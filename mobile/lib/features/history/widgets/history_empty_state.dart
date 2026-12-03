import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

class HistoryEmptyState extends StatelessWidget {
  final bool isFiltered;
  final VoidCallback? onClearFilters;

  const HistoryEmptyState({
    super.key,
    this.isFiltered = false,
    this.onClearFilters,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingLg,
        vertical: 48,
      ),

      child: Column(
        mainAxisSize: MainAxisSize.min,

        children: [
          Container(
            width: 80,
            height: 80,

            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),

            child: Icon(
              isFiltered ? Icons.search_off_rounded : Icons.history_rounded,

              color: AppColors.primary,
              size: 38,
            ),
          ),

          const SizedBox(height: AppConstants.spacingLg),

          Text(
            isFiltered ? 'No matching results' : 'No service history yet',

            textAlign: TextAlign.center,

            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppConstants.fontLg,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: AppConstants.spacingSm),

          Text(
            isFiltered
                ? 'Try another search or change your filters.'
                : 'Your completed and cancelled services '
                      'will appear here.',

            textAlign: TextAlign.center,

            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontSm,
              height: 1.7,
            ),
          ),

          if (isFiltered && onClearFilters != null) ...[
            const SizedBox(height: AppConstants.spacingLg),

            OutlinedButton(
              onPressed: onClearFilters,
              child: const Text('Clear Filters'),
            ),
          ],
        ],
      ),
    );
  }
}
