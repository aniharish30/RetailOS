class Customer {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final String? address;
  final double totalPurchases;
  final int totalOrders;
  final DateTime lastPurchaseDate;
  final int loyaltyPoints;
  final double outstandingBalance;

  const Customer({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.address,
    required this.totalPurchases,
    required this.totalOrders,
    required this.lastPurchaseDate,
    this.loyaltyPoints = 0,
    this.outstandingBalance = 0.0,
  });
}
