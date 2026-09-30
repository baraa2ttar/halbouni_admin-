import 'package:equatable/equatable.dart';

class OrderEntity extends Equatable {
  final String id;
  final String? userId;
  final double total;
  final String status;
  final DateTime createdAt;

  /// Joined from `profiles` (an admin-read policy exists for it) so admins can
  /// see who placed an order without opening the auth dashboard.
  final String? customerEmail;

  /// `orders.notes` — free-text note left by the customer at checkout.
  final String? notes;

  const OrderEntity({
    required this.id,
    this.userId,
    required this.total,
    required this.status,
    required this.createdAt,
    this.customerEmail,
    this.notes,
  });

  @override
  List<Object?> get props =>
      [id, userId, total, status, createdAt, customerEmail, notes];
}
