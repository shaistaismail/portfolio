import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData build(Color accent, Brightness b) {
    final dark = b == Brightness.dark;
    final scheme = ColorScheme.fromSeed(seedColor: accent, brightness: b).copyWith(primary: accent);
    final base = ThemeData(useMaterial3: true, colorScheme: scheme, brightness: b);
    return base.copyWith(
      scaffoldBackgroundColor: dark ? const Color(0xFF0F1117) : const Color(0xFFF8F6FF),
     
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? const Color(0xFF1B1E27) : const Color(0xFFF1F2F6),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: accent, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        ),
      ),
    );
  }

  static bool isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
  static Color card(BuildContext c) => isDark(c) ? const Color(0xFF1A1D26) : Colors.white;
  static Color muted(BuildContext c) => isDark(c) ? Colors.white60 : Colors.black54;
  static Color accent(BuildContext c) => Theme.of(c).colorScheme.primary;

  static LinearGradient gradient(BuildContext c) {
    final a = accent(c);
    return LinearGradient(colors: [a, Color.lerp(a, Colors.white, 0.28)!]);
  }
}