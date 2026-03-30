// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
//
// import '../model/vendor_transaction_model.dart';
//
// class VendorTransactionCard extends StatelessWidget {
//   final VendorTransaction transaction;
//   final VoidCallback onTap;
//
//   const VendorTransactionCard({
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
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: Colors.grey.shade200),
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Container(
//                   width: 36,
//                   height: 36,
//                   decoration: BoxDecoration(
//                     color: transaction.amountColor.withOpacity(0.1),
//                     shape: BoxShape.circle,
//                   ),
//                   child: Icon(
//                     transaction.icon,
//                     color: transaction.amountColor,
//                     size: 16,
//                   ),
//                 ),
//                 const SizedBox(width: 10),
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
//                   '${transaction.prefix}₹${transaction.amount.toStringAsFixed(2)}',
//                   style: TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.bold,
//                     color: transaction.amountColor,
//                   ),
//                 ),
//               ],
//             ),
//             if (transaction.description != null) ...[
//               const SizedBox(height: 8),
//               Text(
//                 transaction.description!,
//                 style: const TextStyle(fontSize: 13, color: Colors.grey),
//               ),
//               const SizedBox(height: 4),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   const Text('Running Balance:',
//                       style: TextStyle(fontSize: 12, color: Colors.grey)),
//                   Text(
//                     '₹${transaction.runningBalance.toStringAsFixed(2)}',
//                     style: TextStyle(
//                       fontSize: 12,
//                       fontWeight: FontWeight.w600,
//                       color: transaction.runningBalance >= 0 ? Colors.red : Colors.green,
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../model/vendor_transaction_model.dart';

/*
class VendorTransactionCard extends StatelessWidget {
  final VendorTransaction transaction;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final String currencySymbol;

  const VendorTransactionCard({
    super.key,
    required this.transaction,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    required this.currencySymbol,
  });

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('h:mm a');
    final dateFormat = DateFormat('MMM d, yyyy');
    final isToday = DateTime.now().difference(transaction.dateTime).inDays == 0;
    final timeOrDate = isToday
        ? timeFormat.format(transaction.dateTime)
        : dateFormat.format(transaction.dateTime);

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: transaction.amountColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  transaction.icon,
                  color: transaction.amountColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 15),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      timeOrDate,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    if (transaction.description != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        transaction.description!,
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      'Running: $currencySymbol${transaction.runningBalance.toStringAsFixed(2)}',
                      style: const TextStyle(
                          fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),

              // Amount and Actions
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${transaction.prefix}$currencySymbol${transaction.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: transaction.amountColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // _icon(Icons.edit, Colors.grey, onEdit),
                      const SizedBox(width: 4),
                      _icon(Icons.delete, Colors.red, onDelete),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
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
}*/


class VendorTransactionCard extends StatelessWidget {
  final VendorTransaction transaction;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final String currencySymbol;

  const VendorTransactionCard({
    super.key,
    required this.transaction,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    required this.currencySymbol,
  });

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('h:mm a');
    final dateFormat = DateFormat('MMM d, yyyy');

    final isToday =
        DateTime.now().difference(transaction.dateTime).inDays == 0;

    final timeOrDate = isToday
        ? timeFormat.format(transaction.dateTime)
        : dateFormat.format(transaction.dateTime);

    // ✅ NET BALANCE LOGIC
    final balance = transaction.runningBalance;
    final isYouOwe = balance >= 0;
    final displayAmount = balance.abs();

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // ICON
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: transaction.amountColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  transaction.icon,
                  color: transaction.amountColor,
                  size: 20,
                ),
              ),

              const SizedBox(width: 12),

              // CONTENT
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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

                    Text(
                      timeOrDate,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),

                    if (transaction.description != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        transaction.description!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],

                    const SizedBox(height: 6),

                    // ✅ BALANCE STATUS (NEW LOGIC)
                    Text(
                      '$currencySymbol${displayAmount.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isYouOwe ? Colors.red : Colors.green,
                      ),
                    ),

                    Text(
                      isYouOwe ? 'You Owe' : 'Vendor Owes',
                      style: TextStyle(
                        fontSize: 11,
                        color: isYouOwe ? Colors.red : Colors.green,
                      ),
                    ),
                  ],
                ),
              ),

              // AMOUNT + ACTIONS
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${transaction.prefix}$currencySymbol${transaction.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: transaction.amountColor,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // // EDIT (optional)
                      // InkWell(
                      //   onTap: onEdit,
                      //   borderRadius: BorderRadius.circular(20),
                      //   child: const Padding(
                      //     padding: EdgeInsets.all(6),
                      //     child: Icon(Icons.edit, size: 18, color: Colors.grey),
                      //   ),
                      // ),

                      const SizedBox(width: 4),

                      // DELETE
                      InkWell(
                        onTap: onDelete,
                        borderRadius: BorderRadius.circular(20),
                        child: const Padding(
                          padding: EdgeInsets.all(6),
                          child: Icon(Icons.delete, size: 18, color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}