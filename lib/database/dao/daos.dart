import 'package:drift/drift.dart';

import '../app_database.dart';

part 'daos.g.dart';

class CategoryWithSpent {
  final CategoryData category;
  final double income;
  final double expense;
  final double spent; // income - expense

  CategoryWithSpent({
    required this.category,
    required this.income,
    required this.expense,
    required this.spent,
  });
}

@DriftAccessor(tables: [Category])
class CategoryDao extends DatabaseAccessor<AppDatabase>
    with _$CategoryDaoMixin {
  CategoryDao(AppDatabase db) : super(db);

  // Get all categories
  Future<List<CategoryData>> getAllCategories() => select(category).get();

  // Watch all categories
  Stream<List<CategoryData>> watchAll() =>
      (select(category)
            ..where((c) => c.isDeleted.equals(false))
            ..orderBy([(c) => OrderingTerm.asc(c.name)]))
          .watch();
  // Get categories by user
  Future<List<CategoryData>> getCategoriesByUser(String userId) {
    return (select(category)..where((c) => c.userId.equals(userId))).get();
  }

  // Get unsynced categories
  Future<List<CategoryData>> getUnsyncedCategories() {
    return (select(category)..where((c) => c.isSynced.equals(false))).get();
  }

  // Get category by id
  Future<CategoryData?> getCategoryById(String id) {
    return (select(category)..where((c) => c.id.equals(id))).getSingleOrNull();
  }

  // Get special categories
  Future<List<CategoryData>> getSpecialCategories(String userId) {
    return (select(
      category,
    )..where((c) => c.userId.equals(userId) & c.special.equals(true))).get();
  }

  // Insert or update category
  Future<void> upsertCategory(CategoryCompanion entry) {
    return into(category).insertOnConflictUpdate(entry);
  }

  // Insert multiple categories
  Future<void> insertCategories(List<CategoryCompanion> entries) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(category, entries);
    });
  }

  // Update category
  Future<bool> updateCategory(CategoryCompanion entry) {
    return update(category).replace(entry);
  }

  // Mark as unsynced
  Future<void> markAsUnsynced(String id) {
    return (update(category)..where((c) => c.id.equals(id))).write(
      const CategoryCompanion(isSynced: Value(false)),
    );
  }

  // Mark as synced
  Future<void> markAsSynced(String id) {
    return (update(category)..where((c) => c.id.equals(id))).write(
      const CategoryCompanion(isSynced: Value(true)),
    );
  }

  // Delete category
  Future<int> deleteCategory(String id) {
    return (delete(category)..where((c) => c.id.equals(id))).go();
  }

  // Watch all categories
  Stream<List<CategoryData>> watchCategories() => select(category).watch();

  Future<List<CategoryWithSpent>> getCategoriesWithSpent(String userId) async {
    final catTable = category;
    final txTable = attachedDatabase.finTransaction;

    // 1) Join category + transaction
    final query = select(catTable).join([
      leftOuterJoin(
        txTable,
        txTable.categoryId.equalsExp(catTable.id) &
            txTable.isDeleted.equals(false),
      ),
    ])..where(catTable.userId.equals(userId));

    // 2) Execute rows
    final rows = await query.get();

    // 3) Group transactions by category
    final Map<String, List<FinTransactionData>> map = {};

    for (final row in rows) {
      final cat = row.readTable(catTable);
      final tx = row.readTableOrNull(txTable);

      map.putIfAbsent(cat.id, () => []);
      if (tx != null) map[cat.id]!.add(tx);
    }

    // 4) Build result
    final List<CategoryWithSpent> result = [];

    for (final entry in map.entries) {
      final catId = entry.key;
      final txs = entry.value;

      double income = 0;
      double expense = 0;

      for (final t in txs) {
        if (t.type == 'INCOME') income += t.amount;
        if (t.type == 'EXPENSE') expense += t.amount;
      }

      final cat = rows
          .firstWhere((row) => row.readTable(catTable).id == catId)
          .readTable(catTable);

      result.add(
        CategoryWithSpent(
          category: cat,
          income: income,
          expense: expense,
          spent: income - expense,
        ),
      );
    }

    return result;
  }

  Stream<List<CategoryWithSpent>> watchCategoriesWithSpent() {
    final catTable = category;
    final txTable = attachedDatabase.finTransaction;

    // Join categories with transactions (live stream)
    final joinStream = select(catTable).join([
      leftOuterJoin(
        txTable,
        txTable.categoryId.equalsExp(catTable.id) &
            txTable.isDeleted.equals(false),
      ),
    ]);

    return joinStream.watch().map((rows) {
      final Map<String, List<FinTransactionData>> grouped = {};

      // Group rows by category
      for (final row in rows) {
        final cat = row.readTable(catTable);
        final tx = row.readTableOrNull(txTable);

        grouped.putIfAbsent(cat.id, () => []);
        if (tx != null) grouped[cat.id]!.add(tx);
      }

      final List<CategoryWithSpent> result = [];

      // Build objects
      for (final entry in grouped.entries) {
        double income = 0;
        double expense = 0;

        for (final t in entry.value) {
          if (t.type == 'INCOME') income += t.amount;
          if (t.type == 'EXPENSE') expense += t.amount;
        }

        // get category from first matching row
        final cat = rows
            .firstWhere((r) => r.readTable(catTable).id == entry.key)
            .readTable(catTable);

        result.add(
          CategoryWithSpent(
            category: cat,
            income: income,
            expense: expense,
            spent: income - expense,
          ),
        );
      }

      return result;
    });
  }
}

