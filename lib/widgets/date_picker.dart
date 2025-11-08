import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../theme/app_colors.dart';

class WeekDatePicker extends StatefulWidget {
  final DateTime initialDate;
  final Function(DateTime) onDateSelected;

  const WeekDatePicker({
    super.key,
    required this.initialDate,
    required this.onDateSelected,
  });

  @override
  State<WeekDatePicker> createState() => _WeekDatePickerState();
}

class _WeekDatePickerState extends State<WeekDatePicker> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
  }

  DateTime get _startOfWeek {
    // Monday = 1, Sunday = 7
    return _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));
  }

  List<DateTime> get _weekDays {
    final start = _startOfWeek;
    return List.generate(7, (i) => start.add(Duration(days: i)));
  }

  void _nextWeek() {
    setState(() => _selectedDate = _selectedDate.add(const Duration(days: 7)));
    widget.onDateSelected(_selectedDate);
  }

  void _prevWeek() {
    setState(
      () => _selectedDate = _selectedDate.subtract(const Duration(days: 7)),
    );
    widget.onDateSelected(_selectedDate);
  }

  @override
  Widget build(BuildContext context) {
    final monthLabel = DateFormat("MMMM - yyyy").format(_selectedDate);

    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.07),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: Colors.white.withOpacity(0.15)),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // --- HEADER (Month + Arrows) ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _headerArrow(Icons.chevron_left, _prevWeek),
                  Text(
                    monthLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  _headerArrow(Icons.chevron_right, _nextWeek),
                ],
              ),

              const SizedBox(height: 16),

              // --- WEEK DAYS ROW ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: _weekDays.map((day) {
                  final isSelected =
                      day.day == _selectedDate.day &&
                      day.month == _selectedDate.month &&
                      day.year == _selectedDate.year;
                  final isOutsideMonth = day.month != _selectedDate.month;

                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedDate = day);
                      widget.onDateSelected(day);
                    },
                    child: Container(
                      width: 40,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.accent
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Text(
                            DateFormat("EEE").format(day).substring(0, 2),
                            style: TextStyle(
                              color: isOutsideMonth
                                  ? Colors.white24
                                  : (isSelected
                                        ? Colors.white70
                                        : Colors.white54),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "${day.day}",
                            style: TextStyle(
                              color: isOutsideMonth
                                  ? Colors.white24
                                  : Colors.white,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _headerArrow(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white70, size: 18),
      ),
    );
  }
}
