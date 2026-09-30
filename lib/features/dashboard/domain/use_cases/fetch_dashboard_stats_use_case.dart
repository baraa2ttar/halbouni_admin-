import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';
import '../entities/dashboard_stats.dart';
import '../repos/dashboard_repo.dart';

class FetchDashboardStatsUseCase extends UseCase<DashboardStats, NoParam> {
  final DashboardRepo dashboardRepo;

  FetchDashboardStatsUseCase(this.dashboardRepo);

  @override
  Future<Either<Failure, DashboardStats>> call([NoParam? param]) async {
    return dashboardRepo.fetchStats();
  }
}
