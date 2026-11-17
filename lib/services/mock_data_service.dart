import 'package:flutter/foundation.dart' hide Category;
import '../models/product.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/customer.dart';
import '../models/category.dart';
import '../models/expense.dart';
import '../models/branch.dart';
import '../models/staff.dart';
import '../models/supplier.dart';

class MockDataService extends ChangeNotifier {
  static final MockDataService _instance = MockDataService._internal();
  factory MockDataService() => _instance;
  MockDataService._internal() {
    _initData();
  }

  // State
  String businessName = 'Harish Supermarket';
  String currentBranch = 'Main Branch - Indiranagar';
  String userRole = 'Store Owner';

  // Metrics
  double todaySales = 84590.00;
  int todayOrdersCount = 248;
  double grossProfit = 18450.00;
  double averageOrderValue = 341.09;

  double yesterdaySales = 75240.00;
  double salesGrowthPct = 12.42;

  // Active POS Cart
  final List<CartItem> _cart = [];
  List<CartItem> get cart => List.unmodifiable(_cart);

  // Entities
  List<Product> products = [];
  List<Category> categories = [];
  List<Order> recentOrders = [];
  List<Customer> customers = [];
  List<Expense> expenses = [];
  List<Branch> branches = [];
  List<Staff> staffMembers = [];
  List<Supplier> suppliers = [];

