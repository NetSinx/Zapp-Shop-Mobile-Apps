import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/product.dart';
import '../services/amazon_api_service.dart';
import '../services/auth_service.dart';
import '../services/cart_service.dart';
import '../utils/error_messages.dart';
import '../widgets/product_card.dart';
import 'cart_page.dart';
import 'orders_page.dart';
import 'product_detail_page.dart';

class HomePage extends StatefulWidget {
  final AmazonApiService? apiService;

  const HomePage({super.key, this.apiService});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const List<String> _electronicsCategories = [
    'Laptop',
    'Smartphone',
    'Headphones',
    'Monitor',
    'Mechanical Keyboard',
    'Smartwatch',
    'Tablet',
    'Camera',
  ];

  static const Map<String, String> _sortOptions = {
    'RELEVANCE': 'Paling Relevan',
    'LOWEST_PRICE': 'Harga Terendah',
    'HIGHEST_PRICE': 'Harga Tertinggi',
    'REVIEWS': 'Rating Tertinggi',
    'NEWEST': 'Terbaru',
  };

  late final AmazonApiService _apiService;
  final TextEditingController _searchController = TextEditingController();

  List<Product> _products = [];
  int _totalProducts = 0;
  int _currentPage = 1;
  String _activeQuery = 'Laptop';
  String _selectedSort = 'RELEVANCE';
  String? _customApiKey;

  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  bool _isAuthError = false;
  bool _isNotFoundError = false;

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? AmazonApiService();
    _searchController.text = _activeQuery;
    _fetchProducts(reset: true);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchProducts({bool reset = false}) async {
    if (reset) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
        _isAuthError = false;
        _isNotFoundError = false;
        _currentPage = 1;
      });
    } else {
      setState(() {
        _isLoadingMore = true;
      });
    }

    try {
      final response = await _apiService.searchProducts(
        query: _activeQuery,
        page: _currentPage,
        sortBy: _selectedSort,
        apiKeyOverride: _customApiKey,
      );

      if (!mounted) return;
      setState(() {
        _totalProducts = response.totalProducts;
        if (reset) {
          _products = response.products;
        } else {
          _products = [..._products, ...response.products];
        }
        _isLoading = false;
        _isLoadingMore = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isAuthError = e.isAuthError;
        _isNotFoundError = e.isNotFound;
        _isLoading = false;
        _isLoadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = friendlyErrorMessage(e);
        _isAuthError = false;
        _isNotFoundError = false;
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  void _onSearchSubmitted(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _activeQuery = trimmed;
    });
    _fetchProducts(reset: true);
  }

  void _onCategorySelected(String category) {
    _searchController.text = category;
    setState(() {
      _activeQuery = category;
    });
    _fetchProducts(reset: true);
  }

  void _loadMore() {
    if (_isLoadingMore) return;
    _currentPage += 1;
    _fetchProducts(reset: false);
  }

  Future<void> _showApiKeyDialog() async {
    final controller = TextEditingController(text: _customApiKey ?? '');

    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Atur RapidAPI Key'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Masukkan X-RapidAPI-Key untuk Real-Time Amazon Data:',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                decoration: const InputDecoration(
                  labelText: 'RapidAPI Key',
                  hintText: 'Tempel key di sini...',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: const Text('Simpan & Muat'),
            ),
          ],
        );
      },
    );

    if (result != null && result.isNotEmpty) {
      setState(() {
        _customApiKey = result;
      });
      _fetchProducts(reset: true);
    }
  }

  Future<void> _signOut() async {
    try {
      await AuthService().signOut();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(friendlyErrorMessage(error))),
        );
    }
  }
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    // final hasKey = ApiConfig.isConfigured(_customApiKey);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/zapp_logo.png',
                width: 34,
                height: 34,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.shopping_bag_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Zapp Shop',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  'Katalog Produk Elektronik',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ],
        ),
        actions: [
          ListenableBuilder(
            listenable: CartService.instance,
            builder: (context, _) {
              final cart = CartService.instance;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Riwayat Pesanan',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const OrdersPage()),
                      );
                    },
                    icon: Badge(
                      isLabelVisible: cart.orders.isNotEmpty,
                      label: Text('${cart.orders.length}'),
                      child: const Icon(Icons.receipt_long_rounded),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Keranjang Belanja',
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
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Akun',
                    onSelected: (value) {
                      if (value == 'sign_out') _signOut();
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        enabled: false,
                        child: Text(
                          Supabase.instance.client.auth.currentUser?.email ??
                              'Akun pengguna',
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'sign_out',
                        child: Text('Keluar'),
                      ),
                    ],
                    icon: const Icon(Icons.account_circle_outlined),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar & Sort
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: _onSearchSubmitted,
                    decoration: InputDecoration(
                      hintText: 'Cari produk elektronik (mis. SSD, Laptop)...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: IconButton(
                        tooltip: 'Cari',
                        icon: const Icon(Icons.arrow_forward_rounded),
                        onPressed: () =>
                            _onSearchSubmitted(_searchController.text),
                      ),
                      filled: true,
                      fillColor: colorScheme.surfaceContainerHighest.withValues(
                        alpha: 0.4,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<String>(
                  tooltip: 'Urutkan',
                  initialValue: _selectedSort,
                  onSelected: (value) {
                    setState(() {
                      _selectedSort = value;
                    });
                    _fetchProducts(reset: true);
                  },
                  itemBuilder: (context) => _sortOptions.entries
                      .map(
                        (e) => PopupMenuItem<String>(
                          value: e.key,
                          child: Text(e.value),
                        ),
                      )
                      .toList(),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest.withValues(
                        alpha: 0.4,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.sort_rounded),
                  ),
                ),
              ],
            ),
          ),

          // Kategori Elektronik Cepat
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _electronicsCategories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = _electronicsCategories[index];
                final isSelected =
                    _activeQuery.toLowerCase() == category.toLowerCase();
                return ChoiceChip(
                  label: Text(category),
                  selected: isSelected,
                  onSelected: (_) => _onCategorySelected(category),
                );
              },
            ),
          ),

          // Info Jumlah Hasil
          if (!_isLoading && _errorMessage == null && _products.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Menampilkan ${_products.length} dari $_totalProducts hasil untuk "$_activeQuery"',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Konten Utama
          Expanded(child: _buildBody(colorScheme)),
        ],
      ),
    );
  }

  Widget _buildBody(ColorScheme colorScheme) {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Mengambil data real-time dari Amazon...'),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _isAuthError
                    ? Icons.vpn_key_off_rounded
                    : _isNotFoundError
                    ? Icons.search_off_rounded
                    : Icons.wifi_off_rounded,
                size: 56,
                color: _isNotFoundError
                    ? colorScheme.outline
                    : colorScheme.error,
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                children: [
                  if (_isAuthError)
                    FilledButton.icon(
                      onPressed: _showApiKeyDialog,
                      icon: const Icon(Icons.key_rounded),
                      label: const Text('Atur API Key'),
                    ),
                  OutlinedButton.icon(
                    onPressed: () => _fetchProducts(reset: true),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    if (_products.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 56,
              color: colorScheme.outline,
            ),
            const SizedBox(height: 10),
            Text('Tidak ada produk ditemukan untuk "$_activeQuery".'),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _fetchProducts(reset: true),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final crossAxisCount = constraints.maxWidth >= 900
              ? 4
              : constraints.maxWidth >= 600
              ? 3
              : 2;

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.66,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final product = _products[index];
                    return ProductCard(
                      product: product,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductDetailPage(product: product),
                          ),
                        );
                      },
                    );
                  }, childCount: _products.length),
                ),
              ),
              if (_products.length < _totalProducts)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    child: _isLoadingMore
                        ? const Center(child: CircularProgressIndicator())
                        : OutlinedButton(
                            onPressed: _loadMore,
                            child: const Text('Muat Lebih Banyak'),
                          ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
