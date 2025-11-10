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
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          Icon(icon, color: Colors.white54, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              obscureText: obscure,
              style: const TextStyle(color: Colors.white),
              controller: controller,
              keyboardType: textInputType,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(color: Colors.white38),
                border: InputBorder.none,
              ),
            ),
          ),
          if (onToggleVisibility != null)
            IconButton(
              onPressed: onToggleVisibility,
              icon: Icon(
                obscure
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: Colors.white54,
              ),
            ),
        ],
      ),
    );
  }
}
