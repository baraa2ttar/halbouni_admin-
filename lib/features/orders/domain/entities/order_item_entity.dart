import 'package:equatable/equatable.dart';

class OrderItemEntity extends Equatable {
  final String id;
  final String orderId;
  final String productId;
  final int quantity;

  /// Unit price captured at purchase time.
  final double price;

  /// Snapshot from `order_items.product_name`, with the joined product name as
  /// a fallback for old rows written before the snapshot column existed.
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
