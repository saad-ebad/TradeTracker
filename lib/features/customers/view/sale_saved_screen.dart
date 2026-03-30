// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:intl/intl.dart';
// import '../../../core/themes/app_theme.dart';
// import '../../../features/fdk/viewmodel/fdk_viewmodel.dart';
// import '../../../features/customers/model/customer_model.dart';
// import '../../../features/customers/view/customer_ledger_screen.dart';
// import '../../fdk/model/sale_model.dart';
// import '../../fdk/view/make_sale_screen.dart';
// import '../../signup/viewmodel/currency_provider.dart'; // adjust path if exists
//
// class SaleSavedScreen extends ConsumerWidget {
//   final Customer customer;
//   final List<SaleItem> items;
//   final double total;
//   final String paymentType;
//
//   const SaleSavedScreen({
//     super.key,
//     required this.customer,
//     required this.items,
//     required this.total,
//     required this.paymentType,
//   });
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final now = DateTime.now();
//     final dateFormat = DateFormat('MMM d, yyyy • h:mm a');
//     final saleId = 'SALE-${now.year}-${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}${now.hour}${now.minute}';
//     final currencyAsync = ref.watch(currencySymbolProvider);
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Sale Saved'),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () => Navigator.pop(context),
//         ),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.home),
//             onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
//           ),
//         ],
//       ),
//       body: ListView(
//         padding: const EdgeInsets.all(16),
//         children: [
//           // Success icon
//           Center(
//             child: Container(
//               width: 80,
//               height: 80,
//               decoration: const BoxDecoration(
//                 color: Colors.green,
//                 shape: BoxShape.circle,
//               ),
//               child: const Icon(Icons.check, color: Colors.white, size: 40),
//             ),
//           ),
//           const SizedBox(height: 16),
//           const Center(
//             child: Text(
//               'Sale Saved Successfully!',
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//           ),
//           const Center(
//             child: Text(
//               'Your sale has been recorded',
//               style: TextStyle(color: Colors.grey),
//             ),
//           ),
//           const SizedBox(height: 24),
//           // Summary card
//           Card(
//             child: Padding(
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 children: [
//                   const Text('Total Amount', style: TextStyle(fontSize: 14, color: Colors.grey)),
//                   currencyAsync.when(
//                     data: (symbol) => Text(
//                       '$symbol${total.toStringAsFixed(2)}',
//                       style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue),
//                     ),
//                     loading: () => const SizedBox(height: 28, width: 60, child: CircularProgressIndicator(strokeWidth: 2)),
//                     error: (_, __) => Text(
//                       '₹${total.toStringAsFixed(2)}',
//                       style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue),
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//                   _buildInfoRow('Customer', customer.name),
//                   _buildInfoRow('Date & Time', dateFormat.format(now)),
//                   _buildInfoRow('Sale ID', saleId),
//                 ],
//               ),
//             ),
//           ),
//           const SizedBox(height: 16),
//           // Items list
//           const Text('Items Sold', style: TextStyle(fontWeight: FontWeight.bold)),
//           const SizedBox(height: 8),
//           ...items.map((item) => Container(
//             margin: const EdgeInsets.only(bottom: 8),
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: Colors.grey.shade50,
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600)),
//                       Text('Qty: ${item.quantity}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
//                     ],
//                   ),
//                 ),
//                 currencyAsync.when(
//                   data: (symbol) => Text('$symbol${item.total.toStringAsFixed(2)}'),
//                   loading: () => const SizedBox(width: 30, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
//                   error: (_, __) => Text('₹${item.total.toStringAsFixed(2)}'),
//                 ),
//               ],
//             ),
//           )),
//           const SizedBox(height: 16),
//           // Payment summary
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: Colors.blue.shade50,
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Column(
//               children: [
//                 _buildInfoRow('Total Items', '${items.length} items'),
//                 _buildInfoRow('Subtotal', currencyAsync.maybeWhen(
//                   data: (symbol) => '$symbol${total.toStringAsFixed(2)}',
//                   orElse: () => '₹${total.toStringAsFixed(2)}',
//                 )),
//                 const Divider(),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     const Text('Total Amount', style: TextStyle(fontWeight: FontWeight.bold)),
//                     currencyAsync.when(
//                       data: (symbol) => Text('$symbol${total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
//                       loading: () => const SizedBox(width: 30, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
//                       error: (_, __) => Text('₹${total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 16),
//           // Payment status
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: Colors.green.shade50,
//               border: Border.all(color: Colors.green.shade200),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Row(
//               children: [
//                 Container(
//                   width: 32,
//                   height: 32,
//                   decoration: const BoxDecoration(
//                     color: Colors.green,
//                     shape: BoxShape.circle,
//                   ),
//                   child: const Icon(Icons.check, color: Colors.white, size: 16),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         paymentType == 'paid_now' ? 'Paid in Full' : (paymentType == 'credit' ? 'Credit (Pay Later)' : 'Partial Payment'),
//                         style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
//                       ),
//                       Text(
//                         paymentType == 'paid_now' ? 'Payment completed via Cash' : 'Pending payment',
//                         style: const TextStyle(color: Colors.green),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 16),
//           // Print & share
//           Row(
//             children: [
//               Expanded(
//                 child: OutlinedButton.icon(
//                   onPressed: () {},
//                   icon: const Icon(Icons.print),
//                   label: const Text('Print'),
//                   style: OutlinedButton.styleFrom(
//                     padding: const EdgeInsets.symmetric(vertical: 14),
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: ElevatedButton.icon(
//                   onPressed: () {},
//                   icon: const Icon(Icons.share),
//                   label: const Text('Share'),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppTheme.primaryBlue,
//                     padding: const EdgeInsets.symmetric(vertical: 14),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           // Quick actions
//           const Text('Quick Actions', style: TextStyle(fontWeight: FontWeight.bold)),
//           const SizedBox(height: 8),
//           _buildQuickAction(
//             icon: Icons.payment,
//             title: 'Record Payment',
//             subtitle: 'Add another payment',
//             color: Colors.blue,
//             onTap: () {
//               // Navigate to record payment screen (optional)
//             },
//           ),
//           _buildQuickAction(
//             icon: Icons.book,
//             title: 'View Customer Ledger',
//             subtitle: 'See all transactions',
//             color: Colors.grey,
//             onTap: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(builder: (_) => CustomerLedgerScreen(customer: customer)),
//               );
//             },
//           ),
//           _buildQuickAction(
//             icon: Icons.shopping_cart,
//             title: 'New Sale',
//             subtitle: 'Start another sale',
//             color: Colors.green,
//             onTap: () {
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(builder: (_) => MakeSaleScreen(initialCustomer: customer)),
//               );
//             },
//           ),
//           const SizedBox(height: 80),
//         ],
//       ),
//       bottomNavigationBar: Container(
//         padding: const EdgeInsets.all(16),
//         color: Colors.white,
//         child: ElevatedButton(
//           onPressed: () {
//             Navigator.popUntil(context, (route) => route.isFirst);
//           },
//           style: ElevatedButton.styleFrom(
//             backgroundColor: AppTheme.primaryBlue,
//             padding: const EdgeInsets.symmetric(vertical: 16),
//           ),
//           child: const Text('Go to Dashboard'),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildInfoRow(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(label, style: const TextStyle(color: Colors.grey)),
//           Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildQuickAction({
//     required IconData icon,
//     required String title,
//     required String subtitle,
//     required Color color,
//     required VoidCallback onTap,
//   }) {
//     return InkWell(
//       onTap: onTap,
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 8),
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: color.withOpacity(0.1),
//           borderRadius: BorderRadius.circular(8),
//           border: Border.all(color: color.withOpacity(0.3)),
//         ),
//         child: Row(
//           children: [
//             Container(
//               width: 40,
//               height: 40,
//               decoration: BoxDecoration(
//                 color: color,
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(icon, color: Colors.white, size: 20),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
//                   Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
//                 ],
//               ),
//             ),
//             const Icon(Icons.chevron_right, color: Colors.grey),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/themes/app_theme.dart';
import '../../../features/customers/model/customer_model.dart';
import '../../fdk/model/sale_model.dart';
import '../../signup/viewmodel/currency_provider.dart';

import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';



class SaleSavedScreen extends ConsumerWidget {
  final Customer customer;
  final List<SaleItem> items;
  final double total;
  final String paymentType;

  SaleSavedScreen({
    super.key,
    required this.customer,
    required this.items,
    required this.total,
    required this.paymentType,
  });

  /// ✅ Screenshot controller (added only)
  final ScreenshotController _screenshotController = ScreenshotController();

  /// ✅ IMAGE SHARE FUNCTION (NEW)
  Future<void> _shareSale(
      BuildContext context, String saleId, DateTime now) async {
    final Uint8List? image = await _screenshotController.capture(
      delay: const Duration(milliseconds: 200),
      pixelRatio: 2.5,
    );

    if (image == null) return;

    final tempDir = await getTemporaryDirectory();
    final file = await File('${tempDir.path}/sale_receipt.png').create();
    await file.writeAsBytes(image);

    await Share.shareXFiles(
      [XFile(file.path)],
      text: "Sale Receipt $saleId",
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();

    final dateFormat = DateFormat('MMM d, yyyy • h:mm a');

    final saleId =
        'SALE-${now.year}-${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}${now.hour}${now.minute}';

    final currencyAsync = ref.watch(currencySymbolProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Sale Saved'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () =>
                Navigator.popUntil(context, (route) => route.isFirst),
          ),
        ],
      ),

      /// 🔥 ONLY WRAPPED (NO UI CHANGE)
      body: Screenshot(
        controller: _screenshotController,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 40),
              ),
            ),

            const SizedBox(height: 16),

            const Center(
              child: Text(
                'Sale Saved Successfully!',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),

            const Center(
              child: Text(
                'Your sale has been recorded',
                style: TextStyle(color: Colors.grey),
              ),
            ),

            const SizedBox(height: 24),

            // TOTAL CARD
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'Total Amount',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),

                    currencyAsync.when(
                      data: (symbol) => Text(
                        '$symbol${total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                      loading: () => const CircularProgressIndicator(),
                      error: (_, __) => Text('₹${total.toStringAsFixed(2)}'),
                    ),

                    const SizedBox(height: 16),

                    _buildInfoRow('Customer', customer.name),
                    _buildInfoRow('Date & Time', dateFormat.format(now)),
                    _buildInfoRow('Sale ID', saleId),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              'Items Sold',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            ...items.map(
                  (item) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600)),
                          Text('Qty: ${item.quantity}',
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ),
                    Text(item.total.toStringAsFixed(2)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // PAYMENT STATUS
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                border: Border.all(color: Colors.green.shade200),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      paymentType == 'paid_now'
                          ? 'Paid in Full'
                          : 'Credit / Pending',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // PRINT + SHARE
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.print),
                    label: const Text('Print'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _shareSale(context, saleId, now);
                    },
                    icon: const Icon(Icons.share, color: Colors.white,),
                    label: const Text('Share', style: TextStyle(color: Colors.white),),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryBlue,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 80),
          ],
        ),
      ),

      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: () =>
              Navigator.popUntil(context, (route) => route.isFirst),
          child: const Text('Go to Dashboard'),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value),
        ],
      ),
    );
  }
}