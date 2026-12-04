import 'package:flutter/material.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_text_styles.dart';
import '../../domain/order_status.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final List<String> allowedTransitions;
  final void Function(String newStatus)? onStatusChanged;
  final bool isUpdating;

  const StatusBadge({
    super.key,
    required this.status,
    this.allowedTransitions = const [],
    this.onStatusChanged,
    this.isUpdating = false,
  });

  Color get _color => switch (status) {
        'pending' => AppColors.warning,
        'confirmed' => AppColors.info,
        'out_for_delivery' => AppColors.primary,
        'delivered' => AppColors.success,
        'cancelled' => AppColors.error,
        _ => AppColors.textMuted,
      };

  @override
  Widget build(BuildContext context) {
    if (onStatusChanged == null || allowedTransitions.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: _buildChip(),
      );
    }

    // The menu only offers targets returned by allowed_order_transitions. The
    // server remains the authority and still rejects anything else.
    return PopupMenuButton<String>(
      enabled: !isUpdating,
      tooltip: isUpdating ? 'Updating...' : 'Change status',
      onSelected: onStatusChanged,
      itemBuilder: (context) => allowedTransitions
          .map(
            (target) => PopupMenuItem(
              value: target,
              child: Text(orderStatusLabel(target)),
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
            orderStatusLabel(status),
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
