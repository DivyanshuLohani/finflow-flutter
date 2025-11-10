import 'dart:ui';

import 'package:fin_flow/database/dao/daos.dart';
import 'package:fin_flow/utils/currency.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SummaryCards extends StatelessWidget {
  const SummaryCards({super.key});

  // A small helper class to make the card data type-safe
  Widget _buildCardContent(
    BuildContext context,
    _SummaryCardData item,
    Color onCardColor,
    Color iconColor,
    ThemeData theme,
  ) {
    if (!item.isPrimary) {
      // --- Simple Stat Card (Income/Expense) ---
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(item.icon, color: iconColor, size: 28),
          const Spacer(),
          Text(
            item.title,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: onCardColor.withOpacity(0.75),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item.amount,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontSize: 19,
              fontWeight: FontWeight.w600,
              color: onCardColor,
            ),
          ),
        ],
      );
    }

    // --- Primary Balance Card (Simplified) ---
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween, // Fills the card
      children: [
        // Row for Title and Icon
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.title,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: onCardColor.withOpacity(0.75),
                fontWeight: FontWeight.w600,
              ),
            ),
            Icon(item.icon, color: iconColor, size: 24),
          ],
        ),

        // The main balance amount (made larger to fill space)
        Text(
          item.amount,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontSize: 24, // Larger font size
            fontWeight: FontWeight.bold,
            color: onCardColor,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final txDao = context.watch<FinTransactionDao>();

    return StreamBuilder<({double income, double expense})>(
      stream: txDao.watchSummary(),
      builder: (context, snapshot) {
        final income = snapshot.data?.income ?? 0.0;
        final expense = snapshot.data?.expense ?? 0.0;
        final remaining = income - expense;

        // Simplified list of card data, no custom colors
        final items = [
          _SummaryCardData(
            title: "Total Income",
            amount: CurrencyFormatter.compact(income),
            icon: Icons.add_card_rounded,
          ),
          _SummaryCardData(
            title: "Total Expense",
            amount: CurrencyFormatter.compact(expense),
            icon: Icons.receipt_long_rounded,
          ),
          _SummaryCardData(
            title: "Remaining",
            amount: CurrencyFormatter.compact(remaining),
            icon: Icons.account_balance_wallet_rounded,
            isPrimary: true, // This will still use the primary theme color
          ),
        ];

        return SizedBox(
          height: 150, // Height is good
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemCount: items.length,
            itemBuilder: (_, i) {
              final item = items[i];
              final active = item.isPrimary;

              // --- REVISED COLOR LOGIC (Theme-based) ---
              final cardColor = active
                  ? theme.colorScheme.primary
                  : theme.cardColor.withOpacity(0.5);
              final onCardColor = active
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.onSurface;

              // Icon color is now just based on the card's text color
              final iconColor = onCardColor.withOpacity(0.9);
              // --- END REVISED COLOR LOGIC ---

              return ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                  child: Container(
                    width: 150,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: cardColor, // Use revised color
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: theme.dividerColor, width: 0.8),
                    ),
                    child: _buildCardContent(
                      context,
                      item,
                      onCardColor,
                      iconColor,
                      theme,
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

/// Simplified helper class
class _SummaryCardData {
  final String title;
  final String amount;
  final IconData icon;
  final bool isPrimary;

  _SummaryCardData({
    required this.title,
    required this.amount,
    required this.icon,
    this.isPrimary = false,
  });
}
