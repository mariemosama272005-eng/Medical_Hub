import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:medical_hub/core/themes/app_colors.dart';
import 'package:medical_hub/core/themes/app_spacing.dart';
import 'chart_empty_state.dart';

class DepartmentSlice {
  const DepartmentSlice(this.name, this.count, this.color);

  final String name;
  final int count;
  final Color color;
}

class DepartmentChart extends StatelessWidget {
  const DepartmentChart({super.key, required this.slices});

  final List<DepartmentSlice> slices;

  @override
  Widget build(BuildContext context) {
    final total = slices.fold<int>(0, (sum, s) => sum + s.count);
    if (total == 0) return const ChartEmptyState();

    return Row(
      children: [
        Expanded(
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 46,
              sections: [
                for (final s in slices)
                  PieChartSectionData(
                    value: s.count.toDouble(),
                    color: s.color,
                    radius: 28,
                    showTitle: false,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final s in slices)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: s.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '${s.name}  ${(s.count * 100 / total).round()}%',
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}