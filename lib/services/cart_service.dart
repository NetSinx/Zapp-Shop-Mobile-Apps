import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/order_record.dart';
import '../models/product.dart';
import 'cart_repository.dart';

export '../models/order_record.dart';

class CartService extends ChangeNotifier {
  CartService._();

  static final CartService instance = CartService._();

  CartRepository? _repository;
  final List<CartItem> _items = [];
  final List<OrderRecord> _orders = [];
  String? _userId;
  int _sessionGeneration = 0;

  List<CartItem> get items => List.unmodifiable(_items);
  List<OrderRecord> get orders => List.unmodifiable(_orders);

  int get totalItems => _items.fold(0, (sum, item) => sum + item.quantity);

  double get totalAmount =>
      _items.fold(0.0, (sum, item) => sum + item.subtotal);

  double get totalOrderSpent =>
      _orders.fold(0.0, (sum, order) => sum + order.totalAmount);

  Future<void> loadForUser(String userId) async {
    final repository = _requireRepository();
    final generation = ++_sessionGeneration;
    _userId = null;
    _items.clear();
    _orders.clear();
    notifyListeners();

    try {
      final results = await Future.wait([
        repository.loadCart(userId),
        repository.loadOrders(userId),
      ]);
      if (generation != _sessionGeneration) return;
      _userId = userId;
      _items
        ..clear()
        ..addAll(results[0] as List<CartItem>);
      _orders
        ..clear()
        ..addAll(results[1] as List<OrderRecord>);
      notifyListeners();
    } catch (_) {
      if (generation == _sessionGeneration) {
        _userId = null;
      }
      rethrow;
    }
  }

  Future<void> refreshOrders() async {
    final userId = _requireUserId();
    final loadedOrders = await _requireRepository().loadOrders(userId);
    if (_userId != userId) return;
    _orders
      ..clear()
      ..addAll(loadedOrders);
    notifyListeners();
  }

  void clearForSignOut() {
    _sessionGeneration++;
    _userId = null;
    _items.clear();
    _orders.clear();
    notifyListeners();
  }

  Future<void> addToCart(Product product) async {
    final userId = _requireUserId();
    final repository = _requireRepository();
    final index = _items.indexWhere(
      (item) => item.product.asin == product.asin,
    );
    final updatedItem = index >= 0
        ? CartItem(
            product: _items[index].product,
            quantity: _items[index].quantity + 1,
          )
        : CartItem(product: product);

    await repository.saveCartItem(userId, updatedItem);
    if (_userId != userId) return;

    if (index >= 0) {
      _items[index].quantity = updatedItem.quantity;
    } else {
      _items.add(updatedItem);
    }
    notifyListeners();
  }

  Future<void> updateQuantity(String asin, int delta) async {
    final userId = _requireUserId();
    final repository = _requireRepository();
    final index = _items.indexWhere((item) => item.product.asin == asin);
    if (index < 0) return;

    final item = _items[index];
    final nextQuantity = item.quantity + delta;
    if (nextQuantity <= 0) {
      await repository.removeCartItem(userId, asin);
      if (_userId != userId) return;
      _items.removeAt(index);
    } else {
      final updatedItem = CartItem(
        product: item.product,
        quantity: nextQuantity,
      );
      await repository.saveCartItem(userId, updatedItem);
      if (_userId != userId) return;
      item.quantity = nextQuantity;
    }
    notifyListeners();
  }

  Future<void> removeFromCart(String asin) async {
    final userId = _requireUserId();
    await _requireRepository().removeCartItem(userId, asin);
    if (_userId != userId) return;
    _items.removeWhere((item) => item.product.asin == asin);
    notifyListeners();
  }

  Future<void> clearCart() async {
    final userId = _requireUserId();
    await _requireRepository().clearCart(userId);
    if (_userId != userId) return;
    _items.clear();
    notifyListeners();
  }

  Future<OrderRecord> placeOrder({
    required String customerName,
    required String shippingAddress,
    required String paymentMethod,
    String? paymentReference,
    String status = 'Lunas',
  }) async {
    final userId = _requireUserId();
    final repository = _requireRepository();
    if (_items.isEmpty) {
      throw StateError('Keranjang kosong.');
    }

    final now = DateTime.now();
    final orderId =
        'ZAPP-${now.millisecondsSinceEpoch.toString().substring(7)}';
    final copiedItems = _items
        .map((item) => CartItem(product: item.product, quantity: item.quantity))
        .toList();
    final order = OrderRecord(
      orderId: orderId,
      createdAt: now,
      customerName: customerName.trim(),
      shippingAddress: shippingAddress.trim(),
      paymentMethod: paymentMethod,
      paymentReference: paymentReference,
      items: copiedItems,
      totalAmount: totalAmount,
      status: status,
    );

    await repository.saveOrder(userId, order);
    await repository.clearCart(userId);
    if (_userId != userId) {
      throw StateError('Sesi pengguna berubah. Silakan coba kembali.');
    }
    _orders.insert(0, order);
    _items.clear();
    notifyListeners();
    return order;
  }

  @visibleForTesting
  void useRepositoryForTesting(CartRepository repository) {
    _repository = repository;
    resetAll();
  }

  void configureRepository(CartRepository repository) {
    _repository = repository;
  }

  @visibleForTesting
  void resetAll() {
    _sessionGeneration++;
    _userId = null;
    _items.clear();
    _orders.clear();
    notifyListeners();
  }

  String _requireUserId() {
    final userId = _userId;
    if (userId == null) {
      throw StateError('Login diperlukan sebelum mengakses keranjang.');
    }
    return userId;
  }

  CartRepository _requireRepository() {
    final repository = _repository;
    if (repository == null) {
      throw StateError('Repository keranjang belum dikonfigurasi.');
    }
    return repository;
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
