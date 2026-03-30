import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/themes/app_theme.dart';
import '../model/signup_models.dart';
import '../viewmodel/signup_viewmodel.dart';

class BusinessSetupScreen extends ConsumerStatefulWidget {
  const BusinessSetupScreen({super.key});

  @override
  ConsumerState<BusinessSetupScreen> createState() => _BusinessSetupScreenState();
}

/// Currency options: code, symbol, display label
const _currencyOptions = [
  ('PKR', '₨', '₨ Pakistani Rupee (PKR)'),
  ('USD', '\$', '\$ US Dollar (USD)'),
  ('GBP', '£', '£ British Pound (GBP)'),
  ('EUR', '€', '€ Euro (EUR)'),
  ('INR', '₹', '₹ Indian Rupee (INR)'),
];

class _BusinessSetupScreenState extends ConsumerState<BusinessSetupScreen> {
  int _currentStep = 1;
  final _shopNameController = TextEditingController();
  String _businessType = '';
  String _currency = '';
  final _addressController = TextEditingController();
  DateTime _startDate = DateTime.now();
  bool _taxEnabled = false;

  bool _loading = true;

  bool get _isStep1Valid =>
      _shopNameController.text.trim().isNotEmpty &&
      _businessType.isNotEmpty &&
      _currency.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _loadOnboarding();
  }

  Future<void> _loadOnboarding() async {
    final viewModel = ref.read(signupViewModelProvider);
    final state = await viewModel.loadOnboardingState();
    if (!mounted) return;
    if (state.currency != null &&
        state.currency!.isNotEmpty &&
        state.currencySymbol != null &&
        state.currencySymbol!.isNotEmpty) {
      setState(() {
        _currency = state.currency!;
        _loading = false;
      });
    } else {
      // Fallback when location didn't run or failed - save default
      final fallback = _currencyOptions.first;
      await viewModel.saveCurrencySelection(fallback.$1, fallback.$2);
      if (!mounted) return;
      setState(() {
        _currency = fallback.$1;
        _loading = false;
      });
    }
  }

  Future<void> _onCurrencyChanged(
    String? value,
    WidgetRef ref,
  ) async {
    if (value == null) return;
    final option =
        _currencyOptions.firstWhere((o) => o.$1 == value, orElse: () => _currencyOptions.first);
    setState(() => _currency = option.$1);
    await ref.read(signupViewModelProvider).saveCurrencySelection(
          option.$1,
          option.$2,
        );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () {
                        if (_currentStep == 1) {
                          Navigator.pop(context);
                        } else {
                          setState(() => _currentStep = 1);
                        }
                      },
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
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.language, size: 16),
                          SizedBox(width: 4),
                          Text('English', style: TextStyle(fontSize: 14)),
                          Icon(Icons.keyboard_arrow_down, size: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Progress
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _currentStep == 1 ? AppTheme.primaryBlue : Colors.green,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _currentStep == 2 ? AppTheme.primaryBlue : Colors.grey.shade300,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('Step $_currentStep of 2', style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _currentStep == 1 ? _buildStep1() : _buildStep2(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep1() {
    return Column(
      children: [
        const SizedBox(height: 20),
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Icon(Icons.store, color: Colors.white, size: 32),
        ),
        const SizedBox(height: 16),
        const Text(
          'Shop Setup',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Tell us about your business',
          style: TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 40),
        // Shop Name
        TextField(
          controller: _shopNameController,
          decoration: const InputDecoration(
            labelText: 'Shop Name *',
            hintText: 'Enter your shop name',
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        // Business Type
        const Align(
          alignment: Alignment.centerLeft,
          child: Text('Business Type *', style: TextStyle(fontWeight: FontWeight.w500)),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildTypeButton('Products', Icons.shopping_bag, 'product'),
            const SizedBox(width: 8),
            _buildTypeButton('Services', Icons.handshake, 'service'),
          ],
        ),
        const SizedBox(height: 16),
        // Currency - from location if available, else selectable
        DropdownButtonFormField<String>(
          value: _currencyOptions.any((o) => o.$1 == _currency)
              ? _currency
              : _currencyOptions.first.$1,
          decoration: const InputDecoration(
            labelText: 'Currency *',
          ),
          items: _currencyOptions
              .map(
                (o) => DropdownMenuItem(
                  value: o.$1,
                  child: Text(o.$3),
                ),
              )
              .toList(),
          onChanged: (value) => _onCurrencyChanged(value, ref),
        ),
        const SizedBox(height: 16),
        // Address
        TextField(
          controller: _addressController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Address (Optional)',
            hintText: 'Enter your business address',
          ),
        ),
        const SizedBox(height: 30),
        // Next button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isStep1Valid ? () => setState(() => _currentStep = 2) : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Next', style: TextStyle(fontSize: 18)),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward),
              ],
            ),
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }

  Widget _buildStep2() {
    final viewModel = ref.read(signupViewModelProvider);

    return Column(
      children: [
        const SizedBox(height: 20),
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Icon(Icons.settings, color: Colors.white, size: 32),
        ),
        const SizedBox(height: 16),
        const Text(
          'Business Preferences',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Set up your ledger preferences',
          style: TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 40),
        // Start Date
        InkWell(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: _startDate,
              firstDate: DateTime(2000),
              lastDate: DateTime.now(),
            );
            if (picked != null) {
              setState(() => _startDate = picked);
            }
          },
          child: InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Ledger Start Date *',
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_startDate.day}/${_startDate.month}/${_startDate.year}',
                ),
                const Icon(Icons.calendar_today),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Choose when to start tracking your business transactions',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ),
        const SizedBox(height: 24),
        // Tax toggle
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.6),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Enable Tax Calculation',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Add tax to your sales and track tax amounts separately',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _taxEnabled,
                onChanged: (val) => setState(() => _taxEnabled = val),
                activeColor: AppTheme.primaryBlue,
              ),
            ],
          ),
        ),
        const SizedBox(height: 30),
        // Finish button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () async {
              final businessData = BusinessSetupModel(
                shopName: _shopNameController.text.trim(),
                businessType: _businessType,
                currency: _currency,
                address: _addressController.text.isNotEmpty ? _addressController.text : null,
                startDate: _startDate,
                taxEnabled: _taxEnabled,
              );
              await viewModel.completeBusinessSetupAndNavigate(
                context,
                businessData: businessData,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check),
                SizedBox(width: 8),
                Text('Finish Setup', style: TextStyle(fontSize: 18)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }

  Widget _buildTypeButton(String label, IconData icon, String value) {
    final isSelected = _businessType == value;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _businessType = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryBlue : Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? Colors.transparent : Colors.grey.shade200,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? Colors.white : Colors.grey.shade600),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.grey.shade700,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}