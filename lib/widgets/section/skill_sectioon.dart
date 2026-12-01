import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../providers/portfolio_provider.dart';
import '../../providers/theme_provider.dart';
import '../common/app_card.dart';
import '../common/edit_actions.dart';
import '../common/section_shell.dart';
import '../forms/form_shell.dart';
import '../forms/skill_form.dart';


class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final skills = context.watch<PortfolioProvider>().data.skills;
    final anim = context.watch<ThemeProvider>().animations;
    return SectionShell(
      id: 'skills',
      title: 'Skills',
      subtitle: 'What I work with',
      onAdd: () => showForm(context, const SkillForm()),
      child: Column(children: [
        for (final s in skills)
          AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5))),
                Text('${s.level}%', style: TextStyle(color: AppTheme.muted(context))),
              ]),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: s.level / 100),
                  duration: anim ? const Duration(milliseconds: 900) : Duration.zero,
                  curve: Curves.easeOutCubic,
                  builder: (_, v, __) => Stack(children: [
                    Container(height: 8, color: AppTheme.accent(context).withOpacity(0.12)),
                    FractionallySizedBox(
                      widthFactor: v,
                      child: Container(height: 8, decoration: BoxDecoration(gradient: AppTheme.gradient(context))),
                    ),
                  ]),
                ),
              ),
              Align(alignment: Alignment.centerRight, child: EditActions(entity: s)),
            ]),
          ),
      ]),
    );
  }
}