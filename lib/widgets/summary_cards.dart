import 'dart:ui';

import 'package:fin_flow/database/dao/daos.dart';
import 'package:fin_flow/utils/currency.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SummaryCards extends StatelessWidget {
  const SummaryCards({super.key});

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

        final items = [
          {
            "title": "Total Income",
            "amount": CurrencyFormatter.compact(income),
            "active": false,
          },
          {
            "title": "Total Expense",
            "amount": CurrencyFormatter.compact(expense),
            "active": true,
          },
          {
            "title": "Remaining",
            "amount": CurrencyFormatter.compact(remaining),
            "active": false,
          },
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
      },
    );
  }
}
