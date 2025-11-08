class TransactionItem {
  final String title;
  final DateTime date;
  final double amount;
  final String category;
  final String paymentMethod; // e.g., Cash, UPI, Card
  final bool isExpense;

  TransactionItem({
    required this.title,
    required this.date,
    required this.amount,
    required this.category,
    required this.paymentMethod,
    required this.isExpense,
  });
}
