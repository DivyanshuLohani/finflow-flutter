import 'package:fin_flow/pages/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class PinUnlockScreen extends StatefulWidget {
  const PinUnlockScreen({super.key});

  @override
  State<PinUnlockScreen> createState() => _PinUnlockScreenState();
}

class _PinUnlockScreenState extends State<PinUnlockScreen>
    with SingleTickerProviderStateMixin {
  final storage = const FlutterSecureStorage();
  final LocalAuthentication auth = LocalAuthentication();
  late AnimationController _fallController;
  late List<Animation<double>> _fallOffsets;
  late List<Animation<double>> _fadeAnimations;

  bool wrongPin = false;

  List<int> entered = [];
  String? savedPin;
  bool showPinUI = false; // <-- Show PIN only if biometrics fail

  void initState() {
    super.initState();
    _loadPin();
    _tryBiometricUnlock();

    _fallController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _fallOffsets = List.generate(4, (i) {
      return Tween<double>(begin: 0, end: 40).animate(
        CurvedAnimation(
          parent: _fallController,
          curve: Interval(i * 0.15, 1.0, curve: Curves.easeOut),
        ),
      );
    });

    _fadeAnimations = List.generate(4, (i) {
      return Tween<double>(begin: 1, end: 0).animate(
        CurvedAnimation(
          parent: _fallController,
          curve: Interval(i * 0.15, 1.0, curve: Curves.easeOut),
        ),
      );
    });

    _fallController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _fallController.reset();
        setState(() {
          entered.clear(); // clear pin after animation
        });
      }
    });
  }

  @override
  void dispose() {
    _fallController.dispose();
    super.dispose();
  }

  Future<void> _loadPin() async {
    savedPin = await storage.read(key: 'user_pin');
  }

  Future<void> _tryBiometricUnlock() async {
    try {
      bool canCheck = await auth.canCheckBiometrics;
      if (!canCheck) return _showPin();

      bool didAuthenticate = await auth.authenticate(
        localizedReason: 'Unlock FinFlow',
      );

      if (didAuthenticate) {
        _unlock();
      } else {
        _showPin();
      }
    } catch (e) {
      _showPin();
    }
  }

  void _showPin() {
    setState(() => showPinUI = true);
  }

  void _unlock() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainScreen()),
    );
  }

  void press(int n) {
    if (entered.length < 4) {
      setState(() => entered.add(n));
      if (entered.length == 4) _checkPin();
    }
  }

  void _checkPin() {
    if (entered.join() == savedPin) {
      _unlock();
    } else {
      HapticFeedback.mediumImpact(); // <----
      setState(() {
        wrongPin = true;
      });

      _fallController.forward();

      Future.delayed(const Duration(milliseconds: 450), () {
        setState(() {
          entered.clear();
          wrongPin = false;
        });
      });
    }
  }

  void back() {
    if (entered.isNotEmpty) setState(() => entered.removeLast());
  }

  @override
  @override
  Widget build(BuildContext context) {
    if (!showPinUI) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: const Center(
          child: CircularProgressIndicator(color: Colors.white70),
        ),
      );
    }

    final baseColor = Colors.white.withOpacity(0.4);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Column(
                children: [
                  // Show Image
                  Image.asset("assets/images/logo.png", height: 100),

                  const SizedBox(height: 18),

                  Text(
                    "Unlock to Continue",
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    "Enter your PIN",
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),

                  const SizedBox(height: 32),

                  // DOTS (with shake animation)
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      // STATIC DOTS (real PIN state)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(4, (i) {
                          bool filled = i < entered.length;
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 14),
                            height: 18,
                            width: 18,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: filled
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context).disabledColor,
                            ),
                          );
                        }),
                      ),
                    ],
                  ),

                  const SizedBox(height: 50),
                ],
              ),
            ),

            // KEYPAD
            _buildGoogleStyleKeypad(),
          ],
        ),
      ),
    );
  }

  Widget _buildGoogleStyleKeypad() {
    Widget key(int number) => Expanded(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => press(number),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                height: 50,
                alignment: Alignment.center,
                child: Text(
                  "$number",
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: 32,
                        fontWeight: FontWeight.w400,
                      ),
                ),
              ),
            ),
          ),
        );

    Widget empty() => const Expanded(child: SizedBox());

    Widget backspace() => Expanded(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: back,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                height: 85,
                alignment: Alignment.center,
                child: Icon(
                  Icons.backspace_outlined,
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                  size: 26,
                ),
              ),
            ),
          ),
        );

    return Column(
      children: [
        Row(children: [key(1), key(2), key(3)]),
        Row(children: [key(4), key(5), key(6)]),
        Row(children: [key(7), key(8), key(9)]),
        Row(children: [empty(), key(0), backspace()]),
      ],
    );
  }
}
