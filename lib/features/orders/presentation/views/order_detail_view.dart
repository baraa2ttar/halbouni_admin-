import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_text_styles.dart';
import '../../../../core/services/setup_service_locator.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../domain/entities/order_detail_entity.dart';
import '../../domain/entities/order_item_entity.dart';
import '../manager/order_detail_cubit/order_detail_cubit.dart';
import '../widgets/status_badge.dart';
import '../widgets/status_change_confirm.dart';

class OrderDetailView extends StatelessWidget {
  final String orderId;

  const OrderDetailView({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<OrderDetailCubit>()..fetch(orderId),
      child: _OrderDetailViewBody(orderId: orderId),
    );
  }
}

class _OrderDetailViewBody extends StatelessWidget {
  final String orderId;

  const _OrderDetailViewBody({required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 1,
        title: Text(_shortReference(orderId), style: AppTextStyles.heading3),
      ),
      body: BlocConsumer<OrderDetailCubit, OrderDetailState>(
        listener: (context, state) {
          if (state is! OrderDetailLoaded) return;
          final message = state.feedbackMessage;
          if (message == null) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor:
                  state.feedbackIsError ? AppColors.error : AppColors.success,
            ),
          );
        },
        builder: (context, state) {
          if (state is OrderDetailFailure) {
            return ErrorView(
              message: state.message,
              onRetry: () => context.read<OrderDetailCubit>().fetch(orderId),
            );
          }

          if (state is! OrderDetailLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          final detail = state.detail;
          return LoadingOverlay(
            isLoading: state.isUpdating,
            child: SingleChildScrollView(
              padding: EdgeInsets.all(
                ResponsiveUtils.contentPadding(context),
              ),
              child: ResponsiveUtils.isMobile(context)
                  ? _MobileDetailLayout(
                      detail: detail,
                      allowedTransitions: state.allowedTransitions,
                    )
                  : ResponsiveUtils.isTablet(context)
                      ? _TabletDetailLayout(
                          detail: detail,
                          allowedTransitions: state.allowedTransitions,
                        )
                      : _WideDetailLayout(
                          detail: detail,
                          allowedTransitions: state.allowedTransitions,
                        ),
            ),
          );
        },
      ),
    );
  }

  String _shortReference(String id) {
    if (id.isEmpty) return 'Order details';
    final short = id.length <= 8 ? id : id.substring(0, 8);
    return 'Order ${short.toUpperCase()}';
  }
}

// --- Layouts -----------------------------------------------------------

class _MobileDetailLayout extends StatelessWidget {
  final OrderDetailEntity detail;
  final List<String> allowedTransitions;
  const _MobileDetailLayout({
    required this.detail,
    required this.allowedTransitions,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _HeaderCard(
          detail: detail,
          allowedTransitions: allowedTransitions,
        ),
        const SizedBox(height: 16),
        _NotesCard(notes: detail.order.notes),
        const SizedBox(height: 16),
        _ItemsCard(detail: detail),
      ],
    );
  }
}

class _TabletDetailLayout extends StatelessWidget {
  final OrderDetailEntity detail;
  final List<String> allowedTransitions;
  const _TabletDetailLayout({
    required this.detail,
    required this.allowedTransitions,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _HeaderCard(
          detail: detail,
          allowedTransitions: allowedTransitions,
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: _ItemsCard(detail: detail),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: _NotesCard(notes: detail.order.notes),
            ),
          ],
        ),
      ],
    );
  }
}

class _WideDetailLayout extends StatelessWidget {
  final OrderDetailEntity detail;
  final List<String> allowedTransitions;
  const _WideDetailLayout({
    required this.detail,
    required this.allowedTransitions,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: _ItemsCard(detail: detail),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _HeaderCard(
                detail: detail,
                allowedTransitions: allowedTransitions,
              ),
              const SizedBox(height: 16),
              _NotesCard(notes: detail.order.notes),
            ],
          ),
        ),
      ],
    );
  }
}

