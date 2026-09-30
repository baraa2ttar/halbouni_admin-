import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/entities/paged_result.dart';
import '../../../../core/errors/failure.dart';
import '../entities/order_detail_entity.dart';
import '../entities/order_entity.dart';

/// Statuses the `update_order_status` RPC will accept as a *target*.
///
/// The RPC enforces the transition graph server-side (`pending -> paid`,
/// `pending -> cancelled`, `paid -> refunded`) and raises a Postgres exception
/// for anything else. This map only drives the UI so that admins are not
/// offered a transition that is guaranteed to be rejected — the RPC's error is
/// still surfaced verbatim if one slips through.
class OrderStatusTransitions {
  const OrderStatusTransitions._();

  static const all = <String>['pending', 'paid', 'cancelled', 'refunded'];

  static const Map<String, List<String>> allowed = {
    'pending': ['paid', 'cancelled'],
    'paid': ['refunded'],
    'cancelled': [],
    'refunded': [],
  };

  static List<String> forCurrent(String status) => allowed[status] ?? const [];

  static bool isTerminal(String status) => forCurrent(status).isEmpty;
}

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

  /// Loads one order with its line items and the customer's email.
  Future<Either<Failure, OrderDetailEntity>> fetchOrderDetail(String id);

  /// Moves an order to [status] through the `update_order_status` RPC.
  ///
  /// `orders.status` can no longer be written directly — RLS blocks the update
  /// and the RPC owns the transition rules and the stock/ledger side effects.
  /// A rejected transition comes back as a left() carrying the exception text
  /// raised by Postgres.
  Future<Either<Failure, void>> updateOrderStatus(String id, String status);

  Future<Either<Failure, String>> exportOrdersCsv(List<OrderEntity> orders);
}
