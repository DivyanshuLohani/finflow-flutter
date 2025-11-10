import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dao/daos.dart';

part 'app_database.g.dart';

class Category extends Table {
  TextColumn get id => text()(); // cuid from server
  TextColumn get name => text()();
  TextColumn get color => text().withDefault(const Constant("#cccccc"))();
  BoolColumn get special => boolean().withDefault(const Constant(false))();
  TextColumn get userId => text()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(true))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class FinTransaction extends Table {
  TextColumn get id => text()(); // cuid from server
  RealColumn get amount => real()();
  TextColumn get type => text()(); // "INCOME" | "EXPENSE"
  TextColumn get description => text().nullable()();
  DateTimeColumn get date => dateTime()();

  BoolColumn get recurring => boolean().withDefault(const Constant(false))();
  BoolColumn get isAddedByRecurring =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get nextDate => dateTime().nullable()();
  TextColumn get recurringType => text().nullable()(); // DAILY, WEEKLY, etc.

  TextColumn get userId => text()();
  TextColumn get categoryId =>
      text().references(Category, #id, onDelete: KeyAction.cascade)();

  DateTimeColumn get updatedAt => dateTime().nullable()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(true))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [Category, FinTransaction],
  daos: [CategoryDao, FinTransactionDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'finflow.sqlite'));
    return NativeDatabase(file);
  });
}

class SyncStateStorage {
  static const _key = "lastSyncedAt";

  Future<DateTime?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    return raw != null ? DateTime.tryParse(raw) : null;
  }

  Future<void> save(DateTime dt) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, dt.toIso8601String());
  }
}
