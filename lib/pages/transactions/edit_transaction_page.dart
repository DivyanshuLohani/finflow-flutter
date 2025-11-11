import 'dart:async';
import 'dart:ui';

import 'package:drift/drift.dart' as drift;
import 'package:fin_flow/database/app_database.dart';
import 'package:fin_flow/database/dao/daos.dart';
import 'package:fin_flow/pages/cateogry/category_page.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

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
  // --- STATE VARIABLES ---
  late TextEditingController amountCtrl;
  late TextEditingController noteCtrl;
  late CategoryData selectedCategory;
  late bool isExpense;
  late DateTime selectedDate;

  // --- DAO and Category List ---
  late CategoryDao categoryDao;
  List<CategoryData> categoryList = [];
  StreamSubscription? _categorySubscription;

  @override
  void initState() {
    super.initState();
    // 1. Initialize all state from the transaction
    amountCtrl = TextEditingController(
      text: widget.transaction.tx.amount.toString(),
    );
    noteCtrl = TextEditingController(text: widget.transaction.tx.description);
    selectedCategory = widget.transaction.category;
    isExpense = widget.transaction.tx.type == "EXPENSE";
    selectedDate = widget.transaction.tx.date;

    // 2. Load DAOs and categories
    categoryDao = context.read<CategoryDao>();
    _categorySubscription = categoryDao.watchAll().listen((list) {
      if (mounted) {
        setState(() => categoryList = list);
      }
    });
  }

  @override
  void dispose() {
    // 3. Clean up controllers and subscriptions
    amountCtrl.dispose();
    noteCtrl.dispose();
    _categorySubscription?.cancel();
    super.dispose();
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

  // --- 4. IMPLEMENTED SAVE LOGIC ---
  void _save() async {
    final txDao = context.read<FinTransactionDao>();
    final newAmount = double.tryParse(amountCtrl.text);

    if (newAmount == null || newAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid amount")),
      );
      return;
    }

    // Create a companion to update the existing transaction
    final companion = FinTransactionCompanion(
      id: drift.Value(widget.transaction.tx.id), // IMPORTANT: Use existing ID
      amount: drift.Value(newAmount),
      type: drift.Value(isExpense ? "EXPENSE" : "INCOME"),
      description: drift.Value(noteCtrl.text.trim()),
      date: drift.Value(selectedDate),
      categoryId: drift.Value(selectedCategory.id),
      userId: drift.Value(widget.transaction.tx.userId), // Keep original user
      updatedAt: drift.Value(DateTime.now()), // Mark as updated
      isSynced: const drift.Value(false), // Mark for re-sync
    );

    await txDao.upsertTransaction(companion);

    // Call the onSave callback if provided
    if (widget.onSave != null) {
      // Re-build the TransactionWithCategory object to update the UI
      final updatedTxData = await txDao.getTransactionById(
        widget.transaction.tx.id,
      );
      if (updatedTxData != null) {
        widget.onSave!(
          TransactionWithCategory(
            tx: updatedTxData,
            category: selectedCategory,
          ),
        );
      }
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  // --- 5. TAB WIDGET HELPER ---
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

                  // --- 6. ADDED INCOME/EXPENSE TABS ---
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

                  const SizedBox(height: 16),

                  CustomInputField(
                    hint: "Amount",
                    icon: Icons.currency_rupee,
                    controller: amountCtrl,
                    textInputType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),

                  // --- 7. ADDED NOTE FIELD ---
                  CustomInputField(
                    hint: "Note (optional)",
                    icon: Icons.note_alt_outlined,
                    controller: noteCtrl,
                  ),

                  const SizedBox(height: 16),

                  // --- 8. REPLACED CHIPS WITH SCALABLE SELECTOR ---
                  GestureDetector(
                    onTap: () async {
                      // This opens the new search sheet
                      final result = await showModalBottomSheet<CategoryData>(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => _CategorySearchSheet(
                          allCategories: categoryList,
                          categoryDao: categoryDao,
                        ),
                      );

                      if (result != null) {
                        setState(() => selectedCategory = result);
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppColors.accent, // Use accent to show
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            selectedCategory.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                          const Icon(
                            Icons.arrow_drop_down,
                            color: Colors.white70,
                          ),
                        ],
                      ),
                    ),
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

// -----------------------------------------------------------------
// --- 9. ADDED CATEGORY SEARCH SHEET FOR THE SELECTOR TO WORK ---
// -----------------------------------------------------------------
// (This is the same widget we built for the Add Transaction sheet)

class _CategorySearchSheet extends StatefulWidget {
  final List<CategoryData> allCategories;
  final CategoryDao categoryDao; // To allow adding new categories

  const _CategorySearchSheet({
    required this.allCategories,
    required this.categoryDao,
  });

  @override
  State<_CategorySearchSheet> createState() => _CategorySearchSheetState();
}

class _CategorySearchSheetState extends State<_CategorySearchSheet> {
  final TextEditingController searchController = TextEditingController();
  List<CategoryData> filteredCategories = [];

  @override
  void initState() {
    super.initState();
    filteredCategories = widget.allCategories;
    searchController.addListener(_filterCategories);
  }

  @override
  void dispose() {
    searchController.removeListener(_filterCategories);
    searchController.dispose();
    super.dispose();
  }

  void _filterCategories() {
    final query = searchController.text.toLowerCase();
    if (query.isEmpty) {
      setState(() => filteredCategories = widget.allCategories);
    } else {
      setState(() {
        filteredCategories = widget.allCategories
            .where((c) => c.name.toLowerCase().contains(query))
            .toList();
      });
    }
  }

  void _showAddCategoryDialog() {
    // This re-uses the CategoryDialog you already have
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent, // Use blur effect
      builder: (_) => CategoryDialog(categoryDao: widget.categoryDao),
    );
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
          child: Container(
            height: MediaQuery.of(context).size.height * 0.6,
            child: Column(
              children: [
                Container(
                  width: 45,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: searchController,
                  autofocus: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Search categories...",
                    hintStyle: const TextStyle(color: Colors.white30),
                    prefixIcon: const Icon(Icons.search, color: Colors.white30),
                    enabledBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: Colors.white24),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.accent),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    itemCount: filteredCategories.length,
                    itemBuilder: (context, index) {
                      final category = filteredCategories[index];
                      final categoryColor = ColorHex.fromHex(category.color);
                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 4.0),
                        decoration: BoxDecoration(
                          color: categoryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          leading: CircleAvatar(
                            backgroundColor: categoryColor,
                            radius: 8,
                          ),
                          title: Text(
                            category.name,
                            style: const TextStyle(color: Colors.white),
                          ),
                          onTap: () {
                            Navigator.pop(context, category);
                          },
                        ),
                      );
                    },
                  ),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.add, color: AppColors.accent),
                  label: const Text(
                    "Add New Category",
                    style: TextStyle(color: AppColors.accent),
                  ),
                  onPressed: _showAddCategoryDialog,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
