import 'dart:io';

import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../database/dao/daos.dart';

class CsvExportService {
  final FinTransactionDao _transactionDao;

  CsvExportService(this._transactionDao);

  /// Fetches all transactions, converts them to a CSV,
  /// saves to a temporary file, and opens the device share sheet.
  Future<void> exportTransactionsAsCsv() async {
    try {
      // 1. Fetch all transactions with their category data
      final transactions = await _transactionDao
          .getAllTransactionsWithCategories();

      if (transactions.isEmpty) {
        // Handle case with no data to export
        print("No transactions to export.");
        return;
      }

      // 2. Define the header row
      final List<String> header = [
        "transaction_id",
        "date",
        "amount",
        "type", // (INCOME or EXPENSE)
        "description",
        "category_name",
        "category_color", // (as hex string)
        "category_special", // (true/false)
        "transaction_last_updated",
      ];

      // 3. Create the data rows
      final List<List<dynamic>> rows = [];
      rows.add(header); // Add header as the first row

      for (final item in transactions) {
        final tx = item.tx;
        final cat = item.category;

        final List<dynamic> row = [
          tx.id,
          tx.date.toIso8601String(),
          tx.amount,
          tx.type,
          tx.description,
          cat.name,
          cat.color,
          cat.special,
          tx.updatedAt?.toIso8601String() ?? "",
        ];
        rows.add(row);
      }

      // 4. Convert the list of rows to a CSV string
      final String csvString = const ListToCsvConverter().convert(rows);

      // 5. Get a temporary directory to save the file
      final tempDir = await getTemporaryDirectory();
      final String fileName =
          "finflow_export_${DateTime.now().millisecondsSinceEpoch}.csv";
      final File file = File('${tempDir.path}/$fileName');

      // 6. Write the CSV string to the file
      await file.writeAsString(csvString);

      // 7. Use share_plus to share the file
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          subject: "FinFlow Export",
          text: "Check out my FinFlow transactions!",
        ),
      );
    } catch (e) {
      print("Error exporting CSV: $e");
      // Optionally: show a SnackBar to the user
    }
  }
}
