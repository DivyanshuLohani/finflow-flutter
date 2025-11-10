import 'package:fin_flow/utils/currency.dart';
import 'package:flutter/material.dart';

class CategoryGridTile extends StatelessWidget {
  final String name;
  final double amountSpent;
  final double budget;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const CategoryGridTile({
    super.key,
    required this.name,
    required this.amountSpent,
    required this.budget,
    required this.icon,
    required this.color,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textColor = cs.onSurface;

    // Calculate progress, handling 0 budget
    final double progress = (budget > 0) ? amountSpent / budget : 0.0;

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          // Use the category color with opacity for the background
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          // Use a slightly stronger border
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon Bubble
            Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                // A slightly stronger, but still transparent, bubble color
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              // Use the solid category color for the icon itself
              child: Icon(icon, color: color, size: 22),
            ),

            const Spacer(), // Pushes content to the top and bottom
            // Name
            Text(
              name,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),

            // Amount Spent
            Text(
              CurrencyFormatter.format(amountSpent),
              style: TextStyle(
                color: textColor.withOpacity(0.8),
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),

            // // Progress Bar
            // LinearProgressIndicator(
            //   value: progress,
            //   backgroundColor: textColor.withOpacity(0.1),
            //   color: color, // Use the category color for progress
            //   minHeight: 5,
            //   borderRadius: BorderRadius.circular(5),
            // ),
            // const SizedBox(height: 4),
            // // Budget
            // Text(
            //   "of ${NumberFormat.currency(symbol: '\$').format(budget)}",
            //   style: TextStyle(
            //     color: textColor.withOpacity(0.70),
            //     fontSize: 12,
            //   ),
            //   maxLines: 1,
            //   overflow: TextOverflow.ellipsis,
            // ),
          ],
        ),
      ),
    );
  }
}
