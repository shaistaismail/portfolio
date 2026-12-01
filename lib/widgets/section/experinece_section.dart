import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../providers/portfolio_provider.dart';
import '../common/edit_actions.dart';
import '../common/section_shell.dart';

import '../forms/experience_form.drt.dart';
import '../forms/form_shell.dart';

class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final list = context.watch<PortfolioProvider>().data.experiences;
    final accent = AppTheme.accent(context);
    return SectionShell(
      id: 'experience',
      title: 'Experience',
      subtitle: 'My journey',
      onAdd: () => showForm(context, const ExperienceForm()),
      child: Column(children: [
        for (var i = 0; i < list.length; i++)
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SizedBox(
                width: 28,
                child: Column(children: [
                  Container(
                    width: 18,
                    height: 18,
                    margin: const EdgeInsets.only(top: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.card(context),
                      border: Border.all(color: accent, width: 5),
                    ),
                  ),
                  if (i != list.length - 1)
                    Expanded(child: Container(width: 2, color: accent.withOpacity(0.25))),
                ]),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 22, left: 8),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text.rich(TextSpan(children: [
                          TextSpan(text: list[i].title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                          if (list[i].company.isNotEmpty)
                            TextSpan(text: '  ·  ${list[i].company}', style: TextStyle(color: accent, fontWeight: FontWeight.w600)),
                        ])),
                        Text(list[i].period, style: TextStyle(color: AppTheme.muted(context), fontSize: 13)),
                        const SizedBox(height: 4),
                        Text(list[i].description, style: const TextStyle(height: 1.45)),
                      ]),
                    ),
                    EditActions(entity: list[i]),
                  ]),
                ),
              ),
            ]),
          ),
      ]),
    );
  }
}