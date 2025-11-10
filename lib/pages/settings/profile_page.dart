import 'package:fin_flow/pages/auth/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// 1. IMPORT YOUR AUTH PROVIDER
import '../../providers/auth_provider.dart';
import '../../services/sync_service.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userData = context.watch<AuthProvider>().userData;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        title: Text("Profile", style: theme.textTheme.titleLarge),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          children: [
            // Big profile card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: _glassBoxDecoration(context),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                    foregroundImage: userData != null && userData.image != null
                        ? NetworkImage(userData.image!)
                        : null,
                    child: Icon(
                      Icons.person,
                      color: theme.colorScheme.onPrimaryContainer,
                      size: 38,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    userData != null ? userData.name : "",
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    userData != null ? userData.email : "",
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            _sectionLabel("Account Management", context),

            // --- 3. UPDATED LOGOUT BUTTON ---
            _settingsItem(
              Icons.logout,
              "Log Out",
              () async {
                // Use context.read for a one-time function call
                final authProvider = context.read<AuthProvider>();
                final sync = context.read<SyncService>();

                final syncSuccess = await sync.pushAndWipeLocalData();
                if (!syncSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        "Sync failed. Please check your connection and try again.",
                        style: TextStyle(
                          // Use the theme's color for text on an error background
                          color: Theme.of(context).colorScheme.onError,
                        ),
                      ),
                      // Use the theme's main error color
                      backgroundColor: Theme.of(context).colorScheme.error,
                      // Make it "float" to match your glass UI
                      behavior: SnackBarBehavior.floating,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  );
                  return;
                }

                // Call the logout function from your provider
                authProvider.logout();

                // After logging out, navigate to the login screen
                // and clear the entire navigation stack. This prevents
                // the user from pressing "back" and re-entering the app.
                Navigator.of(context).pushAndRemoveUntil(
                  // !! Assumes your login screen is named LoginPage
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              },
              isDanger: true,
              context: context,
            ),
          ],
        ),
      ),
    );
  }

  // --- Re-using your settings item widgets for consistency ---

  Widget _settingsItem(
    IconData icon,
    String label,
    VoidCallback onTap, {
    bool isDanger = false,
    required BuildContext context,
  }) {
    final theme = Theme.of(context);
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
              color: isDanger ? Colors.redAccent : theme.colorScheme.onSurface,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: isDanger
                      ? Colors.redAccent
                      : theme.colorScheme.onSurface,
                  fontSize: 15,
                ),
              ),
            ),
            if (!isDanger) // Don't show arrow for logout
              Icon(
                Icons.arrow_forward_ios,
                color: theme.colorScheme.onSurface.withOpacity(0.6),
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
    final theme = Theme.of(context);
    return BoxDecoration(
      color: theme.colorScheme.primary.withOpacity(0.06),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: theme.colorScheme.primary.withOpacity(0.08)),
    );
  }
}
