import 'package:equatable/equatable.dart';

class OrderEntity extends Equatable {
  final String id;
  final String? userId;
  final double total;
  final String status;
  final DateTime createdAt;

  /// Joined from `profiles` when it still exists. A deleted account leaves
  /// `user_id` null and no profile row, so this is legitimately absent.
  final String? customerEmail;

  final String? customerName;
  final String? customerPhone;
  final String? deliveryArea;
  final String? deliveryAddress;
  final double deliveryFee;

  /// `orders.notes` — free-text note left by the customer at checkout.
  final String? notes;

  const OrderEntity({
    required this.id,
    this.userId,
    required this.total,
    required this.status,
    required this.createdAt,
    this.customerEmail,
    this.customerName,
    this.customerPhone,
    this.deliveryArea,
    this.deliveryAddress,
    this.deliveryFee = 0,
    this.notes,
  });

  /// Short uppercase reference used in lists and the detail header.
  String get reference {
    final trimmed = id.trim();
    if (trimmed.isEmpty) return '';
    final short = trimmed.length <= 8 ? trimmed : trimmed.substring(0, 8);
    return short.toUpperCase();
  }

  /// Customer name safe to render, including the deleted-account case.
  String get displayCustomerName {
    final name = customerName?.trim();
    if (name != null && name.isNotEmpty) return name;
    if (userId == null) return 'Deleted customer';
    return 'Unknown customer';
  }

  bool get hasCustomerEmail =>
      customerEmail != null && customerEmail!.trim().isNotEmpty;

  /// The server owns `total` and `delivery_fee`; this is their difference for
  /// display only.
  double get itemsTotal {
    final value = total - deliveryFee;
    return value < 0 ? 0 : value;
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        total,
        status,
        createdAt,
        customerEmail,
        customerName,
        customerPhone,
        deliveryArea,
        deliveryAddress,
        deliveryFee,
        notes,
      ];
}
