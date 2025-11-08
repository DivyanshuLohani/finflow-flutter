import 'package:flutter/material.dart';

class EntryTile extends StatelessWidget {
  final String title;
  final String date;
  final String amount;
  final String payment;

  const EntryTile({
    super.key,
    required this.title,
    required this.date,
    required this.amount,
    required this.payment,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).cardColor,
        child: Icon(Icons.circle, size: 14, color: Theme.of(context).colorScheme.primary),
      ),
      title: Text(title, style: Theme.of(context).textTheme.bodyLarge),
      subtitle: Text(
        date,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(amount, style: Theme.of(context).textTheme.bodyLarge),
          Text(
            payment,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
