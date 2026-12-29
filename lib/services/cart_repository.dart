import '../models/cart_item.dart';

abstract interface class CartRepository {
  Future<List<CartItem>> loadCart(String userId);
  Future<void> saveCartItem(String userId, CartItem item);
  Future<void> removeCartItem(String userId, String asin);
  Future<void> clearCart(String userId);
}
