import 'package:flutter/material.dart';

import '../widgets/home_header.dart';
import '../widgets/latest_entries_list.dart';
import '../widgets/quick_actions.dart';
import '../widgets/summary_cards.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 14),
          child: Column(
            children: const [
              HomeHeader(),
              SizedBox(height: 18),
              SummaryCards(),
              QuickActions(),
              SizedBox(height: 6),
              LatestEntriesList(),
              SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }
}
