import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:z_net_shop/config/api_config.dart';
<<<<<<< HEAD
import 'package:z_net_shop/models/cart_item.dart';
=======
>>>>>>> origin/master
import 'package:z_net_shop/models/product.dart';
import 'package:z_net_shop/pages/home_page.dart';
import 'package:z_net_shop/pages/product_detail_page.dart';
import 'package:z_net_shop/services/amazon_api_service.dart';
import 'package:z_net_shop/services/cart_service.dart';
<<<<<<< HEAD
import 'package:z_net_shop/services/cart_repository.dart';
=======
>>>>>>> origin/master

void main() {
  const samplePayload = {
    'status': 'OK',
    'request_id': 'req-123',
    'data': {
      'total_products': 2,
      'country': 'US',
      'domain': 'amazon.com',
      'products': [
        {
          'asin': 'B08N5WRWNW',
          'product_title': 'Apple MacBook Pro 13.3" - Space Gray',
          'product_price': '\$1,299.00',
          'product_original_price': '\$1,499.00',
          'currency': 'USD',
          'product_star_rating': '4.8',
          'product_num_ratings': 3120,
          'product_url': 'https://www.amazon.com/dp/B08N5WRWNW',
          'product_photo': '',
          'product_availability': 'In Stock',
          'is_best_seller': true,
          'is_amazon_choice': false,
          'is_prime': true,
          'sales_volume': '100+ bought in past month',
          'delivery': 'FREE delivery Tomorrow',
        },
      ],
    },
  };

  group('AmazonApiService', () {
    test(
      'mengirim header & query yang benar dan memparsing respons JSON',
      () async {
        late Uri capturedUri;
        late Map<String, String> capturedHeaders;

        final mockClient = MockClient((request) async {
          capturedUri = request.url;
          capturedHeaders = request.headers;
          return http.Response(jsonEncode(samplePayload), 200);
        });

        final service = AmazonApiService(client: mockClient);
        final result = await service.searchProducts(
          query: 'MacBook Pro',
          apiKeyOverride: 'test-rapidapi-key',
        );

        expect(capturedUri.host, 'real-time-amazon-data.p.rapidapi.com');
        expect(capturedUri.path, '/search');
        expect(capturedUri.queryParameters['query'], 'MacBook Pro');
        expect(capturedUri.queryParameters['country'], 'US');
        expect(capturedUri.queryParameters['category_id'], '172282');
        expect(capturedHeaders['X-RapidAPI-Key'], 'test-rapidapi-key');
        expect(
          capturedHeaders['X-RapidAPI-Host'],
          'real-time-amazon-data.p.rapidapi.com',
        );

        expect(result.totalProducts, 2);
        expect(result.products.length, 1);
        expect(result.products.first.asin, 'B08N5WRWNW');
        expect(
          result.products.first.title,
          'Apple MacBook Pro 13.3" - Space Gray',
        );
        expect(result.products.first.isBestSeller, isTrue);
      },
    );

    test('melempar ApiException saat API Key belum diatur', () async {
      final service = AmazonApiService(
        client: MockClient((_) async => http.Response('{}', 200)),
      );

      expect(
        () => service.searchProducts(
          query: 'Laptop',
          apiKeyOverride: 'YOUR_RAPIDAPI_KEY_HERE',
        ),
        throwsA(isA<ApiException>()),
      );
    });

    test('menolak kata kunci non-elektronik dengan ApiException', () async {
      final service = AmazonApiService(
        client: MockClient((_) async => http.Response('{}', 200)),
      );

      for (final query in [
        'sepatu olahraga',
        'panci stainless',
        'gitar akustik',
      ]) {
        await expectLater(
          () => service.searchProducts(
            query: query,
            apiKeyOverride: 'test-rapidapi-key',
          ),
          throwsA(
            predicate<ApiException>(
              (e) => e.isNotFound && e.message == 'Produk tidak ditemukan.',
            ),
          ),
        );
      }
    });

    test('melempar ApiException saat server mengembalikan 403', () async {
      final service = AmazonApiService(
        client: MockClient((_) async => http.Response('Forbidden', 403)),
      );

      expect(
        () => service.searchProducts(
          query: 'Laptop',
          apiKeyOverride: 'invalid-key',
        ),
        throwsA(
          predicate<ApiException>((e) => e.isAuthError && e.statusCode == 403),
        ),
      );
    });
  });

  group('HomeScreen', () {
    testWidgets('menampilkan daftar produk dan mendukung pencarian', (
      tester,
    ) async {
      final mockClient = MockClient((request) async {
        final q = request.url.queryParameters['query'] ?? '';
        final payload = {
          'status': 'OK',
          'data': {
            'total_products': 1,
            'country': 'US',
            'domain': 'amazon.com',
            'products': [
              {
                'asin': 'ASIN-$q',
                'product_title': 'Produk $q Terbaik',
                'product_price': '\$299.00',
                'product_star_rating': '4.7',
                'product_num_ratings': 120,
                'product_photo': '',
              },
            ],
          },
        };
        return http.Response(jsonEncode(payload), 200);
      });

      final service = AmazonApiService(client: mockClient);
      final apiConfig = ApiConfig();

      await tester.pumpWidget(
        MaterialApp(home: _TestHomeWrapper(service: service)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Zapp Shop'), findsOneWidget);
      if (apiConfig.isConfigured(null)) {
        expect(find.text('Produk Laptop Terbaik'), findsOneWidget);
      } else {
        expect(find.text('Atur API Key'), findsOneWidget);
      }
    });
  });

  group('CartService & Simulasi Order', () {
<<<<<<< HEAD
    setUp(() async {
      CartService.instance.useRepositoryForTesting(_MemoryCartRepository());
      await CartService.instance.loadForUser('test-user');
    });

    test('tambah keranjang, ubah jumlah, dan checkout', () async {
=======
    setUp(() {
      CartService.instance.resetAll();
    });

    test('tambah keranjang, ubah jumlah, dan checkout tanpa login', () {
>>>>>>> origin/master
      final cart = CartService.instance;
      const product = Product(
        asin: 'B08N5WRWNW',
        title: 'Apple MacBook Pro 13.3"',
        price: '\$1,299.00',
      );

<<<<<<< HEAD
      await cart.addToCart(product);
      await cart.addToCart(product);
=======
      cart.addToCart(product);
      cart.addToCart(product);
>>>>>>> origin/master
      expect(cart.totalItems, 2);
      expect(cart.totalAmount, 2598.0);
      expect(CartService.formatUsd(cart.totalAmount), '\$2,598.00');

<<<<<<< HEAD
      await cart.updateQuantity(product.asin, -1);
      expect(cart.totalItems, 1);

      final order = await cart.placeOrder(
=======
      cart.updateQuantity(product.asin, -1);
      expect(cart.totalItems, 1);

      final order = cart.placeOrder(
>>>>>>> origin/master
        customerName: 'Budi Santoso',
        shippingAddress: 'Jl. Merdeka No. 10',
        paymentMethod: 'E-Wallet (QRIS)',
      );

      expect(order.orderId, startsWith('ZAPP-'));
      expect(order.totalAmount, 1299.0);
      expect(cart.items, isEmpty);
      expect(cart.orders.length, 1);
    });

<<<<<<< HEAD
    test('keranjang dimuat kembali khusus untuk pengguna yang sama', () async {
      final cart = CartService.instance;
      const product = Product(
        asin: 'B08N5WRWNW',
        title: 'Apple MacBook Pro',
        price: '\$1,299.00',
      );

      await cart.addToCart(product);
      await cart.loadForUser('other-user');
      expect(cart.items, isEmpty);

      await cart.loadForUser('test-user');
      expect(cart.totalItems, 1);
      expect(cart.items.single.product.asin, product.asin);
    });

    test(
      'logout hanya mengosongkan tampilan, bukan keranjang tersimpan',
      () async {
        final cart = CartService.instance;
        const product = Product(
          asin: 'B08N5WRWNW',
          title: 'Apple MacBook Pro',
          price: '\$1,299.00',
        );

        await cart.addToCart(product);
        cart.clearForSignOut();
        expect(cart.items, isEmpty);

        await cart.loadForUser('test-user');
        expect(cart.totalItems, 1);
        expect(cart.items.single.product.asin, product.asin);
      },
    );

=======
>>>>>>> origin/master
    testWidgets(
      'ProductDetailScreen menampilkan tombol Keranjang dan Beli Sekarang (tanpa tombol Amazon)',
      (tester) async {
        const product = Product(
          asin: 'B0TEST123',
          title: 'Sony WH-1000XM5 Headphones',
          price: '\$349.00',
        );

        await tester.pumpWidget(
          const MaterialApp(home: ProductDetailPage(product: product)),
        );

        expect(find.text('Lihat Produk di Amazon'), findsNothing);
        expect(find.text('Keranjang'), findsOneWidget);
        expect(find.text('Beli Sekarang'), findsOneWidget);

        await tester.tap(find.text('Keranjang'));
<<<<<<< HEAD
        await tester.pumpAndSettle();
=======
        await tester.pump();
>>>>>>> origin/master
        expect(CartService.instance.totalItems, 1);
      },
    );
  });
}

class _TestHomeWrapper extends StatelessWidget {
  final AmazonApiService service;

  const _TestHomeWrapper({required this.service});

  @override
  Widget build(BuildContext context) {
    return HomePage(apiService: service);
  }
}
<<<<<<< HEAD

class _MemoryCartRepository implements CartRepository {
  final Map<String, Map<String, CartItem>> _itemsByUser = {};

  @override
  Future<List<CartItem>> loadCart(String userId) async {
    return (_itemsByUser[userId]?.values ?? const <CartItem>[])
        .map((item) => CartItem(product: item.product, quantity: item.quantity))
        .toList();
  }

  @override
  Future<void> saveCartItem(String userId, CartItem item) async {
    _itemsByUser.putIfAbsent(userId, () => {})[item.product.asin] = CartItem(
      product: item.product,
      quantity: item.quantity,
    );
  }

  @override
  Future<void> removeCartItem(String userId, String asin) async {
    _itemsByUser[userId]?.remove(asin);
  }

  @override
  Future<void> clearCart(String userId) async {
    _itemsByUser.remove(userId);
  }
}
=======
>>>>>>> origin/master
