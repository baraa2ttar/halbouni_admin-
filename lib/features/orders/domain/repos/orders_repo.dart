import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/entities/paged_result.dart';
import '../../../../core/errors/failure.dart';
import '../entities/order_detail_entity.dart';
import '../entities/order_entity.dart';

class OrderFilters extends Equatable {
  final String? status;
  final DateTime? startDate;
  final DateTime? endDate;

  /// 1-based page number.
  final int page;
  final int pageSize;

  const OrderFilters({
    this.status,
    this.startDate,
    this.endDate,
    this.page = 1,
    this.pageSize = PagedResult.defaultPageSize,
  })  : assert(page >= 1, 'page is 1-based'),
        assert(pageSize > 0, 'pageSize must be positive');

  bool get hasActiveFilters =>
      status != null || startDate != null || endDate != null;

  /// Changing a filter or the page size rewinds to page 1; changing the page
  /// keeps everything else.
  OrderFilters copyWith({
    String? status,
    bool clearStatus = false,
    DateTime? startDate,
    DateTime? endDate,
    bool clearDates = false,
    int? page,
    int? pageSize,
  }) {
    return OrderFilters(
      status: clearStatus ? null : (status ?? this.status),
      startDate: clearDates ? null : (startDate ?? this.startDate),
      endDate: clearDates ? null : (endDate ?? this.endDate),
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
    );
  }

  @override
  List<Object?> get props => [status, startDate, endDate, page, pageSize];
}

abstract class OrdersRepo {
  Future<Either<Failure, PagedResult<OrderEntity>>> fetchOrders(
    OrderFilters filters,
  );

  /// Loads one order with its line items and the customer's email when the
  /// account still exists.
  Future<Either<Failure, OrderDetailEntity>> fetchOrderDetail(String id);

  /// Returns the statuses the server will accept as a target from
  /// [currentStatus]. The app never hardcodes this graph.
  Future<Either<Failure, List<String>>> fetchAllowedTransitions(
    String currentStatus,
  );

  /// Moves an order to [status] through the `update_order_status` RPC.
  ///
  /// `orders.status` can no longer be written directly — RLS blocks the update
  /// and the RPC owns the transition rules and the stock/ledger side effects.
  Future<Either<Failure, void>> updateOrderStatus(String id, String status);

  Future<Either<Failure, String>> exportOrdersCsv(List<OrderEntity> orders);
}
