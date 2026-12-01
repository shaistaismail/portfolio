import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';

import '../../core/contsatnt.dart';
import '../../providers/portfolio_provider.dart';
import '../../providers/ui_provider.dart';
import '../../services/storage_service.dart';
import '../forms/form_router.dart';
import 'amange_dialog.dart';


/// Floating "+" that expands into quick-add pills (edit mode only).
class SpeedDialFab extends StatelessWidget {
  const SpeedDialFab({super.key});

  @override
  Widget build(BuildContext context) {
    final ui = context.watch<UiProvider>();
    final accent = AppTheme.accent(context);

    Future<void> photo() async {
      final pv = context.read<PortfolioProvider>();
      try {
        final f = await Pickers.image();
        if (f == null) return;
        ui.showToast('Uploading photo…');
        await pv.changePhoto(f);
        ui.showToast('Photo updated');
      } catch (e) {
        ui.showToast('$e');
      }
    }

    final items = <(String, VoidCallback)>[
      ('🛠 Manage all', () => showDialog(context: context, builder: (_) => const ManageDialog())),
      ('🔗 Add link', () => openAddForm(context, ManageTab.links)),
      ('🎓 Add certificate', () => openAddForm(context, ManageTab.certificates)),
      ('💼 Add experience', () => openAddForm(context, ManageTab.experience)),
      ('⚡ Add skill', () => openAddForm(context, ManageTab.skills)),
      ('🚀 Add project', () => openAddForm(context, ManageTab.projects)),
      ('📷 Profile photo', photo),
    ];

    return Stack(children: [
      if (ui.fabOpen)
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: ui.closeFab,
            child: const SizedBox.expand(),
          ),
        ),
      Positioned(
        right: 16,
        bottom: 16,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
          if (ui.fabOpen)
            for (final it in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: AppTheme.card(context),
                  elevation: 4,
                  borderRadius: BorderRadius.circular(24),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () {
                      ui.closeFab();
                      it.$2();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      child: Text(it.$1, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                    ),
                  ),
                ),
              ),
          FloatingActionButton(
            backgroundColor: accent,
            foregroundColor: Colors.white,
            onPressed: ui.toggleFab,
            child: AnimatedRotation(
              turns: ui.fabOpen ? 0.125 : 0,
              duration: const Duration(milliseconds: 200),
              child: const Icon(Icons.add_rounded, size: 30),
            ),
          ),
        ]),
      ),
    ]);
  }
}