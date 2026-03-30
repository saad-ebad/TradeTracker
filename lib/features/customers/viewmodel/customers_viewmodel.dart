//
//
//
//
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'dart:convert';
// import '../../../data/app_database.dart';
// import '../model/add_customer_model.dart';
// import '../model/customer_model.dart';
// import '../model/transaction_model.dart';
//
// final customersProvider = StateNotifierProvider<CustomersNotifier, List<Customer>>((ref) {
//   return CustomersNotifier();
// });
//
// class CustomersNotifier extends StateNotifier<List<Customer>> {
//   CustomersNotifier() : super([]) {
//     _loadCustomers();
//   }
//
//   Future<void> _loadCustomers() async {
//     final customers = await AppDatabase.instance.getCustomers();
//     state = customers;
//   }
//
//   Future<void> addCustomer(AddCustomerModel model) async {
//     final id = DateTime.now().millisecondsSinceEpoch.toString();
//     final customer = Customer(
//       id: id,
//       name: model.name,
//       phone: model.phone,
//       balance: model.openingBalance,
//       balanceType: model.balanceType,
//     );
//     await AppDatabase.instance.insertCustomer(customer);
//     state = [...state, customer];
//   }
//
//   Future<void> updateCustomer(Customer customer) async {
//     await AppDatabase.instance.updateCustomer(customer);
//     state = state.map((c) => c.id == customer.id ? customer : c).toList();
//   }
//
//   Future<void> deleteCustomer(String id) async {
//     await AppDatabase.instance.deleteCustomer(id);
//     state = state.where((c) => c.id != id).toList();
//   }
//
//   // ✅ New: Add a sale transaction and update customer balance
//   Future<void> addSaleTransaction({
//     required Customer customer,
//     required List<Map<String, dynamic>> items,
//     required double subtotal,
//     required double discount,
//     required double total,
//     required String paymentType,
//     required String paymentMethod,
//     required double? amountTendered,
//     required String? notes, // kept for future use; currently not stored
//   }) async {
//     // Amount paid now
//     double amountPaid = 0;
//     if (paymentType == 'paid_now') {
//       amountPaid = total;
//     } else if (paymentType == 'partial') {
//       amountPaid = amountTendered ?? 0;
//     }
//     // For 'credit' amountPaid stays 0
//
//     // Net change to customer's balance (positive = they owe more)
//     double netChange = total - amountPaid;
//
//     // Current net balance (positive = they owe you)
//     double oldNetBalance = customer.balanceType == BalanceType.owesYou
//         ? customer.balance
//         : -customer.balance;
//
//     double newNetBalance = oldNetBalance + netChange;
//
//     // Convert back to balance & type
//     BalanceType newBalanceType;
//     double newBalance;
//     if (newNetBalance >= 0) {
//       newBalanceType = BalanceType.owesYou;
//       newBalance = newNetBalance;
//     } else {
//       newBalanceType = BalanceType.youOwe;
//       newBalance = -newNetBalance;
//     }
//
//     final updatedCustomer = customer.copyWith(
//       balance: newBalance,
//       balanceType: newBalanceType,
//     );
//
//     await AppDatabase.instance.updateCustomer(updatedCustomer);
//
//     // Create transaction record
//     final transactionId = DateTime.now().millisecondsSinceEpoch.toString();
//     final transaction = TransactionItem(
//       id: transactionId,
//       customerId: customer.id,
//       title: 'Sale #${transactionId.substring(transactionId.length - 4)}',
//       dateTime: DateTime.now(),
//       amount: total,
//       type: TransactionType.sale,
//       items: jsonEncode(items),
//       runningBalance: newBalance,
//       paymentMethod: paymentMethod,
//       amountTendered: amountTendered,
//     );
//
//     await AppDatabase.instance.insertTransaction(transaction);
//
//     // Update state
//     final customerIndex = state.indexWhere((c) => c.id == customer.id);
//     if (customerIndex != -1) {
//       final newList = [...state];
//       newList[customerIndex] = updatedCustomer;
//       state = newList;
//     }
//   }
//
//
//   Future<void> addPaymentTransaction({
//     required Customer customer,
//     required double amount,
//     required String paymentMethod,
//     String? notes,
//   }) async {
//     // Convert current balance to signed value
//     double oldNetBalance = customer.balanceType == BalanceType.owesYou
//         ? customer.balance
//         : -customer.balance;
//
//     // Payment reduces balance
//     double newNetBalance = oldNetBalance - amount;
//
//     // Convert back
//     BalanceType newType;
//     double newBalance;
//
//     if (newNetBalance >= 0) {
//       newType = BalanceType.owesYou;
//       newBalance = newNetBalance;
//     } else {
//       newType = BalanceType.youOwe;
//       newBalance = -newNetBalance;
//     }
//
//     final updatedCustomer = customer.copyWith(
//       balance: newBalance,
//       balanceType: newType,
//     );
//
//     await AppDatabase.instance.updateCustomer(updatedCustomer);
//
//     // Create transaction
//     final id = DateTime.now().millisecondsSinceEpoch.toString();
//
//     final transaction = TransactionItem(
//       id: id,
//       customerId: customer.id,
//       title: 'Payment',
//       dateTime: DateTime.now(),
//       amount: amount,
//       type: TransactionType.payment,
//       items: '',
//       runningBalance: newBalance,
//       paymentMethod: paymentMethod,
//       amountTendered: amount,
//     );
//
//     await AppDatabase.instance.insertTransaction(transaction);
//
//     // Update state
//     final index = state.indexWhere((c) => c.id == customer.id);
//     if (index != -1) {
//       final newList = [...state];
//       newList[index] = updatedCustomer;
//       state = newList;
//     }
//   }
//
//   // Existing transaction methods
//   Future<List<TransactionItem>> getTransactionsForCustomer(String customerId) async {
//     return await AppDatabase.instance.getTransactionsForCustomer(customerId);
//   }
//
//   Future<void> addTransaction(TransactionItem transaction) async {
//     await AppDatabase.instance.insertTransaction(transaction);
//     await _recalculateCustomerBalance(transaction.customerId);
//   }
//
//   Future<void> updateTransaction(TransactionItem transaction) async {
//     await AppDatabase.instance.updateTransaction(transaction);
//     await _recalculateCustomerBalance(transaction.customerId);
//   }
//
//   Future<void> deleteTransaction(String transactionId, String customerId, ) async {
//     await AppDatabase.instance.deleteTransaction(transactionId);
//     await _recalculateCustomerBalance(customerId);
//   }
//
//
//
//
//   Future<void> _recalculateCustomerBalance(String customerId) async {
//     final transactions = await getTransactionsForCustomer(customerId);
//     transactions.sort((a, b) => a.dateTime.compareTo(b.dateTime));
//
//     // ✅ STEP 1: Get customer (to access opening balance)
//     final index = state.indexWhere((c) => c.id == customerId);
//     if (index == -1) return;
//
//     final customer = state[index];
//
//     // ✅ STEP 2: Convert opening balance to signed value
//     double opening = customer.balanceType == BalanceType.owesYou
//         ? customer.balance
//         : -customer.balance;
//
//     double running = opening;
//
//     // ✅ STEP 3: Apply transactions ON TOP of opening
//     for (var t in transactions) {
//       if (t.type == TransactionType.sale) {
//         running += t.amount;
//       } else if (t.type == TransactionType.payment) {
//         running -= t.amount;
//       } else if (t.type == TransactionType.refund) {
//         running -= t.amount;
//       }
//
//       t.runningBalance = running;
//       await AppDatabase.instance.updateTransaction(t);
//     }
//
//     // ✅ STEP 4: Convert back to UI format
//     BalanceType type;
//     double balance;
//
//     if (running >= 0) {
//       type = BalanceType.owesYou;
//       balance = running;
//     } else {
//       type = BalanceType.youOwe;
//       balance = -running;
//     }
//
//     final updatedCustomer = customer.copyWith(
//       balance: balance,
//       balanceType: type,
//     );
//
//     await AppDatabase.instance.updateCustomer(updatedCustomer);
//
//     final newList = [...state];
//     newList[index] = updatedCustomer;
//     state = newList;
//   }
//
//   List<Customer> filterCustomers(String query, String filter) {
//     return state.where((c) {
//       final matchesQuery = c.name.toLowerCase().contains(query.toLowerCase()) ||
//           c.phone.toLowerCase().contains(query.toLowerCase());
//       if (filter == 'all') return matchesQuery;
//       if (filter == 'owes-you') return matchesQuery && c.balanceType == BalanceType.owesYou;
//       if (filter == 'you-owe') return matchesQuery && c.balanceType == BalanceType.youOwe;
//       return matchesQuery;
//     }).toList();
//   }
// }
//
// extension CustomerCopy on Customer {
//   Customer copyWith({
//     String? id,
//     String? name,
//     String? phone,
//     double? balance,
//     BalanceType? balanceType,
//   }) {
//     return Customer(
//       id: id ?? this.id,
//       name: name ?? this.name,
//       phone: phone ?? this.phone,
//       balance: balance ?? this.balance,
//       balanceType: balanceType ?? this.balanceType,
//     );
//   }
// }

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import '../../../data/app_database.dart';
import '../../fdk/viewmodel/dashboard_stats_provider.dart';
import '../model/add_customer_model.dart';
import '../model/customer_model.dart';
import '../model/transaction_model.dart';

