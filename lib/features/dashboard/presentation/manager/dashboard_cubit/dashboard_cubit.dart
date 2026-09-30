import 'package:bloc/bloc.dart';

import 'package:meta/meta.dart';



import '../../../domain/entities/async_section.dart';
import '../../../domain/entities/dashboard_stats.dart';

import '../../../domain/use_cases/fetch_dashboard_stats_use_case.dart';



part 'dashboard_state.dart';



class DashboardCubit extends Cubit<DashboardState> {

  final FetchDashboardStatsUseCase fetchDashboardStatsUseCase;



  DashboardCubit({required this.fetchDashboardStatsUseCase})

      : super(DashboardLoaded(DashboardStats.loading()));



  Future<void> fetchStats() async {

    emit(DashboardLoaded(DashboardStats.loading()));

    final result = await fetchDashboardStatsUseCase();

    result.fold(

      (failure) => emit(DashboardLoaded(DashboardStats(

        kpis: AsyncSection.error(failure.message),

        revenue: AsyncSection.error(failure.message),

        recentOrders: AsyncSection.error(failure.message),

        lowStock: AsyncSection.error(failure.message),

      ))),

      (stats) => emit(DashboardLoaded(stats)),

    );

  }

}


