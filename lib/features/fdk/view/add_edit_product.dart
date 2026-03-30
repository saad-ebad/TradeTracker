//
//
//
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../../signup/viewmodel/currency_provider.dart';
// import '../model/product_model.dart';
// import '../viewmodel/fdk_viewmodel.dart';
//
// class AddEditProductModal extends ConsumerStatefulWidget {
//   final Product? productToEdit;
//
//   const AddEditProductModal({super.key, this.productToEdit});
//
//   @override
//   ConsumerState<AddEditProductModal> createState() => _AddEditProductModalState();
// }
//
// class _AddEditProductModalState extends ConsumerState<AddEditProductModal> {
//   late TextEditingController _nameController;
//   late TextEditingController _purchasePriceController;
//   late TextEditingController _salesPriceController;
//   late TextEditingController _quantityController;
//   late String _selectedType; // 'product' or 'service'
//   late String _selectedCategory;
//   late String _selectedVendor;
//   late List<String> _categories;
//   late List<String> _vendors;
//
//   @override
//   void initState() {
//     super.initState();
//     final isEditing = widget.productToEdit != null;
//     _nameController = TextEditingController(text: widget.productToEdit?.name ?? '');
//     _purchasePriceController = TextEditingController(
//         text: widget.productToEdit?.purchasePrice?.toString() ?? '');
//     _salesPriceController = TextEditingController(
//         text: widget.productToEdit?.price.toString() ?? '');
//     _quantityController = TextEditingController(
//         text: widget.productToEdit?.stock?.toString() ?? '');
//     _selectedType = isEditing
//         ? (widget.productToEdit!.type == ItemType.product ? 'product' : 'service')
//         : 'product';
//     _selectedCategory = widget.productToEdit?.category ?? '';
//     _selectedVendor = widget.productToEdit?.vendorId ?? '';
//
//     // Hardcoded categories & vendors – replace with actual data from provider if needed
//     _categories = [
//       'Electronics',
//       'Accessories',
//       'Repair Services',
//       'Software',
//     ];
//     _vendors = [
//       'ABC Electronics',
//       'Tech Suppliers Ltd',
//       'Mobile Parts Co.',
//     ];
//   }
//
//   @override
//   void dispose() {
//     _nameController.dispose();
//     _purchasePriceController.dispose();
//     _salesPriceController.dispose();
//     _quantityController.dispose();
//     super.dispose();
//   }
//
//   void _showAddCategoryDialog() {
//     final TextEditingController newCategoryController = TextEditingController();
//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Add New Category'),
//         content: TextField(
//           controller: newCategoryController,
//           decoration: const InputDecoration(
//             hintText: 'Enter category name',
//             border: OutlineInputBorder(),
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () {
//               final newCat = newCategoryController.text.trim();
//               if (newCat.isNotEmpty) {
//                 setState(() {
//                   _categories.add(newCat);
//                   _selectedCategory = newCat;
//                 });
//               }
//               Navigator.pop(ctx);
//             },
//             child: const Text('Add'),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _save() {
//     if (_nameController.text.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please enter name')),
//       );
//       return;
//     }
//     final salesPrice = double.tryParse(_salesPriceController.text);
//     if (salesPrice == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please enter a valid sales price')),
//       );
//       return;
//     }
//
//     final purchasePrice = double.tryParse(_purchasePriceController.text);
//     final quantity = int.tryParse(_quantityController.text);
//
//     final isEditing = widget.productToEdit != null;
//     final viewModel = ref.read(fdkViewModelProvider.notifier);
//
//     if (isEditing) {
//       final updated = Product(
//         id: widget.productToEdit!.id,
//         name: _nameController.text,
//         price: salesPrice,
//         type: widget.productToEdit!.type, // type cannot change on edit
//         stock: _selectedType == 'product' ? quantity : null,
//         unit: widget.productToEdit!.unit,
//         purchasePrice: purchasePrice,
//         category: _selectedCategory.isNotEmpty ? _selectedCategory : null,
//         vendorId: _selectedVendor.isNotEmpty ? _selectedVendor : null,
//       );
//       viewModel.editItem(updated);
//     } else {
//       final newItem = Product(
//         id: '',
//         name: _nameController.text,
//         price: salesPrice,
//         type: _selectedType == 'product' ? ItemType.product : ItemType.service,
//         stock: _selectedType == 'product' ? quantity : null,
//         unit: null,
//         purchasePrice: purchasePrice,
//         category: _selectedCategory.isNotEmpty ? _selectedCategory : null,
//         vendorId: _selectedVendor.isNotEmpty ? _selectedVendor : null,
//       );
//       viewModel.addItem(newItem);
//     }
//
//     Navigator.pop(context);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final currencyAsync = ref.watch(currencySymbolProvider);
//     final isEditing = widget.productToEdit != null;
//     final size = MediaQuery.of(context).size;
//
//     return Container(
//       height: size.height * 0.9,
//       decoration: const BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//       ),
//       child: Column(
//         children: [
//           // Fixed Header with Type Toggle
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
//               border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
//             ),
//             child: Column(
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     const Text(
//                       'Add Product/Service',
//                       style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                     ),
//                     GestureDetector(
//                       onTap: () => Navigator.pop(context),
//                       child: Container(
//                         width: 36,
//                         height: 36,
//                         decoration: BoxDecoration(
//                           color: Colors.grey.shade100,
//                           shape: BoxShape.circle,
//                         ),
//                         child: const Icon(Icons.close, size: 18, color: Colors.grey),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 12),
//                 // Type Selector
//                 Container(
//                   padding: const EdgeInsets.all(4),
//                   decoration: BoxDecoration(
//                     color: Colors.grey.shade100,
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Row(
//                     children: [
//                       _buildTypeButton('Product', 'product', !isEditing),
//                       _buildTypeButton('Service', 'service', !isEditing),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           // Scrollable Form Body
//           Expanded(
//             child: ListView(
//               padding: const EdgeInsets.all(16),
//               children: [
//                 // Name
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Name *',
//                       style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
//                     ),
//                     const SizedBox(height: 8),
//                     TextField(
//                       controller: _nameController,
//                       decoration: InputDecoration(
//                         hintText: 'Enter product/service name',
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
//                 // Category + Add Button
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Category',
//                       style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
//                     ),
//                     const SizedBox(height: 8),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: Container(
//                             padding: const EdgeInsets.symmetric(horizontal: 12),
//                             decoration: BoxDecoration(
//                               color: Colors.grey.shade50,
//                               borderRadius: BorderRadius.circular(12),
//                               border: Border.all(color: Colors.grey.shade200),
//                             ),
//                             child: DropdownButtonHideUnderline(
//                               child: DropdownButton<String>(
//                                 value: _selectedCategory.isEmpty ? null : _selectedCategory,
//                                 hint: const Text('Select category'),
//                                 isExpanded: true,
//                                 items: _categories.map((cat) {
//                                   return DropdownMenuItem(
//                                     value: cat,
//                                     child: Text(cat),
//                                   );
//                                 }).toList(),
//                                 onChanged: (val) => setState(() => _selectedCategory = val!),
//                               ),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         GestureDetector(
//                           onTap: _showAddCategoryDialog,
//                           child: Container(
//                             width: 48,
//                             height: 48,
//                             decoration: BoxDecoration(
//                               color: Colors.blue.shade50,
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             child: Icon(Icons.add, color: Colors.blue.shade600),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 // Picture Upload Placeholder
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Picture',
//                       style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
//                     ),
//                     const SizedBox(height: 8),
//                     Center(
//                       child: GestureDetector(
//                         onTap: () {
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             const SnackBar(content: Text('Image picker not implemented')),
//                           );
//                         },
//                         child: Container(
//                           height: 100,
//                           width: 200,
//                           decoration: BoxDecoration(
//                             color: Colors.grey.shade50,
//                             borderRadius: BorderRadius.circular(12),
//                             border: Border.all(color: Colors.grey.shade300, width: 2),
//                           ),
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Icon(Icons.camera_alt, size: 32, color: Colors.grey.shade400),
//                               const SizedBox(height: 4),
//                               Text(
//                                 'Tap to add photo',
//                                 style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 // Purchase Price
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Purchase Price',
//                       style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
//                     ),
//                     const SizedBox(height: 8),
//                     currencyAsync.when(
//                       data: (symbol) => TextField(
//                         controller: _purchasePriceController,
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
//                       loading: () => const SizedBox(height: 50, child: Center(child: CircularProgressIndicator())),
//                       error: (_, __) => TextField(
//                         controller: _purchasePriceController,
//                         keyboardType: TextInputType.number,
//                         decoration: const InputDecoration(
//                           prefixIcon: Padding(
//                             padding: EdgeInsets.all(12),
//                             child: Text('₹'),
//                           ),
//                           hintText: '0',
//                           border: OutlineInputBorder(),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 // Sales Price
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Sales Price *',
//                       style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
//                     ),
//                     const SizedBox(height: 8),
//                     currencyAsync.when(
//                       data: (symbol) => TextField(
//                         controller: _salesPriceController,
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
//                       loading: () => const SizedBox(height: 50, child: Center(child: CircularProgressIndicator())),
//                       error: (_, __) => TextField(
//                         controller: _salesPriceController,
//                         keyboardType: TextInputType.number,
//                         decoration: const InputDecoration(
//                           prefixIcon: Padding(
//                             padding: EdgeInsets.all(12),
//                             child: Text('₹'),
//                           ),
//                           hintText: '0',
//                           border: OutlineInputBorder(),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 // Quantity (only for product)
//                 if (_selectedType == 'product') ...[
//                   const SizedBox(height: 16),
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         'Current Quantity',
//                         style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
//                       ),
//                       const SizedBox(height: 8),
//                       TextField(
//                         controller: _quantityController,
//                         keyboardType: TextInputType.number,
//                         decoration: InputDecoration(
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
//                     ],
//                   ),
//                 ],
//                 const SizedBox(height: 16),
//                 // Preferred Vendor
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Preferred Vendor',
//                       style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
//                     ),
//                     const SizedBox(height: 8),
//                     Container(
//                       padding: const EdgeInsets.symmetric(horizontal: 12),
//                       decoration: BoxDecoration(
//                         color: Colors.grey.shade50,
//                         borderRadius: BorderRadius.circular(12),
//                         border: Border.all(color: Colors.grey.shade200),
//                       ),
//                       child: DropdownButtonHideUnderline(
//                         child: DropdownButton<String>(
//                           value: _selectedVendor.isEmpty ? null : _selectedVendor,
//                           hint: const Text('Select vendor'),
//                           isExpanded: true,
//                           items: _vendors.map((ven) {
//                             return DropdownMenuItem(
//                               value: ven,
//                               child: Text(ven),
//                             );
//                           }).toList(),
//                           onChanged: (val) => setState(() => _selectedVendor = val!),
//                         ),
//                       ),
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
//                     onPressed: _save,
//                     style: TextButton.styleFrom(
//                       padding: const EdgeInsets.symmetric(vertical: 16),
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//                     ),
//                     child: Text(
//                       isEditing ? 'Update' : 'Save ${_selectedType == 'product' ? 'Product' : 'Service'}',
//                       style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTypeButton(String label, String value, bool enabled) {
//     final isSelected = _selectedType == value;
//     return Expanded(
//       child: GestureDetector(
//         onTap: enabled
//             ? () {
//           setState(() {
//             _selectedType = value;
//           });
//         }
//             : null,
//         child: Container(
//           padding: const EdgeInsets.symmetric(vertical: 8),
//           decoration: BoxDecoration(
//             color: isSelected ? Colors.white : Colors.transparent,
//             borderRadius: BorderRadius.circular(8),
//             boxShadow: isSelected
//                 ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))]
//                 : null,
//           ),
//           child: Text(
//             label,
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               color: isSelected ? const Color(0xFF3B82F6) : Colors.grey.shade600,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../signup/viewmodel/currency_provider.dart';
import '../model/product_model.dart';
import '../viewmodel/fdk_viewmodel.dart';

class AddEditProductModal extends ConsumerStatefulWidget {
  final Product? productToEdit;
  final VoidCallback? onProductAdded; // Added callback

  const AddEditProductModal({super.key, this.productToEdit, this.onProductAdded});

  @override
  ConsumerState<AddEditProductModal> createState() => _AddEditProductModalState();
}

class _AddEditProductModalState extends ConsumerState<AddEditProductModal> {
  late TextEditingController _nameController;
  late TextEditingController _purchasePriceController;
  late TextEditingController _salesPriceController;
  late TextEditingController _quantityController;
  late String _selectedType; // 'product' or 'service'
  late String _selectedCategory;
  late String _selectedVendor;
  late List<String> _categories;
  late List<String> _vendors;

  @override
  void initState() {
    super.initState();
    final isEditing = widget.productToEdit != null;
    _nameController = TextEditingController(text: widget.productToEdit?.name ?? '');
    _purchasePriceController = TextEditingController(
        text: widget.productToEdit?.purchasePrice?.toString() ?? '');
    _salesPriceController = TextEditingController(
        text: widget.productToEdit?.price.toString() ?? '');
    _quantityController = TextEditingController(
        text: widget.productToEdit?.stock?.toString() ?? '');
    _selectedType = isEditing
        ? (widget.productToEdit!.type == ItemType.product ? 'product' : 'service')
        : 'product';
    _selectedCategory = widget.productToEdit?.category ?? '';
    _selectedVendor = widget.productToEdit?.vendorId ?? '';

    // Hardcoded categories & vendors – replace with actual data from provider if needed
    _categories = [
      'Electronics',
      'Accessories',
      'Repair Services',
      'Software',
    ];
    _vendors = [
      'ABC Electronics',
      'Tech Suppliers Ltd',
      'Mobile Parts Co.',
    ];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _purchasePriceController.dispose();
    _salesPriceController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void _showAddCategoryDialog() {
    final TextEditingController newCategoryController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add New Category'),
        content: TextField(
          controller: newCategoryController,
          decoration: const InputDecoration(
            hintText: 'Enter category name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final newCat = newCategoryController.text.trim();
              if (newCat.isNotEmpty) {
                setState(() {
                  _categories.add(newCat);
                  _selectedCategory = newCat;
                });
              }
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _save() {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter name')),
      );
      return;
    }
    final salesPrice = double.tryParse(_salesPriceController.text);
    if (salesPrice == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid sales price')),
      );
      return;
    }

    final purchasePrice = double.tryParse(_purchasePriceController.text);
    final quantity = int.tryParse(_quantityController.text);

    final isEditing = widget.productToEdit != null;
    final viewModel = ref.read(fdkViewModelProvider.notifier);

    if (isEditing) {
      final updated = Product(
        id: widget.productToEdit!.id,
        name: _nameController.text,
        price: salesPrice,
        type: widget.productToEdit!.type,
        stock: _selectedType == 'product' ? quantity : null,
        unit: widget.productToEdit!.unit,
        purchasePrice: purchasePrice,
        category: _selectedCategory.isNotEmpty ? _selectedCategory : null,
        vendorId: _selectedVendor.isNotEmpty ? _selectedVendor : null,
      );
      viewModel.editItem(updated);
    } else {
      final newItem = Product(
        id: '',
        name: _nameController.text,
        price: salesPrice,
        type: _selectedType == 'product' ? ItemType.product : ItemType.service,
        stock: _selectedType == 'product' ? quantity : null,
        unit: null,
        purchasePrice: purchasePrice,
        category: _selectedCategory.isNotEmpty ? _selectedCategory : null,
        vendorId: _selectedVendor.isNotEmpty ? _selectedVendor : null,
      );
      viewModel.addItem(newItem);
    }

    // Close modal and notify parent
    Navigator.pop(context);
    widget.onProductAdded?.call(); // <-- Callback after saving
  }

  @override
  Widget build(BuildContext context) {
    final currencyAsync = ref.watch(currencySymbolProvider);
    final isEditing = widget.productToEdit != null;
    final size = MediaQuery.of(context).size;

    return Container(
      height: size.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Fixed Header with Type Toggle
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Add Product/Service',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, size: 18, color: Colors.grey),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Type Selector
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      _buildTypeButton('Product', 'product', !isEditing),
                      _buildTypeButton('Service', 'service', !isEditing),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Scrollable Form Body
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Name
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Name *',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        hintText: 'Enter product/service name',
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
                // Category + Add Button
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Category',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedCategory.isEmpty ? null : _selectedCategory,
                                hint: const Text('Select category'),
                                isExpanded: true,
                                items: _categories.map((cat) {
                                  return DropdownMenuItem(
                                    value: cat,
                                    child: Text(cat),
                                  );
                                }).toList(),
                                onChanged: (val) => setState(() => _selectedCategory = val!),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: _showAddCategoryDialog,
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(Icons.add, color: Colors.blue.shade600),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Picture Upload Placeholder
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Picture',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: GestureDetector(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Image picker not implemented')),
                          );
                        },
                        child: Container(
                          height: 100,
                          width: 200,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade300, width: 2),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.camera_alt, size: 32, color: Colors.grey.shade400),
                              const SizedBox(height: 4),
                              Text(
                                'Tap to add photo',
                                style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Purchase Price
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Purchase Price',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    currencyAsync.when(
                      data: (symbol) => TextField(
                        controller: _purchasePriceController,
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
                      loading: () => const SizedBox(height: 50, child: Center(child: CircularProgressIndicator())),
                      error: (_, __) => TextField(
                        controller: _purchasePriceController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          prefixIcon: Padding(
                            padding: EdgeInsets.all(12),
                            child: Text('₹'),
                          ),
                          hintText: '0',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Sales Price
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Sales Price *',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    currencyAsync.when(
                      data: (symbol) => TextField(
                        controller: _salesPriceController,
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
                      loading: () => const SizedBox(height: 50, child: Center(child: CircularProgressIndicator())),
                      error: (_, __) => TextField(
                        controller: _salesPriceController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          prefixIcon: Padding(
                            padding: EdgeInsets.all(12),
                            child: Text('₹'),
                          ),
                          hintText: '0',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                // Quantity (only for product)
                if (_selectedType == 'product') ...[
                  const SizedBox(height: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Current Quantity',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _quantityController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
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
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                // Preferred Vendor
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Preferred Vendor',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedVendor.isEmpty ? null : _selectedVendor,
                          hint: const Text('Select vendor'),
                          isExpanded: true,
                          items: _vendors.map((ven) {
                            return DropdownMenuItem(
                              value: ven,
                              child: Text(ven),
                            );
                          }).toList(),
                          onChanged: (val) => setState(() => _selectedVendor = val!),
                        ),
                      ),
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
                    onPressed: _save,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text(
                      isEditing ? 'Update' : 'Save ${_selectedType == 'product' ? 'Product' : 'Service'}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeButton(String label, String value, bool enabled) {
    final isSelected = _selectedType == value;
    return Expanded(
      child: GestureDetector(
        onTap: enabled
            ? () {
          setState(() {
            _selectedType = value;
          });
        }
            : null,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isSelected
                ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? const Color(0xFF3B82F6) : Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}