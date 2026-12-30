import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/cart_item.dart';
import '../models/order_record.dart';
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

  @override
  Future<List<OrderRecord>> loadOrders(String userId) async {
    try {
      final rows = await _client
          .from('orders')
          .select(
            'id, customer_name, shipping_address, payment_method, '
            'payment_reference, items, total_amount, status, created_at',
          )
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return rows
          .map((row) => OrderRecord.fromRow(Map<String, dynamic>.from(row)))
          .toList();
    } on PostgrestException catch (error) {
      // Jika tabel orders belum dibuat di Supabase SQL Editor, fallback aman.
      if (error.code == '42P01' || error.code == 'PGRST205') {
        debugPrint(
          'Tabel public.orders belum tersedia di Supabase. Jalankan supabase/schema.sql.',
        );
        return const [];
      }
      rethrow;
    }
  }

  @override
  Future<void> saveOrder(String userId, OrderRecord order) async {
    try {
      await _client.from('orders').insert({
        'id': order.orderId,
        'user_id': userId,
        'customer_name': order.customerName,
        'shipping_address': order.shippingAddress,
        'payment_method': order.paymentMethod,
        'payment_reference': order.paymentReference,
        'items': order.itemsToJson(),
        'total_amount': order.totalAmount,
        'status': order.status,
        'created_at': order.createdAt.toUtc().toIso8601String(),
      });
    } on PostgrestException catch (error) {
      if (error.code == '42P01' || error.code == 'PGRST205') {
        debugPrint(
          'Tabel public.orders belum tersedia di Supabase; order disimpan di memori lokal sesi ini.',
        );
        return;
      }
      rethrow;
    }
  }
}
