import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/app_database.dart';

class DashboardStatsProvider {
  final double todaySales;
  final double receivable;
  final double payable;

  DashboardStatsProvider({
    required this.todaySales,
    required this.receivable,
    required this.payable,
  });
}

class DashboardStatsNotifier extends StateNotifier<DashboardStatsProvider> {
  DashboardStatsNotifier() : super(DashboardStatsProvider(todaySales: 0, receivable: 0, payable: 0)) {
    loadStats();
  }

  Future<void> loadStats() async {
    final db = AppDatabase.instance;
    final todaySales = await db.getTodaySales();
    final receivable = await db.getTotalReceivable();
    final payable = await db.getTotalPayable();
    state = DashboardStatsProvider(
      todaySales: todaySales,
      receivable: receivable,
      payable: payable,
    );
  }

  /// Call this method after any transaction that may affect the stats.
  Future<void> refresh() async {
    await loadStats();
  }
}

final dashboardStatsProvider = StateNotifierProvider<DashboardStatsNotifier, DashboardStatsProvider>((ref) {
  return DashboardStatsNotifier();
});