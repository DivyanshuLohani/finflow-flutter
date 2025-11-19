import 'package:fin_flow/database/dao/daos.dart';
import 'package:fin_flow/pages/transactions/transaction_detail.dart';
import 'package:fin_flow/utils/currency.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class EntryTile extends StatelessWidget {
  final TransactionWithCategory transaction;

  const EntryTile({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final categoryColor = Color(
      int.parse(
        "FF${transaction.category.color.replaceFirst('#', '')}",
        radix: 16,
      ),
    );
    return ListTile(
      onTap: () {
        showTransactionDetailSheet(context, transaction);
      },
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).cardColor,
        child: Icon(Icons.circle, size: 14, color: categoryColor),
      ),
      title: Text(
        transaction.category.name,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
      subtitle: Text(
        DateFormat("d MMM yyyy").format(transaction.tx.date),
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            CurrencyFormatter.format(transaction.tx.amount),
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          // Text(
          //   payment,
          //   style: Theme.of(
          //     context,
          //   ).textTheme.bodyMedium?.copyWith(fontSize: 12),
          // ),
        ],
      ),
    );
  }
}
