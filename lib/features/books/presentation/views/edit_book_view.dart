import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/services/setup_service_locator.dart';
import '../../../../core/widgets/admin_shell.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../categories/domain/entities/category_entity.dart';
import '../../../categories/presentation/manager/categories_cubit/categories_cubit.dart';
import '../manager/books_cubit/admin_books_cubit.dart';
import '../widgets/book_form.dart';

class EditBookView extends StatefulWidget {
  final String bookId;

  const EditBookView({super.key, required this.bookId});

  @override
  State<EditBookView> createState() => _EditBookViewState();
}

class _EditBookViewState extends State<EditBookView> {
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              getIt<AdminBooksCubit>()..fetchBookById(widget.bookId),
        ),
        BlocProvider(
          create: (_) => getIt<CategoriesCubit>()..fetchCategories(),
        ),
      ],
      child: AdminPageContent(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextButton.icon(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back to Books'),
            ),
            const SizedBox(height: 16),
            BlocConsumer<AdminBooksCubit, AdminBooksState>(
              listener: (context, state) {
                if (state is AdminBooksFailure) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              },
              builder: (context, booksState) {
                if (booksState is AdminBookDetailLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (booksState is AdminBooksFailure) {
                  return ErrorView(
                    message: booksState.message,
                    onRetry: () => context
                        .read<AdminBooksCubit>()
                        .fetchBookById(widget.bookId),
                  );
                }

                if (booksState is! AdminBookDetailLoaded) {
                  return const SizedBox.shrink();
                }

                return BlocBuilder<CategoriesCubit, CategoriesState>(
                  builder: (context, categoriesState) {
                    if (categoriesState is CategoriesLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (categoriesState is CategoriesFailure) {
                      return ErrorView(
                        message: categoriesState.message,
                        onRetry: () => context
                            .read<CategoriesCubit>()
                            .fetchCategories(),
                      );
                    }

                    final categories = categoriesState is CategoriesLoaded
                        ? categoriesState.categories
                        : <CategoryEntity>[];

                    return BookForm(
                      initialBook: booksState.book,
                      categories: categories,
                      isLoading: false,
                      onSubmit: (book) async {
                        final success = await context
                            .read<AdminBooksCubit>()
                            .updateBook(widget.bookId, book);
                        if (success && context.mounted) {
                          context.go(AppRouter.kBooks);
                        }
                        return success;
                      },
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
