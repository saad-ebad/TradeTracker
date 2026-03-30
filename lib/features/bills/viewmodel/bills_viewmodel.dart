import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/bill_model.dart';
import '../model/bill_summary.dart';
import '../model/payment_model.dart' show PaymentRecord, PaymentMethod;

final billsViewModelProvider = Provider<BillsViewModel>((ref) {
  return BillsViewModel();
});

class BillsViewModel {
  List<Bill> _bills = [
    Bill(
      id: '1',
      name: 'Electricity Bill',
      amount: 125.00,
      frequency: BillFrequency.monthly,
      dueDate: DateTime(2026, 1, 15),
      status: BillStatus.overdue,
      reminderEnabled: true,
      reminderDaysBefore: 3,
    ),
    Bill(
      id: '2',
      name: 'Internet Service',
      amount: 79.99,
      frequency: BillFrequency.monthly,
      dueDate: DateTime(2026, 1, 20),
      status: BillStatus.unpaid,
      reminderEnabled: true,
      reminderDaysBefore: 2,
    ),
    Bill(
      id: '3',
      name: 'Phone Bill',
      amount: 45.00,
      frequency: BillFrequency.weekly,
      dueDate: DateTime(2026, 1, 10),
      status: BillStatus.overdue,
      notes: 'Weekly plan',
    ),
    Bill(
      id: '4',
      name: 'Water Bill',
      amount: 52.30,
      frequency: BillFrequency.monthly,
      dueDate: DateTime(2026, 1, 22),
      status: BillStatus.unpaid,
    ),
    Bill(
      id: '5',
      name: 'Gym Membership',
      amount: 35.00,
      frequency: BillFrequency.custom,
      customDays: 30,
      dueDate: DateTime(2026, 1, 25),
      status: BillStatus.unpaid,
    ),
    Bill(
      id: '6',
      name: 'Car Insurance',
      amount: 145.00,
      frequency: BillFrequency.monthly,
      dueDate: DateTime(2026, 1, 10),
      paidDate: DateTime(2026, 1, 8),
      status: BillStatus.paid,
    ),
    Bill(
      id: '7',
      name: 'Health Insurance',
      amount: 285.50,
      frequency: BillFrequency.monthly,
      dueDate: DateTime(2026, 1, 8),
      paidDate: DateTime(2026, 1, 5),
      status: BillStatus.paid,
    ),
    Bill(
      id: '8',
      name: 'Rent',
      amount: 1200.00,
      frequency: BillFrequency.monthly,
      dueDate: DateTime(2026, 2, 1),
      status: BillStatus.unpaid,
    ),
  ];

  List<Bill> get bills => _bills;

  List<PaymentRecord> _payments = [
    PaymentRecord(
      id: 'p1',
      billId: '6',
      billName: 'Car Insurance',
      amount: 145.00,
      paymentDate: DateTime(2026, 1, 8),
      method: PaymentMethod.bankTransfer,
      notes: 'Policy #AC789456 - Q1 2026',
    ),
    PaymentRecord(
      id: 'p2',
      billId: '7',
      billName: 'Health Insurance',
      amount: 285.50,
      paymentDate: DateTime(2026, 1, 5),
      method: PaymentMethod.cash,
    ),
  ];

  List<PaymentRecord> get payments => _payments;

  BillSummary getSummaryForMonth(DateTime month) {
    final billsThisMonth = _bills.where((b) =>
    b.dueDate.year == month.year && b.dueDate.month == month.month);
    final overdueBills = _bills.where((b) => b.status == BillStatus.overdue);
    return BillSummary(
      overdueTotal: overdueBills.fold(0, (sum, b) => sum + b.amount),
      overdueCount: overdueBills.length,
      thisMonthTotal: billsThisMonth.fold(0, (sum, b) => sum + b.amount),
      thisMonthCount: billsThisMonth.length,
    );
  }

  List<Bill> getBillsByStatus(BillStatus? status, {DateTime? month}) {
    var filtered = _bills;
    if (status != null) {
      filtered = filtered.where((b) => b.status == status).toList();
    }
    if (month != null) {
      filtered = filtered.where((b) =>
      b.dueDate.year == month.year && b.dueDate.month == month.month).toList();
    }
    return filtered;
  }

  List<Bill> getBillsByFilter(String filter) {
    switch (filter) {
      case 'regular':
        return _bills.where((b) => b.status != BillStatus.paid).toList();
      case 'unpaid':
        return _bills.where((b) => b.status == BillStatus.unpaid || b.status == BillStatus.overdue).toList();
      case 'paid':
        return _bills.where((b) => b.status == BillStatus.paid).toList();
      default:
        return _bills;
    }
  }

  void addBill(Bill bill) {
    _bills.add(bill);
  }

  void recordPayment(String billId, double amount, DateTime paymentDate, PaymentMethod method, String? notes) {
    final bill = _bills.firstWhere((b) => b.id == billId);
    final updatedBill = Bill(
      id: bill.id,
      name: bill.name,
      amount: bill.amount,
      frequency: bill.frequency,
      customDays: bill.customDays,
      dueDate: bill.dueDate,
      paidDate: paymentDate,
      notes: bill.notes,
      reminderEnabled: bill.reminderEnabled,
      reminderDaysBefore: bill.reminderDaysBefore,
      status: BillStatus.paid,
    );
    _bills.remove(bill);
    _bills.add(updatedBill);
    _payments.add(PaymentRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      billId: billId,
      billName: bill.name,
      amount: amount,
      paymentDate: paymentDate,
      method: method,
      notes: notes,
    ));
  }
}