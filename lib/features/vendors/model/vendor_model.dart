// import 'package:flutter/material.dart';
//
// enum VendorBalanceType { youOwe, vendorOwes }
//
// class Vendor {
//   final String id;
//   final String name;
//   final String phone;
//   final double balance;
//   final VendorBalanceType balanceType;
//
//   Vendor({
//     required this.id,
//     required this.name,
//     required this.phone,
//     required this.balance,
//     required this.balanceType,
//   });
//
//   String get initials {
//     final parts = name.split(' ');
//     if (parts.length > 1) {
//       return parts[0][0] + parts[1][0];
//     }
//     return name.substring(0, 2).toUpperCase();
//   }
//
//   Color get balanceColor => balanceType == VendorBalanceType.youOwe ? Colors.red : Colors.green;
//   String get balancePrefix => balanceType == VendorBalanceType.youOwe ? '-' : '+';
//   String get balanceLabel => balanceType == VendorBalanceType.youOwe ? 'You owe' : 'Vendor owes';
// }


import 'package:flutter/material.dart';

enum VendorBalanceType { youOwe, vendorOwes }

class Vendor {
  final String id;
  final String name;
  final String phone;
  final double balance;
  final VendorBalanceType balanceType;

  Vendor({
    required this.id,
    required this.name,
    required this.phone,
    required this.balance,
    required this.balanceType,
  });

  String get initials {
    if (name.isEmpty) return '';
    List<String> parts = name.trim().split(' ');
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return parts[0][0].toUpperCase() + parts[1][0].toUpperCase();
  }

  Color get balanceColor {
    if (balance == 0) return Colors.grey;
    return balanceType == VendorBalanceType.youOwe ? Colors.red : Colors.green;
  }

  String get balanceLabel {
    if (balance == 0) return 'No Dues';
    return balanceType == VendorBalanceType.youOwe
        ? 'ادا کرنے ہیں /ایڈوانس'
        : 'وصول کرنے ہیں';
  }
}