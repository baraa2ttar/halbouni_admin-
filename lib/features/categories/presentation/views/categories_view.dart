import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_text_styles.dart';
import '../../../../core/services/setup_service_locator.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../../../../core/widgets/admin_shell.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../manager/categories_cubit/categories_cubit.dart';
import '../widgets/categories_data_table.dart';

class CategoriesView extends StatelessWidget {
  const CategoriesView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CategoriesCubit>()..fetchCategories(),
      child: const _CategoriesViewBody(),
    );
  }
}

class _CategoriesViewBody extends StatelessWidget {
  const _CategoriesViewBody();

  Future<void> _showCategoryDialog(
    BuildContext context, {
    String? id,
    String? initialName,
  }) async {
    final controller = TextEditingController(text: initialName ?? '');
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(id == null ? 'Add Category' : 'Edit Category'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Category Name'),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Name is required';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, controller.text.trim());
              }
            },
            child: Text(id == null ? 'Add' : 'Save'),
          ),
        ],
      ),
    );

    if (result == null || !context.mounted) return;

    final cubit = context.read<CategoriesCubit>();
    if (id == null) {
      await cubit.addCategory(result);
    } else {
      await cubit.updateCategory(id, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CategoriesCubit>();
    final isDesktop = ResponsiveUtils.isDesktop(context);

    return AdminPageContent(
      onRefresh: () => cubit.fetchCategories(),
      child: BlocConsumer<CategoriesCubit, CategoriesState>(
        listener: (context, state) {
          if (state is CategoriesFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          return LoadingOverlay(
            isLoading: state is CategoriesLoading,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Manage book categories',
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
                        onPressed: state is CategoriesLoading
                            ? null
                            : () => cubit.fetchCategories(),
                      ),
                      const SizedBox(width: 12),
                    ],
                    CustomButton(
                      label: 'Add Category',
                      icon: Icons.add,
                      onPressed: () => _showCategoryDialog(context),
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
                      CategoriesFailure() => ErrorView(
                          message: state.message,
                          onRetry: () => cubit.fetchCategories(),
                        ),
                      CategoriesLoaded() when state.categories.isEmpty =>
                        const EmptyState(
                          icon: Icons.category_outlined,
                          message: 'No categories yet. Add your first one.',
                        ),
                      CategoriesLoaded() => CategoriesDataTable(
                          categories: state.categories,
                          onEdit: (category) => _showCategoryDialog(
                            context,
                            id: category.id,
                            initialName: category.name,
                          ),
                          onDelete: (category) =>
                              cubit.deleteCategory(category.id),
                        ),
                      _ => const SizedBox(height: 200),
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
