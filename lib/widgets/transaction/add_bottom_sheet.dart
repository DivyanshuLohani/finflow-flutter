import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

import '../../theme/app_colors.dart';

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

  final categories = [
    {"label": "Food", "icon": Icons.fastfood},
    {"label": "Travel", "icon": Icons.directions_car},
    {"label": "Shopping", "icon": Icons.shopping_bag},
    {"label": "Bills", "icon": Icons.receipt_long},
    {"label": "Salary", "icon": Icons.payments},
    {"label": "Other", "icon": Icons.more_horiz},
  ];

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

                const SizedBox(height: 20),

                // categories
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: categories.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: 0.8,
                        ),
                    itemBuilder: (_, i) {
                      final c = categories[i];
                      final active = selectedCategory == c["label"];

                      return GestureDetector(
                        onTap: () => setState(
                          () => selectedCategory = c["label"] as String,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              height: 46,
                              width: 46,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: active
                                    ? AppColors.accent
                                    : Colors.white.withOpacity(0.12),
                                border: Border.all(
                                  color: active ? Colors.white : Colors.white24,
                                  width: 1.2,
                                ),
                              ),
                              child: Icon(
                                c["icon"] as IconData,
                                size: 22,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              c["label"] as String,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      );
                    },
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
