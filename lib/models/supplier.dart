enum PurchaseOrderStatus { draft, ordered, partiallyReceived, received, cancelled }

class Supplier {
  final String id;
  final String name;
  final String companyName;
  final String phone;
  final String email;
  final String address;
  final double totalPurchased;

  const Supplier({
    required this.id,
    required this.name,
    required this.companyName,
    required this.phone,
    required this.email,
    required this.address,
    required this.totalPurchased,
  });
}

class PurchaseOrderItem {
  final String productName;
  final int orderedQty;
  final int receivedQty;
  final double unitCost;

  const PurchaseOrderItem({
    required this.productName,
    required this.orderedQty,
    this.receivedQty = 0,
    required this.unitCost,
  });

  double get totalCost => orderedQty * unitCost;
}

class PurchaseOrder {
  final String id;
  final String orderNumber;
  final String supplierName;
  final DateTime orderDate;
  final List<PurchaseOrderItem> items;
  final double totalAmount;
  final PurchaseOrderStatus status;

  const PurchaseOrder({
    required this.id,
    required this.orderNumber,
    required this.supplierName,
    required this.orderDate,
    required this.items,
    required this.totalAmount,
    this.status = PurchaseOrderStatus.ordered,
  });
}
