import 'package:fin_flow/utils/currency.dart';
import 'package:flutter/material.dart';

class CategoryGridTile extends StatelessWidget {
  final String name;
  final double income;
  final double expense;
  final double spent; // income - expense
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const CategoryGridTile({
    super.key,
    required this.name,
    required this.income,
    required this.expense,
    required this.spent,
    required this.icon,
    required this.color,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textColor = cs.onSurface;

    // Determine color for total
    Color totalColor;
    if (spent < 0) {
      totalColor = Colors.redAccent;
    } else if (spent > 0) {
      totalColor = Colors.greenAccent.withOpacity(0.85);
    } else {
      totalColor = textColor.withOpacity(0.8);
    }

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon container
            Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),

            const Spacer(),

            // Category name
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
            const SizedBox(height: 6),

            // Income + Expense in one line
            Column(
              children: [
                Text(
                  "+${CurrencyFormatter.format(income)}",
                  style: TextStyle(
                    color: textColor.withOpacity(0.5),
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                ),
                // Text(
                //   "   ·   ",
                //   style: TextStyle(
                //     color: textColor.withOpacity(0.4),
                //     fontSize: 12,
                //   ),
                // ),
                Text(
                  "-${CurrencyFormatter.format(expense)}",
                  style: TextStyle(
                    color: textColor.withOpacity(0.5),
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 6),

            // Total (bigger and color-coded)
            Text(
              CurrencyFormatter.format(spent),
              style: TextStyle(
                color: totalColor,
                fontWeight: FontWeight.w700,
                fontSize: 16, // bigger size
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