final customersProvider = StateNotifierProvider<CustomersNotifier, List<Customer>>((ref) {
  return CustomersNotifier(ref);
});

class CustomersNotifier extends StateNotifier<List<Customer>> {
  final Ref _ref;
  CustomersNotifier(this._ref) : super([]) {
    _loadCustomers();
  }

  Future<void> _loadCustomers() async {
    final customers = await AppDatabase.instance.getCustomers();
    state = customers;
  }

  Future<void> addCustomer(AddCustomerModel model) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final customer = Customer(
      id: id,
      name: model.name,
      phone: model.phone,
      balance: model.openingBalance,
      balanceType: model.balanceType,
    );
    await AppDatabase.instance.insertCustomer(customer);
    state = [...state, customer];
    // Refresh dashboard stats (new customer may affect receivable/payable)
    await _ref.read(dashboardStatsProvider.notifier).refresh();
  }

  Future<void> updateCustomer(Customer customer) async {
    await AppDatabase.instance.updateCustomer(customer);
    state = state.map((c) => c.id == customer.id ? customer : c).toList();
    await _ref.read(dashboardStatsProvider.notifier).refresh();
  }

  Future<void> deleteCustomer(String id) async {
    await AppDatabase.instance.deleteCustomer(id);
    state = state.where((c) => c.id != id).toList();
    await _ref.read(dashboardStatsProvider.notifier).refresh();
  }

  Future<void> addSaleTransaction({
    required Customer customer,
    required List<Map<String, dynamic>> items,
    required double subtotal,
    required double discount,
    required double total,
    required String paymentType,
    required String paymentMethod,
    required double? amountTendered,
    required String? notes,
  }) async {
    // Amount paid now
    double amountPaid = 0;
    if (paymentType == 'paid_now') {
      amountPaid = total;
    } else if (paymentType == 'partial') {
      amountPaid = amountTendered ?? 0;
    }

    double netChange = total - amountPaid;

    double oldNetBalance = customer.balanceType == BalanceType.owesYou
        ? customer.balance
        : -customer.balance;

    double newNetBalance = oldNetBalance + netChange;

    BalanceType newBalanceType;
    double newBalance;
    if (newNetBalance >= 0) {
      newBalanceType = BalanceType.owesYou;
      newBalance = newNetBalance;
    } else {
      newBalanceType = BalanceType.youOwe;
      newBalance = -newNetBalance;
    }

    final updatedCustomer = customer.copyWith(
      balance: newBalance,
      balanceType: newBalanceType,
    );

    await AppDatabase.instance.updateCustomer(updatedCustomer);

    final transactionId = DateTime.now().millisecondsSinceEpoch.toString();
    final transaction = TransactionItem(
      id: transactionId,
      customerId: customer.id,
      title: 'Sale #${transactionId.substring(transactionId.length - 4)}',
      dateTime: DateTime.now(),
      amount: total,
      type: TransactionType.sale,
      items: jsonEncode(items),
      runningBalance: newBalance,
      paymentMethod: paymentMethod,
      amountTendered: amountTendered,
    );

    await AppDatabase.instance.insertTransaction(transaction);

    final customerIndex = state.indexWhere((c) => c.id == customer.id);
    if (customerIndex != -1) {
      final newList = [...state];
      newList[customerIndex] = updatedCustomer;
      state = newList;
    }

    // Refresh dashboard stats after sale
    await _ref.read(dashboardStatsProvider.notifier).refresh();
  }

  Future<void> addPaymentTransaction({
    required Customer customer,
    required double amount,
    required String paymentMethod,
    String? notes,
  }) async {
    double oldNetBalance = customer.balanceType == BalanceType.owesYou
        ? customer.balance
        : -customer.balance;

    double newNetBalance = oldNetBalance - amount;

    BalanceType newType;
    double newBalance;
    if (newNetBalance >= 0) {
      newType = BalanceType.owesYou;
      newBalance = newNetBalance;
    } else {
      newType = BalanceType.youOwe;
      newBalance = -newNetBalance;
    }

    final updatedCustomer = customer.copyWith(
      balance: newBalance,
      balanceType: newType,
    );

    await AppDatabase.instance.updateCustomer(updatedCustomer);

    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final transaction = TransactionItem(
      id: id,
      customerId: customer.id,
      title: 'Payment',
      dateTime: DateTime.now(),
      amount: amount,
      type: TransactionType.payment,
      items: '',
      runningBalance: newBalance,
      paymentMethod: paymentMethod,
      amountTendered: amount,
    );

    await AppDatabase.instance.insertTransaction(transaction);

    final index = state.indexWhere((c) => c.id == customer.id);
    if (index != -1) {
      final newList = [...state];
      newList[index] = updatedCustomer;
      state = newList;
    }

    await _ref.read(dashboardStatsProvider.notifier).refresh();
  }

  // Existing transaction methods
  Future<List<TransactionItem>> getTransactionsForCustomer(String customerId) async {
    return await AppDatabase.instance.getTransactionsForCustomer(customerId);
  }

  Future<void> addTransaction(TransactionItem transaction) async {
    await AppDatabase.instance.insertTransaction(transaction);
    await _recalculateCustomerBalance(transaction.customerId);
    await _ref.read(dashboardStatsProvider.notifier).refresh();
  }

  Future<void> updateTransaction(TransactionItem transaction) async {
    await AppDatabase.instance.updateTransaction(transaction);
    await _recalculateCustomerBalance(transaction.customerId);
    await _ref.read(dashboardStatsProvider.notifier).refresh();
  }

  Future<void> deleteTransaction(String transactionId, String customerId) async {
    await AppDatabase.instance.deleteTransaction(transactionId);
    await _recalculateCustomerBalance(customerId);
    await _ref.read(dashboardStatsProvider.notifier).refresh();
  }

  Future<void> _recalculateCustomerBalance(String customerId) async {
    final transactions = await getTransactionsForCustomer(customerId);
    transactions.sort((a, b) => a.dateTime.compareTo(b.dateTime));

    final index = state.indexWhere((c) => c.id == customerId);
    if (index == -1) return;

    final customer = state[index];

    double opening = customer.balanceType == BalanceType.owesYou
        ? customer.balance
        : -customer.balance;

    double running = opening;

    for (var t in transactions) {
      if (t.type == TransactionType.sale) {
        running += t.amount;
      } else if (t.type == TransactionType.payment) {
        running -= t.amount;
      } else if (t.type == TransactionType.refund) {
        running -= t.amount;
      }
      t.runningBalance = running;
      await AppDatabase.instance.updateTransaction(t);
    }

    BalanceType type;
    double balance;
    if (running >= 0) {
      type = BalanceType.owesYou;
      balance = running;
    } else {
      type = BalanceType.youOwe;
      balance = -running;
    }

    final updatedCustomer = customer.copyWith(
      balance: balance,
      balanceType: type,
    );

    await AppDatabase.instance.updateCustomer(updatedCustomer);

    final newList = [...state];
    newList[index] = updatedCustomer;
    state = newList;
  }

  List<Customer> filterCustomers(String query, String filter) {
    return state.where((c) {
      final matchesQuery = c.name.toLowerCase().contains(query.toLowerCase()) ||
          c.phone.toLowerCase().contains(query.toLowerCase());
      if (filter == 'all') return matchesQuery;
      if (filter == 'owes-you') return matchesQuery && c.balanceType == BalanceType.owesYou;
      if (filter == 'you-owe') return matchesQuery && c.balanceType == BalanceType.youOwe;
      return matchesQuery;
    }).toList();
  }
}