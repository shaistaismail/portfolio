import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/utils.dart';
import '../../providers/portfolio_provider.dart';
import '../common/app_card.dart';
import '../common/edit_actions.dart';
import '../common/net_image.dart';
import '../common/section_shell.dart';
import '../forms/certificate_form.dart';
import '../forms/form_shell.dart';

class CertificatesSection extends StatelessWidget {
  const CertificatesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final list = context.watch<PortfolioProvider>().data.certificates;
    return SectionShell(
      id: 'certificates',
      title: 'Certificates',
      subtitle: 'Courses and achievements',
      onAdd: () => showForm(context, const CertificateForm()),
      child: Column(children: [
        for (final c in list)
          AppCard(
            padding: const EdgeInsets.all(14),
            child: Stack(children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: AspectRatio(aspectRatio: 16 / 8, child: NetImage(url: c.imageUrl, emoji: '🎓')),
                ),
                const SizedBox(height: 12),
                Text(c.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16.5)),
                Text([c.issuer, c.year].where((e) => e.isNotEmpty).join(' · '),
                    style: TextStyle(color: AppTheme.muted(context))),
                if (c.verifyLink.isNotEmpty || c.fileUrl.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Wrap(spacing: 8, children: [
                      if (c.verifyLink.isNotEmpty)
                        OutlinedButton(onPressed: () => openUrl(c.verifyLink), child: const Text('Verify ↗')),
                      if (c.fileUrl.isNotEmpty)
                        OutlinedButton(onPressed: () => openUrl(c.fileUrl), child: const Text('View file')),
                    ]),
                  ),
              ]),
              Positioned(top: 8, right: 8, child: EditActions(entity: c)),
            ]),
          ),
      ]),
    );
  }
}