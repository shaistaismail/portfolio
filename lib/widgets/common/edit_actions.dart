import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/entity_model.dart';
import '../../providers/portfolio_provider.dart';
import '../../providers/ui_provider.dart';
import '../forms/form_router.dart';
import 'dialog.dart';


/// Small pencil + trash buttons shown on cards while edit mode is ON.
class EditActions extends StatelessWidget {
  final Entity entity;
  const EditActions({super.key, required this.entity});

  @override
  Widget build(BuildContext context) {
    if (!context.watch<UiProvider>().editMode) return const SizedBox.shrink();
    return Row(mainAxisSize: MainAxisSize.min, children: [
      _MiniBtn(icon: Icons.edit_rounded, color: Colors.deepOrange, onTap: () => openEditForm(context, entity)),
      const SizedBox(width: 6),
      _MiniBtn(
        icon: Icons.delete_outline_rounded,
        color: Colors.grey,
        onTap: () async {
          final pv = context.read<PortfolioProvider>();
          if (await confirmDialog(context, 'Delete "${entity.label}"?')) {
            await pv.remove(entity);
          }
        },
      ),
    ]);
  }
}

class _MiniBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _MiniBtn({required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    elevation: 1.5,
    borderRadius: BorderRadius.circular(8),
    child: InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(padding: const EdgeInsets.all(6), child: Icon(icon, size: 16, color: color)),
    ),
  );
}