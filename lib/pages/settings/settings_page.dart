import 'package:app_settings/app_settings.dart';
import 'package:fin_flow/pages/about_app_page.dart';
import 'package:fin_flow/pages/settings/profile_page.dart';
import 'package:fin_flow/widgets/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../database/dao/daos.dart';
import '../../providers/auth_provider.dart';
import '../../services/csv_service.dart';
import '../../services/sync_service.dart';
import '../../theme/theme_provider.dart';
import '../../widgets/verify_current_pin.dart';
import '../main_screen.dart';
import '../privacy_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userData = context.watch<AuthProvider>().userData;
    final syncService = context.read<SyncService>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        title: Text("Settings", style: Theme.of(context).textTheme.titleLarge),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          children: [
            // --- 2. WRAPPED PROFILE SECTION ---
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfilePage()),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: _glassBoxDecoration(context),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.primary.withOpacity(0.1),
                      foregroundImage:
                          userData != null && userData.image != null
                          ? NetworkImage(userData.image!)
                          : null,
                      child: Icon(Icons.person, size: 38),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        userData != null ? userData.name : "",
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withOpacity(0.6),
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),

            // --- END OF WRAPPED SECTION ---
            const SizedBox(height: 26),

            _sectionLabel("Account", context),
            _settingsItem(Icons.pin, "Change PIN", () {
              showVerifyCurrentPinDialog(context);
            }, context: context),

            const SizedBox(height: 26),

            _sectionLabel("Appearance", context),
            _themeToggle(context),

            const SizedBox(height: 26),
            _sectionLabel("Notifications", context),
            _settingsItem(Icons.notifications, "Notification Settings", () {
              AppSettings.openAppSettings(type: AppSettingsType.notification);
            }, context: context),
            const SizedBox(height: 26),

            _sectionLabel("Data", context),
            _settingsItem(Icons.download_outlined, "Export Data", () async {
              // 1. Make the callback async
              // 2. Get the DAO
              final txDao = context.read<FinTransactionDao>();

              // 3. Create the service
              final csvService = CsvExportService(txDao);

              // 4. Call the function
              // This will open the device's share sheet
              await csvService.exportTransactionsAsCsv();
            }, context: context),
            _settingsItem(Icons.sync, "Sync now", () async {
              // Check if last synced is more than 10 minutes then sync
              final syncService = context.read<SyncService>();
              if (syncService.lastSyncedAt == null ||
                  DateTime.now()
                          .difference(syncService.lastSyncedAt!)
                          .inMinutes >
                      10) {
                try {
                  await syncService.sync();
                  showSnackBar(context, "Synced successfully");
                } catch (e) {
                  showSnackBar(
                    context,
                    "Sync failed",
                    type: SnackBarType.error,
                  );
                }
              } else {
                showSnackBar(context, "Already synced recently");
              }
            }, context: context),

            const SizedBox(height: 26),
            _sectionLabel("About", context),
            _settingsItem(Icons.info_outline, "About App", () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AboutAppPage()),
              );
            }, context: context),
            _settingsItem(Icons.article_outlined, "Privacy Policy", () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PrivacyPolicyPage(),
                ),
              );
            }, context: context),
            _settingsItem(Icons.replay, "Replay Tutorial", () {
              final mainScreenState = context
                  .findAncestorStateOfType<MainScreenState>();
              if (mainScreenState != null) {
                mainScreenState.startTutorialIfFirstTime(force: true);
              }
            }, context: context),
            if (syncService.lastSyncedAt != null) const SizedBox(height: 10),
            if (syncService.lastSyncedAt != null)
              Text(
                "Last synced: ${DateFormat("dd MMM, hh:mm a").format(syncService.lastSyncedAt!)}",
              ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _themeToggle(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProv, _) {
        bool isDark = themeProv.themeMode == ThemeMode.dark;

        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: _glassBoxDecoration(context),
          child: Row(
            children: [
              Icon(
                isDark ? Icons.dark_mode : Icons.light_mode,
                size: 22,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  "Theme",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 15,
                  ),
                ),
              ),
              Switch(
                value: isDark,
                thumbIcon: WidgetStateProperty.resolveWith<Icon?>((
                  Set<WidgetState> states,
                ) {
                  if (themeProv.themeMode == ThemeMode.dark) {
                    return const Icon(Icons.dark_mode);
                  }
                  return const Icon(Icons.light_mode);
                }),
                padding: EdgeInsets.all(0),
                onChanged: (v) => themeProv.toggleTheme(v),
                activeColor: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _settingsItem(
    IconData icon,
    String label,
    VoidCallback onTap, {
    bool isDanger = false,
    required BuildContext context,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: _glassBoxDecoration(context),
        child: Row(
          children: [
            Icon(
              icon,
              size: 22,
              color: isDanger
                  ? Colors.redAccent
                  : Theme.of(context).colorScheme.onSurface,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: isDanger
                      ? Colors.redAccent
                      : Theme.of(context).colorScheme.onSurface,
                  fontSize: 15,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
      ),
    );
  }

  BoxDecoration _glassBoxDecoration(BuildContext context) {
    return BoxDecoration(
      color: Theme.of(context).colorScheme.primary.withOpacity(0.06),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
      ),
    );
  }
}
