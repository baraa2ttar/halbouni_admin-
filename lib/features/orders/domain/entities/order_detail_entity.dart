import 'package:equatable/equatable.dart';

import 'order_entity.dart';
import 'order_item_entity.dart';

/// An order plus its line items, as shown by the order detail screen.
class OrderDetailEntity extends Equatable {
  final OrderEntity order;
  final List<OrderItemEntity> items;

  const OrderDetailEntity({required this.order, required this.items});

  @override
  List<Object?> get props => [order, items];
}