  void _initData() {
    categories = const [
      Category(id: 'cat_all', name: 'All Items', iconName: 'apps', productCount: 42),
      Category(id: 'cat_grocery', name: 'Grocery & Staples', iconName: 'local_grocery_store', productCount: 16),
      Category(id: 'cat_dairy', name: 'Dairy & Eggs', iconName: 'egg', productCount: 8),
      Category(id: 'cat_beverages', name: 'Beverages', iconName: 'coffee', productCount: 6),
      Category(id: 'cat_clothing', name: 'Apparel', iconName: 'checkroom', productCount: 5),
      Category(id: 'cat_electronics', name: 'Electronics', iconName: 'devices', productCount: 7),
    ];

    products = [
      Product(
        id: 'p1',
        name: 'Basmati Rice 5kg',
        category: 'Grocery & Staples',
        sku: 'GRO-RICE-05',
        barcode: '8901030829102',
        purchasePrice: 260.00,
        sellingPrice: 320.00,
        taxRate: 5.0,
        stock: 34,
        minStock: 15,
        unit: 'bag',
      ),
      Product(
        id: 'p2',
        name: 'Sunflower Cooking Oil 1L',
        category: 'Grocery & Staples',
        sku: 'GRO-OIL-01',
        barcode: '8901030441205',
        purchasePrice: 152.00,
        sellingPrice: 185.00,
        taxRate: 5.0,
        stock: 8, // Low Stock Alert
        minStock: 12,
        unit: 'bottle',
      ),
      Product(
        id: 'p3',
        name: 'Refined Sugar 1kg',
        category: 'Grocery & Staples',
        sku: 'GRO-SUG-01',
        barcode: '8901030992301',
        purchasePrice: 38.00,
        sellingPrice: 48.00,
        taxRate: 5.0,
        stock: 52,
        minStock: 20,
        unit: 'kg',
      ),
      Product(
        id: 'p4',
        name: 'Fresh Toned Milk 500ml',
        category: 'Dairy & Eggs',
        sku: 'DAI-MILK-05',
        barcode: '8901030554109',
        purchasePrice: 27.50,
        sellingPrice: 32.00,
        taxRate: 0.0,
        stock: 4, // Critical Low Stock
        minStock: 10,
        unit: 'pouch',
      ),
      Product(
        id: 'p5',
        name: 'Whole Wheat Atta 10kg',
        category: 'Grocery & Staples',
        sku: 'GRO-ATTA-10',
        barcode: '8901030773322',
        purchasePrice: 395.00,
        sellingPrice: 480.00,
        taxRate: 5.0,
        stock: 22,
        minStock: 8,
        unit: 'bag',
      ),
      Product(
        id: 'p6',
        name: 'Farm Fresh Brown Eggs (Pack of 6)',
        category: 'Dairy & Eggs',
        sku: 'DAI-EGG-06',
        barcode: '8901030661129',
        purchasePrice: 48.00,
        sellingPrice: 65.00,
        taxRate: 0.0,
        stock: 28,
        minStock: 10,
        unit: 'pack',
      ),
      Product(
        id: 'p7',
        name: 'Darjeeling Green Tea 250g',
        category: 'Beverages',
        sku: 'BEV-TEA-25',
        barcode: '8901030887122',
        purchasePrice: 165.00,
        sellingPrice: 220.00,
        taxRate: 5.0,
        stock: 19,
        minStock: 5,
        unit: 'box',
      ),
      Product(
        id: 'p8',
        name: 'Premium Cotton Crew T-Shirt',
        category: 'Apparel',
        sku: 'APP-TSH-01',
        barcode: '8901030119933',
        purchasePrice: 280.00,
        sellingPrice: 499.00,
        taxRate: 12.0,
        stock: 45,
        minStock: 10,
        unit: 'pcs',
        variants: const [
          ProductVariant(id: 'v1', name: 'Size M - Navy Blue', sku: 'APP-TSH-M-BLU', price: 499.0, stock: 15),
          ProductVariant(id: 'v2', name: 'Size L - Olive Green', sku: 'APP-TSH-L-GRN', price: 499.0, stock: 18),
          ProductVariant(id: 'v3', name: 'Size XL - Charcoal', sku: 'APP-TSH-XL-BLK', price: 549.0, stock: 12),
        ],
      ),
      Product(
        id: 'p9',
        name: 'Slim Fit Denim Jeans',
        category: 'Apparel',
        sku: 'APP-JNS-01',
        barcode: '8901030224411',
        purchasePrice: 750.00,
        sellingPrice: 1299.00,
        taxRate: 12.0,
        stock: 18,
        minStock: 6,
        unit: 'pcs',
      ),
      Product(
        id: 'p10',
        name: '65W GaN Fast Charger (Type-C)',
        category: 'Electronics',
        sku: 'ELE-CHG-65',
        barcode: '8901030335588',
        purchasePrice: 420.00,
        sellingPrice: 699.00,
        taxRate: 18.0,
        stock: 2, // Low stock
        minStock: 5,
        unit: 'unit',
      ),
    ];

    customers = [
      Customer(
        id: 'c1',
        name: 'Ramesh Kumar',
        phone: '+91 98450 12345',
        email: 'ramesh.k@gmail.com',
        address: '12th Main, HAL 2nd Stage, Indiranagar',
        totalPurchases: 28450.00,
        totalOrders: 34,
        lastPurchaseDate: DateTime.now().subtract(const Duration(hours: 3)),
        loyaltyPoints: 580,
      ),
      Customer(
        id: 'c2',
        name: 'Priya Sharma',
        phone: '+91 97401 56789',
        email: 'priya.sharma@outlook.com',
        address: '4th Cross, Defence Colony, Bangalore',
        totalPurchases: 19800.00,
        totalOrders: 21,
        lastPurchaseDate: DateTime.now().subtract(const Duration(days: 1)),
        loyaltyPoints: 390,
      ),
      Customer(
        id: 'c3',
        name: 'Vikram Patel',
        phone: '+91 99800 88214',
        email: 'vikram.p@patelcorp.in',
        address: '100 Feet Rd, Indiranagar',
        totalPurchases: 42100.00,
        totalOrders: 56,
        lastPurchaseDate: DateTime.now().subtract(const Duration(days: 2)),
        loyaltyPoints: 920,
      ),
    ];

    recentOrders = [
      Order(
        id: 'ord_1024',
        invoiceNumber: 'INV-2026-1024',
        date: DateTime.now().subtract(const Duration(minutes: 18)),
        customerName: 'Ramesh Kumar',
        customerPhone: '+91 98450 12345',
        subtotal: 1250.00,
        discountTotal: 50.00,
        taxTotal: 60.00,
        grandTotal: 1260.00,
        paymentMethod: PaymentMethod.upi,
        items: [
          CartItem(product: products[0], quantity: 2),
          CartItem(product: products[1], quantity: 1),
          CartItem(product: products[3], quantity: 3),
        ],
      ),
      Order(
        id: 'ord_1023',
        invoiceNumber: 'INV-2026-1023',
        date: DateTime.now().subtract(const Duration(minutes: 42)),
        customerName: 'Priya Sharma',
        customerPhone: '+91 97401 56789',
        subtotal: 699.00,
        discountTotal: 0.00,
        taxTotal: 125.82,
        grandTotal: 824.82,
        paymentMethod: PaymentMethod.card,
        items: [
          CartItem(product: products[9], quantity: 1),
        ],
      ),
      Order(
        id: 'ord_1022',
        invoiceNumber: 'INV-2026-1022',
        date: DateTime.now().subtract(const Duration(hours: 1, minutes: 15)),
        customerName: 'Walk-in Customer',
        customerPhone: null,
        subtotal: 480.00,
        discountTotal: 20.00,
        taxTotal: 23.00,
        grandTotal: 483.00,
        paymentMethod: PaymentMethod.cash,
        items: [
          CartItem(product: products[4], quantity: 1),
        ],
      ),
    ];

    expenses = [
      Expense(
        id: 'exp_1',
        title: 'Electricity & Store Utilities',
        category: 'Utilities',
        amount: 8500.00,
        date: DateTime.now().subtract(const Duration(days: 2)),
        paymentMethod: 'Bank Transfer',
      ),
      Expense(
        id: 'exp_2',
        title: 'Store Packing & Carry Bags',
        category: 'Supplies',
        amount: 2400.00,
        date: DateTime.now().subtract(const Duration(days: 4)),
        paymentMethod: 'UPI',
      ),
    ];

    branches = const [
      Branch(
        id: 'b1',
        name: 'Main Branch - Indiranagar',
        code: 'BR-IND-01',
        location: '100 Feet Rd, Bangalore',
        contact: '+91 80 4123 9000',
        todaySales: 84590.00,
        totalInventoryUnits: 3450,
        staffCount: 8,
        isCurrent: true,
      ),
      Branch(
        id: 'b2',
        name: 'Jayanagar 4th Block',
        code: 'BR-JAY-02',
        location: '11th Main, Jayanagar',
        contact: '+91 80 4220 1199',
        todaySales: 62140.00,
        totalInventoryUnits: 2890,
        staffCount: 6,
      ),
      Branch(
        id: 'b3',
        name: 'Whitefield Tech Corridor',
        code: 'BR-WHF-03',
        location: 'ITPL Main Rd, Whitefield',
        contact: '+91 80 4990 8877',
        todaySales: 54300.00,
        totalInventoryUnits: 2150,
        staffCount: 5,
      ),
    ];

    staffMembers = [
      Staff(
        id: 's1',
        name: 'Harish Kumar',
        email: 'harish@retailos.in',
        phone: '+91 98450 00111',
        role: StaffRole.owner,
        branch: 'Main Branch - Indiranagar',
        joinedDate: DateTime(2023, 1, 15),
      ),
      Staff(
        id: 's2',
        name: 'Rajesh Menon',
        email: 'rajesh.m@retailos.in',
        phone: '+91 98450 00222',
        role: StaffRole.manager,
        branch: 'Main Branch - Indiranagar',
        joinedDate: DateTime(2023, 6, 1),
      ),
      Staff(
        id: 's3',
        name: 'Sneha Rao',
        email: 'sneha.r@retailos.in',
        phone: '+91 98450 00333',
        role: StaffRole.cashier,
        branch: 'Main Branch - Indiranagar',
        joinedDate: DateTime(2024, 2, 10),
      ),
    ];

    suppliers = const [
      Supplier(
        id: 'sup_1',
        name: 'Sri Krishna Wholesale Traders',
        companyName: 'Krishna Agri & FMCG Supplies Pvt Ltd',
        phone: '+91 80 2670 1200',
        email: 'orders@krishnatraders.in',
        address: 'APMC Yard, Yeshwanthpur, Bangalore',
        totalPurchased: 450000.00,
      ),
      Supplier(
        id: 'sup_2',
        name: 'Balaji Dairy & Beverages',
        companyName: 'Balaji Distributors',
        phone: '+91 80 2690 4400',
        email: 'balajidist@gmail.com',
        address: 'K.R. Market, Bangalore',
        totalPurchased: 180000.00,
      ),
    ];
  }

