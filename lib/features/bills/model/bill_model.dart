import 'package:flutter/material.dart';

enum BillFrequency { monthly, weekly, custom }
enum BillStatus { paid, unpaid, overdue }

class Bill {
  final String id;
  final String name;
  final double amount;
  final BillFrequency frequency;
  final int? customDays; // for custom frequency
  final DateTime dueDate;
  final DateTime? paidDate;
  final String? notes;
  final bool reminderEnabled;
  final int? reminderDaysBefore;
  final BillStatus status;

  Bill({
    required this.id,
    required this.name,
    required this.amount,
    required this.frequency,
    this.customDays,
    required this.dueDate,
    this.paidDate,
    this.notes,
    this.reminderEnabled = false,
    this.reminderDaysBefore,
    this.status = BillStatus.unpaid,
  });

  bool get isOverdue => status == BillStatus.overdue;
  bool get isPaid => status == BillStatus.paid;

  Color get statusColor {
    switch (status) {
      case BillStatus.paid:
        return Colors.green;
      case BillStatus.overdue:
        return Colors.red;
      case BillStatus.unpaid:
        return Colors.orange;
    }
  }

  String get statusText {
    switch (status) {
      case BillStatus.paid:
        return 'Paid';
      case BillStatus.overdue:
        return 'Overdue';
      case BillStatus.unpaid:
        return 'Due';
    }
  }

  IconData get statusIcon {
    switch (status) {
      case BillStatus.paid:
        return Icons.check_circle;
      case BillStatus.overdue:
        return Icons.error;
      case BillStatus.unpaid:
        return Icons.schedule;
    }
  }

  String get frequencyText {
    switch (frequency) {
      case BillFrequency.monthly:
        return 'Monthly';
      case BillFrequency.weekly:
        return 'Weekly';
      case BillFrequency.custom:
        return 'Every $customDays days';
    }
  }
}