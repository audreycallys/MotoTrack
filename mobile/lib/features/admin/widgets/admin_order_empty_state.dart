import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

class AdminOrderEmptyState extends StatelessWidget {
  final bool isFiltered;
  final VoidCallback onClearFilter;

  const AdminOrderEmptyState({
    super.key,
    required this.isFiltered,
    required this.onClearFilter,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.screenPadding,
        vertical: AppConstants.spacingXl,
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
              isFiltered ? Icons.search_off_rounded : Icons.assignment_outlined,

              color: AppColors.primary,
              size: 34,
            ),
          ),

          const SizedBox(height: AppConstants.spacingMd),

          Text(
            isFiltered ? 'No Orders Found' : 'No Service Orders Yet',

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
                ? 'Try changing your search or selected filter.'
                : 'Service requests from customers '
                      'will appear here.',

            textAlign: TextAlign.center,

            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontSm,
              height: 1.6,
            ),
          ),

          if (isFiltered) ...[
            const SizedBox(height: AppConstants.spacingLg),

            OutlinedButton.icon(
              onPressed: onClearFilter,

              icon: const Icon(Icons.filter_alt_off_outlined),

              label: const Text('Clear Filters'),
            ),
          ],
        ],
      ),
    );
  }
}
