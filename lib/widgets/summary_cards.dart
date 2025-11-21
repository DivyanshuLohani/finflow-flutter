import 'dart:ui';

import 'package:fin_flow/database/dao/daos.dart';
import 'package:fin_flow/utils/currency.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

enum SummaryRange { day, month, all }

class SummaryCards extends StatefulWidget {
  const SummaryCards({super.key});

  @override
  State<SummaryCards> createState() => _SummaryCardsState();
}

class _SummaryCardsState extends State<SummaryCards> {
  SummaryRange _range = SummaryRange.month;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final txDao = context.watch<FinTransactionDao>();

    /// SELECT STREAM BASED ON CURRENT TAB
    Stream<({double income, double expense})> stream = switch (_range) {
      SummaryRange.day => txDao.watchSummaryToday(),
      SummaryRange.month => txDao.watchSummaryMonth(),
      SummaryRange.all => txDao.watchSummaryAll(),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ---------------- TAB SWITCHER ----------------
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              _rangeChip(context, "All", SummaryRange.all),
              const SizedBox(width: 10),
              _rangeChip(context, "Day", SummaryRange.day),
              const SizedBox(width: 10),
              _rangeChip(context, "Month", SummaryRange.month),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // ---------------- SUMMARY CARDS ----------------
        StreamBuilder(
          stream: stream,
          builder: (context, snapshot) {
            final income = snapshot.data?.income ?? 0.0;
            final expense = snapshot.data?.expense ?? 0.0;
            final remaining = income - expense;

            final items = [
              _SummaryCardData(
                title: "Income",
                amount: CurrencyFormatter.compact(income),
                icon: Icons.add_card_rounded,
              ),
              _SummaryCardData(
                title: "Expense",
                amount: CurrencyFormatter.compact(expense),
                icon: Icons.receipt_long_rounded,
              ),
              _SummaryCardData(
                title: "Remaining",
                amount: CurrencyFormatter.compact(remaining),
                icon: Icons.account_balance_wallet_rounded,
                isPrimary: true,
              ),
            ];

            return SizedBox(
              height: 150,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final item = items[i];
                  final active = item.isPrimary;

                  final cardColor = active
                      ? theme.colorScheme.primary
                      : theme.cardColor.withOpacity(0.5);

                  final onCardColor = active
                      ? theme.colorScheme.onPrimary
                      : theme.colorScheme.onSurface;

                  final iconColor = onCardColor.withOpacity(0.9);

                  return ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                      child: Container(
                        width: 150,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: theme.dividerColor.withOpacity(0.6),
                            width: 0.8,
                          ),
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
        ),
      ],
    );
  }

  // ---------------- FILTER CHIP ----------------
  Widget _rangeChip(BuildContext context, String label, SummaryRange value) {
    final theme = Theme.of(context);
    final bool isSelected = _range == value;

    return GestureDetector(
      onTap: () => setState(() => _range = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary
              : theme.cardColor.withOpacity(0.08),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary.withOpacity(0.4)
                : theme.dividerColor,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: isSelected
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSurface.withOpacity(0.8),
          ),
        ),
      ),
    );
  }

  // ---------------- CARD BUILDER ----------------
  Widget _buildCardContent(
    BuildContext context,
    _SummaryCardData item,
    Color onCardColor,
    Color iconColor,
    ThemeData theme,
  ) {
    if (!item.isPrimary) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(item.icon, color: iconColor, size: 26),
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

    // PRIMARY REMAINING CARD
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
        Text(
          item.amount,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: onCardColor,
          ),
        ),
      ],
    );
  }
}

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
