import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/theme_provider.dart';
import '../../widgets/verify_current_pin.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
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
            // Profile section
            Container(
              padding: const EdgeInsets.all(18),
              decoration: _glassBoxDecoration(context),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.1),
                    child: Icon(
                      Icons.person,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      "Your Name",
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

            const SizedBox(height: 26),

            _sectionLabel("Account", context),
            _settingsItem(
              Icons.email_outlined,
              "Change Email",
              () {},
              context: context,
            ),
            _settingsItem(
              Icons.lock_outline,
              "Change Password",
              () {},
              context: context,
            ),
            _settingsItem(Icons.pin, "Change PIN", () {
              showVerifyCurrentPinDialog(context);
            }, context: context),

            const SizedBox(height: 26),

            _sectionLabel("Appearance", context),
            _themeToggle(context),

            const SizedBox(height: 26),

            _sectionLabel("Data", context),
            _settingsItem(
              Icons.download_outlined,
              "Export Data",
              () {},
              context: context,
            ),
            _settingsItem(
              Icons.delete_outline,
              "Clear All Data",
              () {},
              isDanger: true,
              context: context,
            ),

            const SizedBox(height: 26),

            _sectionLabel("About", context),
            _settingsItem(
              Icons.info_outline,
              "About App",
              () {},
              context: context,
            ),
            _settingsItem(
              Icons.article_outlined,
              "Terms & Policy",
              () {},
              context: context,
            ),

            const SizedBox(height: 40),

            // Logout
            GestureDetector(
              onTap: () {},
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.red.withOpacity(0.85),
                ),
                alignment: Alignment.center,
                child: const Text(
                  "LOG OUT",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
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
                Icons.brightness_6,
                size: 22,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  "Dark Mode",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 15,
                  ),
                ),
              ),
              Switch(
                value: isDark,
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
