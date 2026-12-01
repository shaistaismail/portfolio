import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/plates.dart';



class ThemeProvider extends ChangeNotifier {
  ThemeProvider._(this._prefs) {
    paletteIndex = (_prefs.getInt('palette') ?? 0).clamp(0, kPalettes.length - 1);
    final c = _prefs.getInt('custom');
    custom = c == null ? null : Color(c);
    mode = ThemeMode.values[(_prefs.getInt('mode') ?? 0).clamp(0, 2)];
    animations = _prefs.getBool('anim') ?? true;
  }

  static Future<ThemeProvider> load() async => ThemeProvider._(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;
  int paletteIndex = 0;
  Color? custom;
  ThemeMode mode = ThemeMode.system; // Auto
  bool animations = true;

  Color get accent => custom ?? kPalettes[paletteIndex].a;

  void setPalette(int i) {
    paletteIndex = i;
    custom = null;
    _prefs.setInt('palette', i);
    _prefs.remove('custom');
    notifyListeners();
  }

  void setCustom(Color c) {
    custom = c;
    _prefs.setInt('custom', c.value);
    notifyListeners();
  }

  void setMode(ThemeMode m) {
    mode = m;
    _prefs.setInt('mode', m.index);
    notifyListeners();
  }

  void toggleAnimations() {
    animations = !animations;
    _prefs.setBool('anim', animations);
    notifyListeners();
  }

  void resetTheme() {
    paletteIndex = 0;
    custom = null;
    mode = ThemeMode.system;
    animations = true;
    _prefs.clear();
    notifyListeners();
  }
}