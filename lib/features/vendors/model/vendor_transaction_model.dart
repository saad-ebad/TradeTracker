
import 'package:flutter/material.dart';

enum VendorTransactionType { purchase, payment }

class VendorTransaction {
  final String id;
  final String vendorId;
  final String title;
  final DateTime dateTime;
  final double amount;
  final VendorTransactionType type;
  final String? description;
   double runningBalance;
  final String? itemsJson; // JSON string of purchased items
  final String? paymentMethod;
  final double? amountTendered;

  VendorTransaction({
    required this.id,
    required this.vendorId,
    required this.title,
    required this.dateTime,
    required this.amount,
    required this.type,
    this.description,
    required this.runningBalance,
    this.itemsJson,
    this.paymentMethod,
    this.amountTendered,
  });

  factory VendorTransaction.fromMap(Map<String, dynamic> map) {
    return VendorTransaction(
      id: map['id'],
      vendorId: map['vendorId'],
      title: map['title'],
      dateTime: DateTime.fromMillisecondsSinceEpoch(map['dateTime']),
      amount: map['amount'],
      type: VendorTransactionType.values[map['type']],
      description: map['items'] != null ? 'Purchase items' : null, // You can parse items for description
      runningBalance: map['runningBalance'],
      itemsJson: map['items'],
      paymentMethod: map['paymentMethod'],
      amountTendered: map['amountTendered'] != null ? (map['amountTendered'] as num).toDouble() : null,
    );
  }

  Color get amountColor => type == VendorTransactionType.purchase ? Colors.red : Colors.green;
  IconData get icon => type == VendorTransactionType.purchase ? Icons.shopping_cart : Icons.credit_card;
  String get prefix => type == VendorTransactionType.purchase ? '+' : '-';
}