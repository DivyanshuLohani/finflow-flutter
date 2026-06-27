import 'dart:ui';

import 'package:fin_flow/database/dao/daos.dart';
import 'package:fin_flow/theme/category_icons.dart';
import 'package:fin_flow/utils/currency.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'edit_transaction_page.dart';

Future showTransactionDetailSheet(
  BuildContext context,
  TransactionWithCategory transaction,
) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _TransactionDetailSheet(transaction: transaction),
  );
}

class _TransactionDetailSheet extends StatelessWidget {
  final TransactionWithCategory transaction;

  const _TransactionDetailSheet({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isExpense = transaction.tx.type == "EXPENSE";
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
        child: Padding(
          padding: EdgeInsets.only(
            left: 22,
            right: 22,
            top: 22,
            bottom: MediaQuery.of(context).viewInsets.bottom + 22,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ───── Drag Handle ─────
              Center(
                child: Container(
                  height: 4,
                  width: 40,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // ───── Header ─────
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      getDummyIcon(transaction.category.name, receipt: true),
                      color: isExpense ? Colors.redAccent : Colors.greenAccent,
                      size: 26,
                    ),
                  ),

                  const SizedBox(width: 14),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          transaction.category.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isExpense
                                ? Colors.red.withOpacity(0.18)
                                : Colors.green.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            isExpense ? "Expense" : "Income",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: isExpense
                                  ? Colors.redAccent
                                  : Colors.greenAccent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // EDIT
                  GestureDetector(
                    onTap: () async {
                      Navigator.pop(context);

                      await showDialog(
                        context: context,
                        barrierColor: Colors.black54,
                        builder: (_) =>
                            EditTransactionDialog(transaction: transaction),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.edit,
                        size: 20,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // DELETE
                  GestureDetector(
                    onTap: () async {
                      final txDao = context.read<FinTransactionDao>();
                      await txDao.softDeleteTransaction(transaction.tx.id);
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.18),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.delete_outline,
                        size: 20,
                        color: Colors.redAccent,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ───── Amount (Hero) ─────
              Center(
                child: Text(
                  "${isExpense ? "-" : "+"} ${CurrencyFormatter.format(transaction.tx.amount)}",
                  style: TextStyle(
                    color: isExpense ? Colors.redAccent : Colors.greenAccent,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              Divider(
                color: Colors.white.withOpacity(0.08),
                thickness: 1,
                height: 30,
              ),

              // ───── Info ─────
              _infoRow(
                "Date",
                DateFormat("EEE, d MMM yyyy").format(transaction.tx.date),
              ),

              _infoRow("Time", DateFormat("HH:mm").format(transaction.tx.date)),

              if (transaction.tx.description != null &&
                  transaction.tx.description!.isNotEmpty)
                _infoRow("Note", transaction.tx.description!),

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white54, fontSize: 14),
          ),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
