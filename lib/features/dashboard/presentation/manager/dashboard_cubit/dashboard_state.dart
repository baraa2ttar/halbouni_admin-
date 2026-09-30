part of 'dashboard_cubit.dart';



@immutable

sealed class DashboardState {}



final class DashboardLoaded extends DashboardState {

  final DashboardStats stats;

  DashboardLoaded(this.stats);

}


