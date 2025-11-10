import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final NumberFormat _formatter = NumberFormat.currency(
    locale: "en_IN", // Indian number system
    symbol: "₹",
    decimalDigits: 2,
  );

  /// Format standard Indian currency
  static String format(double amount) {
    return _formatter.format(amount);
  }

  /// Format without symbol: 12,34,567.89
  static String formatPlain(double amount) {
    return NumberFormat("#,##,##0.00", "en_IN").format(amount);
  }

  /// Compact format:
  /// 1.2K, 3.5L, 2.1M, 1.3B
  static String compact(double amount) {
    final absValue = amount.abs();
    String suffix;
    double val;

    if (absValue >= 1000000000) {
      val = amount / 1000000000;
      suffix = "B";
    } else if (absValue >= 10000000) {
      val = amount / 10000000;
      suffix = "Cr"; // Crore
    } else if (absValue >= 100000) {
      val = amount / 100000;
      suffix = "L"; // Lakh
    } else if (absValue >= 1000) {
      val = amount / 1000;
      suffix = "K";
    } else {
      return "₹${amount.toStringAsFixed(2)}";
    }

    return "₹${val.toStringAsFixed(1)}$suffix";
  }
}
