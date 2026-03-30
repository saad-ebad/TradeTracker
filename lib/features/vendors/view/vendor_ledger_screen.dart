import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ziepie_khatta_app/features/vendors/view/transaction_detail_screen.dart';
import '../../../core/themes/app_theme.dart';
import '../../fdk/widgets/bottom_nav_bar.dart';
import '../../signup/viewmodel/currency_provider.dart';
import '../model/vendor_model.dart';
import '../model/vendor_transaction_model.dart';
import '../viewmodel/vendors_viewmodel.dart';
import '../widgets/vendor_transaction_card.dart';
import 'make_purchase_screen.dart';








/*

class VendorLedgerScreen extends ConsumerStatefulWidget {
  final Vendor vendor;
  const VendorLedgerScreen({super.key, required this.vendor});

  @override
  ConsumerState<VendorLedgerScreen> createState() => _VendorLedgerScreenState();
}

class _VendorLedgerScreenState extends ConsumerState<VendorLedgerScreen> {
  String _selectedFilter = 'all';
  late Future<List<VendorTransaction>> _transactionsFuture;

  @override
  void initState() {
    super.initState();
    _refreshTransactions();
  }

  void _refreshTransactions() {
    setState(() {
      _transactionsFuture = ref
          .read(vendorsViewModelProvider.notifier)
          .getTransactionsForVendor(widget.vendor.id);
    });
  }

  // Manually reload the vendor list from the provider
  Future<void> _refreshVendorData() async {
    await ref.read(vendorsViewModelProvider.notifier).loadVendors();
  }

  @override
  Widget build(BuildContext context) {
    // Watch the provider to get the latest vendor list
    final vendors = ref.watch(vendorsViewModelProvider);
    // Find the current vendor from the latest list, fallback to the passed one
    final currentVendor = vendors.firstWhere(
          (v) => v.id == widget.vendor.id,
      orElse: () => widget.vendor,
    );

    final currencyAsync = ref.watch(currencySymbolProvider);

    return Scaffold(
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
              // Header (unchanged)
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
                          'Vendor Ledger',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.8),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.more_vert, size: 18),
                      ),
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: 'edit', child: Text('Edit Vendor')),
                      ],
                    ),
                  ],
                ),
              ),
              // Vendor header card – uses currentVendor (latest balance)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF9800), Color(0xFFF44336)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                currentVendor.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.phone, color: Colors.white70, size: 14),
                                  const SizedBox(width: 4),
                                  Text(
                                    currentVendor.phone,
                                    style: const TextStyle(color: Colors.white70),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'Payable Balance',
                              style: TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                            currencyAsync.when(
                              data: (symbol) => Text(
                                '$symbol${currentVendor.balance.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                              ),
                              loading: () => const SizedBox(
                                height: 20,
                                width: 40,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              error: (_, __) => Text(
                                '₹${currentVendor.balance.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              // Refresh vendor data before navigating
                              await _refreshVendorData();
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => MakePurchaseScreenVendor(
                                    initialVendor: currentVendor,
                                  ),
                                ),
                              );
                              // After returning, refresh both transactions and vendor data
                              _refreshTransactions();
                              await _refreshVendorData();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.2),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add, size: 16),
                                  SizedBox(width: 4),
                                  Text('Add Purchase', overflow: TextOverflow.ellipsis),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              // Record payment screen (to be implemented)
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.2),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.credit_card, size: 16),
                                  SizedBox(width: 4),
                                  Text('Record Payment'),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Filter tabs
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    _buildFilterTab('All', 'all'),
                    _buildFilterTab('Purchases', 'purchases'),
                    _buildFilterTab('Payments', 'payments'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Transaction list
              Expanded(
                child: FutureBuilder<List<VendorTransaction>>(
                  future: _transactionsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    }
                    final transactions = snapshot.data ?? [];
                    final filtered = transactions.where((t) {
                      if (_selectedFilter == 'all') return true;
                      if (_selectedFilter == 'purchases') return t.type == VendorTransactionType.purchase;
                      return t.type == VendorTransactionType.payment;
                    }).toList();

                    if (filtered.isEmpty) {
                      return const Center(child: Text('No transactions found'));
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final transaction = filtered[index];
                        return VendorTransactionCard(
                          transaction: transaction,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TransactionDetailScreen(
                                  vendor: currentVendor,
                                  transaction: transaction,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: 2,
        onTap: (index) {
          if (index == 0) Navigator.pop(context);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await _refreshVendorData();
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => MakePurchaseScreenVendor(initialVendor: currentVendor)),
          );
          _refreshTransactions();
          await _refreshVendorData();
        },
        backgroundColor: AppTheme.primaryBlue,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFilterTab(String label, String filterValue) {
    final isSelected = _selectedFilter == filterValue;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedFilter = filterValue),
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
}*/

import 'dart:convert';


class VendorLedgerScreen extends ConsumerStatefulWidget {
  final Vendor vendor;
  const VendorLedgerScreen({super.key, required this.vendor});

  @override
  ConsumerState<VendorLedgerScreen> createState() => _VendorLedgerScreenState();
}

