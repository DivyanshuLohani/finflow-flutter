import 'package:fin_flow/pages/pin/pin_login.dart';
import 'package:fin_flow/pages/pin/set_pin_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../theme/app_colors.dart';
import 'onboarding/page_view.dart';

class SplashDecider extends StatefulWidget {
  const SplashDecider({super.key});

  @override
  State<SplashDecider> createState() => _SplashDeciderState();
}

class _SplashDeciderState extends State<SplashDecider> {
  final storage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    _decideRoute();
  }

  Future<void> _decideRoute() async {
    await Future.delayed(const Duration(milliseconds: 900)); // splash timing

    final token = "hello"; //await storage.read(key: 'auth_token');
    final isPinSet = SharedAppData.getValue(context, "pin_enabled", () {
      return false;
    });
    final pin = await storage.read(key: 'user_pin');

    // USER NOT LOGGED IN → GO TO ONBOARDING (NOT LOGIN DIRECTLY)
    if (token == null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OnboardingPageView()),
      );
      return;
    }
    if (isPinSet && pin != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const PinUnlockScreen()),
      );
      return;
    }
    // USER LOGGED IN BUT PIN IS NOT SET → GO TO SET PIN
    if (pin == null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SetPinScreen()),
      );
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const PinUnlockScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(child: Image.asset("assets/images/logo.png", height: 80)),
    );
  }
}
