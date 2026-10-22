import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_text_styles.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../../../../core/widgets/admin_shell.dart';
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
    if (orders.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text('No orders found'),
        ),
      );
    }

    // A horizontally-scrolling DataTable just gets narrower on a phone, it
    // doesn't actually become usable — swap to stacked cards on a phone and a
    // two-column card grid on a tablet.
    if (!ResponsiveUtils.isDesktop(context)) {
      return ResponsiveCardList(
        cards: orders
            .map(
              (order) => _OrderCard(
                order: order,
                onStatusChanged: onStatusChanged,
              ),
            )
            .toList(),
      );
    }

    final dateFormat = DateFormat('MMM d, yyyy HH:mm');

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        showCheckboxColumn: false,
        headingRowColor: WidgetStateProperty.all(AppColors.divider),
        headingTextStyle: AppTextStyles.label.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
        dataRowMinHeight: 56,
        columns: const [
          DataColumn(label: Text('Order')),
          DataColumn(label: Text('Customer')),
          DataColumn(label: Text('Total')),
          DataColumn(label: Text('Status')),
          DataColumn(label: Text('Date')),
          DataColumn(label: Text('')),
        ],
        rows: orders.map((order) {
          return DataRow(
            // Makes the whole row tappable (ripple + hover) without adding a
            // checkbox column — this is the only way to reach the order
            // detail screen (and the notes on it) from here.
            onSelectChanged: (_) =>
                context.push(AppRouter.orderDetailPath(order.id)),
            cells: [
              DataCell(
                Text(order.id.substring(0, 8), style: AppTextStyles.bodySmall),
              ),
              DataCell(_CustomerCell(order: order)),
              DataCell(Text('\$${order.total.toStringAsFixed(2)}')),
              DataCell(
                StatusBadge(
                  status: order.status,
                  onStatusChanged: (status) =>
                      onStatusChanged(order.id, status),
                ),
              ),
              DataCell(Text(dateFormat.format(order.createdAt.toLocal()))),
              DataCell(
                const Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

/// One order as a card, shared by the phone (single column) and tablet (two
/// column) presentations.
class _OrderCard extends StatelessWidget {
  final OrderEntity order;
  final void Function(String orderId, String status) onStatusChanged;

  const _OrderCard({required this.order, required this.onStatusChanged});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM d, HH:mm');
    final hasNotes = order.notes != null && order.notes!.trim().isNotEmpty;

    return InkWell(
      onTap: () => context.push(AppRouter.orderDetailPath(order.id)),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    order.customerEmail ??
                        order.userId?.substring(0, 8) ??
                        'Order #${order.id.substring(0, 8)}',
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (hasNotes)
                  const Padding(
                    padding: EdgeInsets.only(left: 6),
                    child: Icon(
                      Icons.sticky_note_2_outlined,
                      size: 16,
                      color: AppColors.primary,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text('Order #${order.id.substring(0, 8)}',
                style: AppTextStyles.bodySmall),
            const SizedBox(height: 2),
            Text(
              dateFormat.format(order.createdAt.toLocal()),
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                StatusBadge(
                  status: order.status,
                  onStatusChanged: (status) =>
                      onStatusChanged(order.id, status),
                ),
                Text(
                  '\$${order.total.toStringAsFixed(2)}',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Customer email when available (the admin-read policy on `profiles` makes
/// this possible), with a note indicator so an order with delivery notes is
/// visible from the list, not just once you open it.
class _CustomerCell extends StatelessWidget {
  final OrderEntity order;
  const _CustomerCell({required this.order});

  @override
  Widget build(BuildContext context) {
    final hasNotes = order.notes != null && order.notes!.trim().isNotEmpty;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          order.customerEmail ?? order.userId?.substring(0, 8) ?? '\u2014',
          style: AppTextStyles.bodySmall,
        ),
        if (hasNotes) ...[
          const SizedBox(width: 6),
          const Tooltip(
            message: 'Has delivery notes',
            child: Icon(
              Icons.sticky_note_2_outlined,
              size: 14,
              color: AppColors.primary,
            ),
          ),
        ],
      ],
    );
  }
}
