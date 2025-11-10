import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:http/http.dart' as http; // 1. Import http
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart'; // 2. Import url_launcher

class AboutAppPage extends StatefulWidget {
  const AboutAppPage({super.key});

  @override
  State<AboutAppPage> createState() => _AboutAppPageState();
}

class _AboutAppPageState extends State<AboutAppPage> {
  String _version = "Loading...";
  String _readmeContent = "Loading..."; // 3. Add state for README

  @override
  void initState() {
    super.initState();
    _loadAppInfo(); // 4. Rename load method
  }

  Future<void> _loadAppInfo() async {
    // 3. --- DEFINE YOUR GITHUB URL HERE ---
    // Make sure this is the "raw" content URL
    final readmeUrl = Uri.parse(
      "https://raw.githubusercontent.com/DivyanshuLohani/FinFlow/refs/heads/main/README.md",
    );

    try {
      // Load Version
      final PackageInfo info = await PackageInfo.fromPlatform();
      final String version =
          "Version ${info.version} (Build ${info.buildNumber})";

      // 4. --- LOAD README FROM GITHUB ---
      String readme = "Could not load app info.";
      try {
        final response = await http.get(readmeUrl);
        if (response.statusCode == 200) {
          readme = response.body;
        } else {
          readme =
              "Failed to load content. Status code: ${response.statusCode}";
        }
      } catch (e) {
        readme = "Failed to load content: $e";
      }

      // Set state for both
      setState(() {
        _version = version;
        _readmeContent = readme;
      });
    } catch (e) {
      setState(() {
        _version = "Version not found";
        _readmeContent = "Could not load app info.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        title: Text("About FinFlow", style: theme.textTheme.titleLarge),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Center(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              // We re-use the app logo from your login screen
              Image.asset("assets/images/logo.png", height: 60),
              const SizedBox(height: 16),
              Text(
                "FinFlow",
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _version,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 30),
              // --- 6. INFO CARD IS NOW THE MARKDOWN RENDERER ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: _glassBoxDecoration(context),
                child: MarkdownBody(
                  data: _readmeContent,
                  // 5. --- ADD LINK TAPPING ---
                  onTapLink: (text, href, title) {
                    if (href != null) {
                      launchUrl(Uri.parse(href));
                    }
                  },
                  styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
                    // 8. Style it to match your theme
                    p: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.8),
                      height: 1.5,
                    ),
                    h1: theme.textTheme.titleLarge,
                    h2: theme.textTheme.titleMedium,
                    a: TextStyle(color: theme.colorScheme.primary),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Licenses Card
              GestureDetector(
                onTap: () {
                  showLicensePage(
                    context: context,
                    applicationName: "FinFlow",
                    applicationIcon: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Image.asset("assets/images/logo.png", height: 40),
                    ),
                    applicationVersion: _version.replaceFirst("Version ", ""),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  decoration: _glassBoxDecoration(context),
                  child: Row(
                    children: [
                      Icon(
                        Icons.description_outlined,
                        size: 22,
                        color: theme.colorScheme.onSurface,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          "Open Source Licenses",
                          style: TextStyle(
                            color: theme.colorScheme.onSurface,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Text(
                "© 2025 FinFlow. All rights reserved.",
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Copied from your SettingsPage to match the theme
  BoxDecoration _glassBoxDecoration(BuildContext context) {
    final theme = Theme.of(context);
    return BoxDecoration(
      color: theme.colorScheme.primary.withOpacity(0.06),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: theme.colorScheme.primary.withOpacity(0.08)),
    );
  }
}
