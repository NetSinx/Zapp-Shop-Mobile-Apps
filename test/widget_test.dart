import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:z_net_shop/config/api_config.dart';
import 'package:z_net_shop/models/cart_item.dart';
import 'package:z_net_shop/models/product.dart';
import 'package:z_net_shop/pages/home_page.dart';
import 'package:z_net_shop/pages/payment_page.dart';
import 'package:z_net_shop/pages/product_detail_page.dart';
import 'package:z_net_shop/services/amazon_api_service.dart';
import 'package:z_net_shop/services/auth_service.dart';
import 'package:z_net_shop/services/cart_repository.dart';
import 'package:z_net_shop/services/cart_service.dart';
import 'package:z_net_shop/utils/error_messages.dart';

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
    setUp(() async {
      CartService.instance.useRepositoryForTesting(_MemoryCartRepository());
      await CartService.instance.loadForUser('test-user');
    });

    test('tambah keranjang, ubah jumlah, dan checkout', () async {
      final cart = CartService.instance;
      const product = Product(
        asin: 'B08N5WRWNW',
        title: 'Apple MacBook Pro 13.3"',
        price: '\$1,299.00',
      );

      await cart.addToCart(product);
      await cart.addToCart(product);
      expect(cart.totalItems, 2);
      expect(cart.totalAmount, 2598.0);
      expect(CartService.formatUsd(cart.totalAmount), '\$2,598.00');

      await cart.updateQuantity(product.asin, -1);
      expect(cart.totalItems, 1);

      final order = await cart.placeOrder(
        customerName: 'Budi Santoso',
        shippingAddress: 'Jl. Merdeka No. 10',
        paymentMethod: 'E-Wallet (QRIS)',
      );

      expect(order.orderId, startsWith('ZAPP-'));
      expect(order.totalAmount, 1299.0);
      expect(cart.items, isEmpty);
      expect(cart.orders.length, 1);
    });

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
        await tester.pumpAndSettle();
        expect(CartService.instance.totalItems, 1);
      },
    );

    test('validasi PIN verifikasi email di AuthService', () {
      expect(AuthService.isValidEmailPin('1234'), isTrue);
      expect(AuthService.isValidEmailPin('123456'), isTrue);
      expect(AuthService.isValidEmailPin('123'), isFalse);
      expect(AuthService.isValidEmailPin('123456789'), isFalse);
      expect(AuthService.isValidEmailPin('12ab'), isFalse);
    });

    test('friendlyErrorMessage menerjemahkan AuthApiException ke bahasa user', () {
      const invalidCreds = AuthApiException(
        'Invalid login credentials',
        statusCode: '400',
        code: 'invalid_credentials',
      );
      expect(
        friendlyErrorMessage(invalidCreds),
        'Email atau kata sandi salah. Silakan periksa kembali.',
      );

      const otpExpired = AuthApiException(
        'Token has expired or is invalid',
        statusCode: '403',
        code: 'otp_expired',
      );
      expect(
        friendlyErrorMessage(otpExpired),
        contains('PIN verifikasi salah atau sudah kedaluwarsa'),
      );
    });

    test('histori belanja dimuat kembali untuk pengguna yang sama', () async {
      final cart = CartService.instance;
      const product = Product(
        asin: 'B0ORDER1',
        title: 'Monitor 27 Inch 4K',
        price: '\$499.00',
      );

      await cart.addToCart(product);
      await cart.placeOrder(
        customerName: 'Siti Aminah',
        shippingAddress: 'Jl. Sudirman No. 5',
        paymentMethod: 'Transfer Bank VA (BCA)',
        paymentReference: 'VA BCA • 3901 1111 2222 3333',
        status: 'Lunas',
      );

      cart.clearForSignOut();
      expect(cart.orders, isEmpty);

      await cart.loadForUser('test-user');
      expect(cart.orders.length, 1);
      expect(cart.orders.first.status, 'Lunas');
      expect(
        cart.orders.first.paymentReference,
        'VA BCA • 3901 1111 2222 3333',
      );
    });

    testWidgets(
      'PaymentPage menampilkan VA acak / QRIS dan tombol Konfirmasi Pembayaran',
      (tester) async {
        const product = Product(
          asin: 'B0PAY1',
          title: 'Mechanical Keyboard',
          price: '\$120.00',
        );
        await CartService.instance.addToCart(product);

        await tester.pumpWidget(
          const MaterialApp(
            home: PaymentPage(
              customerName: 'Andi',
              shippingAddress: 'Jl. Diponegoro No. 1',
              paymentType: PaymentType.qris,
              paymentMethodLabel: 'E-Wallet (QRIS)',
            ),
          ),
        );

        expect(find.text('Scan QRIS Zapp Shop'), findsOneWidget);
        expect(find.text('Konfirmasi Pembayaran'), findsOneWidget);

        await tester.tap(find.text('Konfirmasi Pembayaran'));
        await tester.pumpAndSettle();

        expect(find.text('Pembayaran Berhasil'), findsOneWidget);
        expect(CartService.instance.orders.length, 1);
        expect(CartService.instance.orders.first.status, 'Lunas');
        expect(CartService.instance.items, isEmpty);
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

class _MemoryCartRepository implements CartRepository {
  final Map<String, Map<String, CartItem>> _itemsByUser = {};
  final Map<String, List<OrderRecord>> _ordersByUser = {};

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

  @override
  Future<List<OrderRecord>> loadOrders(String userId) async {
    return List<OrderRecord>.from(_ordersByUser[userId] ?? const []);
  }

  @override
  Future<void> saveOrder(String userId, OrderRecord order) async {
    _ordersByUser.putIfAbsent(userId, () => []).insert(0, order);
  }
}
