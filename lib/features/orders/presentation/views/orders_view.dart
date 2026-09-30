import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_text_styles.dart';
import '../../../../core/services/setup_service_locator.dart';
import '../../../../core/utils/csv_download.dart';
import '../../../../core/widgets/admin_shell.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../domain/repos/orders_repo.dart';
import '../manager/orders_cubit/orders_cubit.dart';
import '../widgets/orders_data_table.dart';
import '../widgets/status_badge.dart';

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

    context.read<OrdersCubit>().fetchOrders(
          filters: OrderFilters(
            status: filters.status,
            startDate: range.start,
            endDate: range.end,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return AdminPageContent(
      child: BlocConsumer<OrdersCubit, OrdersState>(
        listener: (context, state) {
          if (state is OrdersFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          final filters =
              state is OrdersLoaded ? state.filters : const OrderFilters();

          return LoadingOverlay(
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
                    CustomButton(
                      label: 'Export CSV',
                      icon: Icons.download,
                      isOutlined: true,
                      onPressed: state is OrdersLoaded
                          ? () async {
                              final csv =
                                  await context.read<OrdersCubit>().exportCsv();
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
                      width: 180,
                      child: DropdownButtonFormField<String?>(
                        value: filters.status,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                          isDense: true,
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('All statuses'),
                          ),
                          ...StatusBadge.statuses.map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(
                                s[0].toUpperCase() + s.substring(1),
                              ),
                            ),
                          ),
                        ],
                        onChanged: (value) => context
                            .read<OrdersCubit>()
                            .fetchOrders(
                              filters: OrderFilters(
                                status: value,
                                startDate: filters.startDate,
                                endDate: filters.endDate,
                              ),
                            ),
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
                        onPressed: () =>
                            context.read<OrdersCubit>().fetchOrders(
                                  filters: const OrderFilters(),
                                ),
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
                          onRetry: () =>
                              context.read<OrdersCubit>().fetchOrders(),
                        ),
                      OrdersLoaded() when state.orders.isEmpty =>
                        const EmptyState(
                          icon: Icons.receipt_long_outlined,
                          message: 'No orders found.',
                        ),
                      OrdersLoaded() => OrdersDataTable(
                          orders: state.orders,
                          onStatusChanged: (id, status) => context
                              .read<OrdersCubit>()
                              .updateStatus(id, status),
                        ),
                      _ => const SizedBox(height: 300),
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
