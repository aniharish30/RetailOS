class ProductVariant {
  final String id;
  final String name;
  final String sku;
  final double price;
  final int stock;

  const ProductVariant({
    required this.id,
    required this.name,
    required this.sku,
    required this.price,
    required this.stock,
  });
}

class Product {
  final String id;
  final String name;
  final String category;
  final String sku;
  final String barcode;
  final double purchasePrice;
  final double sellingPrice;
  final double taxRate;
  final int stock;
  final int minStock;
  final String unit;
  final String? imageUrl;
  final List<ProductVariant> variants;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.sku,
    required this.barcode,
    required this.purchasePrice,
    required this.sellingPrice,
    this.taxRate = 5.0,
    required this.stock,
    this.minStock = 10,
    this.unit = 'units',
    this.imageUrl,
    this.variants = const [],
  });

  bool get isLowStock => stock > 0 && stock <= minStock;
  bool get isOutOfStock => stock <= 0;

  double get margin => sellingPrice > 0
      ? ((sellingPrice - purchasePrice) / sellingPrice) * 100
      : 0;

  Product copyWith({
    String? id,
    String? name,
    String? category,
    String? sku,
    String? barcode,
    double? purchasePrice,
    double? sellingPrice,
    double? taxRate,
    int? stock,
    int? minStock,
    String? unit,
    String? imageUrl,
    List<ProductVariant>? variants,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      sku: sku ?? this.sku,
      barcode: barcode ?? this.barcode,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      taxRate: taxRate ?? this.taxRate,
      stock: stock ?? this.stock,
      minStock: minStock ?? this.minStock,
      unit: unit ?? this.unit,
      imageUrl: imageUrl ?? this.imageUrl,
      variants: variants ?? this.variants,
    );
  }
}
