import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/themes/app_theme.dart';
import '../../signup/viewmodel/currency_provider.dart';
import '../model/purchase_model.dart'; // if PurchaseItem is here
import '../model/vendor_model.dart';
import '../model/vendor_transaction_model.dart';
import '../view/vendor_ledger_screen.dart'; // to navigate back
import 'make_purchase_screen.dart';

import 'dart:convert';


class TransactionDetailScreen extends ConsumerWidget {
  final Vendor vendor;
  final VendorTransaction transaction;

  const TransactionDetailScreen({
    super.key,
    required this.vendor,
    required this.transaction,
  });

  // Helper to parse itemsJson into List<PurchaseItem>
  List<PurchaseItem> _parseItems() {
    if (transaction.itemsJson == null || transaction.itemsJson!.isEmpty) return [];
    try {
      final List<dynamic> jsonList = jsonDecode(transaction.itemsJson!);
      return jsonList.map((item) => PurchaseItem(
        id: item['productId'] ?? item['id'],
        name: item['name'],
        price: (item['price'] as num).toDouble(),
        quantity: item['quantity'],
      )).toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currencyAsync = ref.watch(currencySymbolProvider);
    final dateFormat = DateFormat('MMM d, yyyy • h:mm a');

    final isPurchase = transaction.type == VendorTransactionType.purchase;
    final title = isPurchase ? 'Purchase Details' : 'Payment Details';
    final icon = isPurchase ? Icons.shopping_cart : Icons.payment;
    final iconColor = isPurchase ? Colors.blue : Colors.green;

    // Parse items if purchase
    final items = isPurchase ? _parseItems() : <PurchaseItem>[];

    // Build items list if any
    Widget itemsList = const SizedBox.shrink();
    if (isPurchase && items.isNotEmpty) {
      itemsList = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Items Purchased', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...items.map((item) => Container(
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
                      Text('Qty: ${item.quantity}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
                currencyAsync.when(
                  data: (symbol) => Text('$symbol${item.total.toStringAsFixed(2)}'),
                  loading: () => const SizedBox(width: 30, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                  error: (_, __) => Text('₹${item.total.toStringAsFixed(2)}'),
                ),
              ],
            ),
          )),
          const SizedBox(height: 16),
        ],
      );
    }

    // Payment summary (subtotal, total)
    Widget paymentSummary = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          if (isPurchase && items.isNotEmpty) ...[
            _buildInfoRow('Total Items', '${items.length} items'),
            _buildInfoRow('Subtotal', currencyAsync.maybeWhen(
              data: (symbol) => '$symbol${transaction.amount.toStringAsFixed(2)}',
              orElse: () => '₹${transaction.amount.toStringAsFixed(2)}',
            )),
            const Divider(),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total Amount', style: TextStyle(fontWeight: FontWeight.bold)),
              currencyAsync.when(
                data: (symbol) => Text('$symbol${transaction.amount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                loading: () => const SizedBox(width: 30, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                error: (_, __) => Text('₹${transaction.amount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
              ),
            ],
          ),
        ],
      ),
    );

    // Payment status
    Widget paymentStatus = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        border: Border.all(color: Colors.green.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: Colors.green,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPurchase
                      ? (transaction.paymentMethod == 'paid_now'
                      ? 'Paid in Full'
                      : (transaction.paymentMethod == 'credit' ? 'Credit (Pay Later)' : 'Partial Payment'))
                      : 'Payment Recorded',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                ),
                Text(
                  isPurchase
                      ? (transaction.paymentMethod == 'paid_now'
                      ? 'Payment completed via Cash'
                      : 'Pending payment')
                      : 'Amount paid',
                  style: const TextStyle(color: Colors.green),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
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
          // Icon
          Center(
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: iconColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 40),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Center(
            child: Text(
              isPurchase ? 'Purchase recorded successfully' : 'Payment recorded',
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          const SizedBox(height: 24),

          // Summary card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text('Amount', style: TextStyle(fontSize: 14, color: Colors.grey)),
                  currencyAsync.when(
                    data: (symbol) => Text(
                      '$symbol${transaction.amount.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue),
                    ),
                    loading: () => const SizedBox(height: 28, width: 60, child: CircularProgressIndicator(strokeWidth: 2)),
                    error: (_, __) => Text(
                      '₹${transaction.amount.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildInfoRow('Vendor', vendor.name),
                  _buildInfoRow('Date & Time', dateFormat.format(transaction.dateTime)), // Fixed: use dateTime
                  _buildInfoRow('Transaction ID', transaction.id),
                  if (transaction.type == VendorTransactionType.purchase && transaction.paymentMethod != null)
                    _buildInfoRow('Payment Method', transaction.paymentMethod!),
                  if (transaction.type == VendorTransactionType.payment && transaction.paymentMethod != null)
                    _buildInfoRow('Payment Method', transaction.paymentMethod!),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          itemsList,
          paymentSummary,
          const SizedBox(height: 16),
          paymentStatus,
          const SizedBox(height: 16),

          // Print & share (optional)
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.print),
                  label: const Text('Print'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.share),
                  label: const Text('Share'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Quick actions
          const Text('Quick Actions', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (isPurchase)
            _buildQuickAction(
              icon: Icons.payment,
              title: 'Record Payment',
              subtitle: 'Add a payment for this purchase',
              color: Colors.blue,
              onTap: () {
                // TODO: Implement record payment for this transaction
              },
            ),
          _buildQuickAction(
            icon: Icons.book,
            title: 'View Vendor Ledger',
            subtitle: 'See all transactions',
            color: Colors.grey,
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => VendorLedgerScreen(vendor: vendor)),
              );
            },
          ),
          if (isPurchase)
            _buildQuickAction(
              icon: Icons.shopping_cart,
              title: 'New Purchase',
              subtitle: 'Start another purchase',
              color: Colors.green,
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => MakePurchaseScreenVendor(initialVendor: vendor)),
                );
              },
            ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildQuickAction({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}