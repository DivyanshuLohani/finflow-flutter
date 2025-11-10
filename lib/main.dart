import 'package:fin_flow/database/dao/daos.dart';
import 'package:fin_flow/pages/splash_decider.dart';
import 'package:fin_flow/services/sync_service.dart';
import 'package:fin_flow/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'database/app_database.dart';
import 'providers/auth_provider.dart';
import 'services/auth_service.dart';
import 'theme/theme_provider.dart';

void main() {
  final db = AppDatabase(); // CHANGE THIS:

  runApp(
    MultiProvider(
      providers: [
        Provider<AppDatabase>(create: (_) => AppDatabase()),
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<FinTransactionDao>(
          create: (context) => FinTransactionDao(context.read<AppDatabase>()),
        ),
        Provider<CategoryDao>(
          create: (context) => CategoryDao(context.read<AppDatabase>()),
        ),

        ChangeNotifierProvider<AuthProvider>(
          create: (context) => AuthProvider(context.read<AuthService>()),
        ),

        ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),

        Provider<SyncService>(
          create: (context) => SyncService(
            context.read<AppDatabase>(),
            context.read<AuthService>(),
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: themeProvider.themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: const SplashDecider(),
    );
  }
}
