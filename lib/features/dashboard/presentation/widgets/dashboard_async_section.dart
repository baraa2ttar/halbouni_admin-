import 'package:flutter/material.dart';

import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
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
    return ErrorView(
      title: 'Could not load this section',
      message: message,
      onRetry: onRetry,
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
