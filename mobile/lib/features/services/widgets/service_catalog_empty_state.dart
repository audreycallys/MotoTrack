import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

class ServiceCatalogEmptyState extends StatelessWidget {
  final bool isSearching;
  final VoidCallback onAdd;

  const ServiceCatalogEmptyState({
    super.key,
    this.isSearching = false,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppConstants.spacingXl,
        horizontal: AppConstants.screenPadding,
      ),

      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,

            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),

            child: Icon(
              isSearching ? Icons.search_off_rounded : Icons.build_outlined,

              color: AppColors.primary,
              size: 34,
            ),
          ),

          const SizedBox(height: AppConstants.spacingMd),

          Text(
            isSearching ? 'No Services Found' : 'No Services Yet',

            textAlign: TextAlign.center,

            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppConstants.fontLg,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: AppConstants.spacingSm),

          Text(
            isSearching
                ? 'Try searching with a different keyword.'
                : 'Add your first service to start '
                      'building the workshop catalog.',

            textAlign: TextAlign.center,

            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontSm,
              height: 1.6,
            ),
          ),

          if (!isSearching) ...[
            const SizedBox(height: AppConstants.spacingLg),

            ElevatedButton.icon(
              onPressed: onAdd,

              icon: const Icon(Icons.add_rounded),

              label: const Text('Add Service'),
            ),
          ],
        ],
      ),
    );
  }
}
