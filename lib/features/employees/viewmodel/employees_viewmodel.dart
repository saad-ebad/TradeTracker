import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/attendance_model.dart';
import '../model/employee_model.dart';
import '../model/payroll_model.dart';

final employeesViewModelProvider = Provider<EmployeesViewModel>((ref) {
  return EmployeesViewModel();
});

class EmployeesViewModel {
  List<Employee> _employees = [
    Employee(
      id: '1',
      name: 'John Doe',
      phone: '+91 98765 43210',
      role: 'Store Manager',
      salaryType: SalaryType.monthly,
      salaryAmount: 45000,
      startDate: DateTime(2023, 1, 15),
    ),
    Employee(
      id: '2',
      name: 'Sarah Patel',
      phone: '+91 87654 32109',
      role: 'Sales Associate',
      salaryType: SalaryType.daily,
      salaryAmount: 800,
      startDate: DateTime(2023, 3, 10),
    ),
    Employee(
      id: '3',
      name: 'Raj Kumar',
      phone: '+91 76543 21098',
      role: 'Delivery Staff',
      salaryType: SalaryType.hourly,
      salaryAmount: 120,
      startDate: DateTime(2023, 6, 1),
    ),
    Employee(
      id: '4',
      name: 'Anita Mehta',
      phone: '+91 65432 10987',
      role: 'Accountant',
      salaryType: SalaryType.monthly,
      salaryAmount: 38000,
      startDate: DateTime(2022, 11, 20),
    ),
    Employee(
      id: '5',
      name: 'Vikram Singh',
      phone: '+91 54321 09876',
      role: 'Store Helper',
      salaryType: SalaryType.daily,
      salaryAmount: 650,
      startDate: DateTime(2023, 9, 5),
    ),
  ];

  List<Employee> get employees => _employees;

  // Attendance records for today (mock)
  List<AttendanceRecord> _attendance = [];

  List<AttendanceRecord> getAttendanceForDate(DateTime date) {
    // Return mock attendance for given date
    return _employees.map((e) {
      final existing = _attendance.firstWhere(
            (a) => a.employeeId == e.id && a.date.year == date.year && a.date.month == date.month && a.date.day == date.day,
        orElse: () => AttendanceRecord(
          employeeId: e.id,
          date: date,
          status: AttendanceStatus.present,
        ),
      );
      return existing;
    }).toList();
  }

  void markAttendance(String employeeId, DateTime date, AttendanceStatus status) {
    _attendance.removeWhere((a) => a.employeeId == employeeId && a.date.year == date.year && a.date.month == date.month && a.date.day == date.day);
    _attendance.add(AttendanceRecord(employeeId: employeeId, date: date, status: status));
  }

  void markAllPresent(DateTime date) {
    for (var e in _employees) {
      markAttendance(e.id, date, AttendanceStatus.present);
    }
  }

  // Payroll records for a month (mock)
  List<PayrollRecord> getPayrollForMonth(DateTime month) {
    // For demo, generate mock payroll based on employees
    return _employees.map((e) {
      final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
      final daysWorked = e.salaryType == SalaryType.monthly ? daysInMonth : 22; // mock
      double salary = 0;
      if (e.salaryType == SalaryType.monthly) {
        salary = e.salaryAmount;
      } else if (e.salaryType == SalaryType.daily) {
        salary = e.salaryAmount * daysWorked;
      } else {
        // hourly: assume 8 hours per day
        salary = e.salaryAmount * 8 * daysWorked;
      }
      return PayrollRecord(
        id: 'pay_${e.id}_${month.month}',
        employeeId: e.id,
        employeeName: e.name,
        month: month,
        daysWorked: daysWorked,
        salaryAmount: salary,
        paymentStatus: e.id.hashCode % 2 == 0 ? PaymentStatus.paid : PaymentStatus.unpaid, // mock
      );
    }).toList();
  }

  void markPayrollAsPaid(String payrollId) {
    // In real app, update record
  }

  void addEmployee(Employee employee) {
    _employees.add(employee);
  }
}