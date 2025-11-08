import 'dart:ui';

import 'package:flutter/material.dart';

class SummaryCards extends StatelessWidget {
  const SummaryCards({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = [
      {"title": "Total Salary", "amount": "\$1,289.38", "active": false},
      {"title": "Total Expense", "amount": "\$298.16", "active": true},
      {"title": "Monthly Budget", "amount": "\$3,380.00", "active": false},
    ];

    return SizedBox(
      height: 150,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemCount: items.length,
        itemBuilder: (_, i) {
          final active = items[i]["active"] as bool;
          final cardColor = active
              ? theme.colorScheme.primary
              : theme.cardColor;
          final onCardColor = active
              ? theme.colorScheme.onPrimary
              : theme.colorScheme.onSurface;

          return ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
              child: Container(
                width: 150,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cardColor.withOpacity(active ? 1.0 : 0.5),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: theme.dividerColor, width: 0.8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(
                      Icons.account_balance_wallet_rounded,
                      color: onCardColor.withOpacity(0.9),
                    ),
                    Text(
                      items[i]["title"] as String,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: onCardColor.withOpacity(0.75),
                      ),
                    ),
                    Text(
                      items[i]["amount"] as String,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        color: onCardColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
