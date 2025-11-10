import 'package:flutter/material.dart';

class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({
    Key? key,
    required this.message,
    this.subMessage,
    this.icon = Icons.inbox_outlined, // Default icon
  }) : super(key: key);

  final String message;
  final String? subMessage;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0), // Add padding
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, size: 80, color: cs.onSurface.withOpacity(0.4)),
            const SizedBox(height: 20),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: cs.onSurface.withOpacity(0.7),
                fontSize: 17,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (subMessage != null) const SizedBox(height: 8),
            if (subMessage != null)
              Text(
                subMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: cs.onSurface.withOpacity(0.5),
                  fontSize: 15,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
