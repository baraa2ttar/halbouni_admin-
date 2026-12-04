import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/data/repos/auth_repo_impl.dart';
import '../../features/auth/domain/repos/auth_repo.dart';
import '../../features/auth/domain/use_cases/sign_in_use_case.dart';
import '../../features/auth/domain/use_cases/sign_out_use_case.dart';
import '../../features/auth/presentation/manager/auth_cubit/auth_cubit.dart';
import '../../features/books/data/repos/books_repo_impl.dart';
import '../../features/books/domain/repos/books_repo.dart';
import '../../features/books/domain/use_cases/add_book_use_case.dart';
import '../../features/books/domain/use_cases/fetch_book_by_id_use_case.dart';
import '../../features/books/domain/use_cases/fetch_books_use_case.dart';
import '../../features/books/domain/use_cases/set_book_active_use_case.dart';
import '../../features/books/domain/use_cases/update_book_use_case.dart';
import '../../features/books/domain/use_cases/update_price_use_case.dart';
import '../../features/books/presentation/manager/books_cubit/admin_books_cubit.dart';
import '../../features/categories/data/repos/categories_repo_impl.dart';
import '../../features/categories/domain/repos/categories_repo.dart';
import '../../features/categories/domain/use_cases/add_category_use_case.dart';
import '../../features/categories/domain/use_cases/delete_category_use_case.dart';
import '../../features/categories/domain/use_cases/fetch_categories_use_case.dart';
import '../../features/categories/domain/use_cases/update_category_use_case.dart';
import '../../features/categories/presentation/manager/categories_cubit/categories_cubit.dart';
import '../../features/dashboard/data/repos/dashboard_repo_impl.dart';
import '../../features/dashboard/domain/repos/dashboard_repo.dart';
import '../../features/dashboard/domain/use_cases/fetch_dashboard_stats_use_case.dart';
import '../../features/dashboard/presentation/manager/dashboard_cubit/dashboard_cubit.dart';
import '../../features/orders/data/repos/orders_repo_impl.dart';
import '../../features/orders/domain/repos/orders_repo.dart';
import '../../features/orders/domain/use_cases/export_orders_csv_use_case.dart';
import '../../features/orders/domain/use_cases/fetch_allowed_order_transitions_use_case.dart';
import '../../features/orders/domain/use_cases/fetch_order_detail_use_case.dart';
import '../../features/orders/domain/use_cases/fetch_orders_use_case.dart';
import '../../features/orders/domain/use_cases/update_order_status_use_case.dart';
import '../../features/orders/presentation/manager/order_detail_cubit/order_detail_cubit.dart';
import '../../features/orders/presentation/manager/orders_cubit/orders_cubit.dart';
import '../../features/settings/data/repos/settings_repo_impl.dart';
import '../../features/settings/domain/repos/settings_repo.dart';
import '../../features/settings/domain/use_cases/fetch_delivery_fee_use_case.dart';
import '../../features/settings/domain/use_cases/set_delivery_fee_use_case.dart';
import '../../features/settings/presentation/manager/settings_cubit/settings_cubit.dart';

final getIt = GetIt.instance;

void setupServiceLocator() {
  final supabase = Supabase.instance.client;

  getIt.registerLazySingleton<SupabaseClient>(() => supabase);

  getIt.registerLazySingleton<AuthRepo>(
    () => AuthRepoImpl(supabase: getIt()),
  );
  getIt.registerLazySingleton(() => SignInUseCase(getIt()));
  getIt.registerLazySingleton(() => SignOutUseCase(getIt()));
  getIt.registerFactory(
    () => AuthCubit(
      signInUseCase: getIt(),
      signOutUseCase: getIt(),
    ),
  );

  getIt.registerLazySingleton<CategoriesRepo>(
    () => CategoriesRepoImpl(supabase: getIt()),
  );
  getIt.registerLazySingleton(() => FetchCategoriesUseCase(getIt()));
  getIt.registerLazySingleton(() => AddCategoryUseCase(getIt()));
  getIt.registerLazySingleton(() => UpdateCategoryUseCase(getIt()));
  getIt.registerLazySingleton(() => DeleteCategoryUseCase(getIt()));
  getIt.registerFactory(
    () => CategoriesCubit(
      fetchCategoriesUseCase: getIt(),
      addCategoryUseCase: getIt(),
      updateCategoryUseCase: getIt(),
      deleteCategoryUseCase: getIt(),
    ),
  );

  getIt.registerLazySingleton<BooksRepo>(
    () => BooksRepoImpl(supabase: getIt()),
  );
  getIt.registerLazySingleton(() => FetchBooksUseCase(getIt()));
  getIt.registerLazySingleton(() => FetchBookByIdUseCase(getIt()));
  getIt.registerLazySingleton(() => AddBookUseCase(getIt()));
  getIt.registerLazySingleton(() => UpdateBookUseCase(getIt()));
  getIt.registerLazySingleton(() => UpdatePriceUseCase(getIt()));
  // Was DeleteBookUseCase, a class that didn't exist anywhere in the repo —
  // leftover from before the soft-delete migration to SetBookActiveUseCase.
  // This made the whole app fail to compile.
  getIt.registerLazySingleton(() => SetBookActiveUseCase(getIt()));
  getIt.registerFactory(
    () => AdminBooksCubit(
      fetchBooksUseCase: getIt(),
      fetchBookByIdUseCase: getIt(),
      addBookUseCase: getIt(),
      updateBookUseCase: getIt(),
      updatePriceUseCase: getIt(),
      setBookActiveUseCase: getIt(),
    ),
  );

  getIt.registerLazySingleton<OrdersRepo>(
    () => OrdersRepoImpl(supabase: getIt()),
  );
  getIt.registerLazySingleton(() => FetchOrdersUseCase(getIt()));
  getIt.registerLazySingleton(() => FetchOrderDetailUseCase(getIt()));
  getIt.registerLazySingleton(() => FetchAllowedOrderTransitionsUseCase(getIt()));
  getIt.registerLazySingleton(() => UpdateOrderStatusUseCase(getIt()));
  getIt.registerLazySingleton(() => ExportOrdersCsvUseCase(getIt()));
  getIt.registerFactory(
    () => OrdersCubit(
      fetchOrdersUseCase: getIt(),
      fetchAllowedTransitionsUseCase: getIt(),
      updateOrderStatusUseCase: getIt(),
      exportOrdersCsvUseCase: getIt(),
    ),
  );
  getIt.registerFactory(
    () => OrderDetailCubit(
      fetchOrderDetailUseCase: getIt(),
      fetchAllowedTransitionsUseCase: getIt(),
      updateOrderStatusUseCase: getIt(),
    ),
  );

  getIt.registerLazySingleton<SettingsRepo>(
    () => SettingsRepoImpl(supabase: getIt()),
  );
  getIt.registerLazySingleton(() => FetchDeliveryFeeUseCase(getIt()));
  getIt.registerLazySingleton(() => SetDeliveryFeeUseCase(getIt()));
  getIt.registerFactory(
    () => SettingsCubit(
      fetchDeliveryFeeUseCase: getIt(),
      setDeliveryFeeUseCase: getIt(),
    ),
  );

  getIt.registerLazySingleton<DashboardRepo>(
    () => DashboardRepoImpl(supabase: getIt()),
  );
  getIt.registerLazySingleton(() => FetchDashboardStatsUseCase(getIt()));
  getIt.registerFactory(
    () => DashboardCubit(fetchDashboardStatsUseCase: getIt()),
  );
}
