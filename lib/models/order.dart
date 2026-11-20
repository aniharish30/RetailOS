import 'cart_item.dart';

enum PaymentMethod { cash, upi, card, split }

enum OrderStatus { completed, refunded, partialRefund, pending }

class Order {
  final String id;
  final String invoiceNumber;
  final DateTime date;
  final String? customerName;
  final String? customerPhone;
  final List<CartItem> items;
  final double subtotal;
  final double discountTotal;
  final double taxTotal;
  final double grandTotal;
  final PaymentMethod paymentMethod;
  final OrderStatus status;
  final String branchName;
  final String cashierName;

  const Order({
    required this.id,
    required this.invoiceNumber,
    required this.date,
    this.customerName,
    this.customerPhone,
    required this.items,
    required this.subtotal,
    required this.discountTotal,
    required this.taxTotal,
    required this.grandTotal,
    required this.paymentMethod,
    this.status = OrderStatus.completed,
    this.branchName = 'Main Branch - Indiranagar',
    this.cashierName = 'Harish K.',
  });

  int get totalItemCount => items.fold(0, (sum, item) => sum + item.quantity);
}
