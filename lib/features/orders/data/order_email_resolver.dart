import 'package:supabase_flutter/supabase_flutter.dart';

import 'models/order_model.dart';

/// Resolves customer emails for orders without a PostgREST `profiles(email)`
/// embed.
///
/// An embed requires `orders.user_id` → `profiles.id` to be registered as a
/// relationship in PostgREST's schema cache. On this project it isn't, so
/// `select('..., profiles(email)')` fails with:
///
///     could not find a relationship between "orders" and "profiles"
///
/// A plain `in` filter on `profiles` needs no relationship at all, so it works
/// whether or not that FK is ever added. If `profiles` turns out to be
/// unreadable (no admin-read policy, missing column, …) the error is swallowed
/// and callers simply get no emails — which the UI already handles by falling
/// back to the user id.
class OrderEmailResolver {
  final SupabaseClient _supabase;

  const OrderEmailResolver({required SupabaseClient supabase})
      : _supabase = supabase;

  /// Maps `profiles.id` → `profiles.email` for [userIds].
  Future<Map<String, String>> emailsFor(Iterable<String?> userIds) async {
    final ids = userIds.whereType<String>().toSet().toList(growable: false);
    if (ids.isEmpty) return const {};

    try {
      final rows = await _supabase
          .from('profiles')
          .select('id, email')
          .inFilter('id', ids);

      return {
        for (final row in rows as List)
          if (row is Map && row['id'] != null && row['email'] != null)
            row['id'] as String: row['email'] as String,
      };
    } catch (_) {
      return const {};
    }
  }

  /// Returns [orders] with `customerEmail` filled in where a profile was found.
  Future<List<OrderModel>> attachEmails(List<OrderModel> orders) async {
    final emails = await emailsFor(orders.map((o) => o.userId));
    return orders
        .map((o) => o.withCustomerEmail(emails[o.userId] ?? o.customerEmail))
        .toList(growable: false);
  }
}
