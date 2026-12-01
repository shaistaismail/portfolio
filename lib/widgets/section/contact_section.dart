import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/utils.dart';
import '../../providers/portfolio_provider.dart';
import '../../providers/ui_provider.dart';
import '../common/app_card.dart';
import '../common/section_shell.dart';
import '../forms/form_shell.dart';
import '../forms/profile_form.dart';

class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PortfolioProvider>().data.profile;
    final accent = AppTheme.accent(context);

    Widget info(IconData i, String t, String v, String url) => AppCard(
      onTap: () async {
        final ui = context.read<UiProvider>();
        if (!await openUrl(url)) ui.showToast('Open nahi ho saka');
      },
      padding: const EdgeInsets.all(18),
      child: SizedBox(
        width: double.infinity,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(i, color: accent, size: 28),
          const SizedBox(height: 10),
          Text(t, style: const TextStyle(fontWeight: FontWeight.w800)),
          Text(v, style: TextStyle(color: AppTheme.muted(context))),
        ]),
      ),
    );

    return SectionShell(
      id: 'contact',
      title: 'Contact',
      subtitle: "Let's work together. Reach me anywhere:",
      addLabel: '✏️ Edit',
      onAdd: () => showForm(context, const ProfileForm()),
      child: Column(children: [
        info(Icons.email_rounded, 'Email', p.email, 'mailto:${p.email}'),
        info(Icons.phone_rounded, 'Phone', p.phone, 'tel:${p.phone.replaceAll(' ', '')}'),
        info(Icons.location_on_rounded, 'Location', p.location,
            'https://www.google.com/maps/search/${Uri.encodeComponent(p.location)}'),
        const SizedBox(height: 40),
        Text('© ${DateTime.now().year} ${p.name}', style: TextStyle(color: AppTheme.muted(context))),
        const SizedBox(height: 90),
      ]),
    );
  }
}