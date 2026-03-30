//
//
//
//
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import '../../../core/themes/app_theme.dart';
// import '../../customers/view/customers_screen.dart';
// import '../../vendors/view/vendors_screen.dart';
// import '../model/product_model.dart';
// import '../viewmodel/fdk_viewmodel.dart';
// import '../widgets/bottom_nav_bar.dart';
// import 'dashboard_screen.dart';
// import 'make_sale_screen.dart';
//
// class ProductsServicesScreen extends ConsumerStatefulWidget {
//   const ProductsServicesScreen({super.key});
//
//   @override
//   ConsumerState<ProductsServicesScreen> createState() => _ProductsServicesScreenState();
// }
//
// class _ProductsServicesScreenState extends ConsumerState<ProductsServicesScreen> {
//   int _selectedFilter = 0; // 0: all, 1: products, 2: services
//   final _searchController = TextEditingController();
//   List<Product> _filteredProducts = [];
//
//
//    List<String> units = [
//     'Piece',
//     'Kg',
//     'Gram',
//     'Litre',
//     'ML',
//     'Dozen',
//     'Pack',
//     'Box',
//     'Meter',
//     'Feet',
//     'Inch',
//     'Set',
//     'Unit',
//   ];
//
//
//
//   @override
//   void initState() {
//     super.initState();
//   }
//
//   void _filter(String query) {
//     final all = ref.read(fdkViewModelProvider);
//     setState(() {
//       _filteredProducts = all.where((p) {
//         final matchesSearch = p.name.toLowerCase().contains(query.toLowerCase());
//         if (_selectedFilter == 0) return matchesSearch;
//         if (_selectedFilter == 1) return matchesSearch && p.type == ItemType.product;
//         return matchesSearch && p.type == ItemType.service;
//       }).toList();
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final allProducts = ref.watch(fdkViewModelProvider);
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _filter(_searchController.text);
//     });
//
//     return Scaffold(
//       body: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [Color(0xFFEFF6FF), Color(0xFFE0E7FF)],
//           ),
//         ),
//         child: SafeArea(
//           child: Column(
//             children: [
//               Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Row(
//                   children: [
//                     IconButton(
//                       onPressed: () => Navigator.pop(context),
//                       icon: Container(
//                         width: 40,
//                         height: 40,
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.8),
//                           shape: BoxShape.circle,
//                         ),
//                         child: const Icon(Icons.arrow_back, size: 18),
//                       ),
//                     ),
//                     const Expanded(
//                       child: Center(
//                         child: Text(
//                           'Products & Services',
//                           style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
//                         ),
//                       ),
//                     ),
//                     IconButton(
//                       onPressed: () {},
//                       icon: Container(
//                         width: 40,
//                         height: 40,
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.8),
//                           shape: BoxShape.circle,
//                         ),
//                         child: const Icon(Icons.more_vert, size: 18),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 16),
//                 child: TextField(
//                   controller: _searchController,
//                   onChanged: _filter,
//                   decoration: InputDecoration(
//                     hintText: 'Search products & services...',
//                     prefixIcon: const Icon(Icons.search, size: 20),
//                     filled: true,
//                     fillColor: Colors.white.withOpacity(0.8),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(16),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 12),
//               Container(
//                 margin: const EdgeInsets.symmetric(horizontal: 16),
//                 padding: const EdgeInsets.all(4),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.6),
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 child: Row(
//                   children: [
//                     _buildFilterTab('All', 0),
//                     _buildFilterTab('Products', 1),
//                     _buildFilterTab('Services', 2),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 12),
//               Expanded(
//                 child: ListView.builder(
//                   padding: const EdgeInsets.symmetric(horizontal: 16),
//                   itemCount: _filteredProducts.length,
//                   itemBuilder: (context, index) {
//                     final product = _filteredProducts[index];
//                     return Container(
//                       margin: const EdgeInsets.only(bottom: 10),
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(14),
//                         border: Border.all(color: Colors.grey.shade200),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.03),
//                             blurRadius: 6,
//                             offset: const Offset(0, 2),
//                           ),
//                         ],
//                       ),
//                       child: Column(
//                         children: [
//                           /// 🔹 TOP SECTION (Split Layout)
//                           Row(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               /// LEFT SIDE (Name + Type)
//                               Expanded(
//                                 flex: 2,
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       product.name,
//                                       maxLines: 2,
//                                       overflow: TextOverflow.ellipsis,
//                                       style: const TextStyle(
//                                         fontWeight: FontWeight.w600,
//                                         fontSize: 15,
//                                       ),
//                                     ),
//                                     const SizedBox(height: 6),
//
//                                     Container(
//                                       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//                                       decoration: BoxDecoration(
//                                         color: product.type == ItemType.product
//                                             ? Colors.blue.shade50
//                                             : Colors.green.shade50,
//                                         borderRadius: BorderRadius.circular(20),
//                                       ),
//                                       child: Text(
//                                         product.type == ItemType.product ? 'Product' : 'Service',
//                                         style: TextStyle(
//                                           fontSize: 11,
//                                           fontWeight: FontWeight.w500,
//                                           color: product.type == ItemType.product
//                                               ? Colors.blue.shade700
//                                               : Colors.green.shade700,
//                                         ),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//
//                               /// RIGHT SIDE (Price + Actions)
//                               Expanded(
//                                 flex: 1,
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.end,
//                                   children: [
//                                     /// PRICE (top-right focus)
//                                     /// 🔹 PRICE (top-right focus)
//                                     Text(
//                                       '₹${product.price.toStringAsFixed(2)}${product.unit != null ? ' / ${product.unit}' : ''}',
//                                       textAlign: TextAlign.end,
//                                       style: const TextStyle(
//                                         fontSize: 18,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//
//                                     const SizedBox(height: 8),
//
//                                     /// ACTIONS (below price)
//                                     Row(
//                                       mainAxisAlignment: MainAxisAlignment.end,
//                                       children: [
//                                         InkWell(
//                                           onTap: () {
//                                             _showAddEditProductModal(context, productToEdit: product);
//                                           },
//                                           child: Padding(
//                                             padding: const EdgeInsets.all(6),
//                                             child: Icon(Icons.edit, size: 18, color: Colors.grey.shade700),
//                                           ),
//                                         ),
//                                         InkWell(
//                                           onTap: () {
//                                             _confirmDelete(context, product);
//                                           },
//                                           child: const Padding(
//                                             padding: EdgeInsets.all(6),
//                                             child: Icon(Icons.delete, size: 18, color: Colors.red),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//
//                           const SizedBox(height: 10),
//
//                           /// 🔹 BOTTOM ROW (Fully Utilized Width)
//                           Row(
//                             children: [
//                               if (product.stock != null)
//                                 Expanded(
//                                   child: Expanded(
//                                     child: Text(
//                                       'Stock: ${product.stock}${product.unit != null ? ' ${product.unit}' : ''}',
//                                       style: const TextStyle(
//                                         fontSize: 14,
//                                         fontWeight: FontWeight.w600,
//                                         color: Colors.black,
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//
//                               if (product.category != null)
//                                 Expanded(
//                                   child: Text(
//                                     product.category!,
//                                     textAlign: TextAlign.center,
//                                     style: TextStyle(
//                                       fontSize: 12,
//                                       color: Colors.grey.shade600,
//                                     ),
//                                   ),
//                                 ),
//
//                               if (product.vendorId != null)
//                                 Expanded(
//                                   child: Text(
//                                     product.vendorId!,
//                                     textAlign: TextAlign.end,
//                                     style: TextStyle(
//                                       fontSize: 12,
//                                       color: Colors.grey.shade600,
//                                     ),
//                                   ),
//                                 ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     );
//                   },
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           _showAddEditProductModal(context); // no product = add mode
//         },
//         backgroundColor: AppTheme.primaryBlue,
//         child: const Icon(Icons.add),
//       ),
//       floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
//       bottomNavigationBar: BottomNavBar(
//         currentIndex: 3,
//         onTap: (index) {
//           if (index == 5) return;
//
//           switch (index) {
//             case 0:
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(builder: (_) => const DashboardScreen()),
//               );
//               break;
//
//             case 1:
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(builder: (_) => const CustomersScreen()),
//               );
//               break;
//
//             case 2:
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(builder: (_) => const VendorsScreen()),
//               );
//               break;
//
//             case 3:
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(builder: (_) => const ProductsServicesScreen()),
//               );
//               break;
//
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
//   Widget _buildFilterTab(String label, int index) {
//     final isSelected = _selectedFilter == index;
//     return Expanded(
//       child: GestureDetector(
//         onTap: () {
//           setState(() {
//             _selectedFilter = index;
//             _filter(_searchController.text);
//           });
//         },
//         child: Container(
//           padding: const EdgeInsets.symmetric(vertical: 8),
//           decoration: BoxDecoration(
//             color: isSelected ? AppTheme.primaryBlue : Colors.transparent,
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: Text(
//             label,
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               color: isSelected ? Colors.white : Colors.grey.shade700,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   // Unified modal for adding or editing
//   void _showAddEditProductModal(BuildContext context, {Product? productToEdit}) {
//     String selectedUnit = productToEdit?.unit ?? 'Piece';
//     final isEditing = productToEdit != null;
//     final nameController = TextEditingController(text: productToEdit?.name ?? '');
//     final priceController =
//     TextEditingController(text: productToEdit?.price.toString() ?? '');
//     final stockController =
//     TextEditingController(text: productToEdit?.stock?.toString() ?? '');
//
//     String selectedType = productToEdit != null
//         ? (productToEdit.type == ItemType.product ? 'product' : 'service')
//         : 'product';
//
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.white, // ✅ WHITE BACKGROUND
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (ctx) {
//         return StatefulBuilder(
//           builder: (ctx, setModalState) {
//             return FractionallySizedBox(
//               heightFactor: 0.9, // ✅ 90% HEIGHT (almost full screen)
//               child: Padding(
//                 padding: EdgeInsets.only(
//                   bottom: MediaQuery.of(ctx).viewInsets.bottom,
//                 ),
//                 child: SingleChildScrollView(
//                   child: Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         /// 🔹 DRAG HANDLE (optional but premium feel)
//                         Center(
//                           child: Container(
//                             width: 40,
//                             height: 5,
//                             margin: const EdgeInsets.only(bottom: 12),
//                             decoration: BoxDecoration(
//                               color: Colors.grey.shade300,
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                           ),
//                         ),
//
//                         /// 🔹 TITLE
//                         Center(
//                           child: Text(
//                             isEditing
//                                 ? 'Edit Product/Service'
//                                 : 'Add Product/Service',
//                             style: const TextStyle(
//                               fontSize: 20,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//
//                         const SizedBox(height: 20),
//
//                         /// 🔹 NAME
//                         TextField(
//                           controller: nameController,
//                           decoration: const InputDecoration(
//                             labelText: 'Name *',
//                             border: OutlineInputBorder(),
//                           ),
//                         ),
//
//                         const SizedBox(height: 16),
//
//                         /// 🔹 TYPE
//                         DropdownButtonFormField<String>(
//                           value: selectedType,
//                           items: const [
//                             DropdownMenuItem(value: 'product', child: Text('Product')),
//                             DropdownMenuItem(value: 'service', child: Text('Service')),
//                           ],
//                           onChanged: isEditing
//                               ? null
//                               : (val) {
//                             setModalState(() {
//                               selectedType = val!;
//                             });
//                           },
//                           decoration: const InputDecoration(
//                             labelText: 'Type *',
//                             border: OutlineInputBorder(),
//                           ),
//                         ),
//
//                         const SizedBox(height: 16),
//
//                         /// 🔹 PRICE
//                         TextField(
//                           controller: priceController,
//                           decoration: const InputDecoration(
//                             labelText: 'Price *',
//                             border: OutlineInputBorder(),
//                           ),
//                           keyboardType: TextInputType.number,
//                         ),
//
//                         /// 🔹 STOCK
//                         if (selectedType == 'product') ...[
//                           const SizedBox(height: 16),
//                           TextField(
//                             controller: stockController,
//                             decoration: const InputDecoration(
//                               labelText: 'Stock',
//                               border: OutlineInputBorder(),
//                             ),
//                             keyboardType: TextInputType.number,
//                           ),
//                         ],
//
//                         const SizedBox(height: 16),
//
//                         /// 🔹 UNIT DROPDOWN
//                         DropdownButtonFormField<String>(
//                           value: selectedUnit,
//                           items: units.map((unit) {
//                             return DropdownMenuItem(
//                               value: unit,
//                               child: Text(unit),
//                             );
//                           }).toList(),
//                           onChanged: (val) {
//                             setModalState(() {
//                               selectedUnit = val!;
//                             });
//                           },
//                           decoration: const InputDecoration(
//                             labelText: 'Unit (Measure)',
//                             border: OutlineInputBorder(),
//                           ),
//                         ),
//
//                         const SizedBox(height: 30),
//
//                         /// 🔹 SAVE BUTTON
//                         ElevatedButton(
//                           onPressed: () async {
//                             if (nameController.text.isEmpty ||
//                                 priceController.text.isEmpty) {
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 const SnackBar(
//                                     content: Text('Name and price are required')),
//                               );
//                               return;
//                             }
//
//                             final double? price =
//                             double.tryParse(priceController.text);
//
//                             if (price == null) {
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 const SnackBar(content: Text('Invalid price')),
//                               );
//                               return;
//                             }
//
//                             int? stock;
//                             if (selectedType == 'product' &&
//                                 stockController.text.isNotEmpty) {
//                               stock = int.tryParse(stockController.text);
//                               if (stock == null) {
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   const SnackBar(
//                                       content: Text('Invalid stock number')),
//                                 );
//                                 return;
//                               }
//                             }
//
//                             final viewModel =
//                             ref.read(fdkViewModelProvider.notifier);
//
//                             if (isEditing) {
//                               final updatedItem = Product(
//                                 id: productToEdit!.id,
//                                 name: nameController.text,
//                                 price: price,
//                                 type: productToEdit.type,
//                                 stock: stock,
//                                 unit: selectedUnit,
//                               );
//
//                               await viewModel.editItem(updatedItem);
//
//                               if (context.mounted) {
//                                 Navigator.pop(ctx);
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   SnackBar(
//                                       content: Text('${updatedItem.name} updated')),
//                                 );
//                               }
//                             } else {
//                               final newItem = Product(
//                                 id: '',
//                                 name: nameController.text,
//                                 price: price,
//                                 type: selectedType == 'product'
//                                     ? ItemType.product
//                                     : ItemType.service,
//                                 stock: stock,
//                                 unit: selectedUnit,
//                               );
//
//                               await viewModel.addItem(newItem);
//
//                               if (context.mounted) {
//                                 Navigator.pop(ctx);
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   SnackBar(
//                                       content: Text('${newItem.name} added')),
//                                 );
//                               }
//                             }
//                           },
//                           style: ElevatedButton.styleFrom(
//                             minimumSize: const Size(double.infinity, 55),
//                           ),
//                           child: Text(isEditing ? 'Update' : 'Save'),
//                         ),
//
//                         const SizedBox(height: 20),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
//
//   // Delete confirmation dialog
//   void _confirmDelete(BuildContext context, Product product) {
//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Delete Item'),
//         content: Text('Are you sure you want to delete "${product.name}"?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () async {
//               Navigator.pop(ctx); // close dialog
//               final viewModel = ref.read(fdkViewModelProvider.notifier);
//               await viewModel.deleteItem(product.id);
//               if (context.mounted) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(content: Text('${product.name} deleted')),
//                 );
//               }
//             },
//             style: TextButton.styleFrom(foregroundColor: Colors.red),
//             child: const Text('Delete'),
//           ),
//         ],
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/themes/app_theme.dart';
import '../../customers/view/customers_screen.dart';
import '../../signup/viewmodel/currency_provider.dart';
import '../../vendors/view/vendors_screen.dart';
import '../model/product_model.dart';
import '../viewmodel/fdk_viewmodel.dart';
import '../widgets/bottom_nav_bar.dart';
import 'add_edit_product.dart';
import 'dashboard_screen.dart';
import 'make_sale_screen.dart';

class ProductsServicesScreen extends ConsumerStatefulWidget {
  const ProductsServicesScreen({super.key});

  @override
  ConsumerState<ProductsServicesScreen> createState() => _ProductsServicesScreenState();
}

class _ProductsServicesScreenState extends ConsumerState<ProductsServicesScreen> {
  int _selectedFilter = 0; // 0: all, 1: products, 2: services
  final _searchController = TextEditingController();
  List<Product> _filteredProducts = [];

  List<String> units = [
    'Piece',
    'Kg',
    'Gram',
    'Litre',
    'ML',
    'Dozen',
    'Pack',
    'Box',
    'Meter',
    'Feet',
    'Inch',
    'Set',
    'Unit',
  ];

  @override
  void initState() {
    super.initState();
  }

  void _filter(String query) {
    final all = ref.read(fdkViewModelProvider);
    setState(() {
      _filteredProducts = all.where((p) {
        final matchesSearch = p.name.toLowerCase().contains(query.toLowerCase());
        if (_selectedFilter == 0) return matchesSearch;
        if (_selectedFilter == 1) return matchesSearch && p.type == ItemType.product;
        return matchesSearch && p.type == ItemType.service;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final allProducts = ref.watch(fdkViewModelProvider);
    final symbolAsync = ref.watch(currencySymbolProvider); // <-- watch symbol

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _filter(_searchController.text);
    });

    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEFF6FF), Color(0xFFE0E7FF)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.8),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.arrow_back, size: 18),
                      ),
                    ),
                    const Expanded(
                      child: Center(
                        child: Text(
                          'Products & Services',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.8),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.more_vert, size: 18),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _searchController,
                  onChanged: _filter,
                  decoration: InputDecoration(
                    hintText: 'Search products & services...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    _buildFilterTab('All', 0),
                    _buildFilterTab('Products', 1),
                    _buildFilterTab('Services', 2),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: symbolAsync.when(
                  data: (symbol) => ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = _filteredProducts[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade200),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            /// TOP SECTION
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                /// LEFT SIDE (Name + Type)
                                Expanded(
                                  flex: 2,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: product.type == ItemType.product
                                              ? Colors.blue.shade50
                                              : Colors.green.shade50,
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          product.type == ItemType.product ? 'Product' : 'Service',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w500,
                                            color: product.type == ItemType.product
                                                ? Colors.blue.shade700
                                                : Colors.green.shade700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                /// RIGHT SIDE (Price + Actions)
                                Expanded(
                                  flex: 1,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      /// PRICE
                                      Text(
                                        '$symbol${product.price.toStringAsFixed(2)}${product.unit != null ? ' / ${product.unit}' : ''}',
                                        textAlign: TextAlign.end,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      /// ACTIONS
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          InkWell(
                                            onTap: () {
                                              _showAddEditProductModal(context, productToEdit: product, currencySymbol: symbol);
                                            },
                                            child: Padding(
                                              padding: const EdgeInsets.all(6),
                                              child: Icon(Icons.edit, size: 18, color: Colors.grey.shade700),
                                            ),
                                          ),
                                          InkWell(
                                            onTap: () {
                                              _confirmDelete(context, product);
                                            },
                                            child: const Padding(
                                              padding: EdgeInsets.all(6),
                                              child: Icon(Icons.delete, size: 18, color: Colors.red),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            /// BOTTOM ROW
                            Row(
                              children: [
                                if (product.stock != null)
                                  Expanded(
                                    child: Text(
                                      'Stock: ${product.stock}${product.unit != null ? ' ${product.unit}' : ''}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                if (product.category != null)
                                  Expanded(
                                    child: Text(
                                      product.category!,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ),
                                if (product.vendorId != null)
                                  Expanded(
                                    child: Text(
                                      product.vendorId!,
                                      textAlign: TextAlign.end,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, __) => ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = _filteredProducts[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade200),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: product.type == ItemType.product
                                              ? Colors.blue.shade50
                                              : Colors.green.shade50,
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          product.type == ItemType.product ? 'Product' : 'Service',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w500,
                                            color: product.type == ItemType.product
                                                ? Colors.blue.shade700
                                                : Colors.green.shade700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  flex: 1,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '₹${product.price.toStringAsFixed(2)}${product.unit != null ? ' / ${product.unit}' : ''}',
                                        textAlign: TextAlign.end,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          InkWell(
                                            onTap: () {
                                              _showAddEditProductModal(context, productToEdit: product, currencySymbol: '₹');
                                            },
                                            child: Padding(
                                              padding: const EdgeInsets.all(6),
                                              child: Icon(Icons.edit, size: 18, color: Colors.grey.shade700),
                                            ),
                                          ),
                                          InkWell(
                                            onTap: () {
                                              _confirmDelete(context, product);
                                            },
                                            child: const Padding(
                                              padding: EdgeInsets.all(6),
                                              child: Icon(Icons.delete, size: 18, color: Colors.red),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                if (product.stock != null)
                                  Expanded(
                                    child: Text(
                                      'Stock: ${product.stock}${product.unit != null ? ' ${product.unit}' : ''}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                if (product.category != null)
                                  Expanded(
                                    child: Text(
                                      product.category!,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ),
                                if (product.vendorId != null)
                                  Expanded(
                                    child: Text(
                                      product.vendorId!,
                                      textAlign: TextAlign.end,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          symbolAsync.when(
            data: (symbol) => _showAddEditProductModal(context, currencySymbol: symbol),
            loading: () {},
            error: (_, __) => _showAddEditProductModal(context, currencySymbol: '₹'),
          );
        },
        backgroundColor: Colors.blue.shade50,
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: BottomNavBar(
        currentIndex: 3,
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

  Widget _buildFilterTab(String label, int index) {
    final isSelected = _selectedFilter == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedFilter = index;
            _filter(_searchController.text);
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }



  void _showAddEditProductModal(BuildContext context,
      {Product? productToEdit, String currencySymbol = '₹'}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AddEditProductModal(
        productToEdit: productToEdit,
        //currencySymbol: currencySymbol,
      ),
    );
  }

  // Delete confirmation dialog (unchanged)
  void _confirmDelete(BuildContext context, Product product) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Are you sure you want to delete "${product.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final viewModel = ref.read(fdkViewModelProvider.notifier);
              await viewModel.deleteItem(product.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${product.name} deleted')),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}