import 'package:flutter/material.dart';
<<<<<<< HEAD

=======
>>>>>>> origin/master
import '../models/product.dart';
import '../services/cart_service.dart';
import 'cart_page.dart';
import 'checkout_page.dart';

class ProductDetailPage extends StatelessWidget {
  final Product product;

  const ProductDetailPage({super.key, required this.product});

<<<<<<< HEAD
  Future<void> _addToCart(BuildContext context) async {
    try {
      await CartService.instance.addToCart(product);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Gagal menyimpan keranjang: $error')),
        );
      return;
    }
    if (!context.mounted) return;
=======
  void _addToCart(BuildContext context) {
    CartService.instance.addToCart(product);
>>>>>>> origin/master
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Produk ditambahkan ke keranjang'),
          action: SnackBarAction(
            label: 'Keranjang',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CartPage()),
              );
            },
          ),
        ),
      );
  }

<<<<<<< HEAD
  Future<void> _buyNow(BuildContext context) async {
    try {
      await CartService.instance.addToCart(product);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Gagal menyimpan keranjang: $error')),
        );
      return;
    }
    if (!context.mounted) return;
=======
  void _buyNow(BuildContext context) {
    CartService.instance.addToCart(product);
>>>>>>> origin/master
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CheckoutPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final cart = CartService.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Produk'),
        actions: [
          ListenableBuilder(
            listenable: cart,
            builder: (context, _) {
              return IconButton(
                tooltip: 'Keranjang',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CartPage()),
                  );
                },
                icon: Badge(
                  isLabelVisible: cart.totalItems > 0,
                  label: Text('${cart.totalItems}'),
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // Gambar Utama
          Container(
            height: 300,
            width: double.infinity,
            color: Colors.white,
            padding: const EdgeInsets.all(20),
            child: product.photoUrl != null && product.photoUrl!.isNotEmpty
                ? Hero(
                    tag: 'product-${product.asin}-${product.photoUrl}',
                    child: Image.network(
                      product.photoUrl!,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Icon(
                        Icons.devices_other_rounded,
                        size: 72,
                        color: colorScheme.outline,
                      ),
                    ),
                  )
                : Icon(
                    Icons.devices_other_rounded,
                    size: 72,
                    color: colorScheme.outline,
                  ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Badges
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (product.isBestSeller)
                      Chip(
                        label: const Text('Best Seller'),
                        backgroundColor: Colors.orange.shade100,
                        labelStyle: TextStyle(
                          color: Colors.orange.shade900,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                    if (product.isAmazonChoice)
                      Chip(
                        label: const Text("Amazon's Choice"),
                        backgroundColor: colorScheme.primaryContainer,
                        labelStyle: TextStyle(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                    if (product.isPrime)
                      Chip(
                        label: const Text('Prime'),
                        backgroundColor: Colors.blue.shade50,
                        labelStyle: TextStyle(
                          color: Colors.blue.shade800,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
                const SizedBox(height: 10),

                // Judul Produk
                Text(
                  product.title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 10),

                // Rating
                if (product.starRating != null)
                  Row(
                    children: [
                      Icon(
                        Icons.star_rounded,
                        color: Colors.amber.shade700,
                        size: 22,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        product.starRating!,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (product.numRatings != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          '(${product.numRatings} ulasan)',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                const SizedBox(height: 16),

                // Harga
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.45,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Harga',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            product.price ?? 'Tidak tersedia',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.primary,
                            ),
                          ),
                          if (product.originalPrice != null &&
                              product.originalPrice != product.price) ...[
                            const SizedBox(width: 10),
                            Text(
                              product.originalPrice!,
                              style: theme.textTheme.titleMedium?.copyWith(
                                decoration: TextDecoration.lineThrough,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Informasi Tambahan
                _InfoTile(
                  icon: Icons.qr_code_2_rounded,
                  label: 'ASIN',
                  value: product.asin.isNotEmpty ? product.asin : '-',
                ),
                if (product.availability != null &&
                    product.availability!.isNotEmpty)
                  _InfoTile(
                    icon: Icons.inventory_2_outlined,
                    label: 'Ketersediaan',
                    value: product.availability!,
                  ),
                if (product.salesVolume != null &&
                    product.salesVolume!.isNotEmpty)
                  _InfoTile(
                    icon: Icons.trending_up_rounded,
                    label: 'Volume Penjualan',
                    value: product.salesVolume!,
                  ),
                if (product.delivery != null && product.delivery!.isNotEmpty)
                  _InfoTile(
                    icon: Icons.local_shipping_outlined,
                    label: 'Pengiriman',
                    value: product.delivery!,
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _addToCart(context),
                  icon: const Icon(Icons.add_shopping_cart_rounded),
                  label: const Text('Keranjang'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _buyNow(context),
                  icon: const Icon(Icons.flash_on_rounded),
                  label: const Text('Beli Sekarang'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          SizedBox(
            width: 125,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
