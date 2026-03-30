class SaleItem {
  final String productId;
  final String name;
  final double price;
  int quantity;
  String? unit; // new field

  SaleItem({
    required this.productId,
    required this.name,
    required this.price,
    this.quantity = 0,
    this.unit, // optional
  });

  double get total => price * quantity;
}
class SaleCart {
  List<SaleItem> items;
  final double taxRate;

  SaleCart({
    List<SaleItem>? items,
    this.taxRate = 0.10,
  }) : items = items ?? [];

  double get subtotal => items.fold(0, (sum, item) => sum + (item.price * item.quantity));
  double get tax => subtotal * 0.10;
  double get total => subtotal + tax;
}