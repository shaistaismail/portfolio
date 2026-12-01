import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../providers/ui_provider.dart';

/// Title + subtitle + optional "+ Add" (edit mode only) + keyed for scroll-to.
class SectionShell extends StatelessWidget {
  final String id, title, subtitle;
  final VoidCallback? onAdd;
  final String addLabel;
  final Widget child;

  const SectionShell({
    super.key,
    required this.id,
    required this.title,
    required this.subtitle,
    required this.child,
    this.onAdd,
    this.addLabel = '+ Add',
  });

  @override
  Widget build(BuildContext context) {
    final ui = context.watch<UiProvider>();
    return KeyedSubtree(
      key: ui.keys[id],
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 36, 20, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(subtitle, style: TextStyle(color: AppTheme.muted(context))),
                    ],
                  ),
                ),
                if (ui.editMode && onAdd != null)
                  FilledButton(onPressed: onAdd, child: Text(addLabel)),
              ],
            ),
            const SizedBox(height: 18),
            child,
          ],
        ),
      ),
    );
  }
}