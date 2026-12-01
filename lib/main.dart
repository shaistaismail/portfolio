import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:my_portfolio_app/providers/feedbackr_provider.dart';
import 'package:my_portfolio_app/services/feedback_repositry.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/portfolio_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/ui_provider.dart';
import 'services/auth_service.dart';
import 'services/portfolio_repositry.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final theme = await ThemeProvider.load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: theme),
        ChangeNotifierProvider(create: (_) => AuthProvider(AuthService())),
        ChangeNotifierProvider(create: (_) => FeedbackProvider(FeedbackRepository())),
        ChangeNotifierProvider(
          create: (_) => PortfolioProvider(PortfolioRepository(), CloudinaryStorageService()),
        ),
        ChangeNotifierProvider(create: (_) => UiProvider()),
      ],
      child: const PortfolioApp(),
    ),
  );
}