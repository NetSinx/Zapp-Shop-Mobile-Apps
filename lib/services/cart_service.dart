import 'package:flutter/foundation.dart';

<<<<<<< HEAD
import '../models/cart_item.dart';
import '../models/product.dart';
import 'cart_repository.dart';
=======
import '../models/product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  double get unitPrice => CartService.parsePrice(product.price);
  double get subtotal => unitPrice * quantity;
}
>>>>>>> origin/master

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

<<<<<<< HEAD
  CartRepository? _repository;
  final List<CartItem> _items = [];
  final List<OrderRecord> _orders = [];
  String? _userId;
  int _sessionGeneration = 0;
=======
  final List<CartItem> _items = [];
  final List<OrderRecord> _orders = [];
>>>>>>> origin/master

  List<CartItem> get items => List.unmodifiable(_items);
  List<OrderRecord> get orders => List.unmodifiable(_orders);

  int get totalItems => _items.fold(0, (sum, item) => sum + item.quantity);

  double get totalAmount =>
      _items.fold(0.0, (sum, item) => sum + item.subtotal);

<<<<<<< HEAD
  Future<void> loadForUser(String userId) async {
    final repository = _requireRepository();
    final generation = ++_sessionGeneration;
    _userId = null;
    _items.clear();
    _orders.clear();
    notifyListeners();

    try {
      final loadedItems = await repository.loadCart(userId);
      if (generation != _sessionGeneration) return;
      _userId = userId;
      _items
        ..clear()
        ..addAll(loadedItems);
      notifyListeners();
    } catch (_) {
      if (generation == _sessionGeneration) {
        _userId = null;
      }
      rethrow;
    }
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
=======
  void addToCart(Product product) {
    final index = _items.indexWhere((e) => e.product.asin == product.asin);
    if (index >= 0) {
      _items[index].quantity += 1;
    } else {
      _items.add(CartItem(product: product));
>>>>>>> origin/master
    }
    notifyListeners();
  }

<<<<<<< HEAD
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
=======
  void updateQuantity(String asin, int delta) {
    final index = _items.indexWhere((e) => e.product.asin == asin);
    if (index < 0) return;

    final nextQty = _items[index].quantity + delta;
    if (nextQty <= 0) {
      _items.removeAt(index);
    } else {
      _items[index].quantity = nextQty;
>>>>>>> origin/master
    }
    notifyListeners();
  }

<<<<<<< HEAD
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
=======
  void removeFromCart(String asin) {
    _items.removeWhere((e) => e.product.asin == asin);
    notifyListeners();
  }

  void clearCart() {
>>>>>>> origin/master
    _items.clear();
    notifyListeners();
  }

<<<<<<< HEAD
  Future<OrderRecord> placeOrder({
    required String customerName,
    required String shippingAddress,
    required String paymentMethod,
  }) async {
    final userId = _requireUserId();
    final repository = _requireRepository();
    if (_items.isEmpty) {
      throw StateError('Keranjang kosong.');
    }

=======
  OrderRecord placeOrder({
    required String customerName,
    required String shippingAddress,
    required String paymentMethod,
  }) {
>>>>>>> origin/master
    final now = DateTime.now();
    final orderId =
        'ZAPP-${now.millisecondsSinceEpoch.toString().substring(7)}';
    final copiedItems = _items
<<<<<<< HEAD
        .map((item) => CartItem(product: item.product, quantity: item.quantity))
        .toList();
=======
        .map((e) => CartItem(product: e.product, quantity: e.quantity))
        .toList();

>>>>>>> origin/master
    final order = OrderRecord(
      orderId: orderId,
      createdAt: now,
      customerName: customerName.trim(),
      shippingAddress: shippingAddress.trim(),
      paymentMethod: paymentMethod,
      items: copiedItems,
      totalAmount: totalAmount,
    );

<<<<<<< HEAD
    await repository.clearCart(userId);
    if (_userId != userId) {
      throw StateError('Sesi pengguna berubah. Silakan coba kembali.');
    }
=======
>>>>>>> origin/master
    _orders.insert(0, order);
    _items.clear();
    notifyListeners();
    return order;
  }

<<<<<<< HEAD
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
=======
  void resetAll() {
>>>>>>> origin/master
    _items.clear();
    _orders.clear();
    notifyListeners();
  }

<<<<<<< HEAD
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

=======
>>>>>>> origin/master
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
