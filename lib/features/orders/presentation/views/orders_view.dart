import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_text_styles.dart';
import '../../../../core/services/setup_service_locator.dart';
import '../../../../core/utils/csv_download.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../../../../core/widgets/admin_shell.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../domain/order_status.dart';
import '../../domain/repos/orders_repo.dart';
import '../manager/orders_cubit/orders_cubit.dart';
import '../widgets/orders_data_table.dart';

class OrdersView extends StatelessWidget {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<OrdersCubit>()..fetchOrders(),
      child: const _OrdersViewBody(),
    );
  }
}

class _OrdersViewBody extends StatelessWidget {
  const _OrdersViewBody();

  Future<void> _pickDateRange(BuildContext context, OrderFilters filters) async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: filters.startDate != null && filters.endDate != null
          ? DateTimeRange(start: filters.startDate!, end: filters.endDate!)
          : null,
    );

    if (!context.mounted || range == null) return;

    context.read<OrdersCubit>().setDateRange(range.start, range.end);
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveUtils.isDesktop(context);

    return BlocConsumer<OrdersCubit, OrdersState>(
      listener: (context, state) {
        final message = switch (state) {
          OrdersFailure(:final message) => message,
          OrdersLoaded(:final feedbackMessage) => feedbackMessage,
          _ => null,
        };
        if (message == null) return;
        final isError = state is OrdersFailure ||
            (state is OrdersLoaded && state.feedbackIsError);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: isError ? AppColors.error : AppColors.success,
          ),
        );
      },
      builder: (context, state) {
        final cubit = context.read<OrdersCubit>();
        final filters =
            state is OrdersLoaded ? state.filters : const OrderFilters();

        return AdminPageContent(
          onRefresh: () => cubit.fetchOrders(),
          child: LoadingOverlay(
            isLoading: state is OrdersLoading,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Track and manage orders',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    if (isDesktop) ...[
                      CustomButton(
                        label: 'Refresh',
                        icon: Icons.refresh,
                        isOutlined: true,
                        onPressed: state is OrdersLoading
                            ? null
                            : () => cubit.fetchOrders(),
                      ),
                      const SizedBox(width: 12),
                    ],
                    CustomButton(
                      label: 'Export CSV',
                      icon: Icons.download,
                      isOutlined: true,
                      onPressed: state is OrdersLoaded
                          ? () async {
                              final csv = await cubit.exportCsv();
                              if (csv != null) {
                                downloadCsv(
                                  csv,
                                  'orders_${DateFormat('yyyyMMdd').format(DateTime.now())}.csv',
                                );
                              }
                            }
                          : null,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 200,
                      child: DropdownButtonFormField<String?>(
                        initialValue: filters.status,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                          isDense: true,
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('All statuses'),
                          ),
                          ...orderStatuses.map(
                            (status) => DropdownMenuItem(
                              value: status,
                              child: Text(orderStatusLabel(status)),
                            ),
                          ),
                        ],
                        onChanged: (value) =>
                            cubit.setStatusFilter(value),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _pickDateRange(context, filters),
                      icon: const Icon(Icons.date_range, size: 18),
                      label: Text(
                        filters.startDate != null && filters.endDate != null
                            ? '${DateFormat('MMM d').format(filters.startDate!)} - ${DateFormat('MMM d').format(filters.endDate!)}'
                            : 'Date range',
                      ),
                    ),
                    if (filters.startDate != null || filters.status != null)
                      TextButton(
                        onPressed: () => cubit.clearFilters(),
                        child: const Text('Clear filters'),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: switch (state) {
                      OrdersFailure() => ErrorView(
                          message: state.message,
                          onRetry: () => cubit.fetchOrders(),
                        ),
                      OrdersLoaded() when state.orders.isEmpty =>
                        const EmptyState(
                          icon: Icons.receipt_long_outlined,
                          message: 'No orders found.',
                        ),
                      OrdersLoaded() => OrdersDataTable(
                          orders: state.orders,
                          transitionsByStatus: state.transitionsByStatus,
                          isUpdating: state.isUpdating,
                          onStatusChanged: (id, status) =>
                              cubit.updateStatus(id, status),
                        ),
                      _ => const SizedBox(height: 300),
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
