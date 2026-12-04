import '../../domain/entities/order_entity.dart';

class OrderModel extends OrderEntity {
  const OrderModel({
    required super.id,
    super.userId,
    required super.total,
    required super.status,
    required super.createdAt,
    super.customerEmail,
    super.customerName,
    super.customerPhone,
    super.deliveryArea,
    super.deliveryAddress,
    super.deliveryFee,
    super.notes,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    // `profiles` comes back either as an object (to-one) or a list, depending
    // on how PostgREST frames the embed. It is null for deleted accounts.
    final profiles = json['profiles'];
    Map<String, dynamic>? profile;
    if (profiles is Map<String, dynamic>) {
      profile = profiles;
    } else if (profiles is List && profiles.isNotEmpty) {
      final first = profiles.first;
      if (first is Map) {
        profile = Map<String, dynamic>.from(first);
      }
    }

    final userId = _asString(json['user_id']);
    final rawCustomerName = _asString(json['customer_name']);

    return OrderModel(
      id: _asString(json['id']) ?? '',
      userId: userId,
      total: _asDouble(json['total']),
      status: _asString(json['status']) ?? 'pending',
      // Supabase returns timestamptz as an absolute UTC instant; DateTime.parse
      // preserves the offset so local formatting downstream is correct.
      createdAt:
          DateTime.tryParse(_asString(json['created_at']) ?? '') ??
              DateTime.now(),
      customerEmail:
          _asString(profile?['email']) ?? _asString(json['user_email']),
      customerName: rawCustomerName ??
          (userId == null ? 'Deleted customer' : null),
      customerPhone: _asString(json['customer_phone']),
      deliveryArea: _asString(json['delivery_area']),
      deliveryAddress: _asString(json['delivery_address']),
      deliveryFee: _asDouble(json['delivery_fee']),
      notes: _asString(json['notes']),
    );
  }

  /// Copy with a different [customerEmail].
  OrderModel withCustomerEmail(String? email) => OrderModel(
        id: id,
        userId: userId,
        total: total,
        status: status,
        createdAt: createdAt,
        customerEmail: email,
        customerName: customerName,
        customerPhone: customerPhone,
        deliveryArea: deliveryArea,
        deliveryAddress: deliveryAddress,
        deliveryFee: deliveryFee,
        notes: notes,
      );
}

String? _asString(Object? value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

double _asDouble(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}
