import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'providers/theme_provider.dart';
import 'screens/home_screen.dart';

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.watch<ThemeProvider>();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Portfolio',
      theme: AppTheme.build(t.accent, Brightness.light),
      darkTheme: AppTheme.build(t.accent, Brightness.dark),
      themeMode: t.mode,
      home: const HomeScreen(),
    );
  }
}