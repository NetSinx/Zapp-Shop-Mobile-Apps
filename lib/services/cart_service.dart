import 'package:flutter/foundation.dart';

import '../models/product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  double get unitPrice => CartService.parsePrice(product.price);
  double get subtotal => unitPrice * quantity;
}

class OrderRecord {
  final String orderId;
  final DateTime createdAt;
  final String customerName;
  final String shippingAddress;
  final String paymentMethod;
  final List<CartItem> items;
  final double totalAmount;
  final String status;

  const OrderRecord({
    required this.orderId,
    required this.createdAt,
    required this.customerName,
    required this.shippingAddress,
    required this.paymentMethod,
    required this.items,
    required this.totalAmount,
    this.status = 'Diproses',
  });
}

class CartService extends ChangeNotifier {
  CartService._();

  static final CartService instance = CartService._();

  final List<CartItem> _items = [];
  final List<OrderRecord> _orders = [];

  List<CartItem> get items => List.unmodifiable(_items);
  List<OrderRecord> get orders => List.unmodifiable(_orders);

  int get totalItems => _items.fold(0, (sum, item) => sum + item.quantity);

  double get totalAmount =>
      _items.fold(0.0, (sum, item) => sum + item.subtotal);

  void addToCart(Product product) {
    final index = _items.indexWhere((e) => e.product.asin == product.asin);
    if (index >= 0) {
      _items[index].quantity += 1;
    } else {
      _items.add(CartItem(product: product));
    }
    notifyListeners();
  }

  void updateQuantity(String asin, int delta) {
    final index = _items.indexWhere((e) => e.product.asin == asin);
    if (index < 0) return;

    final nextQty = _items[index].quantity + delta;
    if (nextQty <= 0) {
      _items.removeAt(index);
    } else {
      _items[index].quantity = nextQty;
    }
    notifyListeners();
  }

  void removeFromCart(String asin) {
    _items.removeWhere((e) => e.product.asin == asin);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  OrderRecord placeOrder({
    required String customerName,
    required String shippingAddress,
    required String paymentMethod,
  }) {
    final now = DateTime.now();
    final orderId =
        'ZAPP-${now.millisecondsSinceEpoch.toString().substring(7)}';
    final copiedItems = _items
        .map((e) => CartItem(product: e.product, quantity: e.quantity))
        .toList();

    final order = OrderRecord(
      orderId: orderId,
      createdAt: now,
      customerName: customerName.trim(),
      shippingAddress: shippingAddress.trim(),
      paymentMethod: paymentMethod,
      items: copiedItems,
      totalAmount: totalAmount,
    );

    _orders.insert(0, order);
    _items.clear();
    notifyListeners();
    return order;
  }

  void resetAll() {
    _items.clear();
    _orders.clear();
    notifyListeners();
  }

  static double parsePrice(String? rawPrice) {
    if (rawPrice == null || rawPrice.isEmpty) return 0.0;
    final cleaned = rawPrice.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(cleaned) ?? 0.0;
  }

  static String formatUsd(double amount) {
    final fixed = amount.toStringAsFixed(2);
    final parts = fixed.split('.');
    final intPart = parts[0];
    final buffer = StringBuffer();
    for (int i = 0; i < intPart.length; i++) {
      final reverseIdx = intPart.length - i;
      if (i > 0 && reverseIdx % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(intPart[i]);
    }
    return '\$${buffer.toString()}.${parts[1]}';
  }
}
