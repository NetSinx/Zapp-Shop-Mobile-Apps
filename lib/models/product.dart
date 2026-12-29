class Product {
  final String asin;
  final String title;
  final String? price;
  final String? originalPrice;
  final String? currency;
  final String? starRating;
  final int? numRatings;
  final String? productUrl;
  final String? photoUrl;
  final String? availability;
  final bool isBestSeller;
  final bool isAmazonChoice;
  final bool isPrime;
  final String? salesVolume;
  final String? delivery;

  const Product({
    required this.asin,
    required this.title,
    this.price,
    this.originalPrice,
    this.currency,
    this.starRating,
    this.numRatings,
    this.productUrl,
    this.photoUrl,
    this.availability,
    this.isBestSeller = false,
    this.isAmazonChoice = false,
    this.isPrime = false,
    this.salesVolume,
    this.delivery,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      asin: (json['asin'] ?? '').toString(),
      title: (json['product_title'] ?? 'Produk Tanpa Nama').toString(),
      price: json['product_price']?.toString(),
      originalPrice: json['product_original_price']?.toString(),
      currency: json['currency']?.toString(),
      starRating: json['product_star_rating']?.toString(),
      numRatings: _parseInt(json['product_num_ratings']),
      productUrl: json['product_url']?.toString(),
      photoUrl: json['product_photo']?.toString(),
      availability: json['product_availability']?.toString(),
      isBestSeller: json['is_best_seller'] == true,
      isAmazonChoice: json['is_amazon_choice'] == true,
      isPrime: json['is_prime'] == true,
      salesVolume: json['sales_volume']?.toString(),
      delivery: json['delivery']?.toString(),
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }
}

class SearchResponse {
  final int totalProducts;
  final String country;
  final String domain;
  final List<Product> products;

  const SearchResponse({
    required this.totalProducts,
    required this.country,
    required this.domain,
    required this.products,
  });

  factory SearchResponse.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final rawProducts = (data['products'] as List<dynamic>?) ?? <dynamic>[];

    return SearchResponse(
      totalProducts: Product._parseInt(data['total_products']) ?? 0,
      country: (data['country'] ?? 'US').toString(),
      domain: (data['domain'] ?? 'amazon.com').toString(),
      products: rawProducts
          .whereType<Map<String, dynamic>>()
          .map(Product.fromJson)
          .toList(),
    );
  }
}
