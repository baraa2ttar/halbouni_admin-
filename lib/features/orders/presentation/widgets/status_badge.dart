import 'package:flutter/material.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_text_styles.dart';
import '../../domain/repos/orders_repo.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final void Function(String newStatus)? onStatusChanged;
  final bool isUpdating;

  static const statuses = OrderStatusTransitions.all;

  const StatusBadge({
    super.key,
    required this.status,
    this.onStatusChanged,
    this.isUpdating = false,
  });

  Color get _color => switch (status) {
        'paid' => AppColors.success,
        'pending' => AppColors.warning,
        'cancelled' => AppColors.error,
        'refunded' => AppColors.info,
        _ => AppColors.textMuted,
      };

  @override
  Widget build(BuildContext context) {
    if (onStatusChanged == null) {
      return _buildChip();
    }

    // Only offer transitions the `update_order_status` RPC accepts. The menu is
    // a convenience, not the guard — the server still rejects anything else and
    // that rejection is surfaced to the user.
    final options = OrderStatusTransitions.forCurrent(status);

    if (options.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: _buildChip(),
      );
    }

    return PopupMenuButton<String>(
      enabled: !isUpdating,
      tooltip: isUpdating ? 'Updating...' : 'Change status',
      onSelected: onStatusChanged,
      itemBuilder: (context) => options
          .map(
            (s) => PopupMenuItem(
              value: s,
              child: Text(s[0].toUpperCase() + s.substring(1)),
            ),
          )
          .toList(),
      child: _buildChip(),
    );
  }

  Widget _buildChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isUpdating) ...[
            SizedBox(
              width: 10,
              height: 10,
              child: CircularProgressIndicator(strokeWidth: 2, color: _color),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            status[0].toUpperCase() + status.substring(1),
            style: AppTextStyles.bodySmall.copyWith(
              color: _color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
