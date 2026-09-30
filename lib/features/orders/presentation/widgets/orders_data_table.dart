import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_text_styles.dart';
import '../../domain/entities/order_entity.dart';
import 'status_badge.dart';

class OrdersDataTable extends StatelessWidget {
  final List<OrderEntity> orders;
  final void Function(String orderId, String status) onStatusChanged;

  const OrdersDataTable({
    super.key,
    required this.orders,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM d, yyyy HH:mm');

    if (orders.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text('No orders found'),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(AppColors.divider),
        columns: const [
          DataColumn(label: Text('Order ID')),
          DataColumn(label: Text('User ID')),
          DataColumn(label: Text('Total')),
          DataColumn(label: Text('Status')),
          DataColumn(label: Text('Date')),
        ],
        rows: orders.map((order) {
          return DataRow(
            cells: [
              DataCell(
                Text(
                  order.id.substring(0, 8),
                  style: AppTextStyles.bodySmall,
                ),
              ),
              DataCell(
                Text(
                  order.userId?.substring(0, 8) ?? '—',
                  style: AppTextStyles.bodySmall,
                ),
              ),
              DataCell(Text('\$${order.total.toStringAsFixed(2)}')),
              DataCell(
                StatusBadge(
                  status: order.status,
                  onStatusChanged: (status) =>
                      onStatusChanged(order.id, status),
                ),
              ),
              DataCell(Text(dateFormat.format(order.createdAt))),
            ],
          );
        }).toList(),
      ),
    );
  }
}
