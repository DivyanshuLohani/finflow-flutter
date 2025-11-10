import 'package:flutter/material.dart';

class CustomInputField extends StatelessWidget {
  final String hint;
  final IconData icon;
  final bool obscure;
  final VoidCallback? onToggleVisibility;
  final TextEditingController? controller;
  final TextInputType? textInputType;
  final String? Function(String?)? validator;

  const CustomInputField({
    super.key,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.onToggleVisibility,
    this.controller,
    this.textInputType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    // Get the current theme from the context
    final theme = Theme.of(context);

    // Using TextFormField to properly handle validation and decoration
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: textInputType,
      validator: validator, // The validator is now correctly applied
      // The text color will be set automatically by the theme
      // (e.g., Colors.black on light theme, Colors.white on dark theme)
      style: theme.textTheme.bodyLarge,
      decoration: InputDecoration(
        hintText: hint,
        // Use the theme's hint color
        hintStyle: TextStyle(color: theme.hintColor),

        // Use the theme's hint color for the prefix icon
        prefixIcon: Icon(icon, color: theme.hintColor, size: 20),

        // Suffix icon for password visibility
        suffixIcon: onToggleVisibility != null
            ? IconButton(
                onPressed: onToggleVisibility,
                icon: Icon(
                  obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  // Use the theme's hint color
                  color: theme.hintColor,
                ),
              )
            : null,

        // --- BORDER STYLING ---
        // This is the default border when not focused
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          // Use the theme's standard border color
          borderSide: BorderSide(color: theme.colorScheme.outline),
        ),
        // This is the border when the field is focused
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          // Use the theme's primary color for a highlight
          borderSide: BorderSide(color: theme.colorScheme.primary, width: 2.0),
        ),
        // This is the border when there is a validation error
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          // Use the theme's error color
          borderSide: BorderSide(color: theme.colorScheme.error, width: 2.0),
        ),
        // This is the border when there is an error AND it's focused
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: theme.colorScheme.error, width: 2.0),
        ),
      ),
    );
  }
}
