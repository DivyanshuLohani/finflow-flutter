import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../pages/pin/set_pin_screen.dart';

Future<void> showVerifyCurrentPinDialog(BuildContext context) {
  return showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => const _VerifyCurrentPinDialog(),
  );
}

class _VerifyCurrentPinDialog extends StatefulWidget {
  const _VerifyCurrentPinDialog();

  @override
  State<_VerifyCurrentPinDialog> createState() =>
      _VerifyCurrentPinDialogState();
}

class _VerifyCurrentPinDialogState extends State<_VerifyCurrentPinDialog>
    with SingleTickerProviderStateMixin {
  final storage = const FlutterSecureStorage();
  String? savedPin;
  List<int> entered = [];
  bool wrongPin = false;

  late AnimationController shakeCtrl;
  late Animation<double> shakeAnim;

  @override
  void initState() {
    super.initState();
    _loadPin();
    shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    shakeAnim = Tween<double>(
      begin: 0,
      end: 12,
    ).chain(CurveTween(curve: Curves.elasticIn)).animate(shakeCtrl);
  }

  Future<void> _loadPin() async {
    savedPin = await storage.read(key: "user_pin");
  }

  @override
  void dispose() {
    shakeCtrl.dispose();
    super.dispose();
  }

  void press(int n) {
    if (entered.length < 4) {
      setState(() => entered.add(n));
      if (entered.length == 4) _check();
    }
  }

  void erase() {
    if (entered.isNotEmpty) setState(() => entered.removeLast());
  }

  void _check() {
    if (entered.join() == savedPin) {
      Navigator.pop(context);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const SetPinScreen(isChangingPin: true),
        ),
      );
    } else {
      HapticFeedback.mediumImpact();
      setState(() => wrongPin = true);
      shakeCtrl.forward(from: 0);

      Future.delayed(const Duration(milliseconds: 450), () {
        setState(() {
          entered.clear();
          wrongPin = false;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Dialog(
          backgroundColor: cs.surface.withOpacity(0.80),
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Verify Current PIN",
                    style: TextStyle(
                      color: cs.onSurface,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // PIN Dots + Shake
                  AnimatedBuilder(
                    animation: shakeCtrl,
                    builder: (_, child) => Transform.translate(
                      offset: Offset(shakeAnim.value, 0),
                      child: child,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(4, (i) {
                        final filled = i < entered.length;
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          height: 14,
                          width: 14,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: wrongPin
                                ? Colors.red
                                : (filled
                                      ? cs.primary
                                      : cs.onSurface.withOpacity(0.4)),
                          ),
                        );
                      }),
                    ),
                  ),

                  const SizedBox(height: 28),
                  _numPad(context),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _numPad(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dialColor = cs.primary.withOpacity(0.07);
    final textColor = cs.onSurface;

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
            if (key == -1) return const SizedBox(width: 60);

            if (key == -2) {
              return IconButton(
                onPressed: erase,
                icon: Icon(
                  Icons.backspace_outlined,
                  color: textColor.withOpacity(0.7),
                ),
              );
            }

            return GestureDetector(
              onTap: () => press(key),
              child: Container(
                margin: const EdgeInsets.all(8),
                height: 58,
                width: 58,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: dialColor,
                  border: Border.all(color: textColor.withOpacity(0.15)),
                ),
                child: Text(
                  "$key",
                  style: TextStyle(fontSize: 21, color: textColor),
                ),
              ),
            );
          }).toList(),
        );
      }).toList(),
    );
  }
}
