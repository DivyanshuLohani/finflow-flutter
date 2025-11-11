import 'dart:ui';

import 'package:fin_flow/widgets/transaction/add_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:showcaseview/showcaseview.dart';

class BottomNavigation extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTabChange;
  final GlobalKey homeTabKey;
  final GlobalKey settingsTabKey;

  const BottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTabChange,
    required this.homeTabKey,
    required this.settingsTabKey,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(22),
        topRight: Radius.circular(22),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: BottomAppBar(
          color: theme.cardColor.withOpacity(0.35),
          elevation: 10,
          child: SizedBox(
            height: 60,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Showcase(
                  key: homeTabKey,
                  showArrow: true,
                  title: 'Home Dashboard',
                  description:
                      "This is your dashboard, where you'll see your balance and latest entries.",
                  child: _navIcon(Icons.home_outlined, Icons.home, 0, context),
                ),
                _navIcon(Icons.check_box_outlined, Icons.check_box, 1, context),
                const SizedBox(width: 48), // FAB gap remains
                _navIcon(Icons.category_outlined, Icons.category, 2, context),
                Showcase(
                  key: settingsTabKey,
                  title: "Settings",
                  description:
                      "Here you can export your data and manage your account",
                  child: _navIcon(
                    Icons.settings_outlined,
                    Icons.settings,
                    3,
                    context,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navIcon(
    IconData icon,
    IconData selectedIcon,
    int index,
    BuildContext context,
  ) {
    final theme = Theme.of(context);
    final isSelected = currentIndex == index;
    return GestureDetector(
      onTap: () => onTabChange(index),
      child: Icon(
        isSelected ? selectedIcon : icon,
        size: 26,
        color: isSelected
            ? theme.colorScheme.primary
            : theme.colorScheme.onSurface.withOpacity(0.55),
      ),
    );
  }
}

class FLoatingActionAddButton extends StatelessWidget {
  const FLoatingActionAddButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 70),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).primaryColor.withOpacity(0.35),
              blurRadius: 18,
              spreadRadius: 1,
            ),
          ],
        ),
        child: FloatingActionButton(
          shape: const CircleBorder(),
          backgroundColor: Theme.of(context).primaryColor,
          onPressed: () async {
            final result = await showAddTransactionSheet(context);
          },
          child: const Icon(Icons.add, size: 30),
        ),
      ),
    );
  }
}
