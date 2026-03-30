// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../../../core/themes/app_theme.dart';
// import '../../customers/model/customer_model.dart';
// import '../../customers/model/transaction_model.dart';
// import '../../customers/view/customers_screen.dart';
// import '../../customers/viewmodel/customers_viewmodel.dart';
// import '../../signup/viewmodel/currency_provider.dart';
// import '../../vendors/view/vendors_screen.dart';
// import '../model/product_model.dart';
// import '../model/sale_model.dart';
// import '../viewmodel/fdk_viewmodel.dart';
// import '../widgets/bottom_nav_bar.dart';
// import '../widgets/product_card.dart';
// import '../widgets/sale_item_card.dart';
// import 'cart_screen.dart';
// import 'checkout_screen.dart';
// import 'dashboard_screen.dart';
// import 'products_services_screen.dart';
// import 'dart:convert';
//
//
// class MakeSaleScreen extends ConsumerStatefulWidget {
//   final Customer? initialCustomer;
//   const MakeSaleScreen({super.key, this.initialCustomer});
//
//   @override
//   ConsumerState<MakeSaleScreen> createState() => _MakeSaleScreenState();
// }
//
// class _MakeSaleScreenState extends ConsumerState<MakeSaleScreen> {
//   String? _selectedCustomerId;
//   String _searchQuery = '';
//
//   @override
//   void initState() {
//     super.initState();
//     _selectedCustomerId = widget.initialCustomer?.id;
//   }
//
//   Future<void> _selectCustomer(BuildContext context, List<Customer> customers) async {
//     final Customer? selected = await showModalBottomSheet<Customer?>(
//       context: context,
//       isScrollControlled: true,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (ctx) => _CustomerSearchSheet(customers: customers),
//     );
//     if (selected != null) {
//       setState(() {
//         _selectedCustomerId = selected.id;
//       });
//     }
//   }
//
//   Widget _categoryChip(String text, bool selected) {
//     return Padding(
//       padding: const EdgeInsets.only(right: 10),
//       child: ChoiceChip(
//         backgroundColor: Colors.white,
//         selectedColor: Colors.white, // 👈 yahan change kiya
//         label: Text(text),
//         selected: selected,
//         labelStyle: TextStyle(
//           color: Colors.black, // 👈 text bhi hamesha black
//         ),
//         side: BorderSide(
//           color: selected ? AppTheme.primaryBlue : Colors.grey.shade300, // optional border
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final productList = ref.watch(fdkViewModelProvider);
//     final viewModel = ref.read(fdkViewModelProvider.notifier);
//     final customers = ref.watch(customersProvider);
//     final symbolAsync = ref.watch(currencySymbolProvider);
//
//     final filteredProducts = productList.where((p) =>
//         p.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
//     final cart = viewModel.cart;
//
//     final selectedCustomer = _selectedCustomerId != null
//         ? customers.firstWhere((c) => c.id == _selectedCustomerId)
//         : null;
//
//     return symbolAsync.when(
//       data: (symbol) => _buildScaffold(symbol, filteredProducts, cart, viewModel, selectedCustomer),
//       loading: () => _buildScaffold('₹', filteredProducts, cart, viewModel, selectedCustomer),
//       error: (_, __) => _buildScaffold('₹', filteredProducts, cart, viewModel, selectedCustomer),
//     );
//   }
//
//   Widget _buildScaffold(String symbol, List<Product> filteredProducts, SaleCart cart, FDKViewModel viewModel, Customer? selectedCustomer) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         title: const Text('Make Sale'),
//         leading: IconButton(
//           icon: const Icon(Icons.menu),
//           onPressed: () {},
//         ),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.shopping_cart_outlined),
//             onPressed: cart.items.isEmpty
//                 ? null
//                 : () async {
//               final result = await Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (ctx) => CartScreen(
//                     viewModel: viewModel,
//                     currencySymbol: symbol,
//                   ),
//                 ),
//               );
//               if (result != null && mounted) {
//                 await _completeSale(
//                   viewModel,
//                   selectedCustomer,
//                   result['paymentMethod'],
//                   result['amountTendered'],
//                 );
//               }
//             },
//           ),
//           IconButton(
//             icon: const Icon(Icons.notifications),
//             onPressed: () {},
//           ),
//         ],
//       ),
//       body: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [Color(0xFFEFF6FF), Color(0xFFE0E7FF)],
//           ),
//         ),
//         child: Column(
//           children: [
//             // Customer selector
//             Padding(
//               padding: const EdgeInsets.all(16),
//               child: InkWell(
//                 onTap: () => _selectCustomer(context, ref.read(customersProvider)), // use fresh read
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(10),
//                     border: Border.all(color: Colors.grey.shade300),
//                   ),
//                   child: Row(
//                     children: [
//                       Expanded(
//                         child: Text(
//                           selectedCustomer?.name ?? 'Walk-in Customer',
//                           style: TextStyle(
//                             color: selectedCustomer == null ? Colors.grey : Colors.black,
//                           ),
//                         ),
//                       ),
//                       const Icon(Icons.arrow_drop_down, color: Colors.grey),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//             // Search products
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 16),
//               child: TextField(
//                 onChanged: (val) => setState(() => _searchQuery = val),
//                 decoration: InputDecoration(
//                   hintText: "Search products or scan barcode...",
//                   prefixIcon: const Icon(Icons.search),
//                   suffixIcon: const Icon(Icons.qr_code_scanner),
//                   filled: true,
//                   fillColor: Colors.white,
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(14),
//                     borderSide: BorderSide.none,
//                   ),
//                   enabledBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(14),
//                     borderSide: BorderSide.none,
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(14),
//                     borderSide: BorderSide.none,
//                   ),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 12),
//             // Categories
//             SizedBox(
//               height: 42,
//               child: ListView(
//                 scrollDirection: Axis.horizontal,
//                 padding: const EdgeInsets.symmetric(horizontal: 16),
//                 children: [
//                   _categoryChip("All", true),
//                   _categoryChip("Electronics", false),
//                   _categoryChip("Clothing", false),
//                   _categoryChip("Accessories", false),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 16),
//             // Product list
//             Expanded(
//               child: ListView.builder(
//                 padding: const EdgeInsets.symmetric(horizontal: 16),
//                 itemCount: filteredProducts.length,
//                 itemBuilder: (context, index) {
//                   final product = filteredProducts[index];
//                   final cartItem = cart.items.firstWhere(
//                         (i) => i.productId == product.id,
//                     orElse: () => SaleItem(
//                       productId: product.id,
//                       name: product.name,
//                       price: product.price,
//                     ),
//                   );
//                   return ProductCard(
//                     product: product,
//                     quantity: cartItem.quantity,
//                     onQuantityChanged: (change) {
//                       viewModel.updateQuantity(product.id, change);
//                       setState(() {});
//                     },
//                     currencySymbol: symbol,
//                   );
//                 },
//               ),
//             ),
//
//             Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.grey.withOpacity(0.1),
//                     blurRadius: 10,
//                     offset: const Offset(0, -5),
//                   ),
//                 ],
//               ),
//               child: SafeArea(
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Text(
//                           '${cart.items.length} items',
//                           style: TextStyle(color: Colors.grey.shade600),
//                         ),
//                         Text(
//                           '$symbol${cart.total.toStringAsFixed(2)}',
//                           style: const TextStyle(
//                             fontWeight: FontWeight.bold,
//                             fontSize: 18,
//                           ),
//                         ),
//                       ],
//                     ),
//                     ElevatedButton(
//                       onPressed: cart.items.isEmpty
//                           ? null
//                           : () async {
//                         final result = await Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (ctx) => CartScreen(
//                               viewModel: viewModel,
//                               currencySymbol: symbol,
//                             ),
//                           ),
//                         );
//                         // If checkout completed in CartScreen, result contains payment details
//                         if (result != null && mounted) {
//                           // result is a map with 'paymentMethod' and 'amountTendered'
//                           await _completeSale(
//                             viewModel,
//                             selectedCustomer,
//                             result['paymentMethod'],
//                             result['amountTendered'],
//                           );
//                         }
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xFFF97316), // orange primary
//                         foregroundColor: Colors.white,
//                         padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(30),
//                         ),
//                       ),
//                       child: const Text('View Cart'),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             // Cart footer
//             Container(
//               constraints: const BoxConstraints(maxHeight: 300),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.grey.withOpacity(0.1),
//                     blurRadius: 10,
//                     offset: const Offset(0, -5),
//                   ),
//                 ],
//               ),
//               child: SingleChildScrollView(
//                 padding: const EdgeInsets.all(16),
//                 child: _buildCartFooter(cart, viewModel, selectedCustomer, symbol),
//               ),
//             ),
//           ],
//         ),
//       ),
//       bottomNavigationBar: BottomNavBar(
//         currentIndex: 4,
//         onTap: (index) {
//           if (index == 5) return;
//           switch (index) {
//             case 0:
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(builder: (_) => const DashboardScreen()),
//               );
//               break;
//             case 1:
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(builder: (_) => const CustomersScreen()),
//               );
//               break;
//             case 2:
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(builder: (_) => const VendorsScreen()),
//               );
//               break;
//             case 3:
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(builder: (_) => const ProductsServicesScreen()),
//               );
//               break;
//             case 4:
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(builder: (_) => const MakeSaleScreen()),
//               );
//               break;
//           }
//         },
//       ),
//     );
//   }
//
//   Widget _buildCartFooter(SaleCart cart, FDKViewModel viewModel, Customer? selectedCustomer, String symbol) {
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         if (cart.items.isNotEmpty) ...[
//           const Text('Cart', style: TextStyle(fontWeight: FontWeight.bold)),
//           const SizedBox(height: 8),
//           ListView.builder(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             itemCount: cart.items.length,
//             itemBuilder: (context, index) {
//               final item = cart.items[index];
//               return SaleItemCard(
//                 item: item,
//                 onQuantityChanged: (change) {
//                   viewModel.updateQuantity(item.productId, change);
//                   setState(() {});
//                 },
//                 currencySymbol: symbol,
//               );
//             },
//           ),
//           const Divider(),
//         ],
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             const Text('Subtotal:'),
//             Text('$symbol${cart.subtotal.toStringAsFixed(2)}'),
//           ],
//         ),
//         const SizedBox(height: 4),
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             const Text('Tax (10%):'),
//             Text('$symbol${cart.tax.toStringAsFixed(2)}'),
//           ],
//         ),
//         const SizedBox(height: 4),
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             const Text('Total:', style: TextStyle(fontWeight: FontWeight.bold)),
//             Text('$symbol${cart.total.toStringAsFixed(2)}',
//                 style: const TextStyle(fontWeight: FontWeight.bold)),
//           ],
//         ),
//         const SizedBox(height: 16),
//         SizedBox(
//           width: double.infinity,
//           child: ElevatedButton(
//             onPressed: cart.items.isEmpty ? null : () => _showPaymentSheet(viewModel, selectedCustomer, symbol),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: AppTheme.primaryBlue,
//               minimumSize: const Size(double.infinity, 55),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(16),
//               ),
//             ),
//             child: const Text(
//               "Checkout →",
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   void _showPaymentSheet(FDKViewModel viewModel, Customer? selectedCustomer, String symbol) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (ctx) => CheckoutScreen(
//           subtotal: viewModel.cart.subtotal,
//           tax: viewModel.cart.tax,
//           total: viewModel.cart.total,
//           itemCount: viewModel.cart.items.length,
//           currencySymbol: symbol,
//           onConfirm: (paymentMethod, amountTendered) async {
//             // Pop the CheckoutScreen first
//             if (ctx.mounted) Navigator.pop(ctx);
//             // Then complete the sale (this uses the original _completeSale method)
//             await _completeSale(viewModel, selectedCustomer, paymentMethod, amountTendered);
//           },
//         ),
//       ),
//     );
//   }
//
//   Future<void> _completeSale(FDKViewModel viewModel, Customer? selectedCustomer,
//       String paymentMethod, double? amountTendered) async {
//     if (selectedCustomer == null) {
//       viewModel.clearCart();
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Sale completed for walk-in customer')),
//         );
//         Navigator.pop(context);
//       }
//       return;
//     }
//
//     final transactionId = DateTime.now().millisecondsSinceEpoch.toString();
//     final itemsList = viewModel.cart.items.map((i) => {
//       'productId': i.productId,
//       'name': i.name,
//       'price': i.price,
//       'quantity': i.quantity,
//     }).toList();
//
//     final transaction = TransactionItem(
//       id: transactionId,
//       customerId: selectedCustomer.id,
//       title: 'Sale #${transactionId.substring(transactionId.length - 4)}',
//       dateTime: DateTime.now(),
//       amount: viewModel.cart.total,
//       type: TransactionType.sale,
//       items: jsonEncode(itemsList),
//       runningBalance: 0,
//       paymentMethod: paymentMethod,
//       amountTendered: amountTendered,
//     );
//
//     final notifier = ref.read(customersProvider.notifier);
//     await notifier.addTransaction(transaction);
//     viewModel.clearCart();
//
//     if (mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Sale added for ${selectedCustomer.name}')),
//       );
//       Navigator.pop(context);
//     }
//   }
// }
//
// // ================== Customer Search Sheet (unchanged) ==================
// class _CustomerSearchSheet extends StatefulWidget {
//   final List<Customer> customers;
//   const _CustomerSearchSheet({required this.customers});
//
//   @override
//   State<_CustomerSearchSheet> createState() => _CustomerSearchSheetState();
// }
//
// class _CustomerSearchSheetState extends State<_CustomerSearchSheet> {
//   final TextEditingController _searchController = TextEditingController();
//   List<Customer> _filteredCustomers = [];
//
//   @override
//   void initState() {
//     super.initState();
//     _filteredCustomers = widget.customers;
//     _searchController.addListener(_filter);
//   }
//
//   @override
//   void dispose() {
//     _searchController.removeListener(_filter);
//     _searchController.dispose();
//     super.dispose();
//   }
//
//   void _filter() {
//     final query = _searchController.text.toLowerCase();
//     setState(() {
//       _filteredCustomers = widget.customers.where((c) =>
//       c.name.toLowerCase().contains(query) ||
//           c.phone.toLowerCase().contains(query)).toList();
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: MediaQuery.of(context).size.height * 0.7,
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         children: [
//           const Text('Select Customer', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//           const SizedBox(height: 8),
//           TextField(
//             controller: _searchController,
//             decoration: InputDecoration(
//               hintText: 'Search by name or phone...',
//               prefixIcon: const Icon(Icons.search),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//             ),
//           ),
//           const SizedBox(height: 8),
//           Expanded(
//             child: ListView.builder(
//               itemCount: _filteredCustomers.length + 1,
//               itemBuilder: (ctx, index) {
//                 if (index == 0) {
//                   return ListTile(
//                     leading: const CircleAvatar(child: Icon(Icons.person_outline)),
//                     title: const Text('Walk-in Customer'),
//                     onTap: () => Navigator.pop(context, null),
//                   );
//                 }
//                 final customer = _filteredCustomers[index - 1];
//                 return ListTile(
//                   leading: CircleAvatar(
//                     backgroundColor: Colors.blue.shade100,
//                     child: Text(customer.initials),
//                   ),
//                   title: Text(customer.name),
//                   subtitle: Text(customer.phone),
//                   onTap: () => Navigator.pop(context, customer),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }




import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/themes/app_theme.dart';
import '../../customers/model/customer_model.dart';
import '../../customers/view/customers_screen.dart';
import '../../customers/view/review_sale_screen.dart';
import '../../customers/viewmodel/customers_viewmodel.dart';
import '../../signup/viewmodel/currency_provider.dart';
import '../../vendors/view/vendors_screen.dart';
import '../model/product_model.dart';
import '../model/sale_model.dart';
import '../viewmodel/fdk_viewmodel.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/product_card.dart';
import 'dashboard_screen.dart';
import 'products_services_screen.dart';

class MakeSaleScreen extends ConsumerStatefulWidget {
  final Customer? initialCustomer;
  const MakeSaleScreen({super.key, this.initialCustomer});

  @override
  ConsumerState<MakeSaleScreen> createState() => _MakeSaleScreenState();
}

class _MakeSaleScreenState extends ConsumerState<MakeSaleScreen> {
  String? _selectedCustomerId;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _selectedCustomerId = widget.initialCustomer?.id;
  }

  Future<void> _selectCustomer(BuildContext context, List<Customer> customers) async {
    final Customer? selected = await showModalBottomSheet<Customer?>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _CustomerSearchSheet(customers: customers),
    );
    if (selected != null) {
      setState(() {
        _selectedCustomerId = selected.id;
      });
    }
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
    final productList = ref.watch(fdkViewModelProvider);
    final viewModel = ref.read(fdkViewModelProvider.notifier);
    final customers = ref.watch(customersProvider);
    final symbolAsync = ref.watch(currencySymbolProvider);

    final filteredProducts = productList.where((p) =>
        p.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    final cart = viewModel.cart;

    final selectedCustomer = _selectedCustomerId != null
        ? customers.firstWhere((c) => c.id == _selectedCustomerId)
        : null;

    return symbolAsync.when(
      data: (symbol) => _buildScaffold(symbol, filteredProducts, cart, viewModel, selectedCustomer),
      loading: () => _buildScaffold('₹', filteredProducts, cart, viewModel, selectedCustomer),
      error: (_, __) => _buildScaffold('₹', filteredProducts, cart, viewModel, selectedCustomer),
    );
  }

  Widget _buildScaffold(String symbol, List<Product> filteredProducts, SaleCart cart, FDKViewModel viewModel, Customer? selectedCustomer) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Make Sale'),
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {},
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {},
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
            // Customer selector
            Padding(
              padding: const EdgeInsets.all(16),
              child: InkWell(
                onTap: () => _selectCustomer(context, ref.read(customersProvider)),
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
                          selectedCustomer?.name ?? 'Walk-in Customer',
                          style: TextStyle(
                            color: selectedCustomer == null ? Colors.grey : Colors.black,
                          ),
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down, color: Colors.grey),
                    ],
                  ),
                ),
              ),
            ),
            // Search products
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
            // Categories chips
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
            // Product list
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: filteredProducts.length,
                itemBuilder: (context, index) {
                  final product = filteredProducts[index];
                  final cartItem = cart.items.firstWhere(
                        (i) => i.productId == product.id,
                    orElse: () => SaleItem(
                      productId: product.id,
                      name: product.name,
                      price: product.price,
                    ),
                  );
                  return ProductCard(
                    product: product,
                    quantity: cartItem.quantity,
                    onQuantityChanged: (change) {
                      viewModel.updateQuantity(product.id, change);
                      setState(() {});
                    },
                    currencySymbol: symbol,
                  );
                },
              ),
            ),
            // Footer with cart summary and Review Sale button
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
                    if (cart.items.isNotEmpty) ...[
                      const Text('Selected Items', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: cart.items.length,
                        itemBuilder: (context, index) {
                          final item = cart.items[index];
                          return _buildSelectedItemCard(item, symbol);
                        },
                      ),
                      const Divider(),
                    ],
                    // Subtotal, tax, total
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Subtotal:'),
                        Text('$symbol${cart.subtotal.toStringAsFixed(2)}'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Tax (${(cart.taxRate * 100).toStringAsFixed(0)}%):'),
                        Text('$symbol${cart.tax.toStringAsFixed(2)}'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total:', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text('$symbol${cart.total.toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: selectedCustomer != null && cart.items.isNotEmpty
                            ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ReviewSaleScreen(
                                customer: selectedCustomer,
                                items: cart.items,
                                subtotal: cart.subtotal,
                                tax: cart.tax,
                                total: cart.total,
                              ),
                            ),
                          ).then((_) => setState(() {})); // refresh after return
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
                          "Review Sale →",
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
      bottomNavigationBar: BottomNavBar(
        currentIndex: 4,
        onTap: (index) {
          if (index == 5) return;
          switch (index) {
            case 0:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const DashboardScreen()),
              );
              break;
            case 1:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const CustomersScreen()),
              );
              break;
            case 2:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const VendorsScreen()),
              );
              break;
            case 3:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const ProductsServicesScreen()),
              );
              break;
            case 4:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const MakeSaleScreen()),
              );
              break;
          }
        },
      ),
    );
  }

  Widget _buildSelectedItemCard(SaleItem item, String symbol) {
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
                onPressed: () {
                  final notifier = ref.read(fdkViewModelProvider.notifier);
                  notifier.updateQuantity(item.productId, -1);
                  setState(() {});
                },
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                padding: EdgeInsets.zero,
              ),
              Text(' ${item.quantity} ', style: const TextStyle(fontWeight: FontWeight.w600)),
              IconButton(
                icon: const Icon(Icons.add, size: 18),
                onPressed: () {
                  final notifier = ref.read(fdkViewModelProvider.notifier);
                  notifier.updateQuantity(item.productId, 1);
                  setState(() {});
                },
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

// ================== Customer Search Sheet (unchanged) ==================
class _CustomerSearchSheet extends StatefulWidget {
  final List<Customer> customers;
  const _CustomerSearchSheet({required this.customers});

  @override
  State<_CustomerSearchSheet> createState() => _CustomerSearchSheetState();
}

class _CustomerSearchSheetState extends State<_CustomerSearchSheet> {
  final TextEditingController _searchController = TextEditingController();
  List<Customer> _filteredCustomers = [];

  @override
  void initState() {
    super.initState();
    _filteredCustomers = widget.customers;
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
      _filteredCustomers = widget.customers.where((c) =>
      c.name.toLowerCase().contains(query) ||
          c.phone.toLowerCase().contains(query)).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text('Select Customer', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
              itemCount: _filteredCustomers.length + 1,
              itemBuilder: (ctx, index) {
                if (index == 0) {
                  return ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person_outline)),
                    title: const Text('Walk-in Customer'),
                    onTap: () => Navigator.pop(context, null),
                  );
                }
                final customer = _filteredCustomers[index - 1];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue.shade100,
                    child: Text(customer.initials),
                  ),
                  title: Text(customer.name),
                  subtitle: Text(customer.phone),
                  onTap: () => Navigator.pop(context, customer),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}