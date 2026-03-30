enum PaymentMethod { cash, bankTransfer }

class PaymentRecord {
  final String id;
  final String billId;
  final String billName;
  final double amount;
  final DateTime paymentDate;
  final PaymentMethod method;
  final String? notes;

  PaymentRecord({
    required this.id,
    required this.billId,
    required this.billName,
    required this.amount,
    required this.paymentDate,
    required this.method,
    this.notes,
  });
}