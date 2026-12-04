import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/setup_service_locator.dart';
import '../widgets/admin_shell.dart';
import '../../features/auth/domain/repos/auth_repo.dart';
import '../../features/auth/presentation/views/auth_login_view.dart';
import '../../features/books/presentation/views/add_book_view.dart';
import '../../features/books/presentation/views/books_list_view.dart';
import '../../features/books/presentation/views/edit_book_view.dart';
import '../../features/categories/presentation/views/categories_view.dart';
import '../../features/dashboard/presentation/views/dashboard_view.dart';
import '../../features/orders/presentation/views/order_detail_view.dart';
import '../../features/orders/presentation/views/orders_view.dart';
import '../../features/settings/presentation/views/settings_view.dart';
import 'go_router_refresh_stream.dart';

abstract class AppRouter {
  static const kLogin = '/login';
  static const kDashboard = '/dashboard';
  static const kBooks = '/books';
  static const kAddBook = '/books/add';
  static const kEditBook = '/books/edit/:id';
  static const kCategories = '/categories';
  static const kOrders = '/orders';
  static const kOrderDetail = '/orders/:id';
  static const kSettings = '/settings';

  static String orderDetailPath(String id) => '/orders/$id';

  static String _currentRoute(GoRouterState state) {
    final location = state.matchedLocation;
    if (location.startsWith('/books')) return kBooks;
    return location;
  }

  static final GoRouter router = GoRouter(
    initialLocation: kLogin,
    refreshListenable: GoRouterRefreshStream(
      Supabase.instance.client.auth.onAuthStateChange,
    ),
    redirect: (context, state) {
      final authRepo = getIt<AuthRepo>();
      final isLoggedIn = authRepo.isAuthenticated && authRepo.isAdmin;
      final isLoginRoute = state.matchedLocation == kLogin;

      if (!isLoggedIn && !isLoginRoute) return kLogin;
      if (isLoggedIn && isLoginRoute) return kDashboard;
      return null;
    },
    routes: [
      GoRoute(path: kLogin, builder: (_, __) => const AuthLoginView()),
      ShellRoute(
        builder: (context, state, child) {
          return AdminShell(
            currentRoute: _currentRoute(state),
            title: _shellTitle(state),
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: kDashboard,
            builder: (_, __) => const DashboardView(),
          ),
          GoRoute(
            path: kBooks,
            builder: (_, __) => const BooksListView(),
          ),
          GoRoute(
            path: kAddBook,
            builder: (_, __) => const AddBookView(),
          ),
          GoRoute(
            path: kEditBook,
            builder: (_, state) {
              final id = state.pathParameters['id']!;
              return EditBookView(bookId: id);
            },
          ),
          GoRoute(
            path: kCategories,
            builder: (_, __) => const CategoriesView(),
          ),
          GoRoute(
            path: kOrders,
            builder: (_, __) => const OrdersView(),
          ),
          GoRoute(
            path: kSettings,
            builder: (_, __) => const SettingsView(),
          ),
        ],
      ),
      // Outside the ShellRoute, deliberately: this is a drill-down reached by
      // tapping a row, not a sidebar destination, so it gets its own pushed
      // screen with a real back button instead of the shell's chrome.
      GoRoute(
        path: kOrderDetail,
        builder: (_, state) {
          final id = state.pathParameters['id']!;
          return OrderDetailView(orderId: id);
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.uri}'),
      ),
    ),
  );

  static String? _shellTitle(GoRouterState state) {
    if (state.matchedLocation == kAddBook) return 'Add Book';
    if (state.matchedLocation.startsWith('/books/edit/')) return 'Edit Book';
    return null;
  }
}
