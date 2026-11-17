import 'product.dart';

class CartItem {
  final Product product;
  int quantity;
  final ProductVariant? selectedVariant;
  double discount; // in percentage

  CartItem({
    required this.product,
    this.quantity = 1,
    this.selectedVariant,
    this.discount = 0.0,
  });

  double get unitPrice => selectedVariant != null ? selectedVariant!.price : product.sellingPrice;

  double get rawSubtotal => unitPrice * quantity;

  double get discountAmount => rawSubtotal * (discount / 100);

  double get discountedTotal => rawSubtotal - discountAmount;

  double get taxAmount => discountedTotal * (product.taxRate / 100);

  double get totalWithTax => discountedTotal + taxAmount;
}
