import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../model/bill_model.dart';
import '../viewmodel/bills_viewmodel.dart';

class NewBillScreen extends ConsumerStatefulWidget {
  const NewBillScreen({super.key});

  @override
  ConsumerState<NewBillScreen> createState() => _NewBillScreenState();
}

class _NewBillScreenState extends ConsumerState<NewBillScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  final _customDaysController = TextEditingController();
  final _reminderDaysController = TextEditingController();

  BillFrequency _selectedFrequency = BillFrequency.monthly;
  DateTime _dueDate = DateTime.now().add(const Duration(days: 1));
  bool _reminderEnabled = false;
  int _selectedReminderDays = 1;
  bool _showCustomFrequency = false;
  bool _showCustomReminder = false;

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    _customDaysController.dispose();
    _reminderDaysController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Bill'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Bill Name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Bill Name',
                border: OutlineInputBorder(),
              ),
              validator: (value) => value!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            // Amount
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixText: '\$ ',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value!.isEmpty) return 'Required';
                if (double.tryParse(value) == null) return 'Invalid number';
                return null;
              },
            ),
            const SizedBox(height: 16),
            // Frequency
            const Text('Frequency', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildFrequencyButton('Monthly', BillFrequency.monthly),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildFrequencyButton('Weekly', BillFrequency.weekly),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildFrequencyButton('Custom', BillFrequency.custom),
                ),
              ],
            ),
            if (_showCustomFrequency) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _customDaysController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Every X days',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            const SizedBox(height: 16),
            // Due Date
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _dueDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
                );
                if (picked != null) {
                  setState(() => _dueDate = picked);
                }
              },
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'First Due Date',
                  border: OutlineInputBorder(),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(DateFormat('yyyy-MM-dd').format(_dueDate)),
                    const Icon(Icons.calendar_today),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Reminder toggle
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Reminder', style: TextStyle(fontWeight: FontWeight.w600)),
                Switch(
                  value: _reminderEnabled,
                  onChanged: (val) => setState(() => _reminderEnabled = val),
                  activeColor: const Color(0xFF4F46E5),
                ),
              ],
            ),
            if (_reminderEnabled) ...[
              const SizedBox(height: 12),
              const Text('Remind me', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  _buildReminderChip('1 day before', 1),
                  _buildReminderChip('3 days before', 3),
                  _buildReminderChip('1 week before', 7),
                  _buildReminderChip('Custom', -1),
                ],
              ),
              if (_showCustomReminder) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _reminderDaysController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Days before due date',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ],
            const SizedBox(height: 16),
            // Notes
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notes (Optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.shade200)),
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _saveBill,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4F46E5),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Save Bill'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFrequencyButton(String label, BillFrequency frequency) {
    final isSelected = _selectedFrequency == frequency;
    return ElevatedButton(
      onPressed: () {
        setState(() {
          _selectedFrequency = frequency;
          _showCustomFrequency = frequency == BillFrequency.custom;
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? const Color(0xFF4F46E5) : Colors.grey.shade100,
        foregroundColor: isSelected ? Colors.white : Colors.grey.shade700,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
      child: Text(label),
    );
  }

  Widget _buildReminderChip(String label, int days) {
    final isSelected = !_showCustomReminder && _selectedReminderDays == days;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          if (days == -1) {
            _showCustomReminder = true;
          } else {
            _showCustomReminder = false;
            _selectedReminderDays = days;
          }
        });
      },
      selectedColor: const Color(0xFF4F46E5).withOpacity(0.2),
      checkmarkColor: const Color(0xFF4F46E5),
    );
  }

  void _saveBill() {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.parse(_amountController.text);
    final customDays = _selectedFrequency == BillFrequency.custom
        ? int.tryParse(_customDaysController.text) ?? 30
        : null;
    final reminderDays = _reminderEnabled
        ? (_showCustomReminder ? int.tryParse(_reminderDaysController.text) ?? 1 : _selectedReminderDays)
        : null;

    final newBill = Bill(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      amount: amount,
      frequency: _selectedFrequency,
      customDays: customDays,
      dueDate: _dueDate,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
      reminderEnabled: _reminderEnabled,
      reminderDaysBefore: reminderDays,
      status: BillStatus.unpaid,
    );

    ref.read(billsViewModelProvider).addBill(newBill);
    Navigator.pop(context);
  }
}