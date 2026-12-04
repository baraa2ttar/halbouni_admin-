import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halbouni_admin/core/entities/paged_result.dart';
import 'package:halbouni_admin/core/errors/failure.dart';
import 'package:halbouni_admin/features/orders/data/models/order_model.dart';
import 'package:halbouni_admin/features/orders/domain/entities/order_detail_entity.dart';
import 'package:halbouni_admin/features/orders/domain/entities/order_entity.dart';
import 'package:halbouni_admin/features/orders/domain/repos/orders_repo.dart';
import 'package:halbouni_admin/features/orders/domain/use_cases/export_orders_csv_use_case.dart';
import 'package:halbouni_admin/features/orders/domain/use_cases/fetch_allowed_order_transitions_use_case.dart';
import 'package:halbouni_admin/features/orders/domain/use_cases/fetch_order_detail_use_case.dart';
import 'package:halbouni_admin/features/orders/domain/use_cases/fetch_orders_use_case.dart';
import 'package:halbouni_admin/features/orders/domain/use_cases/update_order_status_use_case.dart';
import 'package:halbouni_admin/features/orders/presentation/manager/order_detail_cubit/order_detail_cubit.dart';
import 'package:halbouni_admin/features/orders/presentation/manager/orders_cubit/orders_cubit.dart';

void main() {
  group('OrdersCubit', () {
    test('loads the server-provided transitions for each status on the page',
        () async {
      final repo = _FakeOrdersRepo(
        pages: [
          _page([
            _order(id: 'order-1', status: 'pending'),
            _order(id: 'order-2', status: 'out_for_delivery'),
            _order(id: 'order-3', status: 'pending'),
          ]),
        ],
        transitions: {
          'pending': ['confirmed', 'cancelled'],
          'out_for_delivery': ['delivered'],
        },
      );
      final cubit = _ordersCubit(repo);
      addTearDown(cubit.close);

      await cubit.fetchOrders();

      final state = cubit.state as OrdersLoaded;
      expect(state.targetsFor('pending'), ['confirmed', 'cancelled']);
      expect(state.targetsFor('out_for_delivery'), ['delivered']);
      expect(repo.transitionRequests, containsAll(['pending', 'out_for_delivery']));
      // One request per distinct status, not one per order.
      expect(repo.transitionRequests, hasLength(2));
    });

    test('rejected transition shows the exact message and refreshes the page',
        () async {
      final repo = _FakeOrdersRepo(
        pages: [
          _page([_order(id: 'order-1', status: 'pending')]),
          _page([_order(id: 'order-1', status: 'pending')]),
        ],
        transitions: {
          'pending': ['confirmed'],
        },
        updateResult: left(const ServerFailure('raw postgres detail')),
      );
      final cubit = _ordersCubit(repo);
      addTearDown(cubit.close);
      await cubit.fetchOrders();
      expect(repo.fetchOrdersCalls, 1);

      await cubit.updateStatus('order-1', 'confirmed');

      final state = cubit.state as OrdersLoaded;
      expect(state.feedbackMessage, 'This change is not allowed for the current status');
      expect(state.feedbackIsError, isTrue);
      expect(repo.fetchOrdersCalls, 2);
      expect(repo.lastUpdate, ('order-1', 'confirmed'));
    });

    test('accepted transition reloads the page and reports the new status',
        () async {
      final repo = _FakeOrdersRepo(
        pages: [
          _page([_order(id: 'order-1', status: 'pending')]),
          _page([_order(id: 'order-1', status: 'confirmed')]),
        ],
        transitions: {
          'pending': ['confirmed'],
        },
        updateResult: right(null),
      );
      final cubit = _ordersCubit(repo);
      addTearDown(cubit.close);
      await cubit.fetchOrders();

      await cubit.updateStatus('order-1', 'confirmed');

      final state = cubit.state as OrdersLoaded;
      expect(state.orders.single.status, 'confirmed');
      expect(state.feedbackMessage, 'Order moved to Confirmed.');
      expect(state.feedbackIsError, isFalse);
    });
  });

  group('OrderDetailCubit', () {
    test('uses server transitions and does not offer actions for delivered',
        () async {
      final repo = _FakeOrdersRepo(
        detail: _detail(_order(id: 'order-1', status: 'delivered')),
        transitions: {'delivered': []},
      );
      final cubit = _detailCubit(repo);
      addTearDown(cubit.close);

      await cubit.fetch('order-1');

      final state = cubit.state as OrderDetailLoaded;
      expect(state.allowedTransitions, isEmpty);
    });

    test('pending order receives the transitions returned by the server',
        () async {
      final repo = _FakeOrdersRepo(
        detail: _detail(_order(id: 'order-1', status: 'pending')),
        transitions: {
          'pending': ['confirmed', 'cancelled'],
        },
      );
      final cubit = _detailCubit(repo);
      addTearDown(cubit.close);

      await cubit.fetch('order-1');

      final state = cubit.state as OrderDetailLoaded;
      expect(state.allowedTransitions, ['confirmed', 'cancelled']);
    });

    test('rejected transition shows the exact message and re-fetches the order',
        () async {
      final repo = _FakeOrdersRepo(
        detail: _detail(_order(id: 'order-1', status: 'pending')),
        transitions: {
          'pending': ['confirmed'],
        },
        updateResult: left(const ServerFailure('raw postgres detail')),
      );
      final cubit = _detailCubit(repo);
      addTearDown(cubit.close);
      await cubit.fetch('order-1');
      expect(repo.detailCalls, 1);

      await cubit.updateStatus('confirmed');

      final state = cubit.state as OrderDetailLoaded;
      expect(state.feedbackMessage, 'This change is not allowed for the current status');
      expect(state.feedbackIsError, isTrue);
      expect(repo.detailCalls, 2);
    });
  });
}

