import 'package:flutter/material.dart';

enum BalanceType { owesYou, youOwe }

class Customer {
  final String id;
  final String name;
  final String phone;
  final double balance;
  final BalanceType balanceType;

  Customer({
    required this.id,
    required this.name,
    required this.phone,
    required this.balance,
    required this.balanceType,
  });

  String get initials {
    final parts = name.split(' ');
    if (parts.length > 1) {
      return parts[0][0] + parts[1][0];
    }
    return name.substring(0, 2).toUpperCase();
  }

  Color get balanceColor => balanceType == BalanceType.owesYou ? Colors.green : Colors.red;
  String get balancePrefix => balanceType == BalanceType.owesYou ? '+' : '-';
}


extension CustomerCopy on Customer {
  Customer copyWith({
    String? id,
    String? name,
    String? phone,
    double? balance,
    BalanceType? balanceType,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      balance: balance ?? this.balance,
      balanceType: balanceType ?? this.balanceType,
    );
  }
}