class _VendorLedgerScreenState extends ConsumerState<VendorLedgerScreen> {
  String _selectedFilter = 'all';
  List<VendorTransaction> _transactions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() => _isLoading = true);
    final transactions = await ref
        .read(vendorsViewModelProvider.notifier)
        .getTransactionsForVendor(widget.vendor.id);
    setState(() {
      _transactions = transactions;
      _isLoading = false;
    });
  }

  Future<void> _refresh() async {
    await _loadTransactions();
    // Also refresh vendor list to get updated balance
    await ref.read(vendorsViewModelProvider.notifier).loadVendors();
  }

  // ---------- Edit Transaction ----------
  void _editTransaction(VendorTransaction transaction) {
    showDialog(
      context: context,
      builder: (ctx) {
        final amountController = TextEditingController(
            text: transaction.amount.toString());
        final titleController = TextEditingController(
            text: transaction.title);
        return AlertDialog(
          title: const Text('Edit Transaction'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Amount'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final newAmount = double.tryParse(amountController.text) ??
                    transaction.amount;
                final newTitle = titleController.text;
                final updated = VendorTransaction(
                  id: transaction.id,
                  vendorId: transaction.vendorId,
                  title: newTitle,
                  dateTime: transaction.dateTime,
                  amount: newAmount,
                  type: transaction.type,
                  description: transaction.description,
                  runningBalance: transaction.runningBalance,
                  itemsJson: transaction.itemsJson,
                  paymentMethod: transaction.paymentMethod,
                  amountTendered: transaction.amountTendered,
                );
                final notifier = ref.read(vendorsViewModelProvider.notifier);
                await notifier.updateTransaction(updated);
                if (ctx.mounted) Navigator.pop(ctx);
                _refresh();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  // ---------- Delete Transaction ----------
  Future<void> _deleteTransaction(VendorTransaction transaction) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: const Text('Are you sure?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      final notifier = ref.read(vendorsViewModelProvider.notifier);
      await notifier.deleteTransaction(transaction.id, transaction.vendorId);
      _refresh();
    }
  }

  // ---------- View Transaction Details ----------
  void _showTransactionDetails(VendorTransaction transaction) {
    // Only purchases have items; payments may show basic info
    if (transaction.type == VendorTransactionType.purchase) {
      List<Map<String, dynamic>> items = [];
      try {
        if (transaction.itemsJson != null && transaction.itemsJson!.isNotEmpty) {
          // itemsJson is stored as a string like "[{...}]"
          items = List<Map<String, dynamic>>.from(
              jsonDecode(transaction.itemsJson!));
        }
      } catch (e) {
        items = [];
      }

      final symbol = ref.read(currencySymbolProvider).value ?? '₹';

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (ctx) => _PurchaseReceiptDetailsSheet(
          transaction: transaction,
          items: items,
          currencySymbol: symbol,
          onPrint: () {
            Navigator.pop(ctx);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Printing receipt...')),
            );
          },
          onEmail: () {
            Navigator.pop(ctx);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Email sent...')),
            );
          },
        ),
      );
    } else {
      // For payments, show simple dialog
      final symbol = ref.read(currencySymbolProvider).value ?? '₹';
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Payment Details'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Title: ${transaction.title}'),
              const SizedBox(height: 8),
              Text('Amount: $symbol${transaction.amount.toStringAsFixed(2)}'),
              const SizedBox(height: 8),
              if (transaction.paymentMethod != null)
                Text('Method: ${transaction.paymentMethod}'),
              if (transaction.description != null)
                Text('Note: ${transaction.description}'),
              const SizedBox(height: 8),
              Text('Date: ${_formatDateTime(transaction.dateTime)}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }

  // ---------- Build UI ----------
  @override
  Widget build(BuildContext context) {
    final vendors = ref.watch(vendorsViewModelProvider);
    final currentVendor = vendors.firstWhere(
          (v) => v.id == widget.vendor.id,
      orElse: () => widget.vendor,
    );

    final currencyAsync = ref.watch(currencySymbolProvider);

    // Apply filter
    final filteredTransactions = _transactions.where((t) {
      if (_selectedFilter == 'all') return true;
      if (_selectedFilter == 'purchases')
        return t.type == VendorTransactionType.purchase;
      if (_selectedFilter == 'payments')
        return t.type == VendorTransactionType.payment;
      return true;
    }).toList();

    return Scaffold(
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
              // Header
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
                          'Vendor Ledger',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.8),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.more_vert, size: 18),
                      ),
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                            value: 'edit', child: Text('Edit Vendor')),
                      ],
                    ),
                  ],
                ),
              ),

              // Vendor info card
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF9800), Color(0xFFF44336)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                currentVendor.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.phone,
                                      color: Colors.white70, size: 14),
                                  const SizedBox(width: 4),
                                  Text(
                                    currentVendor.phone,
                                    style: const TextStyle(color: Colors.white70),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'Payable Balance',
                              style: TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                            currencyAsync.when(
                              data: (symbol) => Text(
                                '$symbol${currentVendor.balance.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                              ),
                              loading: () => const SizedBox(
                                height: 20,
                                width: 40,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              error: (_, __) => Text(
                                '₹${currentVendor.balance.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              await _refresh(); // ensure fresh data
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => MakePurchaseScreenVendor(
                                    initialVendor: currentVendor,
                                  ),
                                ),
                              );
                              _refresh();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.2),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add, size: 16),
                                  SizedBox(width: 4),
                                  Text('Add Purchase',
                                      overflow: TextOverflow.ellipsis),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              // TODO: Implement payment recording
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.2),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.credit_card, size: 16),
                                  SizedBox(width: 4),
                                  Text('Record Payment'),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Filter tabs
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    _buildFilterTab('All', 'all'),
                    _buildFilterTab('Purchases', 'purchases'),
                    _buildFilterTab('Payments', 'payments'),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Transactions list
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : currencyAsync.when(
                  data: (symbol) => ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredTransactions.length,
                    itemBuilder: (context, index) {
                      final transaction = filteredTransactions[index];
                      return VendorTransactionCard(
                        transaction: transaction,
                        onTap: () => _showTransactionDetails(transaction),
                        onEdit: () => _editTransaction(transaction),
                        onDelete: () => _deleteTransaction(transaction),
                        currencySymbol: symbol,
                      );
                    },
                  ),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, __) => ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredTransactions.length,
                    itemBuilder: (context, index) {
                      final transaction = filteredTransactions[index];
                      return VendorTransactionCard(
                        transaction: transaction,
                        onTap: () => _showTransactionDetails(transaction),
                        onEdit: () => _editTransaction(transaction),
                        onDelete: () => _deleteTransaction(transaction),
                        currencySymbol: '₹',
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: 2,
        onTap: (index) {
          if (index == 0) Navigator.pop(context);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await _refresh();
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => MakePurchaseScreenVendor(initialVendor: currentVendor)),
          );
          _refresh();
        },
        backgroundColor: AppTheme.primaryBlue,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFilterTab(String label, String filterValue) {
    final isSelected = _selectedFilter == filterValue;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedFilter = filterValue),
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
}

