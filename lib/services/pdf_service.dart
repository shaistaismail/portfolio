import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/portfolio_data.dart';

/// Builds the resume PDF automatically from portfolio data.
class PdfService {
  static Future<Uint8List> buildResume(PortfolioData d) async {
    final p = d.profile;
    final doc = pw.Document();

    pw.Widget h(String t) => pw.Padding(
      padding: const pw.EdgeInsets.only(top: 16, bottom: 6),
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Text(t, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, letterSpacing: 1.2)),
        pw.Divider(thickness: 1.2, height: 6),
      ]),
    );

    const body = pw.TextStyle(fontSize: 10.5);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (_) => [
          pw.Text(p.name, style: pw.TextStyle(fontSize: 26, fontWeight: pw.FontWeight.bold)),
          pw.Text(p.role, style: const pw.TextStyle(fontSize: 13)),
          pw.SizedBox(height: 4),
          pw.Text('${p.email}  |  ${p.phone}  |  ${p.location}', style: const pw.TextStyle(fontSize: 10)),

          h('PROFILE'),
          pw.Text(p.about, style: const pw.TextStyle(fontSize: 11)),

          if (d.skills.isNotEmpty) h('SKILLS'),
          if (d.skills.isNotEmpty)
            pw.Text(d.skills.map((s) => s.name).join('  |  '), style: const pw.TextStyle(fontSize: 11)),

          if (d.experiences.isNotEmpty) h('EXPERIENCE'),
          ...d.experiences.map(
                (e) => pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 8),
              child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                pw.Text('${e.title}, ${e.company}  (${e.period})',
                    style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
                if (e.description.isNotEmpty) pw.Text(e.description, style: body),
              ]),
            ),
          ),

          if (d.projects.isNotEmpty) h('PROJECTS'),
          ...d.projects.map(
                (pr) => pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 5),
              child: pw.Text(
                '${pr.title}${pr.tags.isEmpty ? '' : '  -  ${pr.tags.join(', ')}'}',
                style: body,
              ),
            ),
          ),

          if (d.certificates.isNotEmpty) h('CERTIFICATES'),
          ...d.certificates.map((c) => pw.Text('${c.title} - ${c.issuer} (${c.year})', style: body)),

          if (d.links.isNotEmpty) h('LINKS'),
          ...d.links.map((l) => pw.Text('${l.title}: ${l.url}', style: body)),
        ],
      ),
    );
    return doc.save();
  }

  static Future<void> printResume(PortfolioData d) async {
    final bytes = await buildResume(d);
    await Printing.layoutPdf(onLayout: (_) async => bytes, name: '${d.profile.name} - CV.pdf');
  }
}