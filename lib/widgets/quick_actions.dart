import 'package:flutter/material.dart';

class QuickActions extends StatelessWidget {
  const QuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    final actions = [
      {"icon": Icons.add, "label": "Savings"},
      {"icon": Icons.alarm, "label": "Remind"},
      {"icon": Icons.pie_chart_outline, "label": "Budget"},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: actions.map((a) {
          return Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(10),
                child: Icon(a["icon"] as IconData, color: Theme.of(context).colorScheme.primary),
              ),
              const SizedBox(height: 6),
              Text(
                a["label"] as String,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 13),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
