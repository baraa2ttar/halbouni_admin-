import 'package:flutter/material.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_text_styles.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../domain/entities/category_entity.dart';

class CategoriesDataTable extends StatelessWidget {
  final List<CategoryEntity> categories;
  final void Function(CategoryEntity category) onEdit;
  final void Function(CategoryEntity category) onDelete;

  const CategoriesDataTable({
    super.key,
    required this.categories,
    required this.onEdit,
    required this.onDelete,
  });

  Future<void> _confirmDelete(BuildContext context, CategoryEntity category) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete Category',
      message: 'Are you sure you want to delete "${category.name}"?',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed == true) onDelete(category);
  }

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text('No categories yet'),
        ),
      );
    }

    if (ResponsiveUtils.isMobile(context)) {
      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(category.name, style: AppTextStyles.bodyMedium),
                ),
                // Real 48dp targets, same fix as the books/orders lists.
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  iconSize: 22,
                  constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                  tooltip: 'Edit',
                  onPressed: () => onEdit(category),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppColors.error),
                  iconSize: 22,
                  constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                  tooltip: 'Delete',
                  onPressed: () => _confirmDelete(context, category),
                ),
              ],
            ),
          );
        },
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(AppColors.divider),
        columns: const [
          DataColumn(label: Text('Name')),
          DataColumn(label: Text('Actions')),
        ],
        rows: categories.map((category) {
          return DataRow(
            cells: [
              DataCell(Text(category.name, style: AppTextStyles.bodyMedium)),
              DataCell(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      tooltip: 'Edit',
                      onPressed: () => onEdit(category),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          size: 20, color: AppColors.error),
                      tooltip: 'Delete',
                      onPressed: () => _confirmDelete(context, category),
                    ),
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
