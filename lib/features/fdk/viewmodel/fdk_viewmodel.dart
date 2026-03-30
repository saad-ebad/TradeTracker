


import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/app_database.dart';
import '../model/dashboard_model.dart';
import '../model/product_model.dart';
import '../model/sale_model.dart';
import '../model/settings_model.dart';

final fdkViewModelProvider = StateNotifierProvider<FDKViewModel, List<Product>>((ref) {
  return FDKViewModel();
});

class FDKViewModel extends StateNotifier<List<Product>> {
  FDKViewModel() : super([]) {
    _loadItems();
  }

  // Dashboard data (unchanged)
  final DashboardStats stats = DashboardStats(
    todaySales: 2450,
    receivable: 15680,
    payable: 8320,
  );

  final List<ActivityItem> recentActivities = [
    ActivityItem(
      title: 'Sale to Rajesh Kumar',
      time: '2:30 PM',
      amount: 450,
      type: ActivityType.sale,
    ),
    ActivityItem(
      title: 'Payment from Priya Singh',
      time: '1:45 PM',
      amount: 1200,
      type: ActivityType.payment,
    ),
    ActivityItem(
      title: 'Purchase from ABC Suppliers',
      time: '11:20 AM',
      amount: 800,
      type: ActivityType.purchase,
    ),
  ];

  // Sale cart (unchanged)
  final SaleCart _cart = SaleCart();
  SaleCart get cart => _cart;

  void addToCart(Product product, int quantity) {
    final existing = _cart.items.firstWhere(
          (item) => item.productId == product.id,
      orElse: () => SaleItem(productId: product.id, name: product.name, price: product.price),
    );
    if (_cart.items.contains(existing)) {
      existing.quantity += quantity;
    } else {
      _cart.items.add(SaleItem(
        productId: product.id,
        name: product.name,
        price: product.price,
        quantity: quantity,
      ));
    }
  }

  void updateQuantity(String productId, int change) {
    final index = _cart.items.indexWhere((i) => i.productId == productId);

    if (index == -1) {
      if (change > 0) {
        final product = state.firstWhere((p) => p.id == productId);
        _cart.items.add(
          SaleItem(
            productId: product.id,
            name: product.name,
            price: product.price,
            quantity: 1,
            unit: product.unit, // <-- copy unit
          ),
        );
      }
      return;
    }

    final item = _cart.items[index];
    item.quantity += change;

    if (item.quantity <= 0) {
      _cart.items.removeAt(index);
    }

    // refresh UI
    state = [...state];
  }

  // Settings data (unchanged)
  final SystemStatus systemStatus = SystemStatus(
    offlineReady: true,
    storageUsedGB: 2.4,
    storageTotalGB: 5.0,
  );

  final AppInfo appInfo = AppInfo(
    version: '1.0.2',
    lastBackup: '2 hours ago',
  );

  // ---------- Database methods ----------
  Future<void> _loadItems() async {
    final items = await AppDatabase.instance.getAllItems();
    state = items;
  }

  Future<void> addItem(Product newItem) async {
    if (newItem.type == ItemType.product) {
      await AppDatabase.instance.insertProduct(newItem);
    } else {
      await AppDatabase.instance.insertService(newItem);
    }
    await _loadItems();
  }

  // NEW: Edit an existing item
  Future<void> editItem(Product updatedItem) async {
    final parts = updatedItem.id.split('_');
    if (parts.length != 2) return;
    final int id = int.tryParse(parts[1]) ?? -1;
    if (id == -1) return;

    if (updatedItem.type == ItemType.product) {
      await AppDatabase.instance.updateProduct(id, updatedItem);
    } else {
      await AppDatabase.instance.updateService(id, updatedItem);
    }
    await _loadItems();
  }

  // NEW: Delete an item by its prefixed id
  Future<void> deleteItem(String idWithPrefix) async {
    final parts = idWithPrefix.split('_');
    if (parts.length != 2) return;
    final int id = int.tryParse(parts[1]) ?? -1;
    if (id == -1) return;

    if (idWithPrefix.startsWith('p_')) {
      await AppDatabase.instance.deleteProduct(id);
    } else if (idWithPrefix.startsWith('s_')) {
      await AppDatabase.instance.deleteService(id);
    }
    await _loadItems();
  }

  void clearCart() {
    _cart.items.clear();

  }

}