@DriftAccessor(tables: [FinTransaction])
class FinTransactionDao extends DatabaseAccessor<AppDatabase>
    with _$FinTransactionDaoMixin {
  FinTransactionDao(AppDatabase db) : super(db);

  DateTime get _todayStart {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  DateTime get _monthStart {
    final now = DateTime.now();
    return DateTime(now.year, now.month, 1);
  }

  // Get all transactions (excluding deleted)
  Future<List<FinTransactionData>> getAllTransactions() {
    return (select(
      finTransaction,
    )..where((t) => t.isDeleted.equals(false))).get();
  }

  Future<List<TransactionWithCategory>> getAllTransactionsWithCategories() {
    final q =
        select(finTransaction).join([
            innerJoin(
              category,
              category.id.equalsExp(finTransaction.categoryId),
            ),
          ])
          ..where(finTransaction.isDeleted.equals(false))
          ..orderBy([OrderingTerm.desc(finTransaction.date)]);
    return q.get().then((rows) {
      return rows.map((row) {
        return TransactionWithCategory(
          tx: row.readTable(finTransaction),
          category: row.readTable(category),
        );
      }).toList();
    });
  }

  Stream<List<TransactionWithCategory>> watchPaged({
    required int limit,
    required int offset,
    String? type,
    DateTime? start,
    DateTime? end,
    double? minAmount,
    double? maxAmount,
    List<String>? categories,
    String? sortBy, // newest, oldest, high, low
  }) {
    final ft = finTransaction;
    final cat = category;

    final query = select(ft).join([
      innerJoin(cat, cat.id.equalsExp(ft.categoryId)),
    ])..where(ft.isDeleted.equals(false));

    // -----------------------------
    // FILTER: TYPE
    // -----------------------------
    if (type != null) {
      query.where(ft.type.equals(type));
    }

    // -----------------------------
    // FILTER: DATE RANGE
    // -----------------------------
    if (start != null) {
      query.where(ft.date.isBiggerOrEqualValue(start));
    }
    if (end != null) {
      query.where(ft.date.isSmallerOrEqualValue(end));
    }

    // -----------------------------
    // FILTER: MIN/MAX AMOUNT
    // -----------------------------
    if (minAmount != null) {
      query.where(ft.amount.isBiggerOrEqualValue(minAmount));
    }
    if (maxAmount != null) {
      query.where(ft.amount.isSmallerOrEqualValue(maxAmount));
    }

    // -----------------------------
    // FILTER: SELECTED CATEGORIES
    // -----------------------------
    if (categories != null && categories.isNotEmpty) {
      query.where(ft.categoryId.isIn(categories));
    }

    // -----------------------------
    // SORTING
    // -----------------------------
    switch (sortBy) {
      case "oldest":
        query.orderBy([OrderingTerm.asc(ft.date)]);
        break;

      case "high":
        query.orderBy([OrderingTerm.desc(ft.amount)]);
        break;

      case "low":
        query.orderBy([OrderingTerm.asc(ft.amount)]);
        break;

      default: // newest
        query.orderBy([OrderingTerm.desc(ft.date)]);
    }

    // -----------------------------
    // PAGINATION
    // -----------------------------
    query.limit(limit, offset: offset);

    // -----------------------------
    // MAP RESULTS
    // -----------------------------
    return query.watch().map(
      (rows) => rows
          .map(
            (row) => TransactionWithCategory(
              tx: row.readTable(ft),
              category: row.readTable(cat),
            ),
          )
          .toList(),
    );
  }

  Future<List<TransactionWithCategory>> fetchPage({
    required int limit,
    required int offset,
    String? type,
    DateTime? start,
    DateTime? end,
    String? sortBy,
    double? minAmount,
    double? maxAmount,
    List<String>? categories,
  }) async {
    final ft = finTransaction;
    final cat = category;

    final query = select(ft).join([
      innerJoin(cat, cat.id.equalsExp(ft.categoryId)),
    ])..where(ft.isDeleted.equals(false));

    if (type != null) query.where(ft.type.equals(type));
    if (start != null) query.where(ft.date.isBiggerOrEqualValue(start));
    if (end != null) query.where(ft.date.isSmallerOrEqualValue(end));
    if (minAmount != null)
      query.where(ft.amount.isBiggerOrEqualValue(minAmount));
    if (maxAmount != null)
      query.where(ft.amount.isSmallerOrEqualValue(maxAmount));

    if (categories != null && categories.isNotEmpty) {
      query.where(cat.id.isIn(categories));
    }

    // Sorting
    switch (sortBy) {
      case "newest":
        query.orderBy([OrderingTerm.desc(ft.date)]);
        break;
      case "oldest":
        query.orderBy([OrderingTerm.asc(ft.date)]);
        break;
      case "high":
        query.orderBy([OrderingTerm.desc(ft.amount)]);
        break;
      case "low":
        query.orderBy([OrderingTerm.asc(ft.amount)]);
        break;
      default:
        query.orderBy([OrderingTerm.desc(ft.date)]);
    }

    query.limit(limit, offset: offset);

    final rows = await query.get();

    return rows.map((row) {
      return TransactionWithCategory(
        tx: row.readTable(ft),
        category: row.readTable(cat),
      );
    }).toList();
  }

  // Get transactions by category
  Future<List<FinTransactionData>> getTransactionsByCategory(
    String categoryId,
  ) {
    return (select(finTransaction)
          ..where(
            (t) => t.categoryId.equals(categoryId) & t.isDeleted.equals(false),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
  }

  // Get transactions by type (INCOME/EXPENSE)
  Future<List<FinTransactionData>> getTransactionsByType(
    String userId,
    String type,
  ) {
    return (select(finTransaction)
          ..where(
            (t) =>
                t.userId.equals(userId) &
                t.type.equals(type) &
                t.isDeleted.equals(false),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
  }

  // Get transactions by date range
  Future<List<FinTransactionData>> getTransactionsByDateRange(
    String userId,
    DateTime start,
    DateTime end,
  ) {
    return (select(finTransaction)
          ..where(
            (t) =>
                t.userId.equals(userId) &
                t.date.isBiggerOrEqualValue(start) &
                t.date.isSmallerOrEqualValue(end) &
                t.isDeleted.equals(false),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
  }

  // Get unsynced transactions
  Future<List<FinTransactionData>> getUnsyncedTransactions() {
    return (select(
      finTransaction,
    )..where((t) => t.isSynced.equals(false))).get();
  }

  // Get transaction by id
  Future<FinTransactionData?> getTransactionById(String id) {
    return (select(
      finTransaction,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  // Insert or update transaction
  Future<void> upsertTransaction(FinTransactionCompanion entry) {
    return into(finTransaction).insertOnConflictUpdate(entry);
  }

  // Insert multiple transactions
  Future<void> insertTransactions(List<FinTransactionCompanion> entries) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(finTransaction, entries);
    });
  }

  // Update transaction
  Future<bool> updateTransaction(FinTransactionCompanion entry) {
    return update(finTransaction).replace(entry);
  }

  // Soft delete transaction
  Future<void> softDeleteTransaction(String id) {
    return (update(finTransaction)..where((t) => t.id.equals(id))).write(
      FinTransactionCompanion(
        isDeleted: const Value(true),
        isSynced: const Value(false),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  // Hard delete transaction
  Future<int> deleteTransaction(String id) {
    return (delete(finTransaction)..where((t) => t.id.equals(id))).go();
  }

  // Mark as unsynced
  Future<void> markAsUnsynced(String id) {
    return (update(finTransaction)..where((t) => t.id.equals(id))).write(
      const FinTransactionCompanion(isSynced: Value(false)),
    );
  }

  // Mark as synced
  Future<void> markAsSynced(String id) {
    return (update(finTransaction)..where((t) => t.id.equals(id))).write(
      const FinTransactionCompanion(isSynced: Value(true)),
    );
  }

  // Get total income for user
  Future<double> getTotalIncome({DateTime? start, DateTime? end}) async {
    final t = finTransaction;

    final query = selectOnly(t)
      ..addColumns([t.amount.sum()])
      ..where(t.type.equals('INCOME') & t.isDeleted.equals(false));

    if (start != null) {
      query.where(t.date.isBiggerOrEqualValue(start));
    }
    if (end != null) {
      query.where(t.date.isSmallerOrEqualValue(end));
    }

    final result = await query.getSingleOrNull();
    return result?.read(t.amount.sum()) ?? 0.0;
  }

  Future<double> getTotalExpense({DateTime? start, DateTime? end}) async {
    final t = finTransaction;

    final query = selectOnly(t)
      ..addColumns([t.amount.sum()])
      ..where(t.type.equals('EXPENSE') & t.isDeleted.equals(false));

    if (start != null) {
      query.where(t.date.isBiggerOrEqualValue(start));
    }
    if (end != null) {
      query.where(t.date.isSmallerOrEqualValue(end));
    }

    final result = await query.getSingleOrNull();
    return result?.read(t.amount.sum()) ?? 0.0;
  }

  Stream<List<TransactionWithCategory>> watchAllWithCategory() {
    final q =
        select(finTransaction).join([
            innerJoin(
              category,
              category.id.equalsExp(finTransaction.categoryId),
            ),
          ])
          ..where(finTransaction.isDeleted.equals(false))
          ..orderBy([OrderingTerm.desc(finTransaction.date)]);
    return q.watch().map((rows) {
      return rows
          .map(
            (row) => TransactionWithCategory(
              tx: row.readTable(finTransaction),
              category: row.readTable(category),
            ),
          )
          .toList();
    });
  }

  // 3) Single item with category
  Future<TransactionWithCategory?> getByIdWithCategory(String id) async {
    final q =
        (select(
          finTransaction,
        )..where((t) => t.id.equals(id) & t.isDeleted.equals(false))).join([
          innerJoin(category, category.id.equalsExp(finTransaction.categoryId)),
        ]);

    final row = await q.getSingleOrNull();
    if (row == null) return null;
    return TransactionWithCategory(
      tx: row.readTable(finTransaction),
      category: row.readTable(category),
    );
  }

  // Watch transactions by category
  Stream<List<FinTransactionData>> watchTransactionsByCategory(
    String categoryId,
  ) {
    return (select(finTransaction)
          ..where(
            (t) => t.categoryId.equals(categoryId) & t.isDeleted.equals(false),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .watch();
  }

  Stream<List<FinTransactionData>> watchTransactions() {
    return (select(finTransaction)
          ..where((t) => t.isDeleted.equals(false))
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .watch();
  }

  Stream<List<TransactionWithCategory>> watchFiltered({
    String? type, // "INCOME" or "EXPENSE" or null (no filter)
    DateTime? start,
    DateTime? end,
  }) {
    final ft = finTransaction;
    final cat = category;

    final joinQuery = select(
      ft,
    ).join([innerJoin(cat, cat.id.equalsExp(ft.categoryId))]);

    joinQuery.where(ft.isDeleted.equals(false));

    if (type != null) joinQuery.where(ft.type.equals(type));
    if (start != null) joinQuery.where(ft.date.isBiggerOrEqualValue(start));
    if (end != null) joinQuery.where(ft.date.isSmallerOrEqualValue(end));

    joinQuery.orderBy([OrderingTerm.desc(ft.date)]);

    return joinQuery.watch().map((rows) {
      return rows
          .map(
            (row) => TransactionWithCategory(
              tx: row.readTable(ft),
              category: row.readTable(cat),
            ),
          )
          .toList();
    });
  }

  Stream<({double income, double expense})> watchSummaryToday() {
    final start = _todayStart;
    final end = start.add(const Duration(days: 1));
    return watchSummary(start: start, end: end);
  }

  Stream<({double income, double expense})> watchSummaryMonth() {
    final start = _monthStart;
    final end = DateTime(start.year, start.month + 1, 1);
    return watchSummary(start: start, end: end);
  }

  Stream<({double income, double expense})> watchSummaryAll() {
    return watchSummary(); // no timeframe
  }

  Stream<({double income, double expense})> watchSummary({
    DateTime? start,
    DateTime? end,
  }) {
    return watchTransactions().asyncMap((_) async {
      final income = await getTotalIncome(start: start, end: end);
      final expense = await getTotalExpense(start: start, end: end);
      return (income: income, expense: expense);
    });
  }

  Stream<List<({String categoryName, double expense})>>
  watchCategorySpendingThisMonth() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 1);

    final ft = finTransaction;
    final cat = category;

    final query =
        select(ft).join([innerJoin(cat, cat.id.equalsExp(ft.categoryId))])
          ..where(ft.isDeleted.equals(false))
          ..where(ft.type.equals('EXPENSE'))
          ..where(ft.date.isBiggerOrEqualValue(start))
          ..where(ft.date.isSmallerOrEqualValue(end));

    return query.watch().map((rows) {
      final Map<String, double> totals = {};

      for (var row in rows) {
        final c = row.readTable(cat);
        final t = row.readTable(ft);

        totals[c.name] = (totals[c.name] ?? 0) + t.amount;
      }

      return totals.entries
          .map((e) => (categoryName: e.key, expense: e.value))
          .toList();
    });
  }

  Stream<List<({String month, double income, double expense})>>
  watchMonthlyIncomeExpense() {
    final ft = finTransaction;
    final now = DateTime.now();
    final start = DateTime(now.year, now.month - 5, 1);

    final query = select(ft)
      ..where((t) => t.isDeleted.equals(false))
      ..where((t) => t.date.isBiggerOrEqualValue(start));

    return query.watch().map((rows) {
      final Map<String, (double income, double expense)> map = {};

      for (var t in rows) {
        final monthKey =
            "${t.date.year}-${t.date.month.toString().padLeft(2, '0')}";

        map.putIfAbsent(monthKey, () => (0, 0));

        if (t.type == 'INCOME') {
          map[monthKey] = (map[monthKey]!.$1 + t.amount, map[monthKey]!.$2);
        } else {
          map[monthKey] = (map[monthKey]!.$1, map[monthKey]!.$2 + t.amount);
        }
      }

      return map.entries
          .map((e) => (month: e.key, income: e.value.$1, expense: e.value.$2))
          .toList()
        ..sort((a, b) => a.month.compareTo(b.month));
    });
  }
}

class TransactionWithCategory {
  final FinTransactionData tx;
  final CategoryData category;

  TransactionWithCategory({required this.tx, required this.category});
}
