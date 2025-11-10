import 'package:fin_flow/database/dao/daos.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'entry_tile.dart';

class LatestEntriesList extends StatelessWidget {
  const LatestEntriesList({super.key});

  @override
  Widget build(BuildContext context) {
    final dao = context.watch<FinTransactionDao>();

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

        StreamBuilder(
          stream: dao.watchAllWithCategory(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              );
            }

            final list = snapshot.data!;
            if (list.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Text(
                    "No entries yet",
                    style: TextStyle(color: Colors.white54, fontSize: 14),
                  ),
                ),
              );
            }

            // Take latest 5 only
            final recent = list.take(5).toList();

            return Column(
              children: recent
                  .map((row) => EntryTile(transaction: row))
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}
