import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ziepie_khatta_app/features/vendors/view/review_purchase_screen.dart';
import '../../../core/themes/app_theme.dart';
import '../../fdk/view/add_edit_product.dart';
import '../../signup/viewmodel/currency_provider.dart';
import '../model/purchase_model.dart';
import '../model/vendor_model.dart';
import '../viewmodel/vendors_viewmodel.dart';
import 'package:ziepie_khatta_app/features/vendors/view/vendors_screen.dart';
import '../../../data/app_database.dart';
import '../../../features/fdk/model/product_model.dart';
import '../../../features/fdk/widgets/product_card.dart'; // adjust path as needed

class MakePurchaseScreenVendor extends ConsumerStatefulWidget {
  final Vendor? initialVendor;
  const MakePurchaseScreenVendor({super.key, this.initialVendor});

  @override
  ConsumerState<MakePurchaseScreenVendor> createState() => _MakePurchaseScreenState();
}

class _MakePurchaseScreenState extends ConsumerState<MakePurchaseScreenVendor> {
  Vendor? _selectedVendor;
  final Map<String, int> _quantities = {}; // productId -> quantity
  List<Product> _items = [];
  String _searchQuery = '';
  double taxRate = 0.0; // no tax for purchases (adjust if needed)

  @override
  void initState() {
    super.initState();
    _selectedVendor = widget.initialVendor;
    _loadItems();
  }

  Future<void> _loadItems() async {
    final items = await AppDatabase.instance.getAllItems();
    setState(() {
      _items = items;
      for (var item in items) {
        _quantities.putIfAbsent(item.id, () => 0);
      }
    });
  }

  void _refreshItems() async {
    final items = await AppDatabase.instance.getAllItems();
    setState(() {
      _items = items;
      // Preserve quantities for items that still exist
      final newQuantities = <String, int>{};
      for (var item in items) {
        newQuantities[item.id] = _quantities[item.id] ?? 0;
      }
      _quantities.clear();
      _quantities.addAll(newQuantities);
    });
  }

