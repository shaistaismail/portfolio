import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:printing/printing.dart';

import '../../core/app_theme.dart';
import '../../core/utils.dart';

/// Downloads a PDF from [url] and shows every page as an image.
class PdfPagesView extends StatefulWidget {
  final String url;
  const PdfPagesView({super.key, required this.url});

  @override
  State<PdfPagesView> createState() => _PdfPagesViewState();
}

class _PdfPagesViewState extends State<PdfPagesView> {
  late Future<List<Uint8List>> _future = _load();

  @override
  void didUpdateWidget(covariant PdfPagesView old) {
    super.didUpdateWidget(old);
    if (old.url != widget.url) _future = _load();
  }

  Future<List<Uint8List>> _load() async {
    final res = await http.get(Uri.parse(widget.url));
    if (res.statusCode != 200) throw 'PDF download nahi hui (${res.statusCode})';
    final pages = <Uint8List>[];
    await for (final page in Printing.raster(res.bodyBytes, dpi: 110)) {
      pages.add(await page.toPng());
    }
    if (pages.isEmpty) throw 'PDF khali hai';
    return pages;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Uint8List>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(40),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snap.hasError) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              Text('CV preview nahi ban saka:\n${snap.error}',
                  textAlign: TextAlign.center, style: TextStyle(color: AppTheme.muted(context))),
              const SizedBox(height: 10),
              OutlinedButton(onPressed: () => openUrl(widget.url), child: const Text('CV file kholo ↗')),
            ]),
          );
        }
        return Column(children: [
          for (final bytes in snap.data!)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 14, offset: const Offset(0, 4))],
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.memory(bytes, fit: BoxFit.fitWidth, width: double.infinity),
            ),
        ]);
      },
    );
  }
}