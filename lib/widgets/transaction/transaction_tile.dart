import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/transaction_item.dart';
import '../../pages/transactions/transaction_detail.dart';

class TransactionTile extends StatelessWidget {
  final TransactionItem transactionItem;

  const TransactionTile({super.key, required this.transactionItem});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textColor = cs.onSurface;

    return GestureDetector(
      onTap: () {
        showTransactionDetailSheet(
          context,
          transactionItem,
          (updated) {},
          () {},
        );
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
                  child: Icon(Icons.receipt_long, color: textColor, size: 20),
                ),

                const SizedBox(width: 14),

                // Title + Date
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transactionItem.title,
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        DateFormat("d MMM yyyy").format(transactionItem.date),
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
                      "${transactionItem.isExpense ? '-' : '+'} ₹${transactionItem.amount.toStringAsFixed(2)}",
                      style: TextStyle(
                        color: transactionItem.isExpense
                            ? Colors.redAccent
                            : cs.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      transactionItem.paymentMethod,
                      style: TextStyle(
                        color: textColor.withOpacity(0.75),
                        fontSize: 12,
                      ),
                    ),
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
