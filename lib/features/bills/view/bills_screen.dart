import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ziepie_khatta_app/features/bills/view/record_payment_screen.dart';
import '../../fdk/widgets/bottom_nav_bar.dart';
import '../viewmodel/bills_viewmodel.dart';
import '../widgets/bill_card.dart';
import '../widgets/filter_tabs.dart';
import '../widgets/month_selector.dart';
import 'new_bill_screen.dart';

class BillsScreen extends ConsumerStatefulWidget {
  const BillsScreen({super.key});

  @override
  ConsumerState<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends ConsumerState<BillsScreen> {
  DateTime _currentMonth = DateTime.now();
  int _selectedTabIndex = 0; // 0: All Bills, 1: Upcoming, 2: Paid

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.watch(billsViewModelProvider);
    final summary = viewModel.getSummaryForMonth(_currentMonth);
    final filteredBills = viewModel.getBillsByFilter(
      _selectedTabIndex == 0 ? 'regular' : (_selectedTabIndex == 1 ? 'unpaid' : 'paid'),
    );

    return Scaffold(
      body: Container(
        color: Colors.grey.shade50,
        child: SafeArea(
          child: Column(
            children: [
              // Header with menu and add
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.menu),
                      onPressed: () {
                        // Open drawer
                      },
                    ),
                    const Expanded(
                      child: Center(
                        child: Text(
                          'Bills',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.notifications_outlined),
                      onPressed: () {},
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, color: Color(0xFF4F46E5)),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const NewBillScreen()),
                        );
                      },
                    ),
                  ],
                ),
              ),
              // Month selector
              MonthSelector(
                currentMonth: _currentMonth,
                onPrevious: () {
                  setState(() {
                    _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1);
                  });
                },
                onNext: () {
                  setState(() {
                    _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1);
                  });
                },
              ),
              const SizedBox(height: 12),
              // Summary cards
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildSummaryCard(
                        title: 'Overdue',
                        amount: summary.overdueTotal,
                        count: summary.overdueCount,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildSummaryCard(
                        title: 'This Month',
                        amount: summary.thisMonthTotal,
                        count: summary.thisMonthCount,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Filter tabs
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: FilterTabs(
                  tabs: const ['All Bills', 'Upcoming', 'Paid'],
                  selectedIndex: _selectedTabIndex,
                  onTabSelected: (index) => setState(() => _selectedTabIndex = index),
                ),
              ),
              const SizedBox(height: 12),
              // Bills list
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredBills.length,
                  itemBuilder: (context, index) {
                    final bill = filteredBills[index];
                    return BillCard(
                      bill: bill,
                      onRecordPayment: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RecordPaymentScreen(bill: bill),
                          ),
                        );
                      },
                      onEdit: () {
                        // Navigate to edit bill
                      },
                      onTap: () {
                        // Show details
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const NewBillScreen()),
          );
        },
        backgroundColor: const Color(0xFF4F46E5),
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: BottomNavBar(
        currentIndex: 3, // Assuming Bills tab is index 3
        onTap: (index) {
          // Handle navigation
        },
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required double amount,
    required int count,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                title == 'Overdue' ? Icons.error_outline : Icons.calendar_today,
                color: color,
                size: 20,
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$count ${title == 'Overdue' ? 'Due' : 'Bills'}',
                  style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(color: color.withOpacity(0.8), fontSize: 12),
          ),
          Text(
            '\$${amount.toStringAsFixed(2)}',
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}