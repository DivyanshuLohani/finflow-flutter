import 'package:flutter/material.dart';

import '../../models/transaction_item.dart';
import '../../widgets/transaction/transaction_tile.dart';

class TransactionsPage extends StatelessWidget {
  final List<TransactionItem> transactions;

  const TransactionsPage({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        title: Text(
          "Transactions",
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        child: ListView.builder(
          itemCount: transactions.length,
          itemBuilder: (_, i) {
            final t = transactions[i];
            return TransactionTile(transactionItem: t);
          },
        ),
      ),
    );
  }
}
