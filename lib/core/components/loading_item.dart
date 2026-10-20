import 'package:flutter/material.dart';

import '../utils/constant/app_colors.dart';

class LoadingItem extends StatelessWidget {
  const LoadingItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.primary.withValues(alpha: 0.15),
        strokeWidth: 3,
      ),
    );
  }
}
