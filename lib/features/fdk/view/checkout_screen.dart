import 'package:flutter/material.dart';

enum PaymentType { cash, credit, udhar }

class CheckoutScreen extends StatefulWidget {
  final double subtotal;
  final double tax;
  final double total;
  final int itemCount;
  final String currencySymbol;
  final Function(String paymentMethod, double? amountTendered) onConfirm;

  const CheckoutScreen({
    super.key,
    required this.subtotal,
    required this.tax,
    required this.total,
    required this.itemCount,
    required this.currencySymbol,
    required this.onConfirm,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  PaymentType _selectedType = PaymentType.cash;
  bool _isProcessing = false;

  // Controllers
  final _cashReceivedController = TextEditingController();
  final _partialCashController = TextEditingController();
  final _partialCreditController = TextEditingController();

  // Calculated values
  double _change = 0.0;
  double _remaining = 0.0;

  @override
  void initState() {
    super.initState();
    // Pre‑fill cash received with total amount (like HTML)
    _cashReceivedController.text = widget.total.toStringAsFixed(2);
    _updateCashBalance();
    _updatePartialBalance();

    // Add listeners to recalculate on input changes
    _cashReceivedController.addListener(_updateCashBalance);
    _partialCashController.addListener(_updatePartialBalance);
    _partialCreditController.addListener(_updatePartialBalance);
  }

  void _updateCashBalance() {
    final received = double.tryParse(_cashReceivedController.text) ?? 0.0;
    setState(() {
      if (received >= widget.total) {
        _change = received - widget.total;
      } else {
        _change = 0.0;
      }
    });
  }

  void _updatePartialBalance() {
    final cash = double.tryParse(_partialCashController.text) ?? 0.0;
    final credit = double.tryParse(_partialCreditController.text) ?? 0.0;
    setState(() {
      _remaining = widget.total - cash - credit;
      if (_remaining < 0) _remaining = 0.0;
    });
  }

  bool _canComplete() {
    switch (_selectedType) {
      case PaymentType.cash:
        final received = double.tryParse(_cashReceivedController.text) ?? 0.0;
        return received >= widget.total;
      case PaymentType.credit:
        return true; // card always covers full amount
      case PaymentType.udhar:
        final cash = double.tryParse(_partialCashController.text) ?? 0.0;
        final credit = double.tryParse(_partialCreditController.text) ?? 0.0;
        return (cash + credit) >= widget.total;
    }
  }

  void _completeSale() async {
    if (!_canComplete() || _isProcessing) return;

    setState(() => _isProcessing = true);

    String paymentMethod;
    double? amountTendered;

    switch (_selectedType) {
      case PaymentType.cash:
        paymentMethod = 'Cash';
        amountTendered = double.tryParse(_cashReceivedController.text);
        break;
      case PaymentType.credit:
        paymentMethod = 'Credit';
        amountTendered = null;
        break;
      case PaymentType.udhar:
        paymentMethod = 'Partial';
        final cash = double.tryParse(_partialCashController.text) ?? 0.0;
        final credit = double.tryParse(_partialCreditController.text) ?? 0.0;
        amountTendered = cash + credit;
        break;
    }

    // Simulate processing (like HTML timeout)
    await Future.delayed(const Duration(seconds: 1));
    widget.onConfirm(paymentMethod, amountTendered);
    // The screen will be popped by the caller after onConfirm
  }

  @override
  void dispose() {
    _cashReceivedController.dispose();
    _partialCashController.dispose();
    _partialCreditController.dispose();
    super.dispose();
  }

  Widget _buildOrderSummary() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order Summary',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                '${widget.itemCount} items',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Subtotal', style: TextStyle(color: Colors.grey.shade600)),
              Text(
                '${widget.currencySymbol}${widget.subtotal.toStringAsFixed(2)}',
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
                '${widget.currencySymbol}${widget.tax.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(
                '${widget.currencySymbol}${widget.total.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6366f1), // primary indigo
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentTypeSelector() {
    final types = [
      {'type': PaymentType.cash, 'icon': Icons.money, 'label': 'Cash'},
      {'type': PaymentType.credit, 'icon': Icons.credit_card, 'label': 'Credit'},
      {'type': PaymentType.udhar, 'icon': Icons.compare_arrows, 'label': 'Udhar'},
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment Type',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: types.map((item) {
              final isSelected = _selectedType == item['type'];
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedType = item['type'] as PaymentType),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF6366f1) : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          item['icon'] as IconData,
                          color: isSelected ? Colors.white : Colors.grey.shade700,
                          size: 20,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item['label'] as String,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isSelected ? Colors.white : Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCashPayment() {
    final received = double.tryParse(_cashReceivedController.text) ?? 0.0;
    final balance = widget.total - received;
    final showChange = received > widget.total;

    return Column(
      children: [
        // Amount received field
        TextFormField(
          controller: _cashReceivedController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Amount Received',
            prefixText: widget.currencySymbol,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          ),
        ),
        const SizedBox(height: 16),

        // Quick amounts
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Quick amounts:', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _quickAmountButton(3240),
            const SizedBox(width: 8),
            _quickAmountButton(3250),
            const SizedBox(width: 8),
            _quickAmountButton(3300),
            const SizedBox(width: 8),
            _quickAmountButton(3500),
          ],
        ),
        const SizedBox(height: 16),

        // Balance / Change section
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
                  const Text('Balance Due', style: TextStyle(fontWeight: FontWeight.w500)),
                  Text(
                    '${widget.currencySymbol}${balance.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: balance <= 0 ? Colors.green : Colors.red,
                    ),
                  ),
                ],
              ),
              if (showChange) ...[
                const Divider(),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Change', style: TextStyle(fontWeight: FontWeight.w500)),
                    Text(
                      '${widget.currencySymbol}${(received - widget.total).toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _quickAmountButton(double amount) {
    return Expanded(
      child: ElevatedButton(
        onPressed: () {
          _cashReceivedController.text = amount.toStringAsFixed(2);
          _updateCashBalance();
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.grey.shade200,
          foregroundColor: Colors.grey.shade800,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(vertical: 10),
        ),
        child: Text('${widget.currencySymbol}${amount ~/ 1}'),
      ),
    );
  }

  Widget _buildCreditPayment() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.info, color: Colors.blue.shade700, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Insert or tap card when ready',
                  style: TextStyle(color: Colors.blue.shade700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade100, Colors.blue.shade200],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.credit_card, color: Colors.blue.shade700, size: 28),
          ),
          const SizedBox(height: 8),
          Text('Waiting for card...', style: TextStyle(color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  Widget _buildPartialPayment() {
    final cash = double.tryParse(_partialCashController.text) ?? 0.0;
    final credit = double.tryParse(_partialCreditController.text) ?? 0.0;
    final remaining = widget.total - cash - credit;

    return Column(
      children: [
        // Cash amount
        TextFormField(
          controller: _partialCashController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Cash Amount',
            prefixText: widget.currencySymbol,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        const SizedBox(height: 12),
        // Credit amount
        TextFormField(
          controller: _partialCreditController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Credit Card Amount',
            prefixText: widget.currencySymbol,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        const SizedBox(height: 16),
        // Remaining balance
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Remaining Balance', style: TextStyle(fontWeight: FontWeight.w500)),
              Text(
                '${widget.currencySymbol}${remaining.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: remaining <= 0 ? Colors.green : Colors.red,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Payment'),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              // optional menu – can be left empty or show a drawer
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16).copyWith(bottom: 100),
        child: Column(
          children: [
            _buildOrderSummary(),
            _buildPaymentTypeSelector(),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: _selectedType == PaymentType.cash
                  ? _buildCashPayment()
                  : _selectedType == PaymentType.credit
                  ? _buildCreditPayment()
                  : _buildPartialPayment(),
            ),
          ],
        ),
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
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _canComplete() && !_isProcessing ? _completeSale : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                disabledBackgroundColor: Colors.grey.shade300,
              ),
              child: _isProcessing
                  ? const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  ),
                  SizedBox(width: 8),
                  Text('Processing...'),
                ],
              )
                  : const Text(
                'Complete Sale',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ),
    );
  }
}