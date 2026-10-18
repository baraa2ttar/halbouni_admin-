import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/failure.dart';
import '../../../orders/data/models/order_model.dart';
import '../../../orders/domain/entities/order_entity.dart';
import '../../domain/entities/async_section.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../../domain/repos/dashboard_repo.dart';

class DashboardRepoImpl implements DashboardRepo {
  final SupabaseClient _supabase;

  DashboardRepoImpl({required SupabaseClient supabase}) : _supabase = supabase;

  @override
  Future<Either<Failure, DashboardStats>> fetchStats() async {
    final results = await Future.wait([
      _fetchKpis(),
      _fetchRevenue(),
      _fetchRecentOrders(),
      _fetchLowStockItems(),
    ]);

    return right(DashboardStats(
      kpis: results[0] as AsyncSection<KpiData>,
      revenue: results[1] as AsyncSection<List<RevenueDataPoint>>,
      recentOrders: results[2] as AsyncSection<List<OrderEntity>>,
      lowStock: results[3] as AsyncSection<List<LowStockItem>>,
    ));
  }

  /// COUNT/SUM computed in Postgres via `admin_dashboard_kpis()`, not by
  /// downloading every `products`/`orders` row into Dart. The old version did
  /// exactly that — besides being wasteful, it was silently wrong past
  /// PostgREST's default 1000-row cap, since a cut-off row set still "counts"
  /// as a successful response.
  Future<AsyncSection<KpiData>> _fetchKpis() async {
    try {
      final data = await _supabase.rpc('admin_dashboard_kpis') as Map;
      return AsyncSection.success(KpiData(
        totalBooks: (data['total_books'] as num).toInt(),
        totalOrders: (data['total_orders'] as num).toInt(),
        totalRevenue: (data['total_revenue'] as num).toDouble(),
        pendingOrders: (data['pending_orders'] as num).toInt(),
      ));
    } catch (e) {
      return AsyncSection.error(_extractError(e));
    }
  }

  /// Scoped to the last 8 UTC days (comfortably covers "last 7 local days" in
  /// any timezone) instead of every order ever placed, and buckets using the
  /// *viewer's* local calendar day — the previous version compared
  /// `createdAt` (UTC) directly against a local `DateTime.now()`-based day,
  /// so for anyone east of UTC, early-morning orders landed on the wrong bar.
  Future<AsyncSection<List<RevenueDataPoint>>> _fetchRevenue() async {
    try {
      final since = DateTime.now().toUtc().subtract(const Duration(days: 8));
      final ordersData = await _supabase
          .from('orders')
          .select('total, status, created_at')
          .gte('created_at', since.toIso8601String());

      final orders = (ordersData as List)
          .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
          .toList();

      final now = DateTime.now();
      final revenueByDay = List.generate(7, (index) {
        final day = DateTime(now.year, now.month, now.day)
            .subtract(Duration(days: 6 - index));

        final dayRevenue = orders.where((o) {
          if (o.status != 'paid') return false;
          final local = o.createdAt.toLocal();
          return local.year == day.year &&
              local.month == day.month &&
              local.day == day.day;
        }).fold<double>(0, (sum, o) => sum + o.total);

        return RevenueDataPoint(date: day, revenue: dayRevenue);
      });

      return AsyncSection.success(revenueByDay);
    } catch (e) {
      return AsyncSection.error(_extractError(e));
    }
  }

  Future<AsyncSection<List<OrderEntity>>> _fetchRecentOrders() async {
    try {
      final ordersData = await _supabase
          .from('orders')
          .select('id, user_id, total, status, created_at, notes, profiles(email)')
          .order('created_at', ascending: false)
          .limit(5);

      final orders = (ordersData as List)
          .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
          .toList();

      return AsyncSection.success(orders);
    } catch (e) {
      return AsyncSection.error(_extractError(e));
    }
  }

  Future<AsyncSection<List<LowStockItem>>> _fetchLowStockItems() async {
    try {
      const threshold = 5;
      // `products.stock_quantity` is the real column name. The old query
      // selected `stock`, which doesn't exist, so this card has been
      // erroring (gracefully, into AsyncSection.error) on every dashboard
      // load.
      final data = await _supabase
          .from('products')
          .select('id, name, stock_quantity')
          .lte('stock_quantity', threshold)
          .order('stock_quantity')
          .limit(5);

      final items = (data as List).map((item) {
        final map = item as Map<String, dynamic>;
        return LowStockItem(
          id: map['id'] as String,
          name: map['name'] as String,
          stock: (map['stock_quantity'] as num).toInt(),
        );
      }).toList();

      return AsyncSection.success(items);
    } catch (e) {
      return AsyncSection.error(_extractError(e));
    }
  }

  String _extractError(Object e) {
    if (e is PostgrestException) return e.message;
    return e.toString();
  }
}
