import 'package:flutter/material.dart';

import '../constant/app_colors.dart';
import '../constant/app_text_styles.dart';
import '../entities/paged_result.dart';
import '../utils/responsive_utils.dart';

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

    final controls = <Widget>[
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
    ];

    // The single-row layout overflows on a phone because the controls have a
    // fixed intrinsic width; below the mobile breakpoint the range label gets
    // its own line and the controls wrap.
    if (ResponsiveUtils.isMobile(context)) {
      return Padding(
        padding: const EdgeInsets.only(top: 12, left: 4, right: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              rangeLabel,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: controls,
            ),
          ],
        ),
      );
    }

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
          ...controls,
        ],
      ),
    );
  }
}
