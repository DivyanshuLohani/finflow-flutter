import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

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
        backgroundColor: AppColors.cardActive,
        child: Icon(Icons.circle, size: 14, color: AppColors.accent),
      ),
      title: Text(title, style: const TextStyle(color: AppColors.textPrimary)),
      subtitle: Text(
        date,
        style: const TextStyle(color: AppColors.textSecondary),
      ),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(amount, style: const TextStyle(color: AppColors.textPrimary)),
          Text(
            payment,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
