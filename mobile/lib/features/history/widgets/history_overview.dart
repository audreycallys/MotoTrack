import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

class HistoryOverview extends StatelessWidget {
  final int completedCount;
  final int cancelledCount;

  const HistoryOverview({
    super.key,
    required this.completedCount,
    required this.cancelledCount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildStatistic(
            label: 'Completed',
            count: completedCount,
            icon: Icons.check_circle_outline_rounded,
            color: AppColors.success,
            background: AppColors.successSoft,
          ),
        ),

        const SizedBox(width: AppConstants.spacingSmd),

        Expanded(
          child: _buildStatistic(
            label: 'Cancelled',
            count: cancelledCount,
            icon: Icons.cancel_outlined,
            color: AppColors.error,
            background: AppColors.errorSoft,
          ),
        ),
      ],
    );
  }

  Widget _buildStatistic({
    required String label,
    required int count,
    required IconData icon,
    required Color color,
    required Color background,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        border: Border.all(color: AppColors.subtleBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(AppConstants.iconRadius),
                ),
                child: Icon(icon, color: color, size: 21),
              ),

              const SizedBox(width: AppConstants.spacingSm),

              Expanded(
                child: Text(
                  '$count',
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppConstants.spacingSmd),

          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontSm,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
