import 'package:flutter/material.dart';

enum SnackBarType { success, error }

void showSnackBar(
  BuildContext context,
  String message, {
  SnackBarType type = SnackBarType.success,
}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        message,
        style: TextStyle(
          // Use the theme's color for text on an error background
          color: type == SnackBarType.error
              ? Theme.of(context).colorScheme.onSurface
              : Theme.of(context).colorScheme.onSurface,
        ),
      ),
      // Use the theme's main error color
      backgroundColor: type == SnackBarType.error
          ? Theme.of(context).colorScheme.onError
          : Theme.of(context).colorScheme.primary,
      // Make it "float" to match your glass UI
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
