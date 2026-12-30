import 'cart_item.dart';
import 'product.dart';

class OrderRecord {
  final String orderId;
  final DateTime createdAt;
  final String customerName;
  final String shippingAddress;
  final String paymentMethod;
  final String? paymentReference;
  final List<CartItem> items;
  final double totalAmount;
  final String status;

  const OrderRecord({
    required this.orderId,
    required this.createdAt,
    required this.customerName,
    required this.shippingAddress,
    required this.paymentMethod,
    this.paymentReference,
    required this.items,
    required this.totalAmount,
    this.status = 'Lunas',
  });

  List<Map<String, dynamic>> itemsToJson() {
    return items
        .map(
          (item) => {
            'asin': item.product.asin,
            'title': item.product.title,
            'price': item.product.price,
            'photo_url': item.product.photoUrl,
            'quantity': item.quantity,
          },
        )
        .toList();
  }

  factory OrderRecord.fromRow(Map<String, dynamic> row) {
    final rawItems = row['items'];
    final parsedItems = <CartItem>[];
    if (rawItems is List) {
      for (final entry in rawItems) {
        if (entry is Map) {
          final map = Map<String, dynamic>.from(entry);
          parsedItems.add(
            CartItem(
              product: Product(
                asin: map['asin']?.toString() ?? '',
                title: map['title']?.toString() ?? 'Produk',
                price: map['price']?.toString(),
                photoUrl: map['photo_url']?.toString(),
              ),
              quantity: (map['quantity'] as num?)?.toInt() ?? 1,
            ),
          );
        }
      }
    }

    return OrderRecord(
      orderId: row['id']?.toString() ?? '',
      createdAt:
          DateTime.tryParse(row['created_at']?.toString() ?? '')?.toLocal() ??
          DateTime.now(),
      customerName: row['customer_name']?.toString() ?? '',
      shippingAddress: row['shipping_address']?.toString() ?? '',
      paymentMethod: row['payment_method']?.toString() ?? '',
      paymentReference: row['payment_reference']?.toString(),
      items: parsedItems,
      totalAmount: (row['total_amount'] as num?)?.toDouble() ?? 0.0,
      status: row['status']?.toString() ?? 'Lunas',
    );
  }
}
