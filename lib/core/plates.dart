import 'package:flutter/material.dart';

class AppPalette {
  final String name;
  final Color a;
  final Color b;
  const AppPalette(this.name, this.a, this.b);
}

const kPalettes = <AppPalette>[
  AppPalette('Violet', Color(0xFF6D4AFF), Color(0xFF8B6CFF)),
  AppPalette('Mint', Color(0xFF12C2A0), Color(0xFF3EE0B9)),
  AppPalette('Sunset', Color(0xFFFF5E62), Color(0xFFFF9966)),
  AppPalette('Cyan', Color(0xFF14B8D4), Color(0xFF3DD6E8)),
  AppPalette('Crimson', Color(0xFFE11D48), Color(0xFFFB7185)),
  AppPalette('Amber', Color(0xFFD97706), Color(0xFFF5B50A)),
  AppPalette('Grape', Color(0xFF9333EA), Color(0xFFD946EF)),
  AppPalette('Ocean', Color(0xFF2563EB), Color(0xFF0D9488)),
];