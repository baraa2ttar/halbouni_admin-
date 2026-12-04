import 'package:flutter/material.dart';

import '../../../../core/constant/app_text_styles.dart';
import '../../../../core/utils/responsive_utils.dart';

/// Dashboard section heading. Desktop gets a visible Refresh button; phones and
/// tablets use the pull-to-refresh gesture around the whole page.
class DashboardHeader extends StatelessWidget {
  final VoidCallback onRefresh;

  const DashboardHeader({super.key, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text('OVERVIEW', style: AppTextStyles.overline),
        const Spacer(),
        if (ResponsiveUtils.isDesktop(context))
          OutlinedButton.icon(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Refresh'),
          ),
      ],
    );
  }
}
