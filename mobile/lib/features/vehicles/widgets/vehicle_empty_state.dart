import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

class VehicleEmptyState extends StatelessWidget {
  final VoidCallback onAdd;

  const VehicleEmptyState({super.key, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.spacingXl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.two_wheeler_rounded,
              color: AppColors.primary,
              size: 46,
            ),
          ),

          const SizedBox(height: AppConstants.spacingLg),

          const Text(
            'Your garage is empty',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppConstants.fontXl,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: AppConstants.spacingSm),

          const Text(
            'Add your first motorcycle to start '
            'managing services and maintenance.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontSm,
              height: 1.7,
            ),
          ),

          const SizedBox(height: AppConstants.spacingLg),

          ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Motorcycle'),
          ),
        ],
      ),
    );
  }
}
