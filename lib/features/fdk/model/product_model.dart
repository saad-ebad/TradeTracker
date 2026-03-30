enum ItemType { product, service }

class Product {
  final String id;
  final String name;
  final double price;
  final ItemType type;
  int? stock;
  final String? category;
  final String? vendorId;
  final String? image;
  final String? unit;
  final double? purchasePrice;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.type,
    this.stock,
    this.category,
    this.vendorId,
    this.image,
    this.unit,
    this.purchasePrice,
  });

  Product copyWith({
    String? id,
    String? name,
    double? price,
    ItemType? type,
    int? stock,
    String? category,
    String? vendorId,
    String? image,
    String? unit,
    double? purchasePrice,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      type: type ?? this.type,
      stock: stock ?? this.stock,
      category: category ?? this.category,
      vendorId: vendorId ?? this.vendorId,
      image: image ?? this.image,
      unit: unit ?? this.unit,
      purchasePrice: purchasePrice ?? this.purchasePrice,
    );
  }
}