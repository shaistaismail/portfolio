import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/portfolio_provider.dart';
import '../common/section_shell.dart';
import '../forms/form_shell.dart';
import '../forms/profile_form.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PortfolioProvider>().data.profile;
    return SectionShell(
      id: 'about',
      title: 'About Me',
      subtitle: '',
      addLabel: '✏️ Edit',
      onAdd: () => showForm(context, const ProfileForm()),
      child: Text(p.about, style: const TextStyle(fontSize: 16, height: 1.6)),
    );
  }
}