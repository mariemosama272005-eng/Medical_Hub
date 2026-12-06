import 'package:flutter/material.dart';
import 'package:medical_hub/core/themes/app_colors.dart';

class ChartEmptyState extends StatelessWidget {
  const ChartEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.insert_chart_outlined,
              size: 40, color: AppColors.lightBlue),
          SizedBox(height: 8),
          Text(
            'No data yet',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}