class BillSummary {
  final double overdueTotal;
  final int overdueCount;
  final double thisMonthTotal;
  final int thisMonthCount;

  BillSummary({
    required this.overdueTotal,
    required this.overdueCount,
    required this.thisMonthTotal,
    required this.thisMonthCount,
  });
}