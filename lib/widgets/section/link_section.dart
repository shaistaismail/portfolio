import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/utils.dart';
import '../../providers/portfolio_provider.dart';
import '../../providers/ui_provider.dart';
import '../common/app_card.dart';
import '../common/edit_actions.dart';
import '../common/section_shell.dart';
import '../forms/form_shell.dart';
import '../forms/link_form.dart';

class LinksSection extends StatelessWidget {
  const LinksSection({super.key});

  @override
  Widget build(BuildContext context) {
    final list = context.watch<PortfolioProvider>().data.links;

    return SectionShell(
      id: 'links',
      title: 'Links',
      subtitle: 'Find me online',
      onAdd: () => showForm(context, const LinkForm()),
      child: Column(children: [
        for (final l in list)
          AppCard(
            onTap: () async {
              final ui = context.read<UiProvider>();
              if (!await openUrl(l.url)) ui.showToast('Link nahi khula: ${l.url}');
            },
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(gradient: AppTheme.gradient(context), borderRadius: BorderRadius.circular(14)),
                child: Icon(iconForUrl('${l.title} ${l.url}'), color: Colors.white),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  Text(
                    l.url.replaceFirst(RegExp(r'^https?://(www\.)?'), ''),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: AppTheme.muted(context)),
                  ),
                ]),
              ),
              EditActions(entity: l),
              const Icon(Icons.open_in_new_rounded, size: 18),
            ]),
          ),
      ]),
    );
  }
}