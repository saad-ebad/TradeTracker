import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/employee_model.dart';
import '../viewmodel/employees_viewmodel.dart';

class AddEmployeeScreen extends ConsumerStatefulWidget {
  const AddEmployeeScreen({super.key});

  @override
  ConsumerState<AddEmployeeScreen> createState() => _AddEmployeeScreenState();
}

class _AddEmployeeScreenState extends ConsumerState<AddEmployeeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _roleController = TextEditingController();
  final _salaryController = TextEditingController();
  final _notesController = TextEditingController();

  SalaryType _selectedSalaryType = SalaryType.monthly;
  DateTime _startDate = DateTime.now();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _roleController.dispose();
    _salaryController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Employee'),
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
            const Text('Basic Information', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Full Name *',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _roleController,
              decoration: const InputDecoration(
                labelText: 'Role / Job Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Salary Details', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            // Salary type buttons
            Row(
              children: [
                Expanded(
                  child: _buildSalaryTypeButton('Monthly', SalaryType.monthly, Icons.calendar_month),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildSalaryTypeButton('Daily', SalaryType.daily, Icons.calendar_view_day),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildSalaryTypeButton('Hourly', SalaryType.hourly, Icons.access_time),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Helper text
            Text(
              _selectedSalaryType == SalaryType.monthly
                  ? 'Fixed amount paid every month'
                  : (_selectedSalaryType == SalaryType.daily
                  ? 'Amount paid per working day'
                  : 'Amount paid per working hour'),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            // Salary amount
            TextFormField(
              controller: _salaryController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Salary Amount *',
                prefixText: '₹ ',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            // Start date
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _startDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );
                if (picked != null) setState(() => _startDate = picked);
              },
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Start Date *',
                  border: OutlineInputBorder(),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${_startDate.day}/${_startDate.month}/${_startDate.year}'),
                    const Icon(Icons.calendar_today),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Notes
            const Text('Notes (Optional)', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Add any additional information about this employee...',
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
        child: ElevatedButton(
          onPressed: _saveEmployee,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4F46E5),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: const Text('Save Employee'),
        ),
      ),
    );
  }

  Widget _buildSalaryTypeButton(String label, SalaryType type, IconData icon) {
    final isSelected = _selectedSalaryType == type;
    return ElevatedButton(
      onPressed: () => setState(() => _selectedSalaryType = type),
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? const Color(0xFF4F46E5) : Colors.grey.shade100,
        foregroundColor: isSelected ? Colors.white : Colors.grey.shade700,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, size: 16),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  void _saveEmployee() {
    if (!_formKey.currentState!.validate()) return;
    final salary = double.tryParse(_salaryController.text) ?? 0;
    final newEmployee = Employee(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      phone: _phoneController.text.isNotEmpty ? _phoneController.text : null,
      role: _roleController.text.isNotEmpty ? _roleController.text : null,
      salaryType: _selectedSalaryType,
      salaryAmount: salary,
      startDate: _startDate,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    );
    ref.read(employeesViewModelProvider).addEmployee(newEmployee);
    Navigator.pop(context);
  }
}