import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../model/payroll_model.dart';
import '../viewmodel/employees_viewmodel.dart';
import '../widgets/payroll_employee_card.dart';

class PayrollScreen extends ConsumerStatefulWidget {
  const PayrollScreen({super.key});

  @override
  ConsumerState<PayrollScreen> createState() => _PayrollScreenState();
}

class _PayrollScreenState extends ConsumerState<PayrollScreen> {
  DateTime _selectedMonth = DateTime.now();

  void _changeMonth(int months) {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + months);
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.watch(employeesViewModelProvider);
    final payrollRecords = viewModel.getPayrollForMonth(_selectedMonth);
    final totalPayroll = payrollRecords.fold(0.0, (sum, r) => sum + r.salaryAmount);
    final paidTotal = payrollRecords.where((r) => r.paymentStatus == PaymentStatus.paid).fold(0.0, (sum, r) => sum + r.salaryAmount);
    final unpaidTotal = totalPayroll - paidTotal;
    final paidCount = payrollRecords.where((r) => r.paymentStatus == PaymentStatus.paid).length;
    final unpaidCount = payrollRecords.length - paidCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payroll'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Month selector
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _changeMonth(-1),
                ),
                Column(
                  children: [
                    Text(
                      DateFormat('MMMM yyyy').format(_selectedMonth),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${payrollRecords.length} employees',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => _changeMonth(1),
                ),
              ],
            ),
          ),
          // Summary cards
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildSummaryCard('Total Payroll', totalPayroll, Colors.blue),
                const SizedBox(width: 8),
                _buildSummaryCard('Paid', paidTotal, Colors.green),
                const SizedBox(width: 8),
                _buildSummaryCard('Unpaid', unpaidTotal, Colors.red),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Employee payroll list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: payrollRecords.length,
              itemBuilder: (context, index) {
                final record = payrollRecords[index];
                return PayrollEmployeeCard(
                  record: record,
                  onMarkPaid: () {
                    // In real app, update record
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${record.employeeName} marked as paid')),
                    );
                    setState(() {}); // trigger rebuild
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String label, double amount, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(
              '₹${amount.toStringAsFixed(0)}',
              style: TextStyle(fontWeight: FontWeight.bold, color: color),
            ),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}