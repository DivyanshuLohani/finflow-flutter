import 'package:flutter/material.dart';

import 'entry_tile.dart';

class LatestEntriesList extends StatelessWidget {
  const LatestEntriesList({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            "Latest Entries",
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
        ),
        SizedBox(height: 12),
        EntryTile(
          title: "Food",
          date: "20 Feb 2024",
          amount: "+ \$20",
          payment: "Google Pay",
        ),
        EntryTile(
          title: "Uber",
          date: "13 Mar 2024",
          amount: "- \$18",
          payment: "Cash",
        ),
        EntryTile(
          title: "Shopping",
          date: "11 Mar 2024",
          amount: "- \$400",
          payment: "Paytm",
        ),
      ],
    );
  }
}
