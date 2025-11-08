import 'package:flutter/material.dart';

import '../../models/transaction_item.dart';
import '../../widgets/transaction/transaction_tile.dart';

class TransactionsPage extends StatelessWidget {
  final List<TransactionItem> transactions;

  const TransactionsPage({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        title: Text(
          "Transactions",
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      body: transactions.isEmpty
          ? Center(
              child: Text(
                "No transactions yet",
                style: TextStyle(
                  color: cs.onSurface.withOpacity(0.65),
                  fontSize: 15,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 12,
              ).copyWith(bottom: 80),
              physics: const BouncingScrollPhysics(),
              itemCount: transactions.length,
              itemBuilder: (_, index) {
                final t = transactions[index];
                return TransactionTile(transactionItem: t);
              },
            ),
    );
  }
}
