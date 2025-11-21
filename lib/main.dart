import 'package:fin_flow/database/dao/daos.dart';
import 'package:fin_flow/pages/splash_decider.dart';
import 'package:fin_flow/services/notification_service.dart';
import 'package:fin_flow/services/sync_service.dart';
import 'package:fin_flow/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:workmanager/workmanager.dart';

import 'database/app_database.dart';
import 'providers/auth_provider.dart';
import 'services/auth_service.dart';
import 'theme/theme_provider.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    // This is where you'll trigger the sync.
    // You'll need to re-initialize your services here
    final db = AppDatabase();
    final authService = AuthService();
    final syncService = SyncService(db, authService);
    try {
      await syncService.sync();
      return Future.value(true);
    } catch (e) {
      return Future.value(false);
    }
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();
  final notificationService = NotificationService();
  await notificationService.init();
  await notificationService.scheduleDailyNotification();

  final db = AppDatabase(); // CHANGE THIS:
  await GoogleSignIn.instance.initialize(
    serverClientId:
        '705509431053-9rkafqemqdr37dq6q7101tb9ju7vhok9.apps.googleusercontent.com',
  );
  Workmanager().initialize(callbackDispatcher);
  Workmanager().registerPeriodicTask(
    "1",
    "sync",
    frequency: const Duration(hours: 6),
  );
  runApp(
    MultiProvider(
      providers: [
        Provider<AppDatabase>(create: (_) => AppDatabase()),
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<NotificationService>(create: (_) => notificationService),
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
