import 'package:csv/csv.dart';
import 'package:dartz/dartz.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/entities/paged_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/friendly_error.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../domain/entities/order_detail_entity.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/order_status.dart';
import '../../domain/repos/orders_repo.dart';
import '../models/order_detail_model.dart';
import '../models/order_model.dart';

class OrdersRepoImpl implements OrdersRepo {
  final SupabaseClient _supabase;

  OrdersRepoImpl({required SupabaseClient supabase}) : _supabase = supabase;

  /// Every column the list needs to deliver a cash-on-delivery order. The
  /// `profiles` embed is nullable for deleted accounts.
  static const _listSelect = 'id, user_id, total, status, created_at, notes, '
      'customer_name, customer_phone, delivery_area, delivery_address, '
      'delivery_fee, profiles(email)';

  @override
  Future<Either<Failure, PagedResult<OrderEntity>>> fetchOrders(
    OrderFilters filters,
  ) async {
    try {
      final offset = (filters.page - 1) * filters.pageSize;

      // Filters must be applied while the builder is still a
      // PostgrestFilterBuilder, before .order()/.range() turn it into a
      // PostgrestTransformBuilder (which doesn't have .eq/.gte/.lte).
      var builder = _supabase.from('orders').select(_listSelect);

      if (filters.status != null && filters.status!.isNotEmpty) {
        builder = builder.eq('status', filters.status!);
      }
      if (filters.startDate != null) {
        builder = builder.gte(
          'created_at',
          filters.startDate!.toIso8601String(),
        );
      }
      if (filters.endDate != null) {
        // `endDate` comes from a date-range picker, so cover the whole day.
        final endOfDay = DateTime(
          filters.endDate!.year,
          filters.endDate!.month,
          filters.endDate!.day,
          23,
          59,
          59,
          999,
        );
        builder = builder.lte('created_at', endOfDay.toIso8601String());
      }

      final response = await builder
          .order('created_at', ascending: false)
          .range(offset, offset + filters.pageSize - 1)
          .count(CountOption.exact);

      final orders = response.data
          .map((row) => OrderModel.fromJson(row))
          .toList(growable: false);

      return right(
        PagedResult(
          items: orders,
          page: filters.page,
          pageSize: filters.pageSize,
          totalCount: response.count,
        ),
      );
    } on PostgrestException catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    } catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    }
  }

  @override
  Future<Either<Failure, OrderDetailEntity>> fetchOrderDetail(String id) async {
    try {
      final data = await _supabase
          .from('orders')
          .select('id, user_id, total, status, created_at, notes, '
              'customer_name, customer_phone, delivery_area, delivery_address, '
              'delivery_fee, profiles(email), '
              'order_items(id, order_id, product_id, product_name, quantity, '
              'price, products(name, image_url))')
          .eq('id', id)
          .single();

      return right(OrderDetailModel.fromJson(data));
    } on PostgrestException catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    } catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    }
  }

  @override
  Future<Either<Failure, List<String>>> fetchAllowedTransitions(
    String currentStatus,
  ) async {
    try {
      final result = await _supabase.rpc(
        'allowed_order_transitions',
        params: {'current_status': currentStatus},
      );
      return right(_asStatusList(result));
    } on PostgrestException catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    } catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    }
  }

  @override
  Future<Either<Failure, void>> updateOrderStatus(
    String id,
    String status,
  ) async {
    try {
      // Status transitions go through the RPC: RLS rejects direct writes to
      // `orders.status` and the function owns the allowed transition graph.
      await _supabase.rpc(
        'update_order_status',
        params: {'order_id': id, 'new_status': status},
      );
      return right(null);
    } on PostgrestException catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    } catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    }
  }

  @override
  Future<Either<Failure, String>> exportOrdersCsv(
    List<OrderEntity> orders,
  ) async {
    try {
      final dateFormat = DateFormat('yyyy-MM-dd HH:mm');
      final rows = [
        [
          'Order',
          'Customer',
          'Phone',
          'Area',
          'Total',
          'Status',
          'Date',
          'Notes',
        ],
        ...orders.map((order) => [
              order.reference,
              order.displayCustomerName,
              order.customerPhone ?? '',
              order.deliveryArea ?? '',
              formatSyp(order.total),
              orderStatusLabel(order.status),
              dateFormat.format(order.createdAt.toLocal()),
              order.notes ?? '',
            ]),
      ];
      return right(const ListToCsvConverter().convert(rows));
    } catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    }
  }
}

List<String> _asStatusList(Object? result) {
  if (result == null) return const [];
  if (result is List) {
    return result
        .whereType<Object>()
        .map((value) => value.toString())
        .where((value) => value.isNotEmpty)
        .toList(growable: false);
  }
  // Postgres may frame a text[] as `{pending,confirmed}` when it comes back
  // through a driver that does not decode arrays.
  final text = result.toString().trim();
  if (text.startsWith('{') && text.endsWith('}')) {
    return text
        .substring(1, text.length - 1)
        .split(',')
        .map((value) => value.trim().replaceAll('"', ''))
        .where((value) => value.isNotEmpty)
        .toList(growable: false);
  }
  return text.isEmpty ? const [] : [text];
}
