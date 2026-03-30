// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:intl/intl.dart';
// import 'package:ziepie_khatta_app/features/customers/view/sale_checkout_screen.dart';
// import '../../../core/themes/app_theme.dart';
// import '../../../features/fdk/viewmodel/fdk_viewmodel.dart'; // adjust path
// import '../../../features/customers/model/customer_model.dart';
// import '../../fdk/model/sale_model.dart';
// import '../../signup/viewmodel/currency_provider.dart'; // adjust path
//
// class ReviewSaleScreen extends ConsumerStatefulWidget {
//   final Customer customer;
//   final List<SaleItem> items; // same SaleItem from fdk_viewmodel
//   final double subtotal;
//   final double tax;
//   final double total;
//
//   const ReviewSaleScreen({
//     super.key,
//     required this.customer,
//     required this.items,
//     required this.subtotal,
//     required this.tax,
//     required this.total,
//   });
//
//   @override
//   ConsumerState<ReviewSaleScreen> createState() => _ReviewSaleScreenState();
// }
//
// class _ReviewSaleScreenState extends ConsumerState<ReviewSaleScreen> {
//   late List<SaleItem> _items;
//   double _discount = 0;
//   String? _notes;
//   final TextEditingController _discountController = TextEditingController();
//   final TextEditingController _notesController = TextEditingController();
//
//   @override
//   void initState() {
//     super.initState();
//     _items = widget.items.map((e) => SaleItem(
//       productId: e.productId,
//       name: e.name,
//       price: e.price,
//       quantity: e.quantity,
//       unit: e.unit,
//     )).toList();
//   }
//
//   double get _subtotal => _items.fold(0, (sum, item) => sum + item.total);
//   double get _total => _subtotal - _discount;
//
//   void _updateQuantity(SaleItem item, int change) {
//     setState(() {
//       final newQty = item.quantity + change;
//       if (newQty > 0) {
//         item.quantity = newQty;
//       } else {
//         _items.remove(item);
//       }
//     });
//   }
//
//   void _deleteItem(SaleItem item) {
//     setState(() {
//       _items.remove(item);
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final currencyAsync = ref.watch(currencySymbolProvider);
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Review Sale'),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () => Navigator.pop(context),
//         ),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.home),
//             onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
//           ),
//         ],
//       ),
//       body: ListView(
//         padding: const EdgeInsets.all(16),
//         children: [
//           // Customer info
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: Colors.grey.shade50,
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Row(
//               children: [
//                 CircleAvatar(
//                   backgroundColor: Colors.blue.shade100,
//                   child: Text(widget.customer.initials),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(widget.customer.name, style: const TextStyle(fontWeight: FontWeight.bold)),
//                       Text(widget.customer.phone, style: const TextStyle(fontSize: 12, color: Colors.grey)),
//                     ],
//                   ),
//                 ),
//                 TextButton.icon(
//                   onPressed: () => Navigator.pop(context),
//                   icon: const Icon(Icons.edit, size: 16),
//                   label: const Text('Edit'),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 16),
//           // Items list
//           const Text('Items', style: TextStyle(fontWeight: FontWeight.bold)),
//           const SizedBox(height: 8),
//           ..._items.map((item) => _SaleItemCard(
//             item: item,
//             ref: ref,
//             onQuantityChanged: (change) => _updateQuantity(item, change),
//             onDelete: () => _deleteItem(item),
//           )),
//           const SizedBox(height: 16),
//           // Subtotal
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: Colors.grey.shade50,
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text('Subtotal', style: TextStyle(fontWeight: FontWeight.w600)),
//                 currencyAsync.when(
//                   data: (symbol) => Text('$symbol${_subtotal.toStringAsFixed(2)}'),
//                   loading: () => const SizedBox(width: 40, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
//                   error: (_, __) => Text('₹${_subtotal.toStringAsFixed(2)}'),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 16),
//           // Discount field
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               border: Border.all(color: Colors.grey.shade300),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text('Discount (optional)', style: TextStyle(fontWeight: FontWeight.w600)),
//                 const SizedBox(height: 8),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: TextField(
//                         controller: _discountController,
//                         keyboardType: TextInputType.number,
//                         decoration: const InputDecoration(
//                           hintText: 'Enter amount',
//                           border: OutlineInputBorder(),
//                         ),
//                         onChanged: (val) {
//                           setState(() {
//                             _discount = double.tryParse(val) ?? 0;
//                           });
//                         },
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     const Text('₹'), // fixed amount discount
//                   ],
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 16),
//           // Notes
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               border: Border.all(color: Colors.grey.shade300),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text('Notes (optional)', style: TextStyle(fontWeight: FontWeight.w600)),
//                 const SizedBox(height: 8),
//                 TextField(
//                   controller: _notesController,
//                   maxLines: 3,
//                   decoration: const InputDecoration(
//                     hintText: 'Add notes about this sale...',
//                     border: OutlineInputBorder(),
//                   ),
//                   onChanged: (val) => _notes = val,
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 16),
//         ],
//       ),
//       bottomNavigationBar: Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           boxShadow: [
//             BoxShadow(
//               color: Colors.grey.withOpacity(0.1),
//               blurRadius: 10,
//               offset: const Offset(0, -5),
//             ),
//           ],
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text('Subtotal:', style: TextStyle(fontSize: 14)),
//                 currencyAsync.when(
//                   data: (symbol) => Text('$symbol${_subtotal.toStringAsFixed(2)}'),
//                   loading: () => const SizedBox(width: 40, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
//                   error: (_, __) => Text('₹${_subtotal.toStringAsFixed(2)}'),
//                 ),
//               ],
//             ),
//             if (_discount > 0) ...[
//               const SizedBox(height: 4),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   const Text('Discount:', style: TextStyle(fontSize: 14)),
//                   currencyAsync.when(
//                     data: (symbol) => Text('-$symbol${_discount.toStringAsFixed(2)}', style: const TextStyle(color: Colors.green)),
//                     loading: () => const SizedBox(width: 40, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
//                     error: (_, __) => Text('-₹${_discount.toStringAsFixed(2)}', style: const TextStyle(color: Colors.green)),
//                   ),
//                 ],
//               ),
//             ],
//             const Divider(),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text('Total Amount:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//                 currencyAsync.when(
//                   data: (symbol) => Text(
//                     '$symbol${_total.toStringAsFixed(2)}',
//                     style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.primaryBlue),
//                   ),
//                   loading: () => const SizedBox(width: 50, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
//                   error: (_, __) => Text(
//                     '₹${_total.toStringAsFixed(2)}',
//                     style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.primaryBlue),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 onPressed: _items.isNotEmpty
//                     ? () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) => SaleCheckoutScreen(
//                         customer: widget.customer,
//                         items: _items,
//
//                         subtotal: _subtotal,
//                         discount: _discount,
//                         notes: _notes,
//                       ),
//                     ),
//                   );
//                 }
//                     : null,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: AppTheme.primaryBlue,
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                 ),
//                 child: const Text('Checkout'),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// // Custom card for items in review screen
// class _SaleItemCard extends StatelessWidget {
//   final SaleItem item;
//   final WidgetRef ref;
//   final void Function(int change) onQuantityChanged;
//   final VoidCallback onDelete;
//
//   const _SaleItemCard({
//     required this.item,
//     required this.ref,
//     required this.onQuantityChanged,
//     required this.onDelete,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final currencyAsync = ref.watch(currencySymbolProvider);
//     return Container(
//       margin: const EdgeInsets.only(bottom: 8),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Colors.grey.shade50,
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600)),
//                 const SizedBox(height: 4),
//                 currencyAsync.when(
//                   data: (symbol) => Text('$symbol${item.price.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
//                   loading: () => const SizedBox(width: 40, height: 12, child: CircularProgressIndicator(strokeWidth: 2)),
//                   error: (_, __) => Text('₹${item.price.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
//                 ),
//               ],
//             ),
//           ),
//           Row(
//             children: [
//               IconButton(
//                 icon: const Icon(Icons.remove, size: 18),
//                 onPressed: () => onQuantityChanged(-1),
//                 constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
//                 padding: EdgeInsets.zero,
//               ),
//               Text(' ${item.quantity} ', style: const TextStyle(fontWeight: FontWeight.w600)),
//               IconButton(
//                 icon: const Icon(Icons.add, size: 18),
//                 onPressed: () => onQuantityChanged(1),
//                 constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
//                 padding: EdgeInsets.zero,
//               ),
//             ],
//           ),
//           IconButton(
//             icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
//             onPressed: onDelete,
//           ),
//         ],
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ziepie_khatta_app/features/customers/view/sale_checkout_screen.dart';
import '../../../core/themes/app_theme.dart';
import '../../../features/fdk/viewmodel/fdk_viewmodel.dart'; // adjust path
import '../../../features/customers/model/customer_model.dart';
import '../../fdk/model/sale_model.dart';
import '../../signup/viewmodel/currency_provider.dart'; // adjust path

class ReviewSaleScreen extends ConsumerStatefulWidget {
  final Customer customer;
  final List<SaleItem> items;
  final double subtotal;
  final double tax;
  final double total;

  const ReviewSaleScreen({
    super.key,
    required this.customer,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.total,
  });

  @override
  ConsumerState<ReviewSaleScreen> createState() => _ReviewSaleScreenState();
}

class _ReviewSaleScreenState extends ConsumerState<ReviewSaleScreen> {
  late List<SaleItem> _items;
  double _discount = 0;
  String? _notes;
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _items = widget.items.map((e) => SaleItem(
      productId: e.productId,
      name: e.name,
      price: e.price,
      quantity: e.quantity,
      unit: e.unit,
    )).toList();
  }

  double get _subtotal => _items.fold(0, (sum, item) => sum + item.total);
  double get _total => _subtotal - _discount;

  void _updateQuantity(SaleItem item, int change) {
    setState(() {
      final newQty = item.quantity + change;
      if (newQty > 0) {
        item.quantity = newQty;
      } else {
        _items.remove(item);
      }
    });
  }

  void _deleteItem(SaleItem item) {
    setState(() {
      _items.remove(item);
    });
  }

  @override
  Widget build(BuildContext context) {
    final currencyAsync = ref.watch(currencySymbolProvider);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Review Sale'),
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
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Customer info
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.blue.shade100,
                  child: Text(widget.customer.initials),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.customer.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text(widget.customer.phone, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Edit'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Items list
          const Text('Items', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ..._items.map((item) => _SaleItemCard(
            item: item,
            ref: ref,
            onQuantityChanged: (change) => _updateQuantity(item, change),
            onDelete: () => _deleteItem(item),
          )),
          const SizedBox(height: 16),
          // Subtotal
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Subtotal', style: TextStyle(fontWeight: FontWeight.w600)),
                currencyAsync.when(
                  data: (symbol) => Text('$symbol${_subtotal.toStringAsFixed(2)}'),
                  loading: () => const SizedBox(width: 40, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                  error: (_, __) => Text('₹${_subtotal.toStringAsFixed(2)}'), // fallback
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Discount field
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Discount (optional)', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _discountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          hintText: 'Enter amount',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (val) {
                          setState(() {
                            _discount = double.tryParse(val) ?? 0;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Dynamic currency symbol instead of hardcoded ₹
                    currencyAsync.when(
                      data: (symbol) => Text(symbol, style: const TextStyle(fontSize: 16)),
                      loading: () => const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                      error: (_, __) => const Text('₹'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Notes
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Notes (optional)', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Add notes about this sale...',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) => _notes = val,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
      bottomNavigationBar: Container(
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Subtotal:', style: TextStyle(fontSize: 14)),
                currencyAsync.when(
                  data: (symbol) => Text('$symbol${_subtotal.toStringAsFixed(2)}'),
                  loading: () => const SizedBox(width: 40, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                  error: (_, __) => Text('₹${_subtotal.toStringAsFixed(2)}'),
                ),
              ],
            ),
            if (_discount > 0) ...[
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Discount:', style: TextStyle(fontSize: 14)),
                  currencyAsync.when(
                    data: (symbol) => Text('-$symbol${_discount.toStringAsFixed(2)}', style: const TextStyle(color: Colors.green)),
                    loading: () => const SizedBox(width: 40, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                    error: (_, __) => Text('-₹${_discount.toStringAsFixed(2)}', style: const TextStyle(color: Colors.green)),
                  ),
                ],
              ),
            ],
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Amount:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                currencyAsync.when(
                  data: (symbol) => Text(
                    '$symbol${_total.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.primaryBlue),
                  ),
                  loading: () => const SizedBox(width: 50, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                  error: (_, __) => Text(
                    '₹${_total.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.primaryBlue),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _items.isNotEmpty
                    ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SaleCheckoutScreen(
                        customer: widget.customer,
                        items: _items,
                        subtotal: _subtotal,
                        discount: _discount,
                        notes: _notes,
                      ),
                    ),
                  );
                }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Checkout', style: TextStyle(color: Colors.white),),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Custom card for items in review screen
class _SaleItemCard extends StatelessWidget {
  final SaleItem item;
  final WidgetRef ref;
  final void Function(int change) onQuantityChanged;
  final VoidCallback onDelete;

  const _SaleItemCard({
    required this.item,
    required this.ref,
    required this.onQuantityChanged,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final currencyAsync = ref.watch(currencySymbolProvider);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                currencyAsync.when(
                  data: (symbol) => Text('$symbol${item.price.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  loading: () => const SizedBox(width: 40, height: 12, child: CircularProgressIndicator(strokeWidth: 2)),
                  error: (_, __) => Text('₹${item.price.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.remove, size: 18),
                onPressed: () => onQuantityChanged(-1),
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                padding: EdgeInsets.zero,
              ),
              Text(' ${item.quantity} ', style: const TextStyle(fontWeight: FontWeight.w600)),
              IconButton(
                icon: const Icon(Icons.add, size: 18),
                onPressed: () => onQuantityChanged(1),
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}