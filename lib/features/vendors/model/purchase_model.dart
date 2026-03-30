class PurchaseItem {
  final String id;
  final String name;
  final double price;
  int quantity;

  PurchaseItem({
    required this.id,
    required this.name,
    required this.price,
    this.quantity = 1,
  });

  double get total => price * quantity;
}

class PurchaseCart {
  final List<PurchaseItem> items;
  final double discount;
  final String? notes;
  final String? billPhotoPath;

  PurchaseCart({
    this.items = const [],
    this.discount = 0.0,
    this.notes,
    this.billPhotoPath,
  });

  double get subtotal => items.fold(0, (sum, item) => sum + item.total);
  double get total => subtotal - discount;
}