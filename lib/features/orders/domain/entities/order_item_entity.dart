import 'package:equatable/equatable.dart';

class OrderItemEntity extends Equatable {
  final String id;
  final String orderId;
  final String productId;
  final int quantity;

  /// Unit price captured at purchase time.
  final double price;

  /// Joined from `products` so the detail view can show what was actually
  /// ordered. `order_items` only stores the product id, and the product may
  /// since have been renamed or archived.
  final String? productName;
  final String? imageUrl;

  const OrderItemEntity({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.quantity,
    required this.price,
    this.productName,
    this.imageUrl,
  });

  double get lineTotal => price * quantity;

  @override
  List<Object?> get props => [
        id,
        orderId,
        productId,
        quantity,
        price,
        productName,
        imageUrl,
      ];
}
