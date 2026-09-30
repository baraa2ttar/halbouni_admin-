import 'package:flutter/material.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_text_styles.dart';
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
                      onPressed: () async {
                        final confirmed = await ConfirmDialog.show(
                          context,
                          title: 'Delete Category',
                          message:
                              'Are you sure you want to delete "${category.name}"?',
                          confirmLabel: 'Delete',
                          isDestructive: true,
                        );
                        if (confirmed == true) onDelete(category);
                      },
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
