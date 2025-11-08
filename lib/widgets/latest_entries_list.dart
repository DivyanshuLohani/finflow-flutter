import 'package:flutter/material.dart';

import 'entry_tile.dart';

class LatestEntriesList extends StatelessWidget {
  const LatestEntriesList({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            "Latest Entries",
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontSize: 18),
          ),
        ),
        const SizedBox(height: 12),
        const EntryTile(
          title: "Food",
          date: "20 Feb 2024",
          amount: "+ \$20",
          payment: "Google Pay",
        ),
        const EntryTile(
          title: "Uber",
          date: "13 Mar 2024",
          amount: "- \$18",
          payment: "Cash",
        ),
        const EntryTile(
          title: "Shopping",
          date: "11 Mar 2024",
          amount: "- \$400",
          payment: "Paytm",
        ),
      ],
    );
  }
}