OrdersCubit _ordersCubit(_FakeOrdersRepo repo) {
  return OrdersCubit(
    fetchOrdersUseCase: FetchOrdersUseCase(repo),
    fetchAllowedTransitionsUseCase:
        FetchAllowedOrderTransitionsUseCase(repo),
    updateOrderStatusUseCase: UpdateOrderStatusUseCase(repo),
    exportOrdersCsvUseCase: ExportOrdersCsvUseCase(repo),
  );
}

OrderDetailCubit _detailCubit(_FakeOrdersRepo repo) {
  return OrderDetailCubit(
    fetchOrderDetailUseCase: FetchOrderDetailUseCase(repo),
    fetchAllowedTransitionsUseCase:
        FetchAllowedOrderTransitionsUseCase(repo),
    updateOrderStatusUseCase: UpdateOrderStatusUseCase(repo),
  );
}

OrderEntity _order({required String id, required String status}) {
  return OrderModel(
    id: id,
    userId: 'user-1',
    total: 1200,
    status: status,
    createdAt: DateTime.utc(2026, 12, 1, 10, 30),
    customerName: 'Rana Ahmad',
    deliveryFee: 200,
  );
}

PagedResult<OrderEntity> _page(List<OrderEntity> orders) {
  return PagedResult(
    items: orders,
    page: 1,
    pageSize: PagedResult.defaultPageSize,
    totalCount: orders.length,
  );
}

OrderDetailEntity _detail(OrderEntity order) {
  return OrderDetailEntity(order: order, items: const []);
}

class _FakeOrdersRepo implements OrdersRepo {
  final List<PagedResult<OrderEntity>> pages;
  final Map<String, List<String>> transitions;
  final OrderDetailEntity? detail;
  final Either<Failure, void> updateResult;

  int fetchOrdersCalls = 0;
  int detailCalls = 0;
  final List<String> transitionRequests = [];
  (String, String)? lastUpdate;

  _FakeOrdersRepo({
    this.pages = const [],
    this.transitions = const {},
    this.detail,
    this.updateResult = const Right(null),
  });

  @override
  Future<Either<Failure, PagedResult<OrderEntity>>> fetchOrders(
    OrderFilters filters,
  ) async {
    fetchOrdersCalls++;
    if (pages.isEmpty) return right(const PagedResult.empty());
    final index = (fetchOrdersCalls - 1).clamp(0, pages.length - 1);
    return right(pages[index]);
  }

  @override
  Future<Either<Failure, OrderDetailEntity>> fetchOrderDetail(String id) async {
    detailCalls++;
    final value = detail;
    if (value == null) {
      return left(const ServerFailure('not found'));
    }
    return right(value);
  }

  @override
  Future<Either<Failure, List<String>>> fetchAllowedTransitions(
    String currentStatus,
  ) async {
    transitionRequests.add(currentStatus);
    return right(transitions[currentStatus] ?? const []);
  }

  @override
  Future<Either<Failure, void>> updateOrderStatus(
    String id,
    String status,
  ) async {
    lastUpdate = (id, status);
    return updateResult;
  }

  @override
  Future<Either<Failure, String>> exportOrdersCsv(
    List<OrderEntity> orders,
  ) async {
    return right('csv');
  }
}
