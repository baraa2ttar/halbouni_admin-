import 'package:flutter/material.dart';

import '../../../../core/widgets/admin_shell.dart';
import '../../../../core/widgets/shimmer_box.dart';

class KpiCardsShimmer extends StatelessWidget {
  const KpiCardsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveGrid(
      children: List.generate(
        4,
        (_) => const ShimmerBox(height: 88, borderRadius: BorderRadius.all(Radius.circular(12))),
      ),
    );
  }
}

class ChartShimmer extends StatelessWidget {
  final double height;

  const ChartShimmer({super.key, this.height = 200});

  @override
  Widget build(BuildContext context) {
    return ShimmerBox(
      height: height,
      width: double.infinity,
      borderRadius: const BorderRadius.all(Radius.circular(8)),
    );
  }
}

class TableShimmer extends StatelessWidget {
  const TableShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        4,
        (index) => Padding(
          padding: EdgeInsets.only(bottom: index == 3 ? 0 : 12),
          child: const ShimmerBox(height: 36),
        ),
      ),
    );
  }
}

class ListShimmer extends StatelessWidget {
  const ListShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        3,
        (index) => Padding(
          padding: EdgeInsets.only(bottom: index == 2 ? 0 : 12),
          child: const ShimmerBox(height: 56, borderRadius: BorderRadius.all(Radius.circular(8))),
        ),
      ),
    );
  }
}
