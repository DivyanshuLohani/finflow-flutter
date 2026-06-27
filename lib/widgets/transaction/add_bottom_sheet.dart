import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:drift/drift.dart' as drift;
import 'package:fin_flow/theme/category_icons.dart';
import 'package:fin_flow/utils/currency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../database/app_database.dart';
import '../../database/dao/daos.dart';
import '../../pages/cateogry/category_page.dart';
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
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.90, // starting height
          maxChildSize: 0.95, // how large it can stretch
          minChildSize: 0.60,
          expand: false,
          builder: (context, scrollController) {
            return _AddTransactionSheet(scrollController: scrollController);
          },
        );
      },
    );
  }
  return showDialog(
    context: context,
    builder: (_) => const _AddTransactionSheet(),
  );
}

class _AddTransactionSheet extends StatefulWidget {
  final ScrollController? scrollController;
  const _AddTransactionSheet({this.scrollController});

  @override
  State<_AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<_AddTransactionSheet> {
  bool isExpense = true;
  CategoryData? selectedCategory;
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

  late CategoryDao categoryDao;
  List<CategoryData> categoryList = [];

  StreamSubscription? _categorySubscription;

  @override
  void initState() {
    super.initState();
    categoryDao = context.read<CategoryDao>();

    // 2. Store the subscription
    _categorySubscription = categoryDao.watchAll().listen((list) {
      // 3. Check if the widget is still mounted before calling setState
      if (mounted) {
        setState(() => categoryList = list);
      }
    });
  }

  // 4. Add the dispose method
  @override
  void dispose() {
    // Cancel the subscription to prevent memory leaks
    _categorySubscription?.cancel();

    // Dispose controllers
    amountController.dispose();
    noteController.dispose();

    super.dispose();
  }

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
            controller: widget.scrollController,
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                const SizedBox(height: 14),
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
                  style: TextStyle(
                    color: isExpense
                        ? Colors.red
                        : Theme.of(context).colorScheme.primary,
                    fontSize: 28,
                  ),
                  decoration: InputDecoration(
                    hintText: "0.00",
                    hintStyle: TextStyle(color: Colors.white30, fontSize: 28),
                    border: InputBorder.none,
                  ),
                ),

                if (amountController.text.isNotEmpty)
                  Text(
                    "= ${CurrencyFormatter.format(evaluateExpression(amountController.text))}",
                    style: const TextStyle(color: Colors.white54, fontSize: 18),
                  ),
                if (amountController.text.isEmpty)
                  Text(
                    "You can use operators like +, -, *, /",
                    style: const TextStyle(color: Colors.white54, fontSize: 14),
                  ),

                const SizedBox(height: 8),
                // This is the new category selector button
                GestureDetector(
                  onTap: () async {
                    // This opens the new search sheet (which we will build in Step 3)
                    final result = await showModalBottomSheet<CategoryData>(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => DraggableScrollableSheet(
                        initialChildSize: 0.90,
                        maxChildSize: 0.9,
                        builder: (context, scrollController) =>
                            _CategorySearchSheet(
                              allCategories: categoryList,
                              categoryDao: categoryDao,
                            ),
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
                        // Styled just like your 'Note' field
                        color: selectedCategory != null
                            ? AppColors.accent
                            : Colors.white24,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          selectedCategory?.name ?? "Select Category",
                          style: TextStyle(
                            color: selectedCategory != null
                                ? Colors.white
                                : Colors.white30,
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
                  onTap: () async {
                    final txDao = context.read<FinTransactionDao>();

                    final parsedAmount = evaluateExpression(
                      amountController.text,
                    );
                    if (parsedAmount <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Enter a valid amount")),
                      );
                      return;
                    }

                    if (selectedCategory == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Select a category")),
                      );
                      return;
                    }

                    final id = const Uuid().v4(); // local ID (stable)

                    await txDao.upsertTransaction(
                      FinTransactionCompanion(
                        id: drift.Value(id),
                        amount: drift.Value(parsedAmount),
                        type: drift.Value(isExpense ? "EXPENSE" : "INCOME"),
                        description: drift.Value(noteController.text.trim()),
                        date: drift.Value(selectedDate),
                        categoryId: drift.Value(selectedCategory!.id),
                        userId: const drift.Value(
                          "local_user",
                        ), // Replace when user table is added
                        updatedAt: drift.Value(DateTime.now()),
                        isSynced: const drift.Value(false),
                      ),
                    );

                    Navigator.pop(context);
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

///
/// A new modal bottom sheet for searching and selecting a category.
///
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
    // Initially, show all categories
    filteredCategories = widget.allCategories;
    // Listen to the search field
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
    // Note: The parent sheet (_AddTransactionSheet) is already listening
    // to the category stream, so when this dialog adds a new category,
    // the `categoryList` will update automatically.
  }

  @override
  Widget build(BuildContext context) {
    // Re-using the exact styling from _AddTransactionSheet
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
        child: AnimatedPadding(
          duration: const Duration(milliseconds: 200),
          // Add padding for the keyboard
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            top: 22,
            left: 22,
            right: 22,
          ),
          // Set a max height (e.g., 60% of the screen)
          child: Container(
            height: MediaQuery.of(context).size.height * 0.6,
            child: Column(
              children: [
                // Drag Handle
                Container(
                  width: 45,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 16),

                // Search Field
                TextField(
                  controller: searchController,
                  autofocus: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Search categories...",
                    hintStyle: const TextStyle(color: Colors.white30),
                    prefixIcon: const Icon(Icons.search, color: Colors.white30),
                    // Using the same border style as your 'Note' field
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

                // Category List
                Expanded(
                  child: ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    itemCount: filteredCategories.length,
                    itemBuilder: (context, index) {
                      final category = filteredCategories[index];
                      final categoryColor = Color(
                        int.parse(
                          "FF${category.color.replaceFirst('#', '')}",
                          radix: 16,
                        ),
                      );
                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 4.0),
                        decoration: BoxDecoration(
                          // Here is the soft tint you requested
                          color: categoryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          shape: RoundedRectangleBorder(
                            // Match shape for tap ripple
                            borderRadius: BorderRadius.circular(12),
                          ),
                          // This leading dot is a nice UX touch
                          leading: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: categoryColor.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              getDummyIcon(category.name),
                              color: categoryColor,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            category.name,
                            style: const TextStyle(color: Colors.white),
                          ),
                          onTap: () {
                            // Pass the selected category back to the previous sheet
                            Navigator.pop(context, category);
                          },
                        ),
                      );
                    },
                  ),
                ),

                // 'Add New' Button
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
