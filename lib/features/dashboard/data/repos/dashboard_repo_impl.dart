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



  Future<AsyncSection<KpiData>> _fetchKpis() async {

    var totalBooks = 0;

    var totalOrders = 0;

    var totalRevenue = 0.0;

    var pendingOrders = 0;

    String? booksError;

    String? ordersError;



    try {

      final booksData = await _supabase.from('products').select('id');

      totalBooks = (booksData as List).length;

    } catch (e) {

      booksError = _extractError(e);

    }



    try {

      final ordersData = await _supabase.from('orders').select();

      final orders = (ordersData as List)

          .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))

          .toList();



      totalOrders = orders.length;

      totalRevenue = orders

          .where((o) => o.status == 'paid')

          .fold<double>(0, (sum, o) => sum + o.total);

      pendingOrders = orders.where((o) => o.status == 'pending').length;

    } catch (e) {

      ordersError = _extractError(e);

    }



    if (booksError != null && ordersError != null) {

      return AsyncSection.error(booksError);

    }



    return AsyncSection.success(KpiData(

      totalBooks: totalBooks,

      totalOrders: totalOrders,

      totalRevenue: totalRevenue,

      pendingOrders: pendingOrders,

    ));

  }



  Future<AsyncSection<List<RevenueDataPoint>>> _fetchRevenue() async {

    try {

      final ordersData = await _supabase.from('orders').select();

      final orders = (ordersData as List)

          .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))

          .toList();



      final now = DateTime.now();

      final revenueByDay = List.generate(7, (index) {

        final day = DateTime(now.year, now.month, now.day)

            .subtract(Duration(days: 6 - index));

        final dayRevenue = orders.where((o) {

          if (o.status != 'paid') return false;

          return o.createdAt.year == day.year &&

              o.createdAt.month == day.month &&

              o.createdAt.day == day.day;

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

          .select()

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

      final data = await _supabase

          .from('products')

          .select('id, name, stock')

          .lte('stock', threshold)

          .order('stock')

          .limit(5);



      final items = (data as List)

          .map((item) {

            final map = item as Map<String, dynamic>;

            return LowStockItem(

              id: map['id'] as String,

              name: map['name'] as String,

              stock: (map['stock'] as num).toInt(),

            );

          })

          .toList();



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


