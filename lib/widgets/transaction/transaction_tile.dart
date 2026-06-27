import 'dart:ui';

import 'package:fin_flow/database/dao/daos.dart';
import 'package:fin_flow/theme/category_icons.dart';
import 'package:fin_flow/utils/currency.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../pages/transactions/transaction_detail.dart';

class TransactionTile extends StatelessWidget {
  final TransactionWithCategory transactionItem;

  const TransactionTile({super.key, required this.transactionItem});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textColor = cs.onSurface;

    return GestureDetector(
      onTap: () {
        showTransactionDetailSheet(context, transactionItem);
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: cs.primary.withOpacity(0.06),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: cs.primary.withOpacity(0.08)),
            ),
            child: Row(
              children: [
                // Icon Bubble (later category based colors)
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: cs.primary.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    getDummyIcon(transactionItem.category.name, receipt: true),
                    color: textColor,
                    size: 20,
                  ),
                ),

                const SizedBox(width: 14),

                // Title + Date
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transactionItem.category.name,
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        DateFormat(
                          "d MMM yyyy",
                        ).format(transactionItem.tx.date),
                        style: TextStyle(
                          color: textColor.withOpacity(0.75),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                // Amount + Payment method
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      "${transactionItem.tx.type == "EXPENSE" ? '-' : '+'} ${CurrencyFormatter.format(transactionItem.tx.amount)}",
                      style: TextStyle(
                        color: transactionItem.tx.type == "EXPENSE"
                            ? Colors.redAccent
                            : cs.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
