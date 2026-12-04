import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_text_styles.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/services/setup_service_locator.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../../../../core/widgets/admin_shell.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../../core/widgets/pagination_bar.dart';
import '../../../../core/widgets/search_bar_widget.dart';
import '../manager/books_cubit/admin_books_cubit.dart';
import '../widgets/books_data_table.dart';

class BooksListView extends StatelessWidget {
  const BooksListView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AdminBooksCubit>()..fetchBooks(),
      child: const _BooksListViewBody(),
    );
  }
}

class _BooksListViewBody extends StatelessWidget {
  const _BooksListViewBody();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AdminBooksCubit>();
    final isDesktop = ResponsiveUtils.isDesktop(context);

    return AdminPageContent(
      onRefresh: () => cubit.fetchBooks(),
      child: BlocConsumer<AdminBooksCubit, AdminBooksState>(
        listenWhen: (previous, current) =>
            current is AdminBooksFailure || current is AdminBooksActionFailure,
        listener: (context, state) {
          final message = switch (state) {
            AdminBooksFailure(:final message) => message,
            AdminBooksActionFailure(:final message) => message,
            _ => null,
          };
          if (message == null) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: AppColors.error,
            ),
          );
        },
        builder: (context, state) {
          // A rejected mutation keeps the previous page so the table survives.
          final page = switch (state) {
            AdminBooksLoaded(:final page) => page,
            AdminBooksActionFailure(:final page) => page,
            _ => null,
          };
          final includeArchived = switch (state) {
            AdminBooksLoaded(:final includeArchived) => includeArchived,
            AdminBooksActionFailure(:final includeArchived) => includeArchived,
            _ => false,
          };

          return LoadingOverlay(
            isLoading: state is AdminBooksLoading,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Manage your book catalog',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    if (isDesktop) ...[
                      CustomButton(
                        label: 'Refresh',
                        icon: Icons.refresh,
                        isOutlined: true,
                        onPressed: state is AdminBooksLoading
                            ? null
                            : () => cubit.fetchBooks(),
                      ),
                      const SizedBox(width: 12),
                    ],
                    CustomButton(
                      label: 'Add Book',
                      icon: Icons.add,
                      onPressed: () => context.push(AppRouter.kAddBook),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      // Debounced internally: one request per pause in typing
                      // rather than one per keystroke.
                      child: SearchBarWidget(
                        hint: 'Search books by name...',
                        onChanged: cubit.search,
                      ),
                    ),
                    const SizedBox(width: 16),
                    FilterChip(
                      label: const Text('Show archived'),
                      avatar: Icon(
                        Icons.archive_outlined,
                        size: 18,
                        color: includeArchived
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                      selected: includeArchived,
                      onSelected: cubit.setIncludeArchived,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: switch (state) {
                      AdminBooksFailure() => ErrorView(
                          message: state.message,
                          onRetry: () => cubit.fetchBooks(),
                        ),
                      _ when page == null => const SizedBox(height: 300),
                      _ when page.items.isEmpty => EmptyState(
                          icon: Icons.menu_book_outlined,
                          message: includeArchived
                              ? 'No books found.'
                              : 'No active books found.',
                        ),
                      _ => Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            BooksDataTable(
                              books: page.items,
                              onPriceUpdate: cubit.updatePrice,
                              onActiveChanged: cubit.setBookActive,
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                              child: PaginationBar(
                                result: page,
                                itemLabel: 'books',
                                onPageChanged: cubit.setPage,
                                onPageSizeChanged: cubit.setPageSize,
                              ),
                            ),
                          ],
                        ),
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
