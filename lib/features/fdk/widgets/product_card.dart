// import 'package:flutter/material.dart';
//
// import '../model/product_model.dart';
//
// class ProductCard extends StatelessWidget {
//   final Product product;
//   final int quantity;
//   final Function(int) onQuantityChanged;
//
//   const ProductCard({
//     super.key,
//     required this.product,
//     required this.quantity,
//     required this.onQuantityChanged,
//   });
//
//   Color _getGradientColor() {
//     switch (product.id.hashCode % 5) {
//       case 0:
//         return Colors.blue;
//       case 1:
//         return Colors.purple;
//       case 2:
//         return Colors.green;
//       case 3:
//         return Colors.orange;
//       case 4:
//         return Colors.pink;
//       default:
//         return Colors.blue;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final color = _getGradientColor();
//     return Container(
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [color.withOpacity(0.1), Colors.white],
//         ),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.grey.shade200),
//       ),
//       padding: const EdgeInsets.all(10),
//       child: Column(
//         children: [
//           Container(
//             width: 48,
//             height: 48,
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(8),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.grey.withOpacity(0.1),
//                   blurRadius: 4,
//                   offset: const Offset(0, 2),
//                 ),
//               ],
//             ),
//             child: Icon(
//               product.type == ItemType.product ? Icons.shopping_bag : Icons.build,
//               color: color,
//               size: 24,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             product.name,
//             style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
//             textAlign: TextAlign.center,
//           ),
//           const SizedBox(height: 2),
//           Text(
//             'In Stock: ${product.stock}',
//             style: const TextStyle(fontSize: 10, color: Colors.grey),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             '₹${product.price.toStringAsFixed(2)}',
//             style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
//           ),
//           const SizedBox(height: 8),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               InkWell(
//                 onTap: () => onQuantityChanged(-1),
//                 child: Container(
//                   width: 28,
//                   height: 28,
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     border: Border.all(color: Colors.grey.shade300),
//                     borderRadius: BorderRadius.circular(6),
//                   ),
//                   child: const Icon(Icons.remove, size: 14),
//                 ),
//               ),
//               SizedBox(
//                 width: 28,
//                 child: Text(
//                   quantity.toString(),
//                   textAlign: TextAlign.center,
//                   style: const TextStyle(fontWeight: FontWeight.w600),
//                 ),
//               ),
//               InkWell(
//                 onTap: () => onQuantityChanged(1),
//                 child: Container(
//                   width: 28,
//                   height: 28,
//                   decoration: BoxDecoration(
//                     color: color,
//                     borderRadius: BorderRadius.circular(6),
//                   ),
//                   child: const Icon(Icons.add, size: 14, color: Colors.white),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import '../model/product_model.dart';



class ProductCard extends StatelessWidget {
  final Product product;
  final int quantity;
  final Function(int) onQuantityChanged;
  final String currencySymbol; // new parameter

  const ProductCard({
    super.key,
    required this.product,
    required this.quantity,
    required this.onQuantityChanged,
    required this.currencySymbol, // required
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          /// Product Image
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 60,
              height: 60,
              color: Colors.grey.shade100,
              child: product.image != null
                  ? Image.network(
                product.image!,
                fit: BoxFit.cover,
              )
                  : const Icon(Icons.image, size: 28),
            ),
          ),

          const SizedBox(width: 12),

          /// Product Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "$currencySymbol${product.price.toStringAsFixed(2)}",
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF2F6FED),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          /// Quantity Controls
          Row(
            children: [
              /// Minus
              GestureDetector(
                onTap: () => onQuantityChanged(-1),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.remove,
                    size: 18,
                    color: Colors.black54,
                  ),
                ),
              ),

              const SizedBox(width: 10),

              /// Quantity
              Text(
                quantity.toString(),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(width: 10),

              /// Plus
              GestureDetector(
                onTap: () => onQuantityChanged(1),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2F6FED),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.add,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}