  // Vendor selection bottom sheet (matches the customer search sheet)
  Future<void> _selectVendor(BuildContext context) async {
    final vendors = ref.read(vendorsViewModelProvider);
    final Vendor? selected = await showModalBottomSheet<Vendor?>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _VendorSearchSheet(vendors: vendors),
    );
    if (selected != null) {
      setState(() {
        _selectedVendor = selected;
      });
    }
  }

  void _updateQuantity(String productId, int change) {
    setState(() {
      final current = _quantities[productId] ?? 0;
      final newQty = current + change;
      if (newQty >= 0) {
        _quantities[productId] = newQty;
      }
    });
  }

  // Filtered products based on search query
  List<Product> get _filteredProducts {
    if (_searchQuery.isEmpty) return _items;
    return _items
        .where((p) => p.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  // Selected items (quantity > 0)
  List<Product> get _selectedItems {
    return _items.where((item) => (_quantities[item.id] ?? 0) > 0).toList();
  }

  double get _subtotal {
    double total = 0;
    _items.forEach((item) {
      final qty = _quantities[item.id] ?? 0;
      total += qty * item.price;
    });
    return total;
  }

  double get _tax => _subtotal * taxRate;
  double get _total => _subtotal + _tax;

  int get _totalItems => _quantities.values.fold(0, (sum, qty) => sum + qty);

  void _showAddItemModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => AddEditProductModal(
        onProductAdded: _refreshItems,
      ),
    );
  }

  Widget _categoryChip(String text, bool selected) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: ChoiceChip(
        backgroundColor: Colors.white,
        selectedColor: Colors.white,
        label: Text(text),
        selected: selected,
        labelStyle: const TextStyle(color: Colors.black),
        side: BorderSide(
          color: selected ? AppTheme.primaryBlue : Colors.grey.shade300,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencyAsync = ref.watch(currencySymbolProvider);
    return currencyAsync.when(
      data: (symbol) => _buildScaffold(symbol),
      loading: () => _buildScaffold('₹'),
      error: (_, __) => _buildScaffold('₹'),
    );
  }

  Widget _buildScaffold(String symbol) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Make Purchase'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEFF6FF), Color(0xFFE0E7FF)],
          ),
        ),
        child: Column(
          children: [
            // Vendor selector (like customer selector in MakeSaleScreen)
            Padding(
              padding: const EdgeInsets.all(16),
              child: InkWell(
                onTap: () => _selectVendor(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _selectedVendor?.name ?? 'Select Vendor',
                          style: TextStyle(
                            color: _selectedVendor == null ? Colors.grey : Colors.black,
                          ),
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down, color: Colors.grey),
                    ],
                  ),
                ),
              ),
            ),
            // Search bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                onChanged: (val) => setState(() => _searchQuery = val),
                decoration: InputDecoration(
                  hintText: "Search products or scan barcode...",
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: const Icon(Icons.qr_code_scanner),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Categories chips (optional, for consistency)
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _categoryChip("All", true),
                  _categoryChip("Electronics", false),
                  _categoryChip("Clothing", false),
                  _categoryChip("Accessories", false),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Product list using ProductCard
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _filteredProducts.length,
                itemBuilder: (context, index) {
                  final product = _filteredProducts[index];
                  final qty = _quantities[product.id] ?? 0;
                  return ProductCard(
                    product: product,
                    quantity: qty,
                    onQuantityChanged: (change) => _updateQuantity(product.id, change),
                    currencySymbol: symbol,
                  );
                },
              ),
            ),
            // Footer area (similar to cart footer in MakeSaleScreen)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_selectedItems.isNotEmpty) ...[
                      const Text('Selected Items', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _selectedItems.length,
                        itemBuilder: (context, index) {
                          final item = _selectedItems[index];
                          final qty = _quantities[item.id]!;
                          return _buildSelectedItemCard(item, qty, symbol);
                        },
                      ),
                      const Divider(),
                    ],
                    // Subtotal, tax, total
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Subtotal:'),
                        Text('$symbol${_subtotal.toStringAsFixed(2)}'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Tax (${(taxRate * 100).toStringAsFixed(0)}%):'),
                        Text('$symbol${_tax.toStringAsFixed(2)}'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total:', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text('$symbol${_total.toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _selectedVendor != null && _selectedItems.isNotEmpty
                            ? () {
                          final selectedItems = _selectedItems.map((item) => PurchaseItem(
                            id: item.id,
                            name: item.name,
                            price: item.price,
                            quantity: _quantities[item.id]!,
                          )).toList();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ReviewPurchaseScreen(
                                vendor: _selectedVendor!,
                                items: selectedItems,
                              ),
                            ),
                          ).then((_) => _loadItems()); // refresh after returning
                        }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryBlue,
                          minimumSize: const Size(double.infinity, 55),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          "Review Purchase →",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedItemCard(Product item, int qty, String symbol) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('$symbol${item.price.toStringAsFixed(2)}', style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.remove, size: 18),
                onPressed: () => _updateQuantity(item.id, -1),
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                padding: EdgeInsets.zero,
              ),
              Text(' $qty ', style: const TextStyle(fontWeight: FontWeight.w600)),
              IconButton(
                icon: const Icon(Icons.add, size: 18),
                onPressed: () => _updateQuantity(item.id, 1),
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Vendor search bottom sheet (mirrors _CustomerSearchSheet)
class _VendorSearchSheet extends ConsumerStatefulWidget {
  final List<Vendor> vendors;
  const _VendorSearchSheet({required this.vendors});

  @override
  ConsumerState<_VendorSearchSheet> createState() => _VendorSearchSheetState();
}

class _VendorSearchSheetState extends ConsumerState<_VendorSearchSheet> {
  final TextEditingController _searchController = TextEditingController();
  List<Vendor> _filteredVendors = [];

  @override
  void initState() {
    super.initState();
    _filteredVendors = widget.vendors;
    _searchController.addListener(_filter);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filter);
    _searchController.dispose();
    super.dispose();
  }

  void _filter() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredVendors = widget.vendors.where((v) =>
      v.name.toLowerCase().contains(query) ||
          v.phone.toLowerCase().contains(query)).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text('Select Vendor', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search by name or phone...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: _filteredVendors.length + 1,
              itemBuilder: (ctx, index) {
                if (index == 0) {
                  return ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.store)),
                    title: const Text('Add New Vendor'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const VendorsScreen(openAddVendorModal: true),
                        ),
                      ).then((_) {
                        // Optionally refresh vendors list after returning
                        if (context.mounted) {
                          ref.invalidate(vendorsViewModelProvider);
                        }
                      });
                    },
                  );
                }
                final vendor = _filteredVendors[index - 1];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue.shade100,
                    child: Text(vendor.initials),
                  ),
                  title: Text(vendor.name),
                  subtitle: Text(vendor.phone),
                  onTap: () => Navigator.pop(context, vendor),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}