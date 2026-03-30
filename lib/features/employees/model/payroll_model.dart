enum PaymentStatus { paid, unpaid }

class PayrollRecord {
  final String id;
  final String employeeId;
  final String employeeName;
   String? role;
  final DateTime month; // first day of month
  final int daysWorked; // for monthly/daily/hourly we can store days/hours
  final double salaryAmount; // calculated salary for the month
  PaymentStatus paymentStatus;

  PayrollRecord({
    required this.id,
    required this.employeeId,
    required this.employeeName,
     this.role,
    required this.month,
    required this.daysWorked,
    required this.salaryAmount,
    this.paymentStatus = PaymentStatus.unpaid,
  });
}