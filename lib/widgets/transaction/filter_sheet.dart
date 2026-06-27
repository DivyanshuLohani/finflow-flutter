import 'dart:ui';

import 'package:flutter/material.dart';

import '../../database/app_database.dart';
import '../../theme/app_colors.dart';

class FilterSheet extends StatefulWidget {
  final String? selectedType;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? sortBy;
  final double? minAmount;
  final double? maxAmount;
  final List<String> selectedCategories;

  final List<CategoryData> categories;

  final Function({
    String? type,
    DateTime? start,
    DateTime? end,
    String? sortBy,
    double? minAmount,
    double? maxAmount,
    List<String>? categories,
  })
  onApply;

  final VoidCallback onClear;

  const FilterSheet({
    super.key,
    required this.selectedType,
    required this.startDate,
    required this.endDate,
    required this.sortBy,
    required this.minAmount,
    required this.maxAmount,
    required this.selectedCategories,
    required this.categories,
    required this.onApply,
    required this.onClear,
  });

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  String? type;
  DateTime? start;
  DateTime? end;

  // Sorting options
  String? sortBy;

  // Amount range
  double minAmount = 0;
  double maxAmount = 50000000;

  RangeValues? amountRange;

  // Categories
  List<String> selectedCategories = [];

  @override
  void initState() {
    super.initState();

    type = widget.selectedType;
    start = widget.startDate;
    end = widget.endDate;

    sortBy = widget.sortBy;

    selectedCategories = [...widget.selectedCategories];

    minAmount = widget.minAmount ?? 0;
    maxAmount = widget.maxAmount ?? 50000;

    amountRange = RangeValues(minAmount, maxAmount);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    bool todaySelected = false;
    bool yesterdaySelected = false;
    bool monthSelected = false;

    if (start != null && end != null) {
      final now = DateTime.now();

      final todayStart = DateTime(now.year, now.month, now.day);
      final tomorrowStart = todayStart.add(const Duration(days: 1));

      final yesterdayStart = todayStart.subtract(const Duration(days: 1));

      final monthStart = DateTime(now.year, now.month, 1);
      final nextMonthStart = DateTime(now.year, now.month + 1, 1);

      todaySelected =
          start!.isAtSameMomentAs(todayStart) &&
          end!.isAtSameMomentAs(tomorrowStart);

      yesterdaySelected =
          start!.isAtSameMomentAs(yesterdayStart) &&
          end!.isAtSameMomentAs(todayStart);

      monthSelected =
          start!.isAtSameMomentAs(monthStart) &&
          end!.isAtSameMomentAs(nextMonthStart);
    }

    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(26),
        topRight: Radius.circular(26),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
        child: AnimatedPadding(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Material(
            color: Colors.transparent,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Scrollable content
                Flexible(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        top: 22,
                        left: 22,
                        right: 22,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Handle
                          Center(
                            child: Container(
                              width: 45,
                              height: 5,
                              decoration: BoxDecoration(
                                color: Colors.white24,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          Center(
                            child: Text(
                              "Filters",
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),

                          const SizedBox(height: 28),

                          // TYPE FILTER
                          _sectionTitle("Transaction Type"),
                          Wrap(
                            spacing: 10,
                            children: [
                              _typeChip("All", null),
                              _typeChip("Income", "INCOME"),
                              _typeChip("Expense", "EXPENSE"),
                            ],
                          ),

                          const SizedBox(height: 28),

                          // DATE FILTER
                          _sectionTitle("Quick Date Filters"),
                          Wrap(
                            spacing: 10,
                            children: [
                              _dateButton("Today", _selectToday, todaySelected),
                              _dateButton(
                                "Yesterday",
                                _selectYesterday,
                                yesterdaySelected,
                              ),
                              _dateButton(
                                "This Month",
                                _selectThisMonth,
                                monthSelected,
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          GestureDetector(
                            onTap: _selectCustomRange,
                            child: Text(
                              "Select Custom Range",
                              style: TextStyle(
                                color: AppColors.accent,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),

                          const SizedBox(height: 28),

                          // CATEGORY FILTER
                          _sectionTitle("Categories"),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: widget.categories.map((c) {
                              final isSelected = selectedCategories.contains(
                                c.id,
                              );

                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    if (isSelected) {
                                      selectedCategories.remove(c.id);
                                    } else {
                                      selectedCategories.add(c.id);
                                    }
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.accent
                                        : Colors.white10,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.accent
                                          : Colors.white24,
                                    ),
                                  ),
                                  child: Text(
                                    c.name,
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.white70,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),

                          const SizedBox(height: 28),

                          // AMOUNT FILTER
                          _sectionTitle("Amount Range"),
                          RangeSlider(
                            values: amountRange!,
                            min: 0,
                            max: 50000,
                            activeColor: AppColors.accent,
                            inactiveColor: Colors.white24,
                            onChanged: (val) {
                              setState(() => amountRange = val);
                            },
                          ),
                          Text(
                            "₹${amountRange!.start.toInt()} - ₹${amountRange!.end.toInt()}",
                            style: const TextStyle(color: Colors.white70),
                          ),

                          const SizedBox(height: 28),

                          // SORTING
                          _sectionTitle("Sort By"),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              _sortChip("Newest", "NEWEST"),
                              _sortChip("Oldest", "OLDEST"),
                              _sortChip("High Amount", "HIGH"),
                              _sortChip("Low Amount", "LOW"),
                            ],
                          ),

                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),

                // Fixed buttons at bottom
                Container(
                  padding: const EdgeInsets.fromLTRB(22, 15, 22, 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: widget.onClear,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white24),
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              "Reset",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => widget.onApply(
                            type: type,
                            start: start,
                            end: end,
                            sortBy: sortBy,
                            minAmount: amountRange!.start,
                            maxAmount: amountRange!.end,
                            categories: selectedCategories,
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              "Apply",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// UI Helpers

  Widget _sectionTitle(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(t, style: const TextStyle(color: Colors.white70, fontSize: 14)),
  );

  Widget _typeChip(String label, String? val) {
    final isSelected = type == val;

    return GestureDetector(
      onTap: () => setState(() => type = val),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.accent : Colors.white10,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected ? AppColors.accent : Colors.white24,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(color: isSelected ? Colors.white : Colors.white70),
        ),
      ),
    );
  }

  Widget _dateButton(String label, VoidCallback onTap, bool selected) {
    return GestureDetector(
      onTap: () {
        debugPrint("Date button tapped: $label");
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? Theme.of(context).colorScheme.primary
              : Colors.white10,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white24),
        ),
        child: Text(
          label,
          style: TextStyle(color: selected ? Colors.white : Colors.white70),
        ),
      ),
    );
  }

  Widget _sortChip(String label, String val) {
    final isSelected = sortBy == val;

    return GestureDetector(
      onTap: () => setState(() => sortBy = val),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.accent : Colors.white10,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.accent : Colors.white24,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(color: isSelected ? Colors.white : Colors.white70),
        ),
      ),
    );
  }

  // Date quick-select handlers
  void _selectToday() {
    final now = DateTime.now();
    setState(() {
      start = DateTime(now.year, now.month, now.day);
      end = start!.add(const Duration(days: 1));
    });
  }

  void _selectYesterday() {
    final now = DateTime.now().subtract(const Duration(days: 1));
    setState(() {
      start = DateTime(now.year, now.month, now.day);
      end = start!.add(const Duration(days: 1));
    });
  }

  void _selectThisMonth() {
    final now = DateTime.now();
    setState(() {
      start = DateTime(now.year, now.month, 1);
      end = DateTime(now.year, now.month + 1, 1);
    });
  }

  void _selectCustomRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (range != null) {
      setState(() {
        start = range.start;
        end = range.end;
      });
    }
  }
}
