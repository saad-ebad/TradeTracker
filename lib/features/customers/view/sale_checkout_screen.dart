import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ziepie_khatta_app/features/customers/view/sale_saved_screen.dart';
import '../../../core/themes/app_theme.dart';
import '../../../features/fdk/viewmodel/fdk_viewmodel.dart'; // for SaleItem
import '../../../features/customers/model/customer_model.dart';
import '../../fdk/model/sale_model.dart';
import '../../signup/viewmodel/currency_provider.dart';
import '../viewmodel/customers_viewmodel.dart';

class SaleCheckoutScreen extends ConsumerStatefulWidget {
  final Customer customer;
  final List<SaleItem> items;
  final double subtotal;
  final double discount;
  final String? notes;

  const SaleCheckoutScreen({
    super.key,
    required this.customer,
    required this.items,
    required this.subtotal,
    required this.discount,
    this.notes,
  });

  @override
  ConsumerState<SaleCheckoutScreen> createState() => _SaleCheckoutScreenState();
}

class _SaleCheckoutScreenState extends ConsumerState<SaleCheckoutScreen> {
  String _paymentType = 'paid_now'; // paid_now, credit, partial
  String _paymentMethod = 'cash';
  double _partialAmount = 0;
  final TextEditingController _partialController = TextEditingController();
  final TextEditingController _referenceController = TextEditingController();

  double get _total => widget.subtotal - widget.discount;

  Future<void> _saveSale() async {
    // Determine amount tendered
    double? amountTendered;
    if (_paymentType == 'paid_now') {
      amountTendered = _total;
    } else if (_paymentType == 'partial') {
      amountTendered = _partialAmount;
    } else {
      amountTendered = 0; // credit
    }

    // Prepare transaction items as list of maps
    final itemsList = widget.items.map((item) => {
      'productId': item.productId,
      'name': item.name,
      'price': item.price,
      'quantity': item.quantity,
    }).toList();

    // Call the customersProvider to add the transaction and update balance
    final notifier = ref.read(customersProvider.notifier);
    await notifier.addSaleTransaction(
      customer: widget.customer,
      items: itemsList,
      subtotal: widget.subtotal,
      discount: widget.discount,
      total: _total,
      paymentType: _paymentType,
      paymentMethod: _paymentMethod,
      amountTendered: amountTendered,
      notes: widget.notes,
    );

    // After saving, navigate to saved screen
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => SaleSavedScreen(
            customer: widget.customer,
            items: widget.items,
            total: _total,
            paymentType: _paymentType,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyAsync = ref.watch(currencySymbolProvider);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Sale Checkout'),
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
          // Total amount
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                const Text('Total Amount', style: TextStyle(fontSize: 14, color: Colors.grey)),
                const SizedBox(height: 4),
                currencyAsync.when(
                  data: (symbol) => Text(
                    '$symbol${_total.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  loading: () => const SizedBox(height: 28, width: 60, child: CircularProgressIndicator(strokeWidth: 2)),
                  error: (_, __) => Text(
                    '₹${_total.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Payment type
          const Text('Payment Type', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _buildPaymentTypeOption(
            value: 'paid_now',
            title: 'Paid Now',
            subtitle: 'Full payment today',
            icon: Icons.credit_card,
            selectedColor: Colors.blue,
          ),
          _buildPaymentTypeOption(
            value: 'credit',
            title: 'Credit (ادا کرنے ہیں)',
            subtitle: 'Pay later',
            icon: Icons.schedule,
            selectedColor: Colors.orange,
          ),
          _buildPaymentTypeOption(
            value: 'partial',
            title: 'Partial (ادا کرنے ہیں /ایڈوانس)',
            subtitle: 'Pay some now, rest later',
            icon: Icons.percent,
            selectedColor: Colors.purple,
          ),
          const SizedBox(height: 16),
          // Payment details based on type
          if (_paymentType == 'paid_now') _buildPaidNowDetails(),
          if (_paymentType == 'credit') _buildCreditDetails(),
          if (_paymentType == 'partial') _buildPartialDetails(),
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
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _saveSale,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Save Sale', style: TextStyle(color: Colors.white),),
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentTypeOption({
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color selectedColor,
  }) {
    final isSelected = _paymentType == value;
    return GestureDetector(
      onTap: () => setState(() => _paymentType = value),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? selectedColor.withOpacity(0.1) : Colors.white,
          border: Border.all(
            color: isSelected ? selectedColor : Colors.grey.shade300,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? selectedColor : Colors.grey.shade400,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selectedColor,
                  ),
                ),
              )
                  : null,
            ),
            const SizedBox(width: 12),
            Icon(icon, color: isSelected ? selectedColor : Colors.grey.shade600),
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
          ],
        ),
      ),
    );
  }

