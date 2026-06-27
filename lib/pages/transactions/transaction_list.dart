import 'package:fin_flow/database/dao/daos.dart';
import 'package:fin_flow/theme/category_icons.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../widgets/empty_state.dart';
import '../../widgets/transaction/filter_sheet.dart';
import '../../widgets/transaction/transaction_tile.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  static const int maxItemsInMemory = 100;

  // -------------------------
  // FILTER VALUES
  // -------------------------
  String? selectedType;
  DateTime? startDate;
  DateTime? endDate;

  String? sortBy;
  double? minAmount;
  double? maxAmount;

  List<String> selectedCategories = [];
  final Map<String, String> _categoryNameMap = {};

  // -------------------------
  // PAGINATION
  // -------------------------
  int limit = 20;
  int offset = 0;
  bool isLoading = false;
  bool hasMore = true;

  List<TransactionWithCategory> items = [];
  late ScrollController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ScrollController()..addListener(_onScroll);
    _loadInitial();
  }

  void _onScroll() {
    if (!_controller.hasClients || isLoading || !hasMore) return;

    if (_controller.position.pixels >
        _controller.position.maxScrollExtent - 200) {
      debugPrint("Loading more...");
      _loadMore();
    }
  }

  Future<void> _loadInitial() async {
    setState(() {
      isLoading = true;
      offset = 0;
      hasMore = true;
      items.clear();
    });

    final txDao = context.read<FinTransactionDao>();

    final page = await txDao.fetchPage(
      limit: limit,
      offset: offset,
      type: selectedType,
      start: startDate,
      end: endDate,
      sortBy: sortBy,
      minAmount: minAmount,
      maxAmount: maxAmount,
      categories: selectedCategories,
    );

    setState(() {
      items = page;
      hasMore = page.length == limit;
      isLoading = false;
    });
  }

  Future<void> _loadMore() async {
    if (isLoading || !hasMore) return;

    setState(() => isLoading = true);

    offset += limit;

    final txDao = context.read<FinTransactionDao>();
    final page = await txDao.fetchPage(
      limit: limit,
      offset: offset,
      type: selectedType,
      start: startDate,
      end: endDate,
      sortBy: sortBy,
      minAmount: minAmount,
      maxAmount: maxAmount,
      categories: selectedCategories,
    );

    setState(() {
      items.addAll(page);
      hasMore = page.length == limit;
      isLoading = false;
    });
  }

  // -------------------------
  // FILTER SHEET
  // -------------------------
  void _applyFilters({
    String? type,
    DateTime? start,
    DateTime? end,
    String? sortBy,
    double? minAmount,
    double? maxAmount,
    List<String>? categories,
  }) {
    selectedType = type;
    startDate = start;
    endDate = end;
    this.sortBy = sortBy;
    this.minAmount = minAmount;
    this.maxAmount = maxAmount;
    selectedCategories = categories ?? [];
    _controller.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );

    Navigator.pop(context);
    _loadInitial();
  }

  void _clearFilters() {
    selectedType = null;
    startDate = null;
    endDate = null;
    sortBy = null;
    minAmount = null;
    maxAmount = null;
    selectedCategories.clear();

    Navigator.pop(context);
    _loadInitial();
  }

  void _openFilterSheet() async {
    final categories = await context.read<CategoryDao>().getAllCategories();
    for (final c in categories) {
      _categoryNameMap[c.id] = c.name;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => FilterSheet(
        selectedType: selectedType,
        startDate: startDate,
        endDate: endDate,
        sortBy: sortBy,
        minAmount: minAmount,
        maxAmount: maxAmount,
        selectedCategories: selectedCategories,
        categories: categories,
        onApply: _applyFilters,
        onClear: _clearFilters,
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required VoidCallback onClear,
    required ThemeData theme,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onClear,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: theme.colorScheme.primary.withOpacity(0.4),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null)
                Icon(icon, size: 14, color: theme.colorScheme.primary),
              if (icon != null) const SizedBox(width: 6),

              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.close, size: 14, color: theme.colorScheme.primary),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        title: Text("Transactions", style: theme.textTheme.titleLarge),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _openFilterSheet,
          ),
        ],
      ),

      body: Column(
        children: [
          _buildFilterSummaryBar(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadInitial,
              child: items.isEmpty && isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : items.isEmpty
                  ? const EmptyStateWidget(
                      message: "No transactions found",
                      subMessage:
                          "When you make a new transaction, it will show up here.",
                      icon: Icons.receipt_long_outlined,
                    )
                  : ListView.builder(
                      controller: _controller,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ).copyWith(bottom: 80),
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      itemCount: items.length + (hasMore ? 1 : 0),
                      itemBuilder: (_, index) {
                        if (index == items.length) {
                          return const Padding(
                            padding: EdgeInsets.all(20),
                            child: Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          );
                        }

                        return TransactionTile(transactionItem: items[index]);
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSummaryBar() {
    final theme = Theme.of(context);

    final List<Widget> chips = [];

    // TYPE
    if (selectedType != null) {
      chips.add(
        _filterChip(
          label: selectedType == "INCOME" ? "Income" : "Expense",
          onClear: () {
            setState(() => selectedType = null);
            _loadInitial();
          },
          theme: theme,
        ),
      );
    }

    // DATE RANGE
    if (startDate != null && endDate != null) {
      chips.add(
        _filterChip(
          label: _formatDateRange(startDate!, endDate!),
          onClear: () {
            setState(() {
              startDate = null;
              endDate = null;
            });
            _loadInitial();
          },
          theme: theme,
        ),
      );
    }

    // AMOUNT
    if (minAmount != null || maxAmount != null) {
      chips.add(
        _filterChip(
          label:
              "₹${minAmount?.toInt() ?? 0} - ₹${maxAmount?.toInt() ?? 50000}",
          onClear: () {
            setState(() {
              minAmount = null;
              maxAmount = null;
            });
            _loadInitial();
          },
          theme: theme,
        ),
      );
    }

    // SORT
    if (sortBy != null) {
      chips.add(
        _filterChip(
          label: _sortLabel(sortBy!),
          onClear: () {
            setState(() => sortBy = null);
            _loadInitial();
          },
          theme: theme,
        ),
      );
    }

    // CATEGORIES (each removable)
    for (final id in selectedCategories) {
      chips.add(
        _filterChip(
          label: _categoryNameMap[id] ?? id.toString(),
          onClear: () {
            setState(() => selectedCategories.remove(id));
            _loadInitial();
          },
          theme: theme,
          icon: getDummyIcon(_categoryNameMap[id] ?? "Category"),
        ),
      );
    }

    // Hide bar if no filters
    if (chips.isEmpty) return const SizedBox.shrink();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withOpacity(0.9),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
        ],
        border: Border(
          bottom: BorderSide(color: theme.dividerColor.withOpacity(0.4)),
        ),
      ),
      child: SizedBox(
        height: 40,
        child: ListView(scrollDirection: Axis.horizontal, children: chips),
      ),
    );
  }

  String _sortLabel(String s) {
    switch (s) {
      case "NEWEST":
        return "Newest";
      case "OLDEST":
        return "Oldest";
      case "HIGH":
        return "High Amount";
      case "LOW":
        return "Low Amount";
      default:
        return s;
    }
  }

  String _formatDateRange(DateTime s, DateTime e) {
    final months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];

    final sm = months[s.month - 1];
    final em = months[e.month - 1];

    if (s.month == e.month && s.year == e.year) {
      return "$sm ${s.day} - ${e.day}";
    } else {
      return "$sm ${s.day} → $em ${e.day}";
    }
  }
}
