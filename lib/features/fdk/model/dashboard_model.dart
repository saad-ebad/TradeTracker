class DashboardStats {
  final double todaySales;
  final double receivable;
  final double payable;

  DashboardStats({
    required this.todaySales,
    required this.receivable,
    required this.payable,
  });
}

class ActivityItem {
  final String title;
  final String time;
  final double amount;
  final ActivityType type;

  ActivityItem({
    required this.title,
    required this.time,
    required this.amount,
    required this.type,
  });
}

enum ActivityType { sale, payment, purchase }