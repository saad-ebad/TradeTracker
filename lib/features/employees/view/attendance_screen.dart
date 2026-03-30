import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../model/attendance_model.dart';
import '../viewmodel/employees_viewmodel.dart';
import '../widgets/attendance_status_buttons.dart';

class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({super.key});

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  DateTime _selectedDate = DateTime.now();
  late List<AttendanceRecord> _attendanceRecords;

  @override
  void initState() {
    super.initState();
    _attendanceRecords = ref.read(employeesViewModelProvider).getAttendanceForDate(_selectedDate);
  }

  void _changeDate(int days) {
    setState(() {
      _selectedDate = _selectedDate.add(Duration(days: days));
      _attendanceRecords = ref.read(employeesViewModelProvider).getAttendanceForDate(_selectedDate);
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.watch(employeesViewModelProvider);
    final employees = viewModel.employees;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Date selector
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _changeDate(-1),
                ),
                Column(
                  children: [
                    Text(
                      DateFormat('EEEE, MMM d, yyyy').format(_selectedDate),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _selectedDate.day == DateTime.now().day ? 'Today' : '',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => _changeDate(1),
                ),
              ],
            ),
          ),
          // Mark all present button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              onPressed: () {
                viewModel.markAllPresent(_selectedDate);
                setState(() {
                  _attendanceRecords = viewModel.getAttendanceForDate(_selectedDate);
                });
              },
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Mark All Present'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Employee list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: employees.length,
              itemBuilder: (context, index) {
                final employee = employees[index];
                final record = _attendanceRecords.firstWhere(
                      (r) => r.employeeId == employee.id,
                  orElse: () => AttendanceRecord(
                    employeeId: employee.id,
                    date: _selectedDate,
                    status: AttendanceStatus.present,
                  ),
                );
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.blue.shade100,
                            child: Text(employee.initials),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(employee.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                Text(employee.role ?? '', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.note_add_outlined),
                            onPressed: () {
                              // Show note dialog
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      AttendanceStatusButtons(
                        currentStatus: record.status,
                        onStatusSelected: (status) {
                          viewModel.markAttendance(employee.id, _selectedDate, status);
                          setState(() {
                            _attendanceRecords = viewModel.getAttendanceForDate(_selectedDate);
                          });
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.shade200)),
        ),
        child: ElevatedButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Attendance saved')),
            );
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4F46E5),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: const Text('Save Attendance'),
        ),
      ),
    );
  }
}