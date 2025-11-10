import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class PrivacyPolicyPage extends StatefulWidget {
  const PrivacyPolicyPage({super.key});

  @override
  State<PrivacyPolicyPage> createState() => _PrivacyPolicyPageState();
}

class _PrivacyPolicyPageState extends State<PrivacyPolicyPage> {
  String? _policyContent;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPolicy();
  }

  Future<void> _loadPolicy() async {
    final policyUrl = Uri.parse("https://finflow.divyanshulohani.xyz/privacy");

    try {
      final response = await http.get(policyUrl);
      if (response.statusCode == 200) {
        setState(() {
          _policyContent = response.body;
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = "Failed to load policy. Status code: ${response.statusCode}";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = "Failed to load policy: $e";
        _isLoading = false;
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
        title: Text("Privacy Policy", style: theme.textTheme.titleLarge),
      ),
      body: _buildBody(theme),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Text(
            _error!,
            style: TextStyle(color: theme.colorScheme.error),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    // Use the Html widget to render the fetched content
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      child: Html(
        data: _policyContent ?? "",
        // Style the HTML to match your app's theme
        style: {
          "body": Style(
            backgroundColor: Colors.transparent,
            color: theme.colorScheme.onSurface.withOpacity(0.8),
            fontSize: FontSize(15.0),
            lineHeight: const LineHeight(1.5),
          ),
          "h1": Style.fromTextStyle(theme.textTheme.titleLarge!),
          "h2": Style.fromTextStyle(theme.textTheme.titleMedium!),
          "a": Style(
            color: theme.colorScheme.primary,
            textDecoration: TextDecoration.none,
          ),
        },
        // Make links tappable
        onLinkTap: (url, _, __) {
          if (url != null) {
            launchUrl(Uri.parse(url));
          }
        },
      ),
    );
  }
}
