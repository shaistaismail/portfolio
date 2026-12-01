import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';

import '../../core/plates.dart';
import '../../providers/auth_provider.dart';
import '../../providers/portfolio_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/ui_provider.dart';

class ThemeManagerPanel extends StatefulWidget {
  const ThemeManagerPanel({super.key});

  @override
  State<ThemeManagerPanel> createState() => _ThemeManagerPanelState();
}

class _ThemeManagerPanelState extends State<ThemeManagerPanel> {
  bool _confirm = false;
  Timer? _t;

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  Future<void> _reset() async {
    if (!_confirm) {
      setState(() => _confirm = true);
      _t = Timer(const Duration(seconds: 3), () {
        if (mounted) setState(() => _confirm = false);
      });
      return;
    }
    final theme = context.read<ThemeProvider>();
    final pv = context.read<PortfolioProvider>();
    final ui = context.read<UiProvider>();
    final admin = context.read<AuthProvider>().isAdmin;
    theme.resetTheme();
    if (admin) await pv.resetData();
    ui.closePanels();
    ui.showToast(admin ? 'All data reset' : 'Theme reset (sign in to reset data)');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<ThemeProvider>();
    final accent = AppTheme.accent(context);

    Widget label(String s) => Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Text(s, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppTheme.muted(context))),
    );

    Widget modeBtn(String text, ThemeMode m) {
      final sel = t.mode == m;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.only(right: 6),
          child: GestureDetector(
            onTap: () => t.setMode(m),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: sel ? accent : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: sel ? accent : Colors.grey.withOpacity(0.35)),
              ),
              child: Text(text, style: TextStyle(fontWeight: FontWeight.w700, color: sel ? Colors.white : null)),
            ),
          ),
        ),
      );
    }

    return Material(
      color: AppTheme.card(context),
      elevation: 10,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 300,
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('🎨 Theme manager', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          label('Color palette'),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.2,
            children: [
              for (var i = 0; i < kPalettes.length; i++)
                GestureDetector(
                  onTap: () => t.setPalette(i),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [kPalettes[i].a, kPalettes[i].b]),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: (t.custom == null && t.paletteIndex == i)
                            ? (AppTheme.isDark(context) ? Colors.white : Colors.black)
                            : Colors.transparent,
                        width: 2.5,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          label('Custom accent color'),
          GestureDetector(
            onTap: () async {
              final c = await showDialog<Color>(context: context, builder: (_) => _ColorDialog(initial: accent));
              if (c != null) t.setCustom(c);
            },
            child: Container(height: 34, decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(10))),
          ),
          label('Mode'),
          Row(children: [
            modeBtn('Auto', ThemeMode.system),
            modeBtn('☀️ Light', ThemeMode.light),
            modeBtn('🌙 Dark', ThemeMode.dark),
          ]),
          label('Animations'),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: t.toggleAnimations,
              child: Text('✨ Animations: ${t.animations ? 'ON' : 'OFF'}'),
            ),
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: _reset,
            style: TextButton.styleFrom(padding: EdgeInsets.zero, alignment: Alignment.centerLeft),
            child: Text(
              _confirm ? 'Tap again to confirm' : 'Reset all data',
              style: TextStyle(color: _confirm ? Colors.red : null, fontWeight: FontWeight.w600),
            ),
          ),
        ]),
      ),
    );
  }
}

class _ColorDialog extends StatefulWidget {
  final Color initial;
  const _ColorDialog({required this.initial});

  @override
  State<_ColorDialog> createState() => _ColorDialogState();
}

class _ColorDialogState extends State<_ColorDialog> {
  late HSVColor hsv = HSVColor.fromColor(widget.initial);

  @override
  Widget build(BuildContext context) => AlertDialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    title: const Text('Custom accent'),
    content: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(height: 48, decoration: BoxDecoration(color: hsv.toColor(), borderRadius: BorderRadius.circular(12))),
      const SizedBox(height: 10),
      const Align(alignment: Alignment.centerLeft, child: Text('Hue')),
      Slider(value: hsv.hue, min: 0, max: 359, onChanged: (v) => setState(() => hsv = hsv.withHue(v))),
      const Align(alignment: Alignment.centerLeft, child: Text('Saturation')),
      Slider(value: hsv.saturation, onChanged: (v) => setState(() => hsv = hsv.withSaturation(v))),
      const Align(alignment: Alignment.centerLeft, child: Text('Brightness')),
      Slider(value: hsv.value, min: 0.3, onChanged: (v) => setState(() => hsv = hsv.withValue(v))),
    ]),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(onPressed: () => Navigator.pop(context, hsv.toColor()), child: const Text('Apply')),
    ],
  );
}