import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

import '../../theme/app_colors.dart';
import '../date_picker.dart';

Future showAddTransactionSheet(BuildContext context) {
  if (kIsWeb) {
    return showDialog(
      context: context,
      builder: (_) => Dialog(child: const _AddTransactionSheet()),
    );
  }
  if (Platform.isAndroid || Platform.isIOS) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _AddTransactionSheet(),
    );
  }
  return showDialog(
    context: context,
    builder: (_) => const _AddTransactionSheet(),
  );
}

class _AddTransactionSheet extends StatefulWidget {
  const _AddTransactionSheet();

  @override
  State<_AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<_AddTransactionSheet> {
  bool isExpense = true;
  String? selectedCategory;
  final TextEditingController amountController = TextEditingController();
  final TextEditingController noteController = TextEditingController();

  DateTime selectedDate = DateTime.now();

  String get _selectedDateFormatted {
    return "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}";
  }

  void _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF4F7CFF),
            surface: Color(0xFF1B1E27),
          ),
        ),
        child: child!,
      ),
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  final categories = ["Food", "Travel", "Shopping", "Bills", "Salary", "Other"];

  double evaluateExpression(String input) {
    try {
      ShuntingYardParser p = ShuntingYardParser();
      Expression exp = p.parse(input.replaceAll('×', '*').replaceAll('÷', '/'));
      double value = exp.evaluate(EvaluationType.REAL, ContextModel());
      return value;
    } catch (e) {
      return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
        child: AnimatedPadding(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            top: 22,
            left: 22,
            right: 22,
          ),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // tabs
                Row(
                  children: [
                    _tab(
                      "Expense",
                      isExpense,
                      () => setState(() => isExpense = true),
                    ),
                    const SizedBox(width: 10),
                    _tab(
                      "Income",
                      !isExpense,
                      () => setState(() => isExpense = false),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                WeekDatePicker(
                  initialDate: selectedDate,
                  onDateSelected: (d) => setState(() => selectedDate = d),
                ),

                const SizedBox(height: 24),

                // amount field
                TextField(
                  controller: amountController,
                  style: const TextStyle(color: Colors.white, fontSize: 28),
                  decoration: const InputDecoration(
                    hintText: "0.00",
                    hintStyle: TextStyle(color: Colors.white30, fontSize: 28),
                    border: InputBorder.none,
                  ),
                ),

                if (amountController.text.isNotEmpty)
                  Text(
                    "= ${evaluateExpression(amountController.text).toStringAsFixed(2)}",
                    style: const TextStyle(color: Colors.white54, fontSize: 18),
                  ),
                if (amountController.text.isEmpty)
                  Text(
                    "You can use operators like +, -, *, /",
                    style: const TextStyle(color: Colors.white54, fontSize: 14),
                  ),

                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: categories.map((c) {
                      final active = selectedCategory == c;
                      return GestureDetector(
                        onTap: () => setState(() => selectedCategory = c),
                        child: Container(
                          margin: const EdgeInsets.only(right: 10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            color: active
                                ? AppColors.accent
                                : Colors.white.withOpacity(0.08),
                          ),
                          child: Text(
                            c,
                            style: TextStyle(
                              color: active ? Colors.white : Colors.white70,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 16),

                // note
                TextField(
                  controller: noteController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Note (optional)",
                    hintStyle: const TextStyle(color: Colors.white30),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white24),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.accent),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // save button
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context, {
                      "type": isExpense ? "expense" : "income",
                      "amount": double.tryParse(amountController.text) ?? 0,
                      "category": selectedCategory,
                      "note": noteController.text.trim(),
                      "date": DateTime.now(),
                    });
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      "Save",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tab(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: active ? AppColors.accent : Colors.white10,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