// ================== Purchase Receipt Details Sheet ==================
class _PurchaseReceiptDetailsSheet extends StatelessWidget {
  final VendorTransaction transaction;
  final List<Map<String, dynamic>> items;
  final String currencySymbol;
  final VoidCallback? onPrint;
  final VoidCallback? onEmail;

  const _PurchaseReceiptDetailsSheet({
    required this.transaction,
    required this.items,
    required this.currencySymbol,
    this.onPrint,
    this.onEmail,
  });

  @override
  Widget build(BuildContext context) {
    double subtotal = items.fold(
      0,
          (sum, item) => sum + (item['price'] as num) * (item['quantity'] as int),
    );
    double total = transaction.amount;
    double discount = subtotal - total; // if discount is stored as positive
    if (discount < 0) discount = 0; // safety
    String paymentMethod = transaction.paymentMethod ?? 'Cash';
    double amountTendered = transaction.amountTendered ?? total;
    double change = amountTendered - total;
    final symbol = currencySymbol;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Purchase Receipt',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Center(
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue.shade400, Colors.blue.shade600],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.shopping_cart, color: Colors.white, size: 40),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Purchase Recorded',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Transaction processed successfully',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'PURCHASE DETAILS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
              ),
              Text(
                'Order #${transaction.id.substring(0, 4)}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Date', style: TextStyle(color: Colors.grey.shade600)),
              Text(_formatDate(transaction.dateTime),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Time', style: TextStyle(color: Colors.grey.shade600)),
              Text(_formatTime(transaction.dateTime),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          const Divider(height: 24),
          Text(
            'ITEMS PURCHASED',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            itemBuilder: (ctx, index) {
              final item = items[index];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['name'],
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          Text(
                            '$symbol${item['price']} × ${item['quantity']}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '$symbol${(item['price'] * item['quantity']).toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              );
            },
          ),
          const Divider(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Subtotal', style: TextStyle(color: Colors.grey.shade600)),
              Text('$symbol${subtotal.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          if (discount > 0) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Discount', style: TextStyle(color: Colors.grey.shade600)),
                Text('-$symbol${discount.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, color: Colors.green)),
              ],
            ),
          ],
          const Divider(height: 16, thickness: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Amount',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                '$symbol${total.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Text(
            'PAYMENT DETAILS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Payment Method', style: TextStyle(color: Colors.grey.shade600)),
              Text(paymentMethod, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Amount Received', style: TextStyle(color: Colors.grey.shade600)),
              Text('$symbol${amountTendered.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Change Given', style: TextStyle(color: Colors.grey.shade600)),
              Text('$symbol${change.toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, color: Colors.green)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onPrint ??
                          () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Printing...')),
                        );
                      },
                  icon: const Icon(Icons.print),
                  label: const Text('Print'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onEmail ??
                          () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Email sent...')),
                        );
                      },
                  icon: const Icon(Icons.email),
                  label: const Text('Email'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day} ${_monthAbbr(date.month)} ${date.year}';
  }

  String _formatTime(DateTime date) {
    final hour = date.hour;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    return '$hour12:$minute $period';
  }

  String _monthAbbr(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }
}