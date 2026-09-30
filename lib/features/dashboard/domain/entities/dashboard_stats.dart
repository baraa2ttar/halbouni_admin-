import 'package:equatable/equatable.dart';

import '../../../orders/domain/entities/order_entity.dart';
import 'async_section.dart';

class LowStockItem extends Equatable {
  final String id;
  final String name;
  final int stock;

  const LowStockItem({
    required this.id,
    required this.name,
    required this.stock,
  });

  @override
  List<Object?> get props => [id, name, stock];
}

class RevenueDataPoint extends Equatable {
  final DateTime date;
  final double revenue;

  const RevenueDataPoint({required this.date, required this.revenue});

  @override
  List<Object?> get props => [date, revenue];
}

class KpiData extends Equatable {
  final int totalBooks;
  final int totalOrders;
  final double totalRevenue;
  final int pendingOrders;

  const KpiData({
    required this.totalBooks,
    required this.totalOrders,
    required this.totalRevenue,
    required this.pendingOrders,
  });

  static const zero = KpiData(
    totalBooks: 0,
    totalOrders: 0,
    totalRevenue: 0,
    pendingOrders: 0,
  );

  @override
  List<Object?> get props => [
        totalBooks,
        totalOrders,
        totalRevenue,
        pendingOrders,
      ];
}

class DashboardStats extends Equatable {
  final AsyncSection<KpiData> kpis;
  final AsyncSection<List<RevenueDataPoint>> revenue;
  final AsyncSection<List<OrderEntity>> recentOrders;
  final AsyncSection<List<LowStockItem>> lowStock;

  const DashboardStats({
    required this.kpis,
    required this.revenue,
    required this.recentOrders,
    required this.lowStock,
  });

  factory DashboardStats.loading() => const DashboardStats(
        kpis: AsyncSection.loading(),
        revenue: AsyncSection.loading(),
        recentOrders: AsyncSection.loading(),
        lowStock: AsyncSection.loading(),
      );

  @override
  List<Object?> get props => [kpis, revenue, recentOrders, lowStock];
}
