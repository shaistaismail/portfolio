import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

// ---- Map parsing helpers (Firestore safe) ----
String ms(Map m, String k, [String d = '']) => (m[k] ?? d).toString();
int mi(Map m, String k, [int d = 0]) {
  final v = m[k];
  if (v is num) return v.toInt();
  return int.tryParse('$v') ?? d;
}

List<String> ml(Map m, String k) =>
    ((m[k] as List?) ?? const []).map((e) => e.toString()).toList();

List<T> parseList<T>(dynamic raw, T Function(Map<String, dynamic>) f) =>
    ((raw as List?) ?? const []).map((e) => f(Map<String, dynamic>.from(e as Map))).toList();

// ---- URL helpers ----
Future<bool> openUrl(String url) async {
  var u = url.trim();
  if (u.isEmpty) return false;
  if (!RegExp(r'^(https?|mailto|tel):', caseSensitive: false).hasMatch(u)) u = 'https://$u';
  try {
    final uri = Uri.parse(u);
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return true;
    return await launchUrl(uri, mode: LaunchMode.platformDefault);
  } catch (_) {
    return false;
  }
}

String domainOf(String url) {
  final u = Uri.tryParse(url.contains('://') ? url : 'https://$url');
  return (u?.host ?? url).replaceFirst('www.', '');
}

IconData iconForUrl(String url) {
  final d = url.toLowerCase();
  if (d.contains('github')) return Icons.code_rounded;
  if (d.contains('linkedin')) return Icons.business_center_rounded;
  if (d.contains('youtube')) return Icons.play_arrow_rounded;
  if (d.contains('facebook')) return Icons.facebook_rounded;
  if (d.contains('instagram')) return Icons.camera_alt_rounded;
  if (d.contains('twitter') || d.contains('x.com')) return Icons.alternate_email_rounded;
  return Icons.link_rounded;
}

String emojiForCategory(String c) {
  switch (c.toLowerCase()) {
    case 'web':
      return '🚀';
    case 'mobile':
      return '📱';
    case 'design':
      return '🎨';
    default:
      return '✨';
  }
}

// ---- Validators ----
class Validators {
  static String? name(String? v) => (v == null || v.trim().length < 2) ? 'Enter your name' : null;
  static String? email(String? v) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((v ?? '').trim()) ? null : 'Enter a valid email';
  static String? message(String? v) => (v == null || v.trim().length < 10) ? 'Message is too short' : null;
  static String? required(String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null;
}

// ---- Text controller bundle for forms ----
class Ctrls {
  final Map<String, TextEditingController> _m;
  Ctrls(Map<String, String> init)
      : _m = init.map((k, v) => MapEntry(k, TextEditingController(text: v)));
  TextEditingController operator [](String k) => _m[k]!;
  String text(String k) => _m[k]!.text.trim();
  void dispose() {
    for (final c in _m.values) {
      c.dispose();
    }
  }
}

List<String> splitCsv(String s) =>
    s.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();