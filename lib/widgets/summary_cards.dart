import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class SummaryCards extends StatelessWidget {
  const SummaryCards({super.key});

  @override
  Widget build(BuildContext context) {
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

          return ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
              child: Container(
                width: 150,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: (active
                      ? AppColors.accent
                      : Colors.white.withOpacity(0.05)),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.18),
                    width: 0.8,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(
                      Icons.account_balance_wallet_rounded,
                      color: Colors.white.withOpacity(0.9),
                    ),
                    Text(
                      items[i]["title"] as String,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.75),
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      items[i]["amount"] as String,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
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
