import 'package:fin_flow/database/dao/daos.dart';
import 'package:fin_flow/services/sync_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../widgets/empty_state.dart';
import '../../widgets/transaction/transaction_tile.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  String? selectedType; // null = all, "INCOME" or "EXPENSE"
  DateTime? startDate;
  DateTime? endDate;

  int limit = 20;
  int offset = 0;
  bool isLoadingMore = false;
  bool hasMore = true;

  List<TransactionWithCategory> allItems = [];
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_handleScroll);
  }

  void _handleScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  void _loadMore() async {
    if (isLoadingMore) return;
    isLoadingMore = true;

    setState(() => offset += limit);

    isLoadingMore = false;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final txDao = context.watch<FinTransactionDao>();
    final syncService = context.read<SyncService>();

    Stream<List<TransactionWithCategory>> txStream = txDao.watchPaged(
      limit: limit,
      offset: offset,
      type: selectedType,
      start: startDate,
      end: endDate,
    );
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        title: Text(
          "Transactions",
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),

      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<TransactionWithCategory>>(
              stream: txStream,
              builder: (context, snapshot) {
                final pageItems = snapshot.data!;

                // If new page loaded
                if (pageItems.isNotEmpty) {
                  // Append only if not duplicate
                  final firstNewItem = pageItems.first;

                  if (!allItems.contains(firstNewItem)) {
                    allItems.addAll(pageItems);
                  }

                  // If pageItems < limit → no more pages available
                  if (pageItems.length < limit) {
                    hasMore = false;
                  }
                } else {
                  // No items returned → definitely no more pages
                  hasMore = false;
                }

                if (allItems.isEmpty) {
                  return const EmptyStateWidget(
                    message: "No transactions found",
                    subMessage:
                        "When you make a new transaction, it will show up here.",
                    icon: Icons.receipt_long_outlined,
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ).copyWith(bottom: 80),
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  itemCount: allItems.length + (hasMore ? 1 : 0),
                  itemBuilder: (_, index) {
                    if (index == allItems.length) {
                      // Show loader only if next page exists
                      return const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    }

                    return TransactionTile(transactionItem: allItems[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _filterChip("All", selectedType == null, () {
              setState(() => selectedType = null);
            }, theme),

            _filterChip("Income", selectedType == "INCOME", () {
              setState(() => selectedType = "INCOME");
            }, theme),

            _filterChip("Expense", selectedType == "EXPENSE", () {
              setState(() => selectedType = "EXPENSE");
            }, theme),

            const SizedBox(width: 12),

            _dateChip("Today", () {
              final now = DateTime.now().toUtc();
              setState(() {
                startDate = DateTime(now.year, now.month, now.day).toUtc();
                endDate = startDate!.add(const Duration(days: 1));
              });
            }, theme),

            _dateChip("Yesterday", () {
              final now = DateTime.now().toUtc();
              final y = now.subtract(const Duration(days: 1));
              setState(() {
                startDate = DateTime(y.year, y.month, y.day).toUtc();
                endDate = startDate!.add(const Duration(days: 1));
              });
            }, theme),

            _dateChip("This Month", () {
              final now = DateTime.now().toUtc();
              setState(() {
                startDate = DateTime(now.year, now.month, 1).toUtc();
                endDate = DateTime(now.year, now.month + 1, 1).toUtc();
              });
            }, theme),

            _dateChip("Custom", () async {
              final range = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (range != null) {
                setState(() {
                  startDate = range.start.toUtc();
                  endDate = range.end.add(const Duration(days: 1)).toUtc();
                });
              }
            }, theme),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(
    String label,
    bool selected,
    VoidCallback onTap,
    ThemeData theme,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          color: selected
              ? theme.colorScheme.primary
              : theme.cardColor.withOpacity(0.08),
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary.withOpacity(0.6)
                : theme.dividerColor,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSurface.withOpacity(0.85),
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _dateChip(String label, VoidCallback onTap, ThemeData theme) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          color: theme.cardColor.withOpacity(0.08),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: theme.colorScheme.onSurface.withOpacity(0.85),
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
