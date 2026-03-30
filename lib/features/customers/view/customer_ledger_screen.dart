
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/themes/app_theme.dart';
import '../../fdk/view/make_sale_screen.dart';
import '../../fdk/widgets/bottom_nav_bar.dart';
import '../../signup/viewmodel/currency_provider.dart';
import '../model/customer_model.dart';
import '../model/transaction_model.dart';
import '../viewmodel/customers_viewmodel.dart';
import '../widgets/transaction_card.dart';



class CustomerLedgerScreen extends ConsumerStatefulWidget {
  final Customer customer;
  const CustomerLedgerScreen({super.key, required this.customer});

  @override
  ConsumerState<CustomerLedgerScreen> createState() => _CustomerLedgerScreenState();
}

class _CustomerLedgerScreenState extends ConsumerState<CustomerLedgerScreen> {
  String _selectedFilter = 'all';
  List<TransactionItem> _transactions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() => _isLoading = true);
    final transactions = await ref.read(customersProvider.notifier)
        .getTransactionsForCustomer(widget.customer.id);
    setState(() {
      _transactions = transactions;
      _isLoading = false;
    });
  }

  Future<void> _refresh() async {
    await _loadTransactions();
  }

  void _editTransaction(TransactionItem transaction) {
    showDialog(
      context: context,
      builder: (ctx) {
        final amountController = TextEditingController(
            text: transaction.amount.toString());
        final titleController = TextEditingController(text: transaction.title);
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
                final updated = TransactionItem(
                  id: transaction.id,
                  customerId: transaction.customerId,
                  title: newTitle,
                  dateTime: transaction.dateTime,
                  amount: newAmount,
                  type: transaction.type,
                  items: transaction.items,
                  runningBalance: transaction.runningBalance,
                  paymentMethod: transaction.paymentMethod,
                  amountTendered: transaction.amountTendered,
                );
                final notifier = ref.read(customersProvider.notifier);
                await notifier.updateTransaction(updated);
                Navigator.pop(ctx);
                _refresh();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteTransaction(TransactionItem transaction, Customer currentCustomer) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) =>
          AlertDialog(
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
      final notifier = ref.read(customersProvider.notifier);
      await notifier.deleteTransaction(transaction.id, currentCustomer.id);
      _refresh();
    }
  }

  // Full return of a sale (legacy)
  Future<void> _returnTransaction(TransactionItem transaction) async {
    if (transaction.type != TransactionType.sale) return;

    final symbol = ref.read(currencySymbolProvider).value ?? '₹';
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) =>
          AlertDialog(
            title: const Text('Return Items'),
            content: Text('Return entire sale of $symbol${transaction.amount}?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Return'),
              ),
            ],
          ),
    );

    if (confirm == true) {
      final returnId = DateTime.now().millisecondsSinceEpoch.toString();
      final returnTransaction = TransactionItem(
        id: returnId,
        customerId: widget.customer.id,
        title: 'Return of ${transaction.title}',
        dateTime: DateTime.now(),
        amount: -transaction.amount,
        type: TransactionType.refund,
        items: transaction.items,
        runningBalance: 0,
        paymentMethod: 'Refund',
      );

      final notifier = ref.read(customersProvider.notifier);
      await notifier.addTransaction(returnTransaction);
      _refresh();
    }
  }

  // Show details bottom sheet for a sale transaction (with edit capability)
  void _showTransactionDetails(TransactionItem transaction) {
    if (transaction.type != TransactionType.sale) return;

    List<Map<String, dynamic>> items = [];
    try {
      items = List<Map<String, dynamic>>.from(jsonDecode(transaction.items));
    } catch (e) {
      items = [];
    }

    // Get current currency symbol
    final symbol = ref.read(currencySymbolProvider).value ?? '₹';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _SaleReceiptDetailsSheet(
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
  }

  // Process item quantity adjustments and create a new transaction
  Future<void> _processItemAdjustments(TransactionItem originalTransaction,
      List<Map<String, dynamic>> adjustments) async {
    if (adjustments.isEmpty) return;

    double netAmountChange = 0.0;
    List<Map<String, dynamic>> saleItems = [];
    List<Map<String, dynamic>> refundItems = [];

    for (var adj in adjustments) {
      final change = adj['quantityChange'] as int;
      final price = (adj['price'] as num).toDouble();
      final amount = price * change;
      netAmountChange += amount;
      if (change > 0) {
        saleItems.add({
          'productId': adj['productId'],
          'name': adj['name'],
          'price': price,
          'quantity': change,
        });
      } else if (change < 0) {
        refundItems.add({
          'productId': adj['productId'],
          'name': adj['name'],
          'price': price,
          'quantity': -change,
        });
      }
    }

    if (netAmountChange != 0) {
      final newTransactionId = DateTime.now().millisecondsSinceEpoch.toString();
      final transactionType = netAmountChange > 0
          ? TransactionType.sale
          : TransactionType.refund;
      final itemsJson = jsonEncode(
          netAmountChange > 0 ? saleItems : refundItems);
      final title = netAmountChange > 0
          ? 'Additional from ${originalTransaction.title}'
          : 'Refund from ${originalTransaction.title}';

      final newTransaction = TransactionItem(
        id: newTransactionId,
        customerId: widget.customer.id,
        title: title,
        dateTime: DateTime.now(),
        amount: netAmountChange,
        type: transactionType,
        items: itemsJson,
        runningBalance: 0,
        paymentMethod: netAmountChange > 0 ? null : 'Refund',
      );

      final notifier = ref.read(customersProvider.notifier);
      await notifier.addTransaction(newTransaction);
      _refresh();
    }
  }


  void _showAddPaymentDialog(Customer currentCustomer) {


    final amountController = TextEditingController();
    String method = 'cash';

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Add Payment'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Amount'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: method,
                items: const [
                  DropdownMenuItem(value: 'cash', child: Text('Cash')),
                  DropdownMenuItem(value: 'bank', child: Text('Bank')),
                ],
                onChanged: (val) {
                  method = val!;
                },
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
                final amount = double.tryParse(amountController.text) ?? 0;

                if (amount <= 0) return;

                final notifier = ref.read(customersProvider.notifier);

                await notifier.addPaymentTransaction(
                  customer: currentCustomer,
                  amount: amount,
                  paymentMethod: method,
                );

                Navigator.pop(ctx);
                _refresh();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    // Watch the customers provider to get the latest customer list
    final customers = ref.watch(customersProvider);
    // Find the current customer (fallback to the passed one if not found)
    final currentCustomer = customers.firstWhere(
          (c) => c.id == widget.customer.id,
      orElse: () => widget.customer,
    );


    final filteredTransactions = _transactions.where((t) {
      if (_selectedFilter == 'all') return true;
      if (_selectedFilter == 'sales') return t.type == TransactionType.sale;
      if (_selectedFilter == 'payments')
        return t.type == TransactionType.payment;
      return true;
    }).toList();

    final symbolAsync = ref.watch(currencySymbolProvider);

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
                          'Customer Ledger',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w600),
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


              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.blue.shade400, Colors.blue.shade600],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          currentCustomer.initials,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 20),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentCustomer.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 16),
                          ),
                          Text(
                            currentCustomer.phone,
                            style: const TextStyle(fontSize: 13, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    symbolAsync.when(
                      data: (symbol) => Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '$symbol${currentCustomer.balance.toStringAsFixed(0)}',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: currentCustomer.balanceColor,
                            ),
                          ),
                          Text(
                            currentCustomer.balanceType == BalanceType.owesYou
                                ? 'وصول کرنے ہیں'
                                : 'ادا کرنے ہیں / Advance',
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                      loading: () => const SizedBox(
                        height: 40,
                        width: 40,
                        child: Center(child: CircularProgressIndicator(strokeWidth: 1)),
                      ),
                      error: (_, __) => Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '₹${currentCustomer.balance.toStringAsFixed(0)}',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: currentCustomer.balanceColor,
                            ),
                          ),
                          Text(
                            currentCustomer.balanceType == BalanceType.owesYou
                                ? 'وصول کرنے ہیں'
                                : 'ادا کرنے ہیں / Advance',
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          )
                            ],
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Action buttons (unchanged)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MakeSaleScreen(
                                  initialCustomer: currentCustomer),
                            ),
                          ).then((_) => _refresh());
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add, size: 18),
                            SizedBox(width: 4),
                            Text('Add Sale'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          _showAddPaymentDialog(currentCustomer);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.grey.shade700,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.payment, size: 18),
                            SizedBox(width: 4),
                            Text('Add Payment'),
                          ],
                        ),
                      ),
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
                    _buildFilterTab('Sales', 'sales'),
                    _buildFilterTab('Payments', 'payments'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Transactions list
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : symbolAsync.when(
                  data: (symbol) =>
                      ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: filteredTransactions.length,
                        itemBuilder: (context, index) {
                          final transaction = filteredTransactions[index];
                          return TransactionCard(
                            transaction: transaction,
                            onTap: () {},
                            onEdit: () => _editTransaction(transaction),
                            onDelete: () => _deleteTransaction(transaction, currentCustomer),
                            onReturn: transaction.type == TransactionType.sale
                                ? () => _returnTransaction(transaction)
                                : null,
                            onShowDetails: transaction.type ==
                                TransactionType.sale
                                ? () => _showTransactionDetails(transaction)
                                : null,
                            currencySymbol: symbol,
                          );
                        },
                      ),
                  loading: () =>
                  const Center(child: CircularProgressIndicator()),
                  error: (_, __) =>
                      ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: filteredTransactions.length,
                        itemBuilder: (context, index) {
                          final transaction = filteredTransactions[index];
                          return TransactionCard(
                            transaction: transaction,
                            onTap: () {},
                            onEdit: () => _editTransaction(transaction),
                            onDelete: () => _deleteTransaction(transaction, currentCustomer),
                            onReturn: transaction.type == TransactionType.sale
                                ? () => _returnTransaction(transaction)
                                : null,
                            onShowDetails: transaction.type ==
                                TransactionType.sale
                                ? () => _showTransactionDetails(transaction)
                                : null,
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
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) Navigator.pop(context);
        },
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
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryBlue : Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              if (isSelected)
                BoxShadow(
                  color: AppTheme.primaryBlue.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                )
              else
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
            ],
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

