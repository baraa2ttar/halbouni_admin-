import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/setup_service_locator.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../../../../core/widgets/admin_shell.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../manager/dashboard_cubit/dashboard_cubit.dart';
import '../widgets/dashboard_desktop_layout.dart';
import '../widgets/dashboard_mobile_layout.dart';
import '../widgets/dashboard_tablet_layout.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<DashboardCubit>()..fetchStats(),
      child: const _DashboardViewBody(),
    );
  }
}

class _DashboardViewBody extends StatelessWidget {
  const _DashboardViewBody();

  @override
  Widget build(BuildContext context) {
    return AdminPageContent(
      onRefresh: () => context.read<DashboardCubit>().fetchStats(),
      child: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) {
          final stats = state is DashboardLoaded
              ? state.stats
              : DashboardStats.loading();

          return _AdaptiveDashboardContent(
            stats: stats,
            onRetry: () => context.read<DashboardCubit>().fetchStats(),
          );
        },
      ),
    );
  }
}

class _AdaptiveDashboardContent extends StatelessWidget {
  final DashboardStats stats;
  final VoidCallback onRetry;

  const _AdaptiveDashboardContent({
    required this.stats,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    if (ResponsiveUtils.isMobile(context)) {
      return DashboardMobileLayout(stats: stats, onRetry: onRetry);
    }
    if (ResponsiveUtils.isTablet(context)) {
      return DashboardTabletLayout(stats: stats, onRetry: onRetry);
    }
    return DashboardDesktopLayout(stats: stats, onRetry: onRetry);
  }
}