// --- Cards ---------------------------------------------------------------

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final OrderDetailEntity detail;
  final List<String> allowedTransitions;
  const _HeaderCard({
    required this.detail,
    required this.allowedTransitions,
  });

  Future<void> _changeStatus(BuildContext context, String status) async {
    if (await confirmOrderStatusChange(context, status)) {
      if (!context.mounted) return;
      context.read<OrderDetailCubit>().updateStatus(status);
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = detail.order;
    final dateFormat = DateFormat('MMM d, yyyy \u2022 HH:mm');

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Order status', style: AppTextStyles.label),
              StatusBadge(
                status: order.status,
                allowedTransitions: allowedTransitions,
                onStatusChanged: (status) => _changeStatus(context, status),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 16),
          _InfoRow(
            icon: Icons.person_outline,
            label: 'Customer',
            value: order.displayCustomerName,
          ),
          const SizedBox(height: 12),
          if (order.customerPhone != null) ...[
            _PhoneRow(phone: order.customerPhone!),
            const SizedBox(height: 12),
          ],
          _InfoRow(
            icon: Icons.location_on_outlined,
            label: 'Area',
            value: order.deliveryArea ?? 'Not provided',
          ),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.home_outlined,
            label: 'Address',
            value: order.deliveryAddress ?? 'Not provided',
          ),
          if (order.hasCustomerEmail) ...[
            const SizedBox(height: 12),
            _InfoRow(
              icon: Icons.email_outlined,
              label: 'Email',
              value: order.customerEmail!,
            ),
          ],
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.calendar_today_outlined,
            label: 'Placed',
            value: dateFormat.format(order.createdAt.toLocal()),
          ),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.tag,
            label: 'Order ID',
            value: order.id,
            selectable: true,
          ),
        ],
      ),
    );
  }
}

class _PhoneRow extends StatelessWidget {
  final String phone;
  const _PhoneRow({required this.phone});

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: phone));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Phone number copied.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.phone_outlined, size: 18, color: AppColors.textMuted),
        const SizedBox(width: 10),
        SizedBox(
          width: 80,
          child: Text('Phone', style: AppTextStyles.bodySmall),
        ),
        Expanded(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(phone, style: AppTextStyles.bodyMedium),
              TextButton.icon(
                onPressed: () => _copy(context),
                icon: const Icon(Icons.copy, size: 15),
                label: const Text('Copy phone'),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool selectable;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.selectable = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.textMuted),
        const SizedBox(width: 10),
        SizedBox(
          width: 80,
          child: Text(label, style: AppTextStyles.bodySmall),
        ),
        Expanded(
          child: selectable
              ? SelectableText(value, style: AppTextStyles.bodyMedium)
              : Text(value, style: AppTextStyles.bodyMedium),
        ),
      ],
    );
  }
}

class _NotesCard extends StatelessWidget {
  final String? notes;
  const _NotesCard({required this.notes});

  @override
  Widget build(BuildContext context) {
    final hasNotes = notes != null && notes!.trim().isNotEmpty;

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.sticky_note_2_outlined,
                size: 18,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 8),
              Text('Delivery notes', style: AppTextStyles.label),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            hasNotes ? notes!.trim() : 'No notes left by the customer.',
            style: AppTextStyles.bodyMedium.copyWith(
              color: hasNotes ? AppColors.textPrimary : AppColors.textMuted,
              fontStyle: hasNotes ? FontStyle.normal : FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemsCard extends StatelessWidget {
  final OrderDetailEntity detail;
  const _ItemsCard({required this.detail});

  @override
  Widget build(BuildContext context) {
    final order = detail.order;

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Items', style: AppTextStyles.label),
          const SizedBox(height: 12),
          ...detail.items.map((item) => _ItemRow(item: item)),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 12),
          _AmountRow(label: 'Subtotal', value: formatSyp(order.itemsTotal)),
          const SizedBox(height: 8),
          _AmountRow(
            label: 'Delivery fee',
            value: formatSyp(order.deliveryFee),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 12),
          _AmountRow(
            label: 'Total',
            value: formatSyp(order.total),
            emphasize: true,
          ),
        ],
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasize;

  const _AmountRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = emphasize ? AppTextStyles.heading3 : AppTextStyles.bodyMedium;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}

class _ItemRow extends StatelessWidget {
  final OrderItemEntity item;
  const _ItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 44,
              height: 44,
              color: AppColors.divider,
              child: item.imageUrl != null
                  ? Image.network(
                      item.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.menu_book_outlined,
                        size: 20,
                        color: AppColors.textMuted,
                      ),
                    )
                  : const Icon(
                      Icons.menu_book_outlined,
                      size: 20,
                      color: AppColors.textMuted,
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName ?? 'Product no longer available',
                  style: AppTextStyles.bodyMedium,
                ),
                Text(
                  'Qty ${item.quantity} \u00d7 ${formatSyp(item.price)}',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          Text(
            formatSyp(item.lineTotal),
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
