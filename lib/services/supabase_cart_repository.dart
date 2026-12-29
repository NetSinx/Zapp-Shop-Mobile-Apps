import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import 'cart_repository.dart';

class SupabaseCartRepository implements CartRepository {
  SupabaseClient get _client => Supabase.instance.client;

  @override
  Future<List<CartItem>> loadCart(String userId) async {
    final rows = await _client
        .from('cart_items')
        .select('asin, title, price, photo_url, quantity')
        .eq('user_id', userId)
        .order('title');

    return rows.map((row) {
      final data = Map<String, dynamic>.from(row);
      return CartItem(
        product: Product(
          asin: data['asin'] as String,
          title: data['title'] as String,
          price: data['price'] as String?,
          photoUrl: data['photo_url'] as String?,
        ),
        quantity: data['quantity'] as int,
      );
    }).toList();
  }

  @override
  Future<void> saveCartItem(String userId, CartItem item) async {
    await _client.from('cart_items').upsert({
      'user_id': userId,
      'asin': item.product.asin,
      'title': item.product.title,
      'price': item.product.price,
      'photo_url': item.product.photoUrl,
      'quantity': item.quantity,
    }, onConflict: 'user_id,asin');
  }

  @override
  Future<void> removeCartItem(String userId, String asin) async {
    await _client
        .from('cart_items')
        .delete()
        .eq('user_id', userId)
        .eq('asin', asin);
  }

  @override
  Future<void> clearCart(String userId) async {
    await _client.from('cart_items').delete().eq('user_id', userId);
  }
}
