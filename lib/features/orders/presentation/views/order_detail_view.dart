import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_text_styles.dart';
import '../../../../core/services/setup_service_locator.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../domain/entities/order_detail_entity.dart';
import '../../domain/entities/order_item_entity.dart';
import '../manager/order_detail_cubit/order_detail_cubit.dart';
import '../widgets/status_badge.dart';

/// Order detail screen. Was previously built (cubit/model/use case) but never
/// given a view, a route, or a way to be reached from the orders list — this
/// is the first time it's actually shown on screen.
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
        title: Text(
          'Order #${orderId.substring(0, 8)}',
          style: AppTextStyles.heading3,
        ),
      ),
      body: BlocConsumer<OrderDetailCubit, OrderDetailState>(
        listener: (context, state) {
          if (state is OrderDetailActionFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          final detail = switch (state) {
            OrderDetailLoaded(:final detail) => detail,
            OrderDetailActionFailure(:final detail) => detail,
            _ => null,
          };
          final isUpdating =
              state is OrderDetailLoaded && state.isUpdating;

          if (state is OrderDetailFailure) {
            return ErrorView(
              message: state.message,
              onRetry: () =>
                  context.read<OrderDetailCubit>().fetch(orderId),
            );
          }

          if (detail == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return LoadingOverlay(
            isLoading: isUpdating,
            child: SingleChildScrollView(
              padding: EdgeInsets.all(
                ResponsiveUtils.contentPadding(context),
              ),
              child: ResponsiveUtils.isMobile(context)
                  ? _MobileDetailLayout(detail: detail)
                  : ResponsiveUtils.isTablet(context)
                      ? _TabletDetailLayout(detail: detail)
                      : _WideDetailLayout(detail: detail),
            ),
          );
        },
      ),
    );
  }
}

// --- Layouts -----------------------------------------------------------

/// Mobile: one column, notes and status right under the header where they
/// can't be missed — this is specifically what was reported missing.
class _MobileDetailLayout extends StatelessWidget {
  final OrderDetailEntity detail;
  const _MobileDetailLayout({required this.detail});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _HeaderCard(detail: detail),
        const SizedBox(height: 16),
        _NotesCard(notes: detail.order.notes),
        const SizedBox(height: 16),
        _ItemsCard(items: detail.items, total: detail.order.total),
      ],
    );
  }
}

/// Tablet: the header summary spans the full width on top, then the line items
/// and the delivery notes sit side by side. Desktop keeps the taller two-column
/// split; squeezing the status + notes into a narrow right rail at tablet width
/// was the laptop-only assumption this replaces.
class _TabletDetailLayout extends StatelessWidget {
  final OrderDetailEntity detail;
  const _TabletDetailLayout({required this.detail});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _HeaderCard(detail: detail),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: _ItemsCard(items: detail.items, total: detail.order.total),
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

/// Desktop: items on the left (the long list), summary + notes +
/// status on the right, so the important admin action isn't buried below a
/// scroll of line items.
class _WideDetailLayout extends StatelessWidget {
  final OrderDetailEntity detail;
  const _WideDetailLayout({required this.detail});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: _ItemsCard(items: detail.items, total: detail.order.total),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _HeaderCard(detail: detail),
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
  const _HeaderCard({required this.detail});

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
                onStatusChanged: (status) =>
                    context.read<OrderDetailCubit>().updateStatus(status),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 16),
          _InfoRow(
            icon: Icons.person_outline,
            label: 'Customer',
            value: order.customerEmail ?? order.userId ?? 'Unknown',
          ),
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
    final valueWidget = Text(
      value,
      style: AppTextStyles.bodyMedium,
    );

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
              : valueWidget,
        ),
      ],
    );
  }
}

/// This card is the whole point of this screen: delivery notes were being
/// fetched this whole time but never shown anywhere in the admin app.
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
  final List<OrderItemEntity> items;
  final double total;

  const _ItemsCard({required this.items, required this.total});

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Items', style: AppTextStyles.label),
          const SizedBox(height: 12),
          ...items.map((item) => _ItemRow(item: item)),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total', style: AppTextStyles.heading3),
              Text(
                '\$${total.toStringAsFixed(2)}',
                style: AppTextStyles.heading3,
              ),
            ],
          ),
        ],
      ),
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
                  // Product may since have been renamed or archived; the
                  // name at purchase time isn't stored, only the current one.
                  item.productName ?? 'Product no longer available',
                  style: AppTextStyles.bodyMedium,
                ),
                Text(
                  'Qty ${item.quantity} \u00d7 \$${item.price.toStringAsFixed(2)}',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          Text(
            '\$${item.lineTotal.toStringAsFixed(2)}',
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
