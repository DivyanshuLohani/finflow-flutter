import 'package:fin_flow/pages/cateogry/category_page.dart';
import 'package:fin_flow/pages/settings/settings_page.dart';
import 'package:fin_flow/pages/sync_status_pill.dart';
import 'package:fin_flow/pages/transactions/transaction_list.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:showcaseview/showcaseview.dart';

import '../pages/home_page.dart';
import '../services/sync_service.dart';
import '../services/tutorial_service.dart';
import '../widgets/bottom_navigation.dart';
import '../widgets/snack_bar.dart';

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
  bool _isSyncing = true;

  bool _dataSynced = false;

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
    Future.microtask(_initialSync);
  }

  Future<void> _initialSync() async {
    setState(() => _isSyncing = true);

    final sync = context.read<SyncService>();
    final success = await sync.sync();

    if (!success && mounted) {
      showSnackBar(context, "Sync failed.", type: SnackBarType.error);
    }

    if (mounted) {
      setState(() => _isSyncing = false);
    }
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
      showSnackBar(context, "Sync failed.", type: SnackBarType.error);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncChanges();
    }
  }

  Widget _buildSyncOverlay() {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text(
            "Syncing your data…",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          SizedBox(height: 6),
          Text(
            "This may take a moment",
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
        ],
      ),
    );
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
          return true;
        } else {
          setState(() => _currentIndex = 0);
          return false;
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            // MAIN APP
            AnimatedSwitcher(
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
                  child: SlideTransition(
                    position: slideAnimation,
                    child: child,
                  ),
                );
              },
              child: pages[_currentIndex],
            ),

            // SYNC OVERLAY
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              curve: Curves.elasticOut,
              left: 0,
              right: 0,
              bottom: _isSyncing ? 10 : -50,
              child: SyncStatusPill(
                isSyncing: true,
              ),
            )
          ],
        ),
        bottomNavigationBar: BottomNavigation(
          currentIndex: _currentIndex,
          onTabChange: (i) => setState(() => _currentIndex = i),
        ),
      ),
    );
  }
}
