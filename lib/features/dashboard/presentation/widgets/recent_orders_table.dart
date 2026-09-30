import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_text_styles.dart';
import '../../../orders/domain/entities/order_entity.dart';
import '../../../orders/presentation/widgets/status_badge.dart';

class RecentOrdersTable extends StatelessWidget {
  final List<OrderEntity> orders;

  const RecentOrdersTable({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'No recent orders',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    final dateFormat = DateFormat('MMM d, yyyy');

    return DataTable(
      headingRowColor: WidgetStateProperty.all(AppColors.divider),
      columns: const [
        DataColumn(label: Text('Order')),
        DataColumn(label: Text('Total')),
        DataColumn(label: Text('Status')),
        DataColumn(label: Text('Date')),
      ],
      rows: orders.map((order) {
        return DataRow(
          cells: [
            DataCell(Text(order.id.substring(0, 8))),
            DataCell(Text('\$${order.total.toStringAsFixed(2)}')),
            DataCell(StatusBadge(status: order.status)),
            DataCell(Text(dateFormat.format(order.createdAt))),
          ],
        );
      }).toList(),
    );
  }
}
