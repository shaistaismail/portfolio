import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/utils.dart';
import '../../providers/portfolio_provider.dart';
import '../../providers/ui_provider.dart';
import '../../services/pdf_service.dart';
import '../../services/storage_service.dart';
import '../common/app_card.dart';
import '../common/pdf_pages_view.dart';
import '../common/section_shell.dart';

class CvSection extends StatelessWidget {
  const CvSection({super.key});

  Future<void> _uploadCv(BuildContext context) async {
    final pv = context.read<PortfolioProvider>();
    final ui = context.read<UiProvider>();
    try {
      final f = await Pickers.pdf(maxBytes: 8 * 1024 * 1024);
      if (f == null) return;
      ui.showToast('Uploading CV…');
      await pv.uploadCv(f);
      ui.showToast('CV uploaded ✓');
    } catch (e) {
      ui.showToast('$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = context.watch<PortfolioProvider>().data;
    final p = d.profile;
    final accent = AppTheme.accent(context);
    final muted = AppTheme.muted(context);
    final hasPdf = p.cvFileUrl.isNotEmpty;
    final cvUrl = hasPdf ? p.cvFileUrl : p.cvLink;

    Widget head(String t) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t, style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.2, fontSize: 12.5)),
        const SizedBox(height: 4),
        Container(height: 2, color: accent),
      ]),
    );

    // ---- fallback: data se bana resume card (jab PDF upload nahi) ----
    final autoCard = AppCard(
      padding: const EdgeInsets.all(22),
      child: SizedBox(
        width: double.infinity,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(p.name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
          Text(p.role, style: TextStyle(color: accent, fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 4),
          Text('${p.email} · ${p.phone} · ${p.location}', style: TextStyle(color: muted, fontSize: 12.5)),
          head('PROFILE'),
          Text(p.about, style: const TextStyle(height: 1.5)),
          if (d.skills.isNotEmpty) ...[
            head('SKILLS'),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final s in d.skills)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: accent.withOpacity(0.10), borderRadius: BorderRadius.circular(20)),
                  child: Text(s.name, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: accent)),
                ),
            ]),
          ],
          if (d.experiences.isNotEmpty) ...[
            head('EXPERIENCE'),
            for (final e in d.experiences)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text.rich(TextSpan(children: [
                    TextSpan(text: e.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                    if (e.company.isNotEmpty) TextSpan(text: ', ${e.company}'),
                    TextSpan(text: '  (${e.period})', style: TextStyle(fontStyle: FontStyle.italic, color: muted)),
                  ])),
                  if (e.description.isNotEmpty) Text(e.description, style: const TextStyle(height: 1.4)),
                ]),
              ),
          ],
          if (d.projects.isNotEmpty) ...[
            head('PROJECTS'),
            for (final pr in d.projects)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text.rich(TextSpan(children: [
                  TextSpan(text: pr.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  if (pr.tags.isNotEmpty)
                    TextSpan(text: '  –  ${pr.tags.join(', ')}', style: TextStyle(color: muted)),
                ])),
              ),
          ],
          if (d.certificates.isNotEmpty) ...[
            head('CERTIFICATES'),
            for (final c in d.certificates)
              Padding(padding: const EdgeInsets.only(bottom: 6), child: Text('${c.title} – ${c.issuer} (${c.year})')),
          ],
        ]),
      ),
    );

    return SectionShell(
      id: 'cv',
      title: 'CV / Resume',
      subtitle: hasPdf ? 'Aapki uploaded CV ka data' : 'Built automatically from your data',
      addLabel: '⬆️ Upload CV',
      onAdd: () => _uploadCv(context),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 10, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
          if (cvUrl.isNotEmpty)
            FilledButton(
              onPressed: () async {
                final ui = context.read<UiProvider>();
                if (!await openUrl(cvUrl)) ui.showToast('CV nahi khuli');
              },
              child: const Text('⬇ Open / Download CV'),
            ),
          OutlinedButton(
            onPressed: () async {
              final ui = context.read<UiProvider>();
              try {
                await PdfService.printResume(d);
              } catch (e) {
                ui.showToast('Could not create PDF');
              }
            },
            child: const Text('🖨 Print / Save PDF'),
          ),
        ]),
        const SizedBox(height: 16),
        if (hasPdf) PdfPagesView(url: p.cvFileUrl) else autoCard,
      ]),
    );
  }
}