  // Cart operations for POS
  void addToCart(Product product, {int quantity = 1, ProductVariant? variant}) {
    final existingIndex = _cart.indexWhere(
      (item) => item.product.id == product.id && item.selectedVariant?.id == variant?.id,
    );

    if (existingIndex >= 0) {
      _cart[existingIndex].quantity += quantity;
    } else {
      _cart.add(CartItem(
        product: product,
        quantity: quantity,
        selectedVariant: variant,
      ));
    }
    notifyListeners();
  }

  void updateQuantity(int index, int newQuantity) {
    if (newQuantity <= 0) {
      _cart.removeAt(index);
    } else {
      _cart[index].quantity = newQuantity;
    }
    notifyListeners();
  }

  void removeFromCart(int index) {
    _cart.removeAt(index);
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  double get cartSubtotal => _cart.fold(0.0, (sum, item) => sum + item.rawSubtotal);
  double get cartDiscountTotal => _cart.fold(0.0, (sum, item) => sum + item.discountAmount);
  double get cartTaxTotal => _cart.fold(0.0, (sum, item) => sum + item.taxAmount);
  double get cartGrandTotal => _cart.fold(0.0, (sum, item) => sum + item.totalWithTax);

  Order completeSale({
    required PaymentMethod paymentMethod,
    String? customerName,
    String? customerPhone,
  }) {
    final order = Order(
      id: 'ord_${DateTime.now().millisecondsSinceEpoch}',
      invoiceNumber: 'INV-${DateTime.now().year}-${1025 + recentOrders.length}',
      date: DateTime.now(),
      customerName: customerName ?? 'Walk-in Customer',
      customerPhone: customerPhone,
      items: List.from(_cart),
      subtotal: cartSubtotal,
      discountTotal: cartDiscountTotal,
      taxTotal: cartTaxTotal,
      grandTotal: cartGrandTotal,
      paymentMethod: paymentMethod,
      branchName: currentBranch,
    );

    // Update sales totals
    todaySales += order.grandTotal;
    todayOrdersCount += 1;
    grossProfit += (order.grandTotal * 0.22); // ~22% margin
    averageOrderValue = todaySales / todayOrdersCount;

    // Deduct stock
    for (var item in _cart) {
      final pIndex = products.indexWhere((p) => p.id == item.product.id);
      if (pIndex >= 0) {
        final p = products[pIndex];
        products[pIndex] = p.copyWith(stock: (p.stock - item.quantity).clamp(0, 9999));
      }
    }

    recentOrders.insert(0, order);
    clearCart();
    notifyListeners();
    return order;
  }

  void addProduct(Product product) {
    products.insert(0, product);
    notifyListeners();
  }

  void updateProductStock(String productId, int newQuantity) {
    final index = products.indexWhere((p) => p.id == productId);
    if (index >= 0) {
      products[index] = products[index].copyWith(stock: newQuantity);
      notifyListeners();
    }
  }
}
