import 'package:fin_flow/theme/app_colors.dart';
import 'package:fin_flow/widgets/transaction/add_bottom_sheet.dart';
import 'package:flutter/material.dart';

class BottomNavigation extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTabChange;

  const BottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTabChange,
  });

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      color: Theme.of(context).scaffoldBackgroundColor,
      elevation: 3,
      child: SizedBox(
        height: 60,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navIcon(Icons.home, 0),
            _navIcon(Icons.check_box_outlined, 1),
            const SizedBox(width: 48),
            _navIcon(Icons.notifications_none, 2),
            _navIcon(Icons.settings, 3),
          ],
        ),
      ),
    );
  }

  Widget _navIcon(IconData icon, int index) {
    final isSelected = currentIndex == index;
    return GestureDetector(
      onTap: () => onTabChange(index),
      child: Icon(
        icon,
        size: 26,
        color: isSelected ? AppColors.accent : Colors.grey.withOpacity(0.7),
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
            if (result != null) {
              print("NEW TRANSACTION: $result");
              // TODO: Add to state/database
            }
          },
          child: const Icon(Icons.add, size: 30),
        ),
      ),
    );
  }
}
