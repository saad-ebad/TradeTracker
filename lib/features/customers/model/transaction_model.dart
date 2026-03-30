

enum TransactionType { sale, payment, refund }

class TransactionItem {
  final String id;
  final String customerId; // added
  final String title;
  final DateTime dateTime;
  final double amount;
  final TransactionType type;
  final String items;
  double runningBalance; // mutable
  final String? paymentMethod;  // Cash, Card, UPI
  final double? amountTendered; // for cash payments

  TransactionItem({
    required this.id,
    required this.customerId,
    required this.title,
    required this.dateTime,
    required this.amount,
    required this.type,
    required this.items,
    required this.runningBalance,
    this.paymentMethod,
    this.amountTendered,
  });
}