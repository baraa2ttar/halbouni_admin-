import '../../domain/entities/order_detail_entity.dart';
import '../../domain/entities/order_item_entity.dart';
import 'order_model.dart';

class OrderDetailModel extends OrderDetailEntity {
  const OrderDetailModel({required super.order, required super.items});

  factory OrderDetailModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['order_items'];
    final items = rawItems is List
        ? rawItems
            .whereType<Map>()
            .map(
              (row) => OrderItemModel.fromJson(
                Map<String, dynamic>.from(row),
              ),
            )
            .toList(growable: false)
        : const <OrderItemEntity>[];

    return OrderDetailModel(
      order: OrderModel.fromJson(json),
      items: items,
    );
  }

  /// Copy with a different customer email on the nested order.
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
      final first = products.first;
      if (first is Map) {
        product = Map<String, dynamic>.from(first);
      }
    }

    return OrderItemModel(
      id: _asString(json['id']) ?? '',
      orderId: _asString(json['order_id']) ?? '',
      productId: _asString(json['product_id']) ?? '',
      quantity: _asInt(json['quantity']),
      price: _asDouble(json['price']),
      productName:
          _asString(json['product_name']) ?? _asString(product?['name']),
      imageUrl: _asString(product?['image_url']),
    );
  }
}

String? _asString(Object? value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

int _asInt(Object? value) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double _asDouble(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}