  Widget _buildPaidNowDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Payment Method', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildPaymentMethodButton('cash', Icons.money, 'Cash'),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildPaymentMethodButton('bank', Icons.account_balance, 'Bank Transfer'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _buildMethodDetails(),
        const SizedBox(height: 8),
        TextField(
          controller: _referenceController,
          decoration: const InputDecoration(
            labelText: 'Reference (optional)',
            hintText: 'Transaction ID, check number, etc.',
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentMethodButton(String value, IconData icon, String label) {
    final isSelected = _paymentMethod == value;
    return GestureDetector(
      onTap: () => setState(() => _paymentMethod = value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.shade50 : Colors.white,
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey.shade300,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? Colors.blue : Colors.grey),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(color: isSelected ? Colors.blue : Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildMethodDetails() {
    if (_paymentMethod == 'cash') {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text('Cash payment will be recorded.', style: TextStyle(color: Colors.green)),
      );
    } else {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text('Bank transfer details required.', style: TextStyle(color: Colors.blue)),
      );
    }
  }

  Widget _buildCreditDetails() {
    final currencyAsync = ref.watch(currencySymbolProvider);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.info, color: Colors.orange),
          const SizedBox(width: 8),
          Expanded(
            child: currencyAsync.when(
              data: (symbol) => Text(
                'Amount to Pay Later: $symbol${_total.toStringAsFixed(2)}. This will be added to customer\'s balance.',
                style: const TextStyle(color: Colors.orange),
              ),
              loading: () => const SizedBox(height: 16, width: 40, child: CircularProgressIndicator(strokeWidth: 2)),
              error: (_, __) => Text(
                'Amount to Pay Later: ₹${_total.toStringAsFixed(2)}. This will be added to customer\'s balance.',
                style: const TextStyle(color: Colors.orange),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPartialDetails() {
    final currencyAsync = ref.watch(currencySymbolProvider);
    return Column(
      children: [
        TextField(
          controller: _partialController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Amount Paying Now',
            prefixIcon: Text('₹'),
            border: OutlineInputBorder(),
          ),
          onChanged: (val) {
            setState(() {
              _partialAmount = double.tryParse(val) ?? 0;
            });
          },
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Amount'),
                  currencyAsync.when(
                    data: (symbol) => Text('$symbol${_total.toStringAsFixed(2)}'),
                    loading: () => const SizedBox(width: 40, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                    error: (_, __) => Text('₹${_total.toStringAsFixed(2)}'),
                  ),
                ],
              ),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Paying Now', style: TextStyle(fontWeight: FontWeight.w600)),
                  currencyAsync.when(
                    data: (symbol) => Text('$symbol${_partialAmount.toStringAsFixed(2)}'),
                    loading: () => const SizedBox(width: 40, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                    error: (_, __) => Text('₹${_partialAmount.toStringAsFixed(2)}'),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Remaining Balance', style: TextStyle(fontWeight: FontWeight.w600)),
                  currencyAsync.when(
                    data: (symbol) => Text(
                      '$symbol${(_total - _partialAmount).toStringAsFixed(2)}',
                      style: TextStyle(
                        color: (_total - _partialAmount) > 0 ? Colors.red : Colors.green,
                      ),
                    ),
                    loading: () => const SizedBox(width: 40, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                    error: (_, __) => Text(
                      '₹${(_total - _partialAmount).toStringAsFixed(2)}',
                      style: TextStyle(
                        color: (_total - _partialAmount) > 0 ? Colors.red : Colors.green,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        const Text('Payment Method for Amount Paid', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _buildPaymentMethodButton('cash', Icons.money, 'Cash')),
            const SizedBox(width: 8),
            Expanded(child: _buildPaymentMethodButton('bank', Icons.account_balance, 'Bank Transfer')),
          ],
        ),
      ],
    );
  }
}