import 'package:flutter/material.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_text_styles.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../domain/entities/async_section.dart';

class DashboardAsyncSection<T> extends StatelessWidget {
  final AsyncSection<T> section;
  final Widget Function(T data) builder;
  final Widget loading;
  final bool Function(T data)? isEmpty;
  final Widget Function()? empty;
  final VoidCallback? onRetry;

  const DashboardAsyncSection({
    super.key,
    required this.section,
    required this.builder,
    required this.loading,
    this.isEmpty,
    this.empty,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    if (section.isLoading) return loading;

    if (section.hasError) {
      return _SectionError(message: section.error!, onRetry: onRetry);
    }

    final data = section.data;
    if (data == null) {
      return empty?.call() ?? const _SectionEmpty();
    }

    if (isEmpty != null && isEmpty!(data)) {
      return empty?.call() ?? const _SectionEmpty();
    }

    return builder(data);
  }
}

class _SectionError extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const _SectionError({required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_outlined, color: AppColors.error, size: 28),
          const SizedBox(height: 8),
          Text(
            message,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.error),
            textAlign: TextAlign.center,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Retry'),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionEmpty extends StatelessWidget {
  const _SectionEmpty();

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      icon: Icons.inbox_outlined,
      message: 'No data available yet.',
    );
  }
}
