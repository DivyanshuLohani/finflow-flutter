import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:fin_flow/utils/consts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../database/app_database.dart';
import '../services/auth_service.dart';

class SyncService {
  final AppDatabase db;
  final AuthService auth;

  SyncService(this.db, this.auth);

  Future<void> sync() async {
    // 1. Push local unsynced changes
    await _pushLocalChanges();

    // 2. Pull new changes from server
    await _pullRemoteChanges();
  }

  Future<void> _pushLocalChanges() async {
    final token = await auth.loadJwt();
    if (token == null) return;

    final lastSyncedAt = await _loadLastSyncedAt();

    // Collect unsynced rows
    final unsyncedTx = await (db.select(
      db.finTransaction,
    )..where((t) => t.isSynced.equals(false))).get();
    final unsyncedCat = await (db.select(
      db.category,
    )..where((c) => c.isSynced.equals(false))).get();

    if (unsyncedTx.isEmpty && unsyncedCat.isEmpty) return;

    final body = {
      "changes": {
        "transactions": {
          "upserts": unsyncedTx
              .where((t) => !t.isDeleted)
              .map(_txToJson)
              .toList(),
          "deletes": unsyncedTx
              .where((t) => t.isDeleted)
              .map(_deleteJson)
              .toList(),
        },
        "categories": {
          "upserts": unsyncedCat
              .where((c) => !c.isDeleted)
              .map(_catToJson)
              .toList(),
          "deletes": unsyncedCat
              .where((c) => c.isDeleted)
              .map(_deleteJson)
              .toList(),
        },
      },
      "baseLastSyncedAt": lastSyncedAt?.toIso8601String(),
    };

    final res = await http.post(
      Uri.parse("${APIUrls.baseUrl}/mobile/sync/push"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );

    if (res.statusCode == 200) {
      // after server applies changes → mark local as synced
      for (final tx in unsyncedTx) {
        await (db.update(db.finTransaction)
              ..where((tbl) => tbl.id.equals(tx.id)))
            .write(const FinTransactionCompanion(isSynced: Value(true)));
      }
      for (final c in unsyncedCat) {
        await (db.update(db.category)..where((tbl) => tbl.id.equals(c.id)))
            .write(const CategoryCompanion(isSynced: Value(true)));
      }
    }
  }

  Future<void> _pullRemoteChanges() async {
    final token = await auth.loadJwt();
    if (token == null) return;
    final since = await _loadLastSyncedAt();
    final res = await http.post(
      Uri.parse("${APIUrls.baseUrl}/mobile/sync/pull"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: since == null
          ? "{}"
          : jsonEncode({"since": since.toIso8601String()}),
    );
    if (res.statusCode != 200) return;

    final data = jsonDecode(res.body);
    final serverTime = DateTime.parse(data["serverTime"]);

    // apply categories first
    for (final row in data["categories"]) {
      await _applyCategory(row);
    }

    // apply transactions
    for (final row in data["transactions"]) {
      await _applyTransaction(row);
    }

    await _saveLastSyncedAt(serverTime);
  }

  Future<DateTime?> _loadLastSyncedAt() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString("lastSyncedAt");
    return raw != null ? DateTime.tryParse(raw) : null;
  }

  Future<void> _saveLastSyncedAt(DateTime dt) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("lastSyncedAt", dt.toIso8601String());
  }

  // ===== Helpers =====

  Map<String, dynamic> _txToJson(FinTransactionData t) => {
    "id": t.id,
    "amount": t.amount,
    "type": t.type,
    "description": t.description,
    "date": t.date.toUtc().toIso8601String(),
    "categoryId": t.categoryId,
    "updatedAt": t.updatedAt?.toUtc().toIso8601String(),
    "isDeleted": t.isDeleted,
  };

  Map<String, dynamic> _catToJson(CategoryData c) => {
    "id": c.id,
    "name": c.name,
    "color": c.color,
    "updatedAt": c.updatedAt?.toUtc().toIso8601String(),
    "isDeleted": c.isDeleted,
  };

  Map<String, dynamic> _deleteJson(dynamic row) => {
    "id": row.id,
    "updatedAt": row.updatedAt?.toUtc().toIso8601String(),
  };

  Future<void> _applyTransaction(Map row) async {
    final existing = await (db.select(
      db.finTransaction,
    )..where((t) => t.id.equals(row["id"]))).getSingleOrNull();

    final serverUpdated = DateTime.parse(row["updatedAt"]);

    if (existing == null || existing.updatedAt!.isBefore(serverUpdated)) {
      if (row["isDeleted"] == true) {
        await (db.update(
          db.finTransaction,
        )..where((t) => t.id.equals(row["id"]))).write(
          const FinTransactionCompanion(
            isDeleted: Value(true),
            isSynced: Value(true),
          ),
        );
      } else {
        await db
            .into(db.finTransaction)
            .insertOnConflictUpdate(
              FinTransactionCompanion(
                id: Value(row["id"]),
                amount: Value(((row["amount"] as num).toDouble())),
                type: Value(row["type"]),
                description: Value(row["description"]),
                date: Value(DateTime.parse(row["date"])),
                userId: Value("Localuser"),
                categoryId: Value(row["categoryId"]),
                updatedAt: Value(serverUpdated),
                isSynced: const Value(true),
                isDeleted: Value(row["isDeleted"] ?? false),
              ),
            );
      }
    }
  }

  Future<void> _applyCategory(Map row) async {
    final existing = await (db.select(
      db.category,
    )..where((t) => t.id.equals(row["id"]))).getSingleOrNull();

    final serverUpdated = DateTime.parse(row["updatedAt"]);

    if (existing == null || existing.updatedAt!.isBefore(serverUpdated)) {
      if (row["isDeleted"] == true) {
        await (db.update(
          db.category,
        )..where((t) => t.id.equals(row["id"]))).write(
          const CategoryCompanion(
            isDeleted: Value(true),
            isSynced: Value(true),
          ),
        );
      } else {
        await db
            .into(db.category)
            .insertOnConflictUpdate(
              CategoryCompanion(
                id: Value(row["id"]),
                color: Value(row["color"]),
                name: Value(row["name"]),
                special: Value(row["special"]),
                userId: Value("Localuser"),
                updatedAt: Value(serverUpdated),
                isSynced: const Value(true),
                isDeleted: Value(row["isDeleted"] ?? false),
              ),
            );
      }
    }
  }
}
