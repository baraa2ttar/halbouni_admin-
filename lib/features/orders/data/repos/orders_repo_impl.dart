import 'package:csv/csv.dart';
import 'package:dartz/dartz.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/entities/paged_result.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/order_detail_entity.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/repos/orders_repo.dart';
import '../models/order_detail_model.dart';
import '../models/order_model.dart';

class OrdersRepoImpl implements OrdersRepo {
  final SupabaseClient _supabase;

  OrdersRepoImpl({required SupabaseClient supabase}) : _supabase = supabase;

  /// `orders` joined to `profiles` for the customer email. The `profiles` embed
  /// is the to-one FK relationship on `user_id`.
  static const _listSelect = 'id, user_id, total, status, created_at, notes, '
      'profiles(email)';

  @override
  Future<Either<Failure, PagedResult<OrderEntity>>> fetchOrders(
    OrderFilters filters,
  ) async {
    try {
      final offset = (filters.page - 1) * filters.pageSize;

      // Same rule as BooksRepoImpl: filters must be applied while the
      // builder is still a PostgrestFilterBuilder, before .order()/.range()
      // turn it into a PostgrestTransformBuilder (which doesn't have
      // .eq/.gte/.lte). .count() is chained last — it's defined on
      // PostgrestTransformBuilder too, so it still works after order/range.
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
      return left(ServerFailure(e.message));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, OrderDetailEntity>> fetchOrderDetail(String id) async {
    try {
      final data = await _supabase
          .from('orders')
          .select('id, user_id, total, status, created_at, notes, '
              'profiles(email), order_items(id, order_id, product_id, quantity, '
              'price, products(name, image_url))')
          .eq('id', id)
          .single();

      return right(OrderDetailModel.fromJson(data));
    } on PostgrestException catch (e) {
      return left(ServerFailure(e.message));
    } catch (e) {
      return left(ServerFailure(e.toString()));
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
      // When a transition is not allowed the function raises, and PostgREST
      // surfaces it as a PostgrestException whose message is the error text
      // the admin should see.
      await _supabase.rpc(
        'update_order_status',
        params: {'order_id': id, 'new_status': status},
      );
      return right(null);
    } on PostgrestException catch (e) {
      return left(ServerFailure(e.message));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> exportOrdersCsv(
    List<OrderEntity> orders,
  ) async {
    try {
      final dateFormat = DateFormat('yyyy-MM-dd HH:mm');
      final rows = [
        ['Order ID', 'Customer', 'Total', 'Status', 'Date', 'Notes'],
        ...orders.map((order) => [
              order.id,
              order.customerEmail ?? order.userId ?? '',
              order.total.toStringAsFixed(2),
              order.status,
              dateFormat.format(order.createdAt.toLocal()),
              order.notes ?? '',
            ]),
      ];
      return right(const ListToCsvConverter().convert(rows));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }
}
