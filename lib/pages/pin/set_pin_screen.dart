import 'package:fin_flow/pages/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class SetPinScreen extends StatefulWidget {
  final bool isChangingPin;
  const SetPinScreen({super.key, this.isChangingPin = false});

  @override
  State<SetPinScreen> createState() => _SetPinScreenState();
}

class _SetPinScreenState extends State<SetPinScreen> {
  final auth = LocalAuthentication();
  final storage = const FlutterSecureStorage();
  List<int> pin = [];
  String? confirmedPin;

  @override
  void initState() {
    super.initState();

    _authenticateUser();
  }

  void _authenticateUser() async {
    try {
      final bool didAuthenticate = await auth.authenticate(
        localizedReason: 'Please authenticate to continue',
      );
      return;
    } on LocalAuthException catch (e) {
      if (e.code == LocalAuthExceptionCode.noBiometricHardware) {
        // continue with setting the pin basically return
        return;
      }
      // This should show some error and put the user back
    }
  }

  void onKeyPress(int number) {
    if (pin.length < 4) {
      setState(() => pin.add(number));
    }
    if (pin.length == 4) {
      if (confirmedPin == null) {
        confirmedPin = pin.join();
        setState(() => pin.clear());
      } else if (pin.join() == confirmedPin) {
        savePin(pin.join());
      } else {
        setState(() => pin.clear());
        confirmedPin = null; // reset
      }
    }
  }

  Future<void> savePin(String p) async {
    await storage.write(key: 'user_pin', value: p);
    SharedAppData.setValue(context, "pin_enabled", true);
    if (widget.isChangingPin) {
      Navigator.pop(context); // return to Settings
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
      );
    }
  }

  void onBackspace() {
    if (pin.isNotEmpty) {
      setState(() => pin.removeLast());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              confirmedPin == null ? "Create a PIN" : "Confirm PIN",
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(fontSize: 22),
            ),
            const SizedBox(height: 24),

            // Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (i) {
                bool filled = i < pin.length;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  height: 16,
                  width: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: filled
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).disabledColor,
                  ),
                );
              }),
            ),

            const SizedBox(height: 50),

            // KEYPAD
            _buildKeypad(),
          ],
        ),
      ),
    );
  }

  Widget _buildKeypad() {
    final keys = [
      [1, 2, 3],
      [4, 5, 6],
      [7, 8, 9],
      [-1, 0, -2],
    ];

    return Column(
      children: keys.map((row) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: row.map((key) {
            if (key == -1) return _emptyKey();
            if (key == -2) return _backspaceKey();
            return _numberKey(key);
          }).toList(),
        );
      }).toList(),
    );
  }

  Widget _numberKey(int n) {
    return GestureDetector(
      onTap: () => onKeyPress(n),
      child: Container(
        margin: const EdgeInsets.all(12),
        height: 72,
        width: 72,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Text(
          "$n",
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 24),
        ),
      ),
    );
  }

  Widget _backspaceKey() {
    return GestureDetector(
      onTap: onBackspace,
      child: Container(
        margin: const EdgeInsets.all(12),
        height: 72,
        width: 72,
        alignment: Alignment.center,
        child: Icon(
          Icons.backspace_outlined,
          color: Theme.of(context).textTheme.bodyMedium?.color,
          size: 26,
        ),
      ),
    );
  }

  Widget _emptyKey() => const SizedBox(width: 96);
}
