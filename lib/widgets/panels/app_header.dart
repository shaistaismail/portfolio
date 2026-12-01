import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';

import '../../core/contsatnt.dart';
import '../../providers/auth_provider.dart';
import '../../providers/portfolio_provider.dart';
import '../../providers/ui_provider.dart';
import '../common/dialog.dart';
import 'amange_dialog.dart';


/// Thin gradient bar at the very top showing scroll progress.
class ScrollProgressBar extends StatelessWidget {
  const ScrollProgressBar({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.select<UiProvider, double>((u) => u.progress);
    return Align(
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: p.clamp(0.02, 1.0),
        child: Container(height: 3, decoration: BoxDecoration(gradient: AppTheme.gradient(context))),
      ),
    );
  }
}

class EditBanner extends StatelessWidget {
  const EditBanner({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    color: AppTheme.accent(context),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    child: const Text(
      '✏️ Edit mode: use ✏️ / 🗑 on cards or "+ Add". Changes are saved to the cloud.',
      textAlign: TextAlign.center,
      style: TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600),
    ),
  );
}

class AppHeader extends StatelessWidget {
  const AppHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final ui = context.watch<UiProvider>();
    final brand = context.select<PortfolioProvider, String>((p) => p.data.profile.brand);
    final accent = AppTheme.accent(context);

    Future<void> toggleEdit() async {
      if (!ui.editMode && !await ensureAdmin(context)) return;
      ui.setEdit(!ui.editMode);
    }

    Future<void> openManage() async {
      if (!await ensureAdmin(context)) return;
      if (context.mounted) {
        showDialog(context: context, builder: (_) => const ManageDialog());
      }
    }

    Widget pill(Widget child, VoidCallback onTap, {bool filled = false, bool active = false}) => Padding(
      padding: const EdgeInsets.only(left: 6),
      child: Material(
        color: filled ? accent : AppTheme.card(context),
        elevation: 1,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: active ? Border.all(color: accent, width: 1.5) : null,
            ),
            child: DefaultTextStyle.merge(
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: filled ? Colors.white : null),
              child: child,
            ),
          ),
        ),
      ),
    );

    return Container(
      color: AppTheme.card(context).withOpacity(0.92),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(children: [
        Expanded(
          child: GestureDetector(
            onTap: ui.scrollToTop,
            child: Text(brand, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: accent)),
          ),
        ),
        pill(const Text('🛠 Manage'), openManage),
        pill(const Text('✏️ Edit'), toggleEdit, filled: ui.editMode),
        pill(Icon(Icons.palette_rounded, size: 18, color: accent), ui.toggleTheme, active: ui.themeOpen),
        pill(Icon(ui.menuOpen ? Icons.close_rounded : Icons.menu_rounded, size: 18), ui.toggleMenu, active: ui.menuOpen),
      ]),
    );
  }
}

/// Dropdown list of sections (hamburger menu).
class NavMenu extends StatelessWidget {
  const NavMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final ui = context.watch<UiProvider>();
    final auth = context.watch<AuthProvider>();
    final accent = AppTheme.accent(context);
    return Material(
      color: AppTheme.card(context),
      elevation: 6,
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final s in kMenuSections)
          InkWell(
            onTap: () => ui.scrollTo(s.id),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
              child: Text(
                s.label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: ui.active == s.id ? FontWeight.w800 : FontWeight.w500,
                  color: ui.active == s.id ? accent : null,
                ),
              ),
            ),
          ),
        if (auth.isAdmin)
          InkWell(
            onTap: () async {
              ui.setEdit(false);
              ui.closePanels();
              await auth.signOut();
            },
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Text('Sign out', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
            ),
          ),
        const SizedBox(height: 6),
      ]),
    );
  }
}