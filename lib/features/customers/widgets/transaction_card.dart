// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import '../model/transaction_model.dart';
//
// class TransactionCard extends StatelessWidget {
//   final Transaction transaction;
//   final VoidCallback onTap;
//
//   const TransactionCard({
//     super.key,
//     required this.transaction,
//     required this.onTap,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final timeFormat = DateFormat('h:mm a');
//     final dateFormat = DateFormat('MMM d, yyyy');
//     final isToday = DateTime.now().difference(transaction.dateTime).inDays == 0;
//     final timeOrDate = isToday ? timeFormat.format(transaction.dateTime) : dateFormat.format(transaction.dateTime);
//
//     return InkWell(
//       onTap: onTap,
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 12),
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: Colors.white.withOpacity(0.8),
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(color: Colors.grey.shade100),
//         ),
//         child: Column(
//           children: [
//             Row(
//               children: [
//                 Container(
//                   width: 40,
//                   height: 40,
//                   decoration: BoxDecoration(
//                     color: transaction.amountColor.withOpacity(0.1),
//                     shape: BoxShape.circle,
//                   ),
//                   child: Icon(
//                     transaction.icon,
//                     color: transaction.amountColor,
//                     size: 20,
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         transaction.title,
//                         style: const TextStyle(fontWeight: FontWeight.w600),
//                       ),
//                       Text(
//                         timeOrDate,
//                         style: const TextStyle(fontSize: 12, color: Colors.grey),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Text(
//                   '${transaction.type == TransactionType.sale ? '+' : '-'}₹${transaction.amount.toStringAsFixed(0)}',
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                     color: transaction.amountColor,
//                   ),
//                 ),
//               ],
//             ),
//             if (transaction.items != null) ...[
//               const SizedBox(height: 8),
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: Colors.grey.shade50,
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       transaction.items!,
//                       style: const TextStyle(fontSize: 13),
//                     ),
//                     const SizedBox(height: 4),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         const Text(
//                           'Running Balance:',
//                           style: TextStyle(fontSize: 12, color: Colors.grey),
//                         ),
//                         Text(
//                           '₹${transaction.runningBalance.toStringAsFixed(0)}',
//                           style: TextStyle(
//                             fontSize: 12,
//                             fontWeight: FontWeight.w600,
//                             color: transaction.runningBalance >= 0 ? Colors.green : Colors.red,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import '../../../core/themes/app_theme.dart';
import '../model/transaction_model.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../core/themes/app_theme.dart';
import '../model/transaction_model.dart';

import 'dart:convert';
import 'package:flutter/material.dart';
import '../model/transaction_model.dart';

import 'dart:convert';
import 'package:flutter/material.dart';

import 'dart:convert';
import 'package:flutter/material.dart';

import 'dart:convert';
import 'package:flutter/material.dart';
import '../model/transaction_model.dart';

class TransactionCard extends StatelessWidget {
  final TransactionItem transaction;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onReturn;
  final VoidCallback? onShowDetails;
  final String currencySymbol; // <-- new required parameter

  const TransactionCard({
    super.key,
    required this.transaction,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    this.onReturn,
    this.onShowDetails,
    required this.currencySymbol, // <-- added
  });

  String _getItemsSummary() {
    try {
      final items = jsonDecode(transaction.items) as List;
      if (items.isEmpty) return 'No items';
      if (items.length == 1) {
        final item = items.first;
        return '${item['name']} x${item['quantity']}';
      }
      return '${items.length} items';
    } catch (e) {
      return transaction.items.isNotEmpty ? transaction.items : '';
    }
  }

  String _formatDate() {
    final d = transaction.dateTime;
    return '${d.day}/${d.month}/${d.year} ${d.hour}:${d.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final isSale = transaction.type == TransactionType.sale;
    final isPayment = transaction.type == TransactionType.payment;

    final iconColor =
    isSale ? Colors.green : (isPayment ? Colors.orange : Colors.red);

    final iconData = isSale
        ? Icons.shopping_cart
        : (isPayment ? Icons.payment : Icons.assignment_return);

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                /// 🔹 ICON
                CircleAvatar(
                  radius: 22,
                  backgroundColor: iconColor.withOpacity(0.1),
                  child: Icon(iconData, color: iconColor, size: 20),
                ),

                const SizedBox(width: 12),

                /// 🔹 LEFT CONTENT (FLEXIBLE)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// TITLE
                      Text(
                        transaction.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),

                      const SizedBox(height: 4),

                      /// DATE
                      Text(
                        _formatDate(),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),

                      const SizedBox(height: 4),

                      /// ITEMS
                      if (transaction.items.isNotEmpty)
                        Text(
                          _getItemsSummary(),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),

                      const Spacer(),

                      /// PAYMENT METHOD (BOTTOM LEFT)
                      if (transaction.paymentMethod != null)
                        Text(
                          'Paid via: ${transaction.paymentMethod}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(width: 10),

                /// 🔹 RIGHT SIDE (FIXED ALIGNMENT)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    /// AMOUNT (TOP)
                    Text(
                      '$currencySymbol${transaction.amount.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: iconColor,
                      ),
                    ),

                    const SizedBox(height: 2),

                    /// BALANCE
                    Text(
                      '$currencySymbol${transaction.runningBalance.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),

                    const Spacer(),

                    /// ACTIONS (BOTTOM RIGHT FIXED)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: _buildActions(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 🔹 ACTIONS
  List<Widget> _buildActions() {
    final isSale = transaction.type == TransactionType.sale;

    return [
      if (isSale && onShowDetails != null)
        _icon(Icons.visibility, Colors.blue, onShowDetails),

      // if (isSale && onReturn != null)
      //   _icon(Icons.eighteen_mp, Colors.blue, onReturn),

      // _icon(Icons.edit, Colors.grey, onEdit),
      _icon(Icons.delete, Colors.red, onDelete),
    ];
  }

  Widget _icon(IconData icon, Color color, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}