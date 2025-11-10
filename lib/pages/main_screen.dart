import 'package:fin_flow/pages/cateogry/category_page.dart';
import 'package:fin_flow/pages/settings/settings_page.dart';
import 'package:fin_flow/pages/transactions/transaction_list.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../pages/home_page.dart';
import '../services/sync_service.dart';
import '../widgets/bottom_navigation.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Optionally run first sync on entry
    Future.microtask(_syncChanges);
  }

  Future<void> _syncChanges() async {
    final sync = context.read<SyncService>();
    final success = await sync.sync();
    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Sync failed. Please check your connection and try again.",
            style: TextStyle(
              // Use the theme's color for text on an error background
              color: Theme.of(context).colorScheme.onError,
            ),
          ),
          // Use the theme's main error color
          backgroundColor: Theme.of(context).colorScheme.error,
          // Make it "float" to match your glass UI
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncChanges();
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      const HomePage(),
      TransactionsPage(),
      CategoriesPage(),
      SettingsPage(),
    ];

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 150),
        transitionBuilder: (child, animation) {
          final slideAnimation = Tween<Offset>(
            begin: const Offset(0, 0.1), // start slightly down
            end: Offset.zero, // end at normal position
          ).animate(animation);

          final fadeAnimation = Tween<double>(
            begin: 0.0,
            end: 1.0,
          ).animate(animation);

          return FadeTransition(
            opacity: fadeAnimation,
            child: SlideTransition(position: slideAnimation, child: child),
          );
        },
        child: pages[_currentIndex], // <- this animates when index changes
      ),
      floatingActionButton: const FLoatingActionAddButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomNavigation(
        currentIndex: _currentIndex,
        onTabChange: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}