// ================== Transaction Details Sheet (Editable) ==================
class _TransactionDetailsSheet extends StatefulWidget {
  final TransactionItem transaction;
  final List<Map<String, dynamic>> items;
  final Function(List<Map<String, dynamic>> adjustments) onSaveChanges;
  final String currencySymbol; // added

  const _TransactionDetailsSheet({
    required this.transaction,
    required this.items,
    required this.onSaveChanges,
    required this.currencySymbol,
  });

  @override
  State<_TransactionDetailsSheet> createState() => _TransactionDetailsSheetState();
}

class _TransactionDetailsSheetState extends State<_TransactionDetailsSheet> {
  bool _isEditing = false;
  late List<Map<String, dynamic>> _editableItems;

  @override
  void initState() {
    super.initState();
    _editableItems = widget.items.map((item) => Map<String, dynamic>.from(item)).toList();
  }

  void _incrementQuantity(int index) {
    setState(() {
      _editableItems[index]['quantity'] = (_editableItems[index]['quantity'] as int) + 1;
    });
  }

  void _decrementQuantity(int index) {
    setState(() {
      final current = _editableItems[index]['quantity'] as int;
      if (current > 0) {
        _editableItems[index]['quantity'] = current - 1;
      }
    });
  }

  void _saveChanges() {
    List<Map<String, dynamic>> adjustments = [];
    for (int i = 0; i < widget.items.length; i++) {
      final original = widget.items[i];
      final edited = _editableItems[i];
      final originalQty = original['quantity'] as int;
      final newQty = edited['quantity'] as int;
      final diff = newQty - originalQty;
      if (diff != 0) {
        adjustments.add({
          'productId': original['productId'],
          'name': original['name'],
          'price': original['price'],
          'quantityChange': diff,
        });
      }
    }
    widget.onSaveChanges(adjustments);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final symbol = widget.currencySymbol;
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Sale Details', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              IconButton(
                icon: Icon(_isEditing ? Icons.close : Icons.edit),
                onPressed: () {
                  setState(() {
                    _isEditing = !_isEditing;
                    if (!_isEditing) {
                      _editableItems = widget.items.map((item) => Map<String, dynamic>.from(item)).toList();
                    }
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(widget.transaction.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: widget.items.length,
              itemBuilder: (ctx, index) {
                final item = _isEditing ? _editableItems[index] : widget.items[index];
                return Card(
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item['name'], style: const TextStyle(fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              Text('Price: $symbol${item['price']}'),
                            ],
                          ),
                        ),
                        if (_isEditing) ...[
                          IconButton(
                            icon: const Icon(Icons.remove, size: 18),
                            onPressed: () => _decrementQuantity(index),
                          ),
                          Text('${item['quantity']}',
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          IconButton(
                            icon: const Icon(Icons.add, size: 18),
                            onPressed: () => _incrementQuantity(index),
                          ),
                          const SizedBox(width: 8),
                          Text('$symbol${(item['price'] * item['quantity']).toStringAsFixed(0)}',
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                        ] else ...[
                          Text('Qty: ${item['quantity']}'),
                          const SizedBox(width: 8),
                          Text('$symbol${(item['price'] * item['quantity']).toStringAsFixed(0)}',
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          if (_isEditing)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _isEditing = false;
                      _editableItems = widget.items.map((item) => Map<String, dynamic>.from(item)).toList();
                    });
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: _saveChanges,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                  ),
                  child: const Text('Save Changes'),
                ),
              ],
            )
          else
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// ================== Sale Receipt Details Sheet ==================
class _SaleReceiptDetailsSheet extends StatelessWidget {
  final TransactionItem transaction;
  final List<Map<String, dynamic>> items;
  final String currencySymbol;
  final VoidCallback? onPrint;
  final VoidCallback? onEmail;

  const _SaleReceiptDetailsSheet({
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
    double tax = subtotal * 0.10;
    double total = transaction.amount;
    double discount = (subtotal + tax) - total;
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
                'Sale Receipt',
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
                      colors: [Colors.green.shade400, Colors.green.shade600],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 40),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Sale Completed!',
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
                'SALE DETAILS',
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
              Text(
                _formatDate(transaction.dateTime),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Time', style: TextStyle(color: Colors.grey.shade600)),
              Text(
                _formatTime(transaction.dateTime),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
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
              Text(
                '$symbol${subtotal.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Tax (10%)', style: TextStyle(color: Colors.grey.shade600)),
              Text(
                '$symbol${tax.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Discount', style: TextStyle(color: Colors.grey.shade600)),
              Text(
                '-$symbol${discount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.green,
                ),
              ),
            ],
          ),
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
                  color: Colors.green,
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
              Text(
                '$symbol${amountTendered.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Change Given', style: TextStyle(color: Colors.grey.shade600)),
              Text(
                '$symbol${change.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.green,
                ),
              ),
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