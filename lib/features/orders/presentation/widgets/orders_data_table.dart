import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_text_styles.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../../../../core/widgets/admin_shell.dart';
import '../../domain/entities/order_entity.dart';
import 'status_badge.dart';
import 'status_change_confirm.dart';

class OrdersDataTable extends StatelessWidget {
  final List<OrderEntity> orders;
  final Map<String, List<String>> transitionsByStatus;
  final bool isUpdating;
  final void Function(String orderId, String status) onStatusChanged;

  const OrdersDataTable({
    super.key,
    required this.orders,
    required this.transitionsByStatus,
    required this.onStatusChanged,
    this.isUpdating = false,
  });

  Future<void> _requestChange(
    BuildContext context,
    OrderEntity order,
    String status,
  ) async {
    if (await confirmOrderStatusChange(context, status)) {
      onStatusChanged(order.id, status);
    }
  }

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
                allowedTransitions: transitionsByStatus[order.status] ?? const [],
                isUpdating: isUpdating,
                onStatusChanged: (status) =>
                    _requestChange(context, order, status),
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
          DataColumn(label: Text('Date')),
          DataColumn(label: Text('Customer')),
          DataColumn(label: Text('Phone')),
          DataColumn(label: Text('Area')),
          DataColumn(label: Text('Total')),
          DataColumn(label: Text('Status')),
          DataColumn(label: Text('')),
        ],
        rows: orders.map((order) {
          return DataRow(
            // Makes the whole row tappable (ripple + hover) without adding a
            // checkbox column.
            onSelectChanged: (_) =>
                context.push(AppRouter.orderDetailPath(order.id)),
            cells: [
              DataCell(
                Text(order.reference, style: AppTextStyles.bodySmall),
              ),
              DataCell(
                Text(
                  dateFormat.format(order.createdAt.toLocal()),
                  style: AppTextStyles.bodySmall,
                ),
              ),
              DataCell(_CustomerCell(order: order)),
              DataCell(Text(order.customerPhone ?? '\u2014')),
              DataCell(Text(order.deliveryArea ?? '\u2014')),
              DataCell(Text(formatSyp(order.total))),
              DataCell(
                StatusBadge(
                  status: order.status,
                  allowedTransitions:
                      transitionsByStatus[order.status] ?? const [],
                  isUpdating: isUpdating,
                  onStatusChanged: (status) =>
                      _requestChange(context, order, status),
                ),
              ),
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
  final List<String> allowedTransitions;
  final bool isUpdating;
  final void Function(String status) onStatusChanged;

  const _OrderCard({
    required this.order,
    required this.allowedTransitions,
    required this.isUpdating,
    required this.onStatusChanged,
  });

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
                    order.displayCustomerName,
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
            Text(
              'Order ${order.reference}',
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(height: 2),
            Text(
              dateFormat.format(order.createdAt.toLocal()),
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(height: 8),
            _ContactLine(
              icon: Icons.phone_outlined,
              value: order.customerPhone ?? 'No phone',
            ),
            const SizedBox(height: 2),
            _ContactLine(
              icon: Icons.location_on_outlined,
              value: order.deliveryArea ?? 'No delivery area',
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                StatusBadge(
                  status: order.status,
                  allowedTransitions: allowedTransitions,
                  isUpdating: isUpdating,
                  onStatusChanged: onStatusChanged,
                ),
                Text(
                  formatSyp(order.total),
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

class _ContactLine extends StatelessWidget {
  final IconData icon;
  final String value;

  const _ContactLine({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.textMuted),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            style: AppTextStyles.bodySmall,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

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
          order.displayCustomerName,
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
