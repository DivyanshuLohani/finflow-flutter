import 'package:fin_flow/widgets/bottom_navigation.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../widgets/home_header.dart';
import '../widgets/latest_entries_list.dart';
import '../widgets/quick_actions.dart';
import '../widgets/summary_cards.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // FAB Placement
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FLoatingActionAddButton(),

      // Bottom Nav Bar
      bottomNavigationBar: BottomNavigation(),

      // Body content scroll
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 14),
          child: Column(
            children: const [
              HomeHeader(),
              // MonthSelector(),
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
