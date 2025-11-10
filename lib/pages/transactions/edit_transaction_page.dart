import 'dart:ui';

import 'package:fin_flow/database/dao/daos.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../theme/app_colors.dart';
import '../../widgets/custom_input_field.dart';

class EditTransactionDialog extends StatefulWidget {
  final TransactionWithCategory transaction;
  final Function(TransactionWithCategory updated)? onSave;

  const EditTransactionDialog({
    super.key,
    required this.transaction,
    this.onSave,
  });

  @override
  State<EditTransactionDialog> createState() => _EditTransactionDialogState();
}

class _EditTransactionDialogState extends State<EditTransactionDialog> {
  late TextEditingController titleCtrl;
  late TextEditingController amountCtrl;
  late TextEditingController paymentCtrl;
  late String selectedCategory;
  late bool isExpense;
  late DateTime selectedDate;

  final List<String> categories = [
    "Food",
    "Travel",
    "Shopping",
    "Bills",
    "Salary",
    "Other",
    "Rewards",
  ];

  @override
  void initState() {
    super.initState();
    amountCtrl = TextEditingController(
      text: widget.transaction.tx.amount.toString(),
    );
    // paymentCtrl = TextEditingController(text: widget.transaction.);
    selectedCategory = widget.transaction.category.id;
    isExpense = widget.transaction.tx.type == "EXPENSE";
    selectedDate = widget.transaction.tx.date;
  }

  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(primary: AppColors.accent),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => selectedDate = picked);
  }

  void _save() {
    // final updated = TransactionItem(
    //   title: titleCtrl.text.trim(),
    //   date: selectedDate,
    //   amount: double.tryParse(amountCtrl.text) ?? widget.transaction.amount,
    //   category: selectedCategory,
    //   paymentMethod: paymentCtrl.text.trim(),
    //   isExpense: isExpense,
    // );
    // Navigator.pop(context);
    // widget.onSave?.call(updated);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      elevation: 0,
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.07),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: Colors.white.withOpacity(0.15)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Top close & title
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(width: 40),
                      const Text(
                        "Edit Transaction",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.close, color: Colors.white70),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  CustomInputField(
                    hint: "Title",
                    icon: Icons.edit_note,
                    controller: titleCtrl,
                  ),
                  const SizedBox(height: 16),

                  CustomInputField(
                    hint: "Amount",
                    icon: Icons.currency_rupee,
                    controller: amountCtrl,
                    textInputType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),

                  // Category chips
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SingleChildScrollView(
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
                                    : Colors.white.withOpacity(0.10),
                                border: Border.all(
                                  color: active ? Colors.white : Colors.white24,
                                ),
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
                  ),

                  const SizedBox(height: 16),

                  CustomInputField(
                    hint: "Payment Method",
                    icon: Icons.account_balance_wallet_outlined,
                    controller: paymentCtrl,
                  ),
                  const SizedBox(height: 16),

                  GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white24),
                        color: Colors.white.withOpacity(0.08),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today,
                            color: Colors.white54,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            DateFormat("d MMM yyyy").format(selectedDate),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 26),

                  // Save Button
                  GestureDetector(
                    onTap: _save,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: AppColors.accent,
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        "SAVE",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
