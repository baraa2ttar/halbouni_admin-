import '../../domain/entities/order_entity.dart';

class OrderModel extends OrderEntity {
  const OrderModel({
    required super.id,
    super.userId,
    required super.total,
    required super.status,
    required super.createdAt,
    super.customerEmail,
    super.notes,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    // `profiles` comes back either as an object (to-one) or a list, depending
    // on how PostgREST frames the embed.
    final profiles = json['profiles'];
    Map<String, dynamic>? profile;
    if (profiles is Map<String, dynamic>) {
      profile = profiles;
    } else if (profiles is List && profiles.isNotEmpty) {
      profile = profiles.first as Map<String, dynamic>;
    }

    return OrderModel(
      id: json['id'] as String,
      userId: json['user_id'] as String?,
      total: (json['total'] as num).toDouble(),
      status: json['status'] as String? ?? 'pending',
      // Supabase returns timestamptz as an absolute UTC instant; DateTime.parse
      // preserves the offset so local formatting downstream is correct.
      createdAt: DateTime.parse(json['created_at'] as String),
      customerEmail: profile?['email'] as String? ?? json['user_email'] as String?,
      notes: json['notes'] as String?,
    );
  }

  /// Copy with a different [customerEmail].
  ///
  /// Emails are resolved in a second query rather than through a
  /// `profiles(email)` embed (see `OrderEmailResolver`), so the order has to be
  /// rebuilt once the email is known.
  OrderModel withCustomerEmail(String? email) => OrderModel(
        id: id,
        userId: userId,
        total: total,
        status: status,
        createdAt: createdAt,
        customerEmail: email,
        notes: notes,
      );
}
