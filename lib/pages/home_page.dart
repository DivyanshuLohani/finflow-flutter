import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../database/dao/daos.dart';
import '../widgets/charts/category_pie_chart.dart';
import '../widgets/charts/income_expeonse_bar_chart.dart';
import '../widgets/home_header.dart';
import '../widgets/latest_entries_list.dart';
import '../widgets/summary_cards.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final txDao = context.watch<FinTransactionDao>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 14),
          child: Column(
            children: [
              HomeHeader(),
              SizedBox(height: 18),
              SummaryCards(),
              SizedBox(height: 20),
              LatestEntriesList(),
              SizedBox(height: 28),
              // Category Spend Pie Chart
              // StreamBuilder(
              //   stream: txDao.watchCategorySpendingThisMonth(),
              //   builder: (_, snapshot) {
              //     if (!snapshot.hasData) return SizedBox(height: 200);
              //     return Padding(
              //       padding: const EdgeInsets.all(16),
              //       child: SizedBox(
              //         height: 260,
              //         child: CategoryPieChart(data: snapshot.data!),
              //       ),
              //     );
              //   },
              // ),
              //
              // const SizedBox(height: 20),
              //
              // // Monthly Income vs Expense Chart
              // StreamBuilder(
              //   stream: txDao.watchMonthlyIncomeExpense(),
              //   builder: (_, snapshot) {
              //     if (!snapshot.hasData) return SizedBox(height: 240);
              //     return Padding(
              //       padding: const EdgeInsets.all(16),
              //       child: SizedBox(
              //         height: 260,
              //         child: IncomeExpenseBarChart(data: snapshot.data!),
              //       ),
              //     );
              //   },
              // ),
            ],
          ),
        ),
      ),
    );
  }
}
