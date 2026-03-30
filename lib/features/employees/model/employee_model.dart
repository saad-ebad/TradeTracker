enum SalaryType { monthly, daily, hourly }
enum EmployeeStatus { active, inactive }

class Employee {
  final String id;
  final String name;
  final String? phone;
  final String? role;
  final SalaryType salaryType;
  final double salaryAmount;
  final DateTime startDate;
  final String? notes;
  final EmployeeStatus status;

  Employee({
    required this.id,
    required this.name,
    this.phone,
    this.role,
    required this.salaryType,
    required this.salaryAmount,
    required this.startDate,
    this.notes,
    this.status = EmployeeStatus.active,
  });

  String get initials {
    final parts = name.split(' ');
    if (parts.length > 1) {
      return parts[0][0] + parts[1][0];
    }
    return name.substring(0, 2).toUpperCase();
  }

  String get salaryDisplay {
    switch (salaryType) {
      case SalaryType.monthly:
        return '₹${salaryAmount.toStringAsFixed(0)}/month';
      case SalaryType.daily:
        return '₹${salaryAmount.toStringAsFixed(0)}/day';
      case SalaryType.hourly:
        return '₹${salaryAmount.toStringAsFixed(0)}/hour';
    }
  }

  String get salaryLabel {
    switch (salaryType) {
      case SalaryType.monthly:
        return 'Salary';
      case SalaryType.daily:
        return 'Daily Rate';
      case SalaryType.hourly:
        return 'Hourly Rate';
    }
  }
}