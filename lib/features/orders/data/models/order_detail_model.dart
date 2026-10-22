import '../../domain/entities/order_detail_entity.dart';
import '../../domain/entities/order_item_entity.dart';
import 'order_model.dart';

class OrderDetailModel extends OrderDetailEntity {
  const OrderDetailModel({required super.order, required super.items});

  factory OrderDetailModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['order_items'];
    final items = rawItems is List
        ? rawItems
            .map((row) => OrderItemModel.fromJson(row as Map<String, dynamic>))
            .toList(growable: false)
        : const <OrderItemEntity>[];

    return OrderDetailModel(
      order: OrderModel.fromJson(json),
      items: items,
    );
  }

  /// Copy with a different customer email on the nested order. `order` is always
  /// an `OrderModel` here, so the cast is safe.
  OrderDetailModel withOrderEmail(String? email) => OrderDetailModel(
        order: (order as OrderModel).withCustomerEmail(email),
        items: items,
      );
}

class OrderItemModel extends OrderItemEntity {
  const OrderItemModel({
    required super.id,
    required super.orderId,
    required super.productId,
    required super.quantity,
    required super.price,
    super.productName,
    super.imageUrl,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    final products = json['products'];
    Map<String, dynamic>? product;
    if (products is Map<String, dynamic>) {
      product = products;
    } else if (products is List && products.isNotEmpty) {
      product = products.first as Map<String, dynamic>;
    }

    return OrderItemModel(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      productId: json['product_id'] as String,
      quantity: (json['quantity'] as num).toInt(),
      price: (json['price'] as num).toDouble(),
      productName: product?['name'] as String?,
      imageUrl: product?['image_url'] as String?,
    );
  }
}
