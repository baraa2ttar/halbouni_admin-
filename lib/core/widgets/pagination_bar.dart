import 'package:flutter/material.dart';

import '../constant/app_colors.dart';
import '../constant/app_text_styles.dart';
import '../entities/paged_result.dart';

/// Page controls shared by the books and orders tables.
///
/// Kept dumb on purpose: it renders whatever [result] says and reports the
/// requested page back through the callbacks.
class PaginationBar extends StatelessWidget {
  final PagedResult<Object?> result;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onPageSizeChanged;
  final String itemLabel;

  const PaginationBar({
    super.key,
    required this.result,
    required this.onPageChanged,
    required this.onPageSizeChanged,
    this.itemLabel = 'items',
  });

  @override
  Widget build(BuildContext context) {
    final total = result.totalCount;
    final rangeLabel = total == 0
        ? 'No $itemLabel'
        : 'Showing ${result.firstItemIndex}-${result.lastItemIndex} of $total '
            '$itemLabel';

    return Padding(
      padding: const EdgeInsets.only(top: 12, left: 4, right: 4),
      child: Row(
        children: [
          Text(
            rangeLabel,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const Spacer(),
          DropdownButton<int>(
            value: result.pageSize,
            underline: const SizedBox.shrink(),
            isDense: true,
            onChanged: (size) {
              if (size != null) onPageSizeChanged(size);
            },
            items: PagedResult.pageSizeOptions
                .map(
                  (size) => DropdownMenuItem(
                    value: size,
                    child: Text('$size / page'),
                  ),
                )
                .toList(),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Previous page',
            onPressed: result.hasPrevious
                ? () => onPageChanged(result.page - 1)
                : null,
            icon: const Icon(Icons.chevron_left),
          ),
          Text(
            'Page ${result.page} of ${result.totalPages}',
            style: AppTextStyles.bodySmall,
          ),
          IconButton(
            tooltip: 'Next page',
            onPressed: result.hasNext
                ? () => onPageChanged(result.page + 1)
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}
