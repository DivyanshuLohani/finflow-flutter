import 'package:fin_flow/pages/cateogry/category_page.dart';
import 'package:fin_flow/pages/settings/settings_page.dart';
import 'package:fin_flow/pages/transactions/transaction_list.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:showcaseview/showcaseview.dart';

import '../pages/home_page.dart';
import '../services/sync_service.dart';
import '../services/tutorial_service.dart';
import '../widgets/bottom_navigation.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => MainScreenState();
}

class MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  int _currentIndex = 0;
  final GlobalKey _homeTabKey = GlobalKey();
  final GlobalKey _addTransactionKey = GlobalKey();
  final GlobalKey _settingsTabKey = GlobalKey();
  final TutorialService _tutorialService = TutorialService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   // startTutorialIfFirstTime();
    // });
    ShowcaseView.register(
      // This configures the "Next" and "Previous" buttons
      blurValue: 10,

      globalTooltipActionConfig: const TooltipActionConfig(
        position: TooltipActionPosition.inside,
        alignment: MainAxisAlignment.spaceBetween,
        actionGap: 20,
      ),

      // These are the "Next" and "Previous" buttons themselves
      globalTooltipActions: [
        TooltipActionButton(
          type: TooltipDefaultActionType.previous,
          textStyle: const TextStyle(color: Colors.white),
          // Hide "Previous" for the first item
          hideActionWidgetForShowcase: [_homeTabKey],
        ),
        TooltipActionButton(
          type: TooltipDefaultActionType.next,
          textStyle: const TextStyle(color: Colors.white),
          // Hide "Next" for the last item
          hideActionWidgetForShowcase: [_settingsTabKey],
        ),
      ],

      // This runs when the tour is finished (not skipped)
      onFinish: () {
        _tutorialService.markHomeTutorialAsSeen();
      },
    );

    // Optionally run first sync on entry
    Future.microtask(_syncChanges);
  }

  @override
  void dispose() {
    super.dispose();
    ShowcaseView.get().unregister();
  }

  void startTutorialIfFirstTime({bool force = false}) async {
    setState(() {
      _currentIndex = 0;
    });
    final bool shouldShow = await _tutorialService.shouldShowHomeTutorial();
    if ((force || shouldShow) && mounted) {
      // 4. Start the showcase!
      ShowcaseView.get().startShowCase([
        _homeTabKey,
        _addTransactionKey,
        _settingsTabKey,
      ]);
    }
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

    return WillPopScope(
      onWillPop: () async {
        if (_currentIndex == 0) {
          // On Home → exit app
          return true;
        } else {
          // Not on Home → go to Home instead of exiting
          setState(() => _currentIndex = 0);
          return false;
        }
      },
      child: Scaffold(
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 150),
          transitionBuilder: (child, animation) {
            final slideAnimation = Tween<Offset>(
              begin: const Offset(0, 0.1),
              end: Offset.zero,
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
          child: pages[_currentIndex],
        ),
        floatingActionButton: Showcase(
          key: _addTransactionKey,
          title: "Add Transactions",
          description: "Tap this button to add a new income or expense.",
          child: FLoatingActionAddButton(),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: BottomNavigation(
          currentIndex: _currentIndex,
          onTabChange: (i) => setState(() => _currentIndex = i),
          homeTabKey: _homeTabKey,
          settingsTabKey: _settingsTabKey,
        ),
      ),
    );
  }
}
