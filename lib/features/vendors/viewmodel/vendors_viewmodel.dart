


import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/app_database.dart';
import '../../fdk/model/product_model.dart';
import '../../fdk/viewmodel/dashboard_stats_provider.dart';
import '../../fdk/viewmodel/fdk_viewmodel.dart';
import '../model/add_vendor_model.dart';
import '../model/purchase_model.dart';
import '../model/vendor_model.dart';
import '../model/vendor_transaction_model.dart';

final vendorsViewModelProvider = StateNotifierProvider<VendorsViewModel, List<Vendor>>((ref) {
  return VendorsViewModel(ref);
});

class VendorsViewModel extends StateNotifier<List<Vendor>> {
  final Ref _ref;
  VendorsViewModel(this._ref) : super([]) {
    loadVendors();
  }

  Future<void> loadVendors() async {
    final vendors = await AppDatabase.instance.getVendors();
    state = vendors;
  }

  Future<void> addVendor(AddVendorModel model) async {
    final newVendor = Vendor(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: model.name,
      phone: model.phone,
      balance: model.openingBalance,
      balanceType: model.balanceType,
    );
    await AppDatabase.instance.insertVendor(newVendor);
    await loadVendors();
    await _ref.read(dashboardStatsProvider.notifier).refresh();
  }

  Future<void> savePurchase({
    required Vendor vendor,
    required List<PurchaseItem> items,
    required double subtotal,
    required double discount,
    required double total,
    required String paymentType,
    required String? paymentMethod,
    required double? amountTendered,
    required String? notes,
  }) async {
    final db = AppDatabase.instance;

    double amountPaid;
    if (paymentType == 'paid_now') {
      amountPaid = total;
    } else if (paymentType == 'partial') {
      amountPaid = amountTendered ?? 0;
    } else {
      amountPaid = 0;
    }

    double netChange = total - amountPaid;

    double oldNetBalance = vendor.balanceType == VendorBalanceType.youOwe
        ? vendor.balance
        : -vendor.balance;

    double newNetBalance = oldNetBalance + netChange;

    VendorBalanceType newBalanceType;
    double newBalance;
    if (newNetBalance >= 0) {
      newBalanceType = VendorBalanceType.youOwe;
      newBalance = newNetBalance;
    } else {
      newBalanceType = VendorBalanceType.vendorOwes;
      newBalance = -newNetBalance;
    }

    final updatedVendor = Vendor(
      id: vendor.id,
      name: vendor.name,
      phone: vendor.phone,
      balance: newBalance,
      balanceType: newBalanceType,
    );

    await db.updateVendor(updatedVendor);

    final transactionId = 'TXN_${DateTime.now().millisecondsSinceEpoch}';
    final transaction = VendorTransaction(
      id: transactionId,
      vendorId: vendor.id,
      title: 'Purchase',
      dateTime: DateTime.now(),
      amount: total,
      type: VendorTransactionType.purchase,
      description: notes ?? 'Purchase of ${items.length} items',
      runningBalance: newNetBalance,
      itemsJson: items.map((e) => {
        'id': e.id,
        'name': e.name,
        'price': e.price,
        'quantity': e.quantity,
      }).toList().toString(),
      paymentMethod: paymentMethod,
      amountTendered: amountTendered,
    );
    await db.insertVendorTransaction(transaction);

    // Update product stock
    for (var item in items) {
      if (item.id.startsWith('p_')) {
        final productId = int.tryParse(item.id.substring(2));
        if (productId != null) {
          final allItems = await db.getAllItems();
          final product = allItems.firstWhere(
                (p) => p.id == item.id,
            orElse: () => Product(id: '', name: '', price: 0, type: ItemType.product, stock: 0),
          );
          if (product.stock != null) {
            final newStock = product.stock! + item.quantity;
            await db.updateProduct(productId, product.copyWith(stock: newStock));
          }
        }
      }
    }

    await loadVendors();
    // Refresh dashboard stats after purchase
    _ref.invalidate(fdkViewModelProvider);
    await _ref.read(dashboardStatsProvider.notifier).refresh();
  }

  Future<List<VendorTransaction>> getTransactionsForVendor(String vendorId) async {
    return await AppDatabase.instance.getTransactionsForVendor(vendorId);
  }

  Future<void> updateTransaction(VendorTransaction transaction) async {
    await AppDatabase.instance.updateVendorTransaction(transaction);
    await _recalculateVendorBalance(transaction.vendorId);
    await loadVendors();
    await _ref.read(dashboardStatsProvider.notifier).refresh();
  }

  Future<void> deleteTransaction(String transactionId, String vendorId) async {
    await AppDatabase.instance.deleteVendorTransaction(transactionId);
    await _recalculateVendorBalance(vendorId);
    await loadVendors();
    await _ref.read(dashboardStatsProvider.notifier).refresh();
  }

  Future<void> _recalculateVendorBalance(String vendorId) async {
    final transactions = await getTransactionsForVendor(vendorId);
    transactions.sort((a, b) => a.dateTime.compareTo(b.dateTime));

    double netBalance = 0.0;

    for (var t in transactions) {
      if (t.type == VendorTransactionType.purchase) {
        netBalance += t.amount;
      } else if (t.type == VendorTransactionType.payment) {
        netBalance -= t.amount;
      }
      t.runningBalance = netBalance;
      await AppDatabase.instance.updateVendorTransaction(t);
    }

    final vendors = await AppDatabase.instance.getVendors();
    final vendor = vendors.firstWhere((v) => v.id == vendorId);

    VendorBalanceType newType;
    double newBalance;
    if (netBalance >= 0) {
      newType = VendorBalanceType.youOwe;
      newBalance = netBalance;
    } else {
      newType = VendorBalanceType.vendorOwes;
      newBalance = -netBalance;
    }

    final updatedVendor = vendor.copyWith(
      balance: newBalance,
      balanceType: newType,
    );

    await AppDatabase.instance.updateVendor(updatedVendor);
    await loadVendors();
  }
}