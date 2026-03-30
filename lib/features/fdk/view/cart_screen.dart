import 'package:flutter/material.dart';
import 'package:ziepie_khatta_app/features/fdk/model/sale_model.dart';
import 'package:ziepie_khatta_app/features/fdk/viewmodel/fdk_viewmodel.dart';

import 'checkout_screen.dart'; // we already created this

class CartScreen extends StatefulWidget {
  final FDKViewModel viewModel;
  final String currencySymbol;

  const CartScreen({
    super.key,
    required this.viewModel,
    required this.currencySymbol,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late SaleCart _cart;

  @override
  void initState() {
    super.initState();
    _cart = widget.viewModel.cart;
  }

  void _refresh() {
    setState(() {
      _cart = widget.viewModel.cart;
    });
  }

  void _updateQuantity(String productId, int change) {
    widget.viewModel.updateQuantity(productId, change);
    _refresh();
  }

  void _deleteAll() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Cart'),
        content: const Text('Are you sure you want to remove all items?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              widget.viewModel.clearCart();
              _refresh();
              Navigator.pop(ctx);
              if (_cart.items.isEmpty) Navigator.pop(context); // go back if empty
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
  }

  void _goToCheckout() {
    if (_cart.items.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => CheckoutScreen(
          subtotal: _cart.subtotal,
          tax: _cart.tax,
          total: _cart.total,
          itemCount: _cart.items.length,
          currencySymbol: widget.currencySymbol,
          onConfirm: (paymentMethod, amountTendered) async {
            // Pop checkout first
            if (ctx.mounted) Navigator.pop(ctx);
            // Then complete sale (handled in MakeSaleScreen via callback)
            // We'll pass the result back to MakeSaleScreen using Navigator.pop with result
            Navigator.pop(context, {
              'paymentMethod': paymentMethod,
              'amountTendered': amountTendered,
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _cart.items;
    final subtotal = _cart.subtotal;
    final totalItems = items.fold(0, (sum, item) => sum + item.quantity);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'My Cart',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        actions: [
          if (items.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: _deleteAll,
            ),
        ],
      ),
      body: items.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text('Your cart is empty', style: TextStyle(fontSize: 18, color: Colors.grey)),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16).copyWith(bottom: 100),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return _CartItemTile(
            item: item,
            currencySymbol: widget.currencySymbol,
            onIncrease: () => _updateQuantity(item.productId, 1),
            onDecrease: () => _updateQuantity(item.productId, -1),
          );
        },
      ),
      bottomSheet: items.isNotEmpty
          ? Container(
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Subtotal ($totalItems items)',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  Text(
                    '${widget.currencySymbol}${subtotal.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Delivery Fee', style: TextStyle(color: Colors.grey)),
                  Text('FREE', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                ],
              ),
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Amount', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(
                    '${widget.currencySymbol}${_cart.total.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _goToCheckout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF97316), // orange primary
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Checkout',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      )
          : null,
    );
  }
}

class _CartItemTile extends StatelessWidget {
  final SaleItem item;
  final String currencySymbol;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;

  const _CartItemTile({
    required this.item,
    required this.currencySymbol,
    required this.onIncrease,
    required this.onDecrease,
  });

  @override
  Widget build(BuildContext context) {
    // For demonstration, we use a placeholder image/icon
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product image placeholder
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.image, color: Colors.grey, size: 30),
          ),
          const SizedBox(width: 12),
          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                // Optional: unit / weight placeholder
                if (item.unit != null && item.unit!.isNotEmpty)
                  Text(
                    item.unit!,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$currencySymbol${(item.price * item.quantity).toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    // Quantity controls
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: onDecrease,
                            icon: const Icon(Icons.remove, size: 16),
                            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                            padding: EdgeInsets.zero,
                            color: Colors.grey.shade700,
                          ),
                          Text(
                            '${item.quantity}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          IconButton(
                            onPressed: onIncrease,
                            icon: const Icon(Icons.add, size: 16),
                            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                            padding: EdgeInsets.zero,
                            color: const Color(0xFFF97316), // primary orange
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}