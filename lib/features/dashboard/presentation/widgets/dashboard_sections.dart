import 'package:flutter/material.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/admin_shell.dart';
import '../../../orders/domain/entities/order_entity.dart';
import '../../domain/entities/async_section.dart';
import '../../domain/entities/dashboard_stats.dart';
import 'dashboard_async_section.dart';
import 'dashboard_section_shimmers.dart';
import 'low_stock_alerts.dart';
import 'recent_orders_table.dart';
import 'revenue_chart.dart';
import 'stat_card.dart';

class KpiCardsSection extends StatelessWidget {
  final AsyncSection<KpiData> section;
  final VoidCallback? onRetry;

  const KpiCardsSection({
    super.key,
    required this.section,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return DashboardAsyncSection<KpiData>(
      section: section,
      onRetry: onRetry,
      loading: const KpiCardsShimmer(),
      builder: (data) => ResponsiveGrid(
        children: [
          StatCard(
            title: 'Total Books',
            value: data.totalBooks.toString(),
            icon: Icons.menu_book,
            color: AppColors.info,
          ),
          StatCard(
            title: 'Total Orders',
            value: data.totalOrders.toString(),
            icon: Icons.receipt_long,
            color: AppColors.primary,
          ),
          StatCard(
            title: 'Revenue (delivered orders)',
            value: formatSyp(data.totalRevenue),
            icon: Icons.attach_money,
            color: AppColors.success,
          ),
          StatCard(
            title: 'Pending Orders',
            value: data.pendingOrders.toString(),
            icon: Icons.pending_actions,
            color: AppColors.warning,
          ),
        ],
      ),
    );
  }
}

class RevenueSection extends StatelessWidget {
  final AsyncSection<List<RevenueDataPoint>> section;
  final double height;
  final VoidCallback? onRetry;

  const RevenueSection({
    super.key,
    required this.section,
    required this.height,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return DashboardAsyncSection<List<RevenueDataPoint>>(
      section: section,
      onRetry: onRetry,
      loading: ChartShimmer(height: height),
      empty: () => SizedBox(
        height: height,
        child: Center(
          child: Text(
            'No revenue data for the last 7 days',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ),
      isEmpty: (data) => data.every((point) => point.revenue == 0),
      builder: (data) => SizedBox(
        height: height,
        child: RevenueChart(dataPoints: data),
      ),
    );
  }
}

class RecentOrdersSection extends StatelessWidget {
  final AsyncSection<List<OrderEntity>> section;
  final VoidCallback? onRetry;

  const RecentOrdersSection({
    super.key,
    required this.section,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return DashboardAsyncSection<List<OrderEntity>>(
      section: section,
      onRetry: onRetry,
      loading: const TableShimmer(),
      empty: () => Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'No recent orders',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ),
      isEmpty: (data) => data.isEmpty,
      builder: (data) => RecentOrdersTable(orders: data),
    );
  }
}

class LowStockSection extends StatelessWidget {
  final AsyncSection<List<LowStockItem>> section;
  final VoidCallback? onRetry;

  const LowStockSection({
    super.key,
    required this.section,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return DashboardAsyncSection<List<LowStockItem>>(
      section: section,
      onRetry: onRetry,
      loading: const ListShimmer(),
      empty: () => const LowStockAlerts(items: []),
      isEmpty: (data) => data.isEmpty,
      builder: (data) => LowStockAlerts(items: data),
    );
  }
}
