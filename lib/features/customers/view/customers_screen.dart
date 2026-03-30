//
//
//
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../../../core/themes/app_theme.dart';
// import '../../fdk/view/dashboard_screen.dart';
// import '../../fdk/view/make_sale_screen.dart';
// import '../../fdk/view/products_services_screen.dart';
// import '../../fdk/widgets/bottom_nav_bar.dart';
// import '../../signup/viewmodel/currency_provider.dart';
// import '../../vendors/view/vendors_screen.dart';
// import '../model/add_customer_model.dart';
// import '../model/customer_model.dart';
// import '../viewmodel/customers_viewmodel.dart';
// import '../widgets/customer_card.dart';
// import 'customer_ledger_screen.dart';
//
//
//
//
//
// class CustomersScreen extends ConsumerStatefulWidget {
//   const CustomersScreen({super.key});
//
//   @override
//   ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
// }
//
// class _CustomersScreenState extends ConsumerState<CustomersScreen> {
//   final _searchController = TextEditingController();
//   String _selectedFilter = 'all';
//
//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }
//
//   void _showAddCustomerModal() {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (ctx) => AddCustomerModal(
//         onCustomerAdded: () {
//           // No need to do anything, provider will update automatically
//         },
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final customers = ref.watch(customersProvider);
//     final filteredCustomers = customers.where((c) {
//       final matchesQuery = c.name.toLowerCase().contains(_searchController.text.toLowerCase()) ||
//           c.phone.toLowerCase().contains(_searchController.text.toLowerCase());
//       if (_selectedFilter == 'all') return matchesQuery;
//       if (_selectedFilter == 'owes-you') return matchesQuery && c.balanceType == BalanceType.owesYou;
//       if (_selectedFilter == 'you-owe') return matchesQuery && c.balanceType == BalanceType.youOwe;
//       return matchesQuery;
//     }).toList();
//
//     return Scaffold(
//       body: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [Color(0xFFEFF6FF), Color(0xFFE0E7FF)],
//           ),
//         ),
//         child: SafeArea(
//           child: Column(
//             children: [
//               // Header
//               Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Row(
//                   children: [
//                     IconButton(
//                       onPressed: () => Navigator.pop(context),
//                       icon: Container(
//                         width: 40,
//                         height: 40,
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.8),
//                           shape: BoxShape.circle,
//                         ),
//                         child: const Icon(Icons.arrow_back, size: 18),
//                       ),
//                     ),
//                     const Expanded(
//                       child: Center(
//                         child: Text(
//                           'Customers',
//                           style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
//                         ),
//                       ),
//                     ),
//                     IconButton(
//                       onPressed: _showAddCustomerModal,
//                       icon: Container(
//                         width: 40,
//                         height: 40,
//                         decoration: BoxDecoration(
//                           gradient: AppTheme.primaryGradient,
//                           shape: BoxShape.circle,
//                         ),
//                         child: const Icon(Icons.add, size: 18, color: Colors.white),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               // Search
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 16),
//                 child: TextField(
//                   controller: _searchController,
//                   onChanged: (_) => setState(() {}),
//                   decoration: InputDecoration(
//                     hintText: 'Search customers...',
//                     prefixIcon: const Icon(Icons.search, size: 20),
//                     filled: true,
//                     fillColor: Colors.white.withOpacity(0.8),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(16),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 12),
//               // Filter tabs
//               Container(
//                 margin: const EdgeInsets.symmetric(horizontal: 16),
//                 padding: const EdgeInsets.all(4),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.6),
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 child: Row(
//                   children: [
//                     _buildFilterTab('All', 'all'),
//                     _buildFilterTab('Owes You', 'owes-you'),
//                     _buildFilterTab('You Owe', 'you-owe'),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 12),
//               // Customers list
//               Expanded(
//                 child: ListView.builder(
//                   padding: const EdgeInsets.symmetric(horizontal: 16),
//                   itemCount: filteredCustomers.length,
//                   itemBuilder: (context, index) {
//                     final customer = filteredCustomers[index];
//                     return CustomerCard(
//                       customer: customer,
//                       onTap: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => CustomerLedgerScreen(customer: customer),
//                           ),
//                         );
//                       },
//                     );
//                   },
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//       bottomNavigationBar: BottomNavBar(
//         currentIndex: 1,
//         onTap: (index) {
//           if (index == 5) return;
//           switch (index) {
//             case 0:
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(builder: (_) => const DashboardScreen()),
//               );
//               break;
//             case 1:
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(builder: (_) => const CustomersScreen()),
//               );
//               break;
//             case 2:
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(builder: (_) => const VendorsScreen()),
//               );
//               break;
//             case 3:
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(builder: (_) => const ProductsServicesScreen()),
//               );
//               break;
//             case 4:
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(builder: (_) => const MakeSaleScreen()),
//               );
//               break;
//           }
//         },
//       ),
//     );
//   }
//
//   Widget _buildFilterTab(String label, String filterValue) {
//     final isSelected = _selectedFilter == filterValue;
//     return Expanded(
//       child: GestureDetector(
//         onTap: () {
//           setState(() {
//             _selectedFilter = filterValue;
//           });
//         },
//         child: Container(
//           padding: const EdgeInsets.symmetric(vertical: 8),
//           decoration: BoxDecoration(
//             color: isSelected ? AppTheme.primaryBlue : Colors.transparent,
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: Text(
//             label,
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               color: isSelected ? Colors.white : Colors.grey.shade700,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// // AddCustomerModal (updated to use currency symbol)
// class AddCustomerModal extends ConsumerStatefulWidget {
//   final VoidCallback onCustomerAdded;
//   const AddCustomerModal({super.key, required this.onCustomerAdded});
//
//   @override
//   ConsumerState<AddCustomerModal> createState() => _AddCustomerModalState();
// }
//
// class _AddCustomerModalState extends ConsumerState<AddCustomerModal> {
//   final _nameController = TextEditingController();
//   final _phoneController = TextEditingController();
//   final _balanceController = TextEditingController();
//   BalanceType _selectedBalanceType = BalanceType.owesYou;
//
//   @override
//   Widget build(BuildContext context) {
//     final symbolAsync = ref.watch(currencySymbolProvider);
//     final size = MediaQuery.of(context).size;
//
//     return Container(
//       height: size.height * 0.8, // similar to max-h-[70vh]
//       decoration: const BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//       ),
//       child: Column(
//         children: [
//           // Header
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//             decoration: BoxDecoration(
//               border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text(
//                   'Add Customer',
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
//                 ),
//                 GestureDetector(
//                   onTap: () => Navigator.pop(context),
//                   child: Container(
//                     width: 32,
//                     height: 32,
//                     decoration: BoxDecoration(
//                       color: Colors.grey.shade100,
//                       shape: BoxShape.circle,
//                     ),
//                     child: const Icon(Icons.close, size: 16, color: Colors.grey),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           // Scrollable content
//           Expanded(
//             child: ListView(
//               padding: const EdgeInsets.all(16),
//               children: [
//                 // Add from Contacts
//                 Container(
//                   width: double.infinity,
//                   decoration: BoxDecoration(
//                     gradient: const LinearGradient(
//                       colors: [Color(0xFF3B82F6), Color(0xFF4F46E5)],
//                       begin: Alignment.centerLeft,
//                       end: Alignment.centerRight,
//                     ),
//                     borderRadius: BorderRadius.circular(16),
//                   ),
//                   child: TextButton.icon(
//                     onPressed: () {
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         const SnackBar(content: Text('Contacts picker not implemented')),
//                       );
//                     },
//                     icon: const Icon(Icons.contact_phone, color: Colors.white, size: 20),
//                     label: const Text(
//                       'Add from Contacts',
//                       style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
//                     ),
//                     style: TextButton.styleFrom(
//                       padding: const EdgeInsets.symmetric(vertical: 12),
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//                 // OR divider
//                 Row(
//                   children: [
//                     Expanded(child: Divider(color: Colors.grey.shade300)),
//                     Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 12),
//                       child: Text(
//                         'OR',
//                         style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
//                       ),
//                     ),
//                     Expanded(child: Divider(color: Colors.grey.shade300)),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 // Customer Name
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Customer Name',
//                       style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
//                     ),
//                     const SizedBox(height: 8),
//                     TextField(
//                       controller: _nameController,
//                       decoration: InputDecoration(
//                         hintText: 'Enter customer name',
//                         filled: true,
//                         fillColor: Colors.grey.shade50,
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: BorderSide(color: Colors.grey.shade200),
//                         ),
//                         enabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: BorderSide(color: Colors.grey.shade200),
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
//                         ),
//                         contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 // Phone Number
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Phone Number',
//                       style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
//                     ),
//                     const SizedBox(height: 8),
//                     TextField(
//                       controller: _phoneController,
//                       keyboardType: TextInputType.phone,
//                       decoration: InputDecoration(
//                         hintText: '+92 3XXXXXXXX',
//                         filled: true,
//                         fillColor: Colors.grey.shade50,
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: BorderSide(color: Colors.grey.shade200),
//                         ),
//                         enabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: BorderSide(color: Colors.grey.shade200),
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
//                         ),
//                         contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 // Opening Balance
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Opening Balance',
//                       style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
//                     ),
//                     const SizedBox(height: 8),
//                     symbolAsync.when(
//                       data: (symbol) => TextField(
//                         controller: _balanceController,
//                         keyboardType: TextInputType.number,
//                         decoration: InputDecoration(
//                           prefixIcon: Padding(
//                             padding: const EdgeInsets.all(12),
//                             child: Text(symbol, style: const TextStyle(color: Colors.grey)),
//                           ),
//                           hintText: '0',
//                           filled: true,
//                           fillColor: Colors.grey.shade50,
//                           border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(12),
//                             borderSide: BorderSide(color: Colors.grey.shade200),
//                           ),
//                           enabledBorder: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(12),
//                             borderSide: BorderSide(color: Colors.grey.shade200),
//                           ),
//                           focusedBorder: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(12),
//                             borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
//                           ),
//                           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//                         ),
//                       ),
//                       loading: () => const SizedBox(
//                         height: 48,
//                         child: Center(child: CircularProgressIndicator(strokeWidth: 1)),
//                       ),
//                       error: (_, __) => TextField(
//                         controller: _balanceController,
//                         keyboardType: TextInputType.number,
//                         decoration: InputDecoration(
//                           prefixIcon: const Padding(
//                             padding: EdgeInsets.all(12),
//                             child: Text('₹', style: TextStyle(color: Colors.grey)),
//                           ),
//                           hintText: '0',
//                           filled: true,
//                           fillColor: Colors.grey.shade50,
//                           border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(12),
//                             borderSide: BorderSide(color: Colors.grey.shade200),
//                           ),
//                           enabledBorder: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(12),
//                             borderSide: BorderSide(color: Colors.grey.shade200),
//                           ),
//                           focusedBorder: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(12),
//                             borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
//                           ),
//                           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 // Balance Type
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Balance Type',
//                       style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
//                     ),
//                     const SizedBox(height: 8),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: _buildBalanceTypeButton(
//                             label: 'Owes You',
//                             type: BalanceType.owesYou,
//                             color: Colors.green,
//                             icon: Icons.arrow_downward,
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: _buildBalanceTypeButton(
//                             label: 'You Owe',
//                             type: BalanceType.youOwe,
//                             color: Colors.red,
//                             icon: Icons.arrow_upward,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 24),
//                 // Save Button
//                 Container(
//                   width: double.infinity,
//                   decoration: BoxDecoration(
//                     gradient: const LinearGradient(
//                       colors: [Color(0xFF3B82F6), Color(0xFF4F46E5)],
//                       begin: Alignment.centerLeft,
//                       end: Alignment.centerRight,
//                     ),
//                     borderRadius: BorderRadius.circular(16),
//                   ),
//                   child: TextButton(
//                     onPressed: _saveCustomer,
//                     style: TextButton.styleFrom(
//                       padding: const EdgeInsets.symmetric(vertical: 14),
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//                     ),
//                     child: const Text(
//                       'Save Customer',
//                       style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildBalanceTypeButton({
//     required String label,
//     required BalanceType type,
//     required Color color,
//     required IconData icon,
//   }) {
//     final isSelected = _selectedBalanceType == type;
//     return GestureDetector(
//       onTap: () => setState(() => _selectedBalanceType = type),
//       child: Container(
//         padding: const EdgeInsets.symmetric(vertical: 12),
//         decoration: BoxDecoration(
//           color: isSelected ? color.withOpacity(0.1) : Colors.white,
//           border: Border.all(
//             color: isSelected ? color : Colors.grey.shade300,
//             width: 2,
//           ),
//           borderRadius: BorderRadius.circular(12),
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(icon, color: isSelected ? color : Colors.grey, size: 16),
//             const SizedBox(width: 8),
//             Text(
//               label,
//               style: TextStyle(
//                 color: isSelected ? color : Colors.grey,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   void _saveCustomer() {
//     if (_nameController.text.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please enter customer name')),
//       );
//       return;
//     }
//     final balance = double.tryParse(_balanceController.text) ?? 0;
//     final model = AddCustomerModel(
//       name: _nameController.text,
//       phone: _phoneController.text,
//       openingBalance: balance,
//       balanceType: _selectedBalanceType,
//     );
//     final notifier = ref.read(customersProvider.notifier);
//     notifier.addCustomer(model);
//     Navigator.pop(context);
//     widget.onCustomerAdded();
//   }
// }
//
//



import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_contacts_service/flutter_contacts_service.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/themes/app_theme.dart';
import '../../fdk/view/dashboard_screen.dart';
import '../../fdk/view/make_sale_screen.dart';
import '../../fdk/view/products_services_screen.dart';
import '../../fdk/widgets/bottom_nav_bar.dart';
import '../../signup/viewmodel/currency_provider.dart';
import '../../vendors/view/vendors_screen.dart';
import '../model/add_customer_model.dart';
import '../model/customer_model.dart';
import '../viewmodel/customers_viewmodel.dart';
import '../widgets/customer_card.dart';
import 'customer_ledger_screen.dart';

class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  final _searchController = TextEditingController();
  String _selectedFilter = 'all';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddCustomerModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => AddCustomerModal(
        onCustomerAdded: () {
          // No need to do anything, provider will update automatically
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final customers = ref.watch(customersProvider);
    final filteredCustomers = customers.where((c) {
      final matchesQuery = c.name.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          c.phone.toLowerCase().contains(_searchController.text.toLowerCase());
      if (_selectedFilter == 'all') return matchesQuery;
      if (_selectedFilter == 'owes-you') return matchesQuery && c.balanceType == BalanceType.owesYou;
      if (_selectedFilter == 'you-owe') return matchesQuery && c.balanceType == BalanceType.youOwe;
      return matchesQuery;
    }).toList();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEFF6FF), Color(0xFFE0E7FF)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.8),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.arrow_back, size: 18),
                      ),
                    ),
                    const Expanded(
                      child: Center(
                        child: Text(
                          'Customers',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _showAddCustomerModal,
                      icon: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.add, size: 18, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              // Search
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search customers...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Filter tabs
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    _buildFilterTab('All', 'all'),
                    _buildFilterTab('وصول کرنے ہیں', 'owes-you'),
                    _buildFilterTab('ادا کرنے ہیں / Advance', 'you-owe'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Customers list
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredCustomers.length,
                  itemBuilder: (context, index) {
                    final customer = filteredCustomers[index];
                    return CustomerCard(
                      customer: customer,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CustomerLedgerScreen(customer: customer),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: 1,
        onTap: (index) {
          if (index == 5) return;
          switch (index) {
            case 0:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const DashboardScreen()),
              );
              break;
            case 1:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const CustomersScreen()),
              );
              break;
            case 2:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const VendorsScreen()),
              );
              break;
            case 3:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const ProductsServicesScreen()),
              );
              break;
            case 4:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const MakeSaleScreen()),
              );
              break;
          }
        },
      ),
    );
  }

  Widget _buildFilterTab(String label, String filterValue) {
    final isSelected = _selectedFilter == filterValue;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedFilter = filterValue;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

// AddCustomerModal (updated to use flutter_contacts_service)
// AddCustomerModal (updated to use flutter_contacts_service correctly)
class AddCustomerModal extends ConsumerStatefulWidget {
  final VoidCallback onCustomerAdded;
  const AddCustomerModal({super.key, required this.onCustomerAdded});

  @override
  ConsumerState<AddCustomerModal> createState() => _AddCustomerModalState();
}

class _AddCustomerModalState extends ConsumerState<AddCustomerModal> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _balanceController = TextEditingController();
  BalanceType _selectedBalanceType = BalanceType.owesYou;

  Future<void> _pickContact() async {
    // Request permission
    PermissionStatus status = await Permission.contacts.request();
    if (!status.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Contacts permission denied')),
        );
      }
      return;
    }

    try {
      // Open device contact picker (returns ContactInfo? on selection, null if canceled)
      final ContactInfo? contact = await FlutterContactsService.openDeviceContactPicker();
      if (contact != null && mounted) {
        // Set name
        if (contact.displayName != null && contact.displayName!.isNotEmpty) {
          _nameController.text = contact.displayName!;
        }
        // Set first phone number (if available)
        if (contact.phones != null && contact.phones!.isNotEmpty) {
          // Assuming Phone object has a 'value' field. Adjust if different.
          _phoneController.text = contact.phones!.first.value ?? '';
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking contact: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final symbolAsync = ref.watch(currencySymbolProvider);
    final size = MediaQuery.of(context).size;

    return Container(
      height: size.height * 0.8,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Add Customer',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, size: 16, color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
          // Scrollable content
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Add from Contacts button
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF3B82F6), Color(0xFF4F46E5)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: TextButton.icon(
                    onPressed: _pickContact,
                    icon: const Icon(Icons.contact_phone, color: Colors.white, size: 20),
                    label: const Text(
                      'Add from Contacts',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // OR divider
                Row(
                  children: [
                    Expanded(child: Divider(color: Colors.grey.shade300)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'OR',
                        style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                      ),
                    ),
                    Expanded(child: Divider(color: Colors.grey.shade300)),
                  ],
                ),
                const SizedBox(height: 16),
                // Customer Name
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Customer Name',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        hintText: 'Enter customer name',
                        filled: true,
                        fillColor: Colors.grey.shade50,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Phone Number
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Phone Number',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        hintText: '+92 3XXXXXXXX',
                        filled: true,
                        fillColor: Colors.grey.shade50,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Opening Balance
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Opening Balance',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    symbolAsync.when(
                      data: (symbol) => TextField(
                        controller: _balanceController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          prefixIcon: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(symbol, style: const TextStyle(color: Colors.grey)),
                          ),
                          hintText: '0',
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade200),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade200),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                      ),
                      loading: () => const SizedBox(
                        height: 48,
                        child: Center(child: CircularProgressIndicator(strokeWidth: 1)),
                      ),
                      error: (_, __) => TextField(
                        controller: _balanceController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          prefixIcon: const Padding(
                            padding: EdgeInsets.all(12),
                            child: Text('₹', style: TextStyle(color: Colors.grey)),
                          ),
                          hintText: '0',
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade200),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade200),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Balance Type
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Balance Type',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    // In _AddCustomerModalState build method, inside Balance Type row:
                    Row(
                      children: [
                        Expanded(
                          child: _buildBalanceTypeButton(
                            label: 'وصول کرنے ہیں',
                            type: BalanceType.owesYou,
                            color: Colors.green,
                            icon: Icons.arrow_downward,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildBalanceTypeButton(
                            label: 'ادا کرنے ہیں / Advance',
                            type: BalanceType.youOwe,
                            color: Colors.red,
                            icon: Icons.arrow_upward,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Save Button
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF3B82F6), Color(0xFF4F46E5)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: TextButton(
                    onPressed: _saveCustomer,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text(
                      'Save Customer',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceTypeButton({
    required String label,
    required BalanceType type,
    required Color color,
    required IconData icon,
  }) {
    final isSelected = _selectedBalanceType == type;
    return GestureDetector(
      onTap: () => setState(() => _selectedBalanceType = type),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.white,
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade300,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? color : Colors.grey, size: 16),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? color : Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveCustomer() {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter customer name')),
      );
      return;
    }
    final balance = double.tryParse(_balanceController.text) ?? 0;
    final model = AddCustomerModel(
      name: _nameController.text,
      phone: _phoneController.text,
      openingBalance: balance,
      balanceType: _selectedBalanceType,
    );
    final notifier = ref.read(customersProvider.notifier);
    notifier.addCustomer(model);
    Navigator.pop(context);
    widget.onCustomerAdded();
  }
}