import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

import '../core/configure.dart';

class PickedFile {
  final String name;
  final Uint8List bytes;
  PickedFile(this.name, this.bytes);
}

class Pickers {
  /// Opens the system picker. Throws a String message when a file is too big.
  static Future<List<PickedFile>> pick({
    FileType type = FileType.any,
    List<String>? ext,
    bool multi = false,
    int? maxBytes,
  }) async {
    final t = ext != null ? FileType.custom : type;

    final List<PlatformFile> files;
    if (multi) {
      files = await FilePicker.pickFiles(type: t, allowedExtensions: ext);
    } else {
      final one = await FilePicker.pickFile(type: t, allowedExtensions: ext);
      files = one == null ? <PlatformFile>[] : [one];
    }
    if (files.isEmpty) return [];

    final out = <PickedFile>[];
    for (final f in files) {
      final data = await f.readAsBytes();
      if (maxBytes != null && data.length > maxBytes) {
        throw 'File too large (max ${(maxBytes / 1024).round()} KB)';
      }
      out.add(PickedFile(f.name, data));
    }
    return out;
  }

  static Future<PickedFile?> image() async {
    final l = await pick(type: FileType.image, maxBytes: 8 * 1024 * 1024);
    return l.isEmpty ? null : l.first;
  }

  static Future<PickedFile?> pdf({int? maxBytes}) async {
    final l = await pick(ext: ['pdf'], maxBytes: maxBytes);
    return l.isEmpty ? null : l.first;
  }

  static Future<List<PickedFile>> videos({int maxBytes = 40 * 1024 * 1024}) =>
      pick(type: FileType.video, multi: true, maxBytes: maxBytes);
}

abstract class StorageService {
  /// Uploads a file and returns its public https URL.
  Future<String> upload(PickedFile f, String folder);
}

/// Cloudinary unsigned upload (images, videos, PDF).
class CloudinaryStorageService implements StorageService {
  CloudinaryStorageService({this.cloudName = kCloudName, this.uploadPreset = kUploadPreset});

  final String cloudName;
  final String uploadPreset;

  String _safe(String n) => n.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');

  bool _isVideo(String name) {
    final n = name.toLowerCase();
    return n.endsWith('.mp4') || n.endsWith('.mov') || n.endsWith('.webm') || n.endsWith('.mkv');
  }

  @override
  Future<String> upload(PickedFile f, String folder) async {
    if (cloudName.isEmpty || cloudName == 'YOUR_CLOUD_NAME') {
      throw 'Cloudinary cloud name set nahi hai (lib/core/configure.dart)';
    }

    final video = _isVideo(f.name);
    final uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/$cloudName/${video ? 'video' : 'auto'}/upload');
    final timeout = video ? const Duration(minutes: 8) : const Duration(minutes: 2);

    Object? lastError;
    for (var attempt = 1; attempt <= 2; attempt++) {
      try {
        final req = http.MultipartRequest('POST', uri)
          ..fields['upload_preset'] = uploadPreset
          ..fields['folder'] = 'portfolio/$folder'
          ..files.add(http.MultipartFile.fromBytes('file', f.bytes, filename: _safe(f.name)));

        final streamed = await req.send().timeout(timeout);
        final res = await http.Response.fromStream(streamed);

        Map<String, dynamic> body = {};
        try {
          body = jsonDecode(res.body) as Map<String, dynamic>;
        } catch (_) {}

        if (res.statusCode != 200) {
          final msg = (body['error'] as Map?)?['message'] ?? res.body;
          throw 'Cloudinary (${res.statusCode}): $msg';
        }

        final url = body['secure_url'] as String?;
        if (url == null || url.isEmpty) throw 'Cloudinary ne URL nahi diya';
        return url;
      } on TimeoutException {
        lastError =
        'Timeout: "${f.name}" upload mein bahut der lagi (internet slow ya file bari)';
      } on http.ClientException catch (e) {
        lastError = 'Connection error: ${e.message}';
      } catch (e) {
        throw '$e';
      }
      if (attempt == 1) await Future.delayed(const Duration(seconds: 2));
    }
    throw '$lastError';
  }
}