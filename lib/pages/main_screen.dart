import 'package:fin_flow/pages/notifications/reminder_page.dart';
import 'package:fin_flow/pages/settings/settings_page.dart';
import 'package:fin_flow/pages/transactions/transaction_list.dart';
import 'package:flutter/material.dart';

import '../models/transaction_item.dart';
import '../pages/home_page.dart';
import '../widgets/bottom_navigation.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final List<TransactionItem> sampleTransactions = [
    TransactionItem(
      title: "Food Delivery",
      date: DateTime(2025, 2, 12),
      amount: 320.50,
      paymentMethod: "UPI",
      isExpense: true,
      category: "Rewards",
    ),
    TransactionItem(
      title: "Uber Ride",
      date: DateTime(2025, 2, 11),
      amount: 149.00,
      paymentMethod: "Cash",
      category: "Rewards",
      isExpense: true,
    ),
    TransactionItem(
      title: "Salary Credit",
      date: DateTime(2025, 2, 1),
      amount: 20000.00,
      paymentMethod: "Bank",
      category: "Salary",
      isExpense: false,
    ),
    TransactionItem(
      title: "Mobile Recharge",
      date: DateTime(2025, 1, 29),
      amount: 249.00,
      paymentMethod: "UPI",
      category: "Recharge",
      isExpense: true,
    ),
    TransactionItem(
      title: "Rewards Cashback",
      date: DateTime(2025, 1, 28),
      amount: 85.00,
      paymentMethod: "Wallet",
      category: "Rewards",
      isExpense: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final List<Widget> _pages = [
      const HomePage(),
      TransactionsPage(transactions: sampleTransactions),
      RemindersPage(),
      SettingsPage(),
    ];
    return Scaffold(
      body: _pages[_currentIndex],

      // floating add button
      floatingActionButton: const FLoatingActionAddButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      bottomNavigationBar: BottomNavigation(
        currentIndex: _currentIndex,
        onTabChange: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}
