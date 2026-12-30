import '../models/cart_item.dart';
import '../models/order_record.dart';

abstract interface class CartRepository {
  Future<List<CartItem>> loadCart(String userId);
  Future<void> saveCartItem(String userId, CartItem item);
  Future<void> removeCartItem(String userId, String asin);
  Future<void> clearCart(String userId);

  Future<List<OrderRecord>> loadOrders(String userId);
  Future<void> saveOrder(String userId, OrderRecord order);
}
