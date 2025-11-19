import 'dart:ui';

import 'package:fin_flow/widgets/transaction/add_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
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
          elevation: 0,
          child: SizedBox(
            height: 62,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Showcase(
                  key: homeTabKey,
                  title: 'Home Dashboard',
                  description:
                      "Your dashboard showing your balance and latest entries.",
                  child: _navItem(context, index: 0, icon: LucideIcons.home),
                ),

                _navItem(context, index: 1, icon: LucideIcons.listOrdered),

                const SizedBox(width: 48), // FAB space

                _navItem(context, index: 2, icon: LucideIcons.folder),

                Showcase(
                  key: settingsTabKey,
                  title: "Settings",
                  description: "Manage your account and export your data.",
                  child: _navItem(
                    context,
                    index: 3,
                    icon: LucideIcons.settings,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(
    BuildContext context, {
    required int index,
    required IconData icon,
  }) {
    final isSelected = currentIndex == index;
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;

    return GestureDetector(
      onTap: () => onTabChange(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? 18 : 14,
          vertical: isSelected ? 10 : 8,
        ),
        decoration: BoxDecoration(
          color: isSelected ? accent.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(
          icon,
          size: isSelected ? 30 : 26,
          color: isSelected
              ? accent
              : theme.colorScheme.onSurface.withOpacity(0.55),
        ),
      ),
    );
  }
}

class FLoatingActionAddButton extends StatelessWidget {
  const FLoatingActionAddButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 72),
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
            await showAddTransactionSheet(context);
          },
          child: const Icon(Icons.add, size: 30),
        ),
      ),
    );
  }
}
