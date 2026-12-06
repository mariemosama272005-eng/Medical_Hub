import 'package:flutter/material.dart';
import 'package:medical_hub/core/themes/app_colors.dart';

class PagePlaceholder extends StatelessWidget {
  const PagePlaceholder(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        '$name (coming soon)',
        style: const TextStyle(
          fontSize: 20,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}