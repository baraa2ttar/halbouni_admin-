import 'package:flutter/material.dart';

import '../../../../core/constant/app_text_styles.dart';
import '../../domain/entities/dashboard_stats.dart';
import 'dashboard_section_card.dart';
import 'dashboard_sections.dart';

class DashboardDesktopLayout extends StatelessWidget {
  final DashboardStats stats;
  final VoidCallback onRetry;

  const DashboardDesktopLayout({
    super.key,
    required this.stats,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Overview', style: AppTextStyles.bodyLarge),
        const SizedBox(height: 24),
        KpiCardsSection(section: stats.kpis, onRetry: onRetry),
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: DashboardSectionCard(
                title: 'Revenue (Last 7 Days)',
                child: RevenueSection(
                  section: stats.revenue,
                  height: 260,
                  onRetry: onRetry,
                ),
              ),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: DashboardSectionCard(
                title: 'Low Stock Alerts',
                child: LowStockSection(
                  section: stats.lowStock,
                  onRetry: onRetry,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        DashboardSectionCard(
          title: 'Recent Orders',
          child: RecentOrdersSection(
            section: stats.recentOrders,
            onRetry: onRetry,
          ),
        ),
      ],
    );
  }
}
