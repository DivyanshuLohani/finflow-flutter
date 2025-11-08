import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ReminderTile extends StatelessWidget {
  final String title;
  final String message;
  final DateTime time;
  final IconData icon;
  final VoidCallback? onMore;

  const ReminderTile({
    super.key,
    required this.title,
    required this.message,
    required this.time,
    required this.icon,
    this.onMore,
  });

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inMinutes < 1) return "Just now";
    if (diff.inMinutes < 60) return "${diff.inMinutes}m ago";
    if (diff.inHours < 24) return "${diff.inHours}h ago";
    return DateFormat('d MMM').format(time);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textColor = cs.onSurface;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: cs.primary.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.primary.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          // Icon Bubble
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: cs.primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: textColor, size: 22),
          ),

          const SizedBox(width: 12),

          // Text content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: TextStyle(
                    color: textColor.withOpacity(0.80),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Time + More menu
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatTime(time),
                style: TextStyle(
                  color: textColor.withOpacity(0.75),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: onMore,
                child: Icon(
                  Icons.more_horiz,
                  color: textColor.withOpacity(0.75),
                  size: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
