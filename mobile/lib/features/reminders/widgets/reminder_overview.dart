import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

class ReminderOverview extends StatelessWidget {
  final int upcomingCount;
  final int dueCount;
  final int overdueCount;

  const ReminderOverview({
    super.key,
    required this.upcomingCount,
    required this.dueCount,
    required this.overdueCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,

      decoration: BoxDecoration(
        color: AppColors.dark,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
      ),

      child: Stack(
        children: [
          // DECORATIVE BACKGROUND
          Positioned(
            top: -70,
            right: -55,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  width: 30,
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingMlg),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,

                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(
                          AppConstants.iconRadius,
                        ),
                      ),

                      child: const Icon(
                        Icons.calendar_month_outlined,
                        color: AppColors.automotiveHighlight,
                        size: 25,
                      ),
                    ),

                    const Spacer(),

                    const Text(
                      'MAINTENANCE CARE',

                      style: TextStyle(
                        color: AppColors.automotiveHighlight,
                        fontSize: AppConstants.fontXs,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppConstants.spacingLg),

                const Text(
                  'Keep your ride ready.',

                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.6,
                  ),
                ),

                const SizedBox(height: AppConstants.spacingSm),

                const Text(
                  "Stay on top of your motorcycle's "
                  'maintenance schedule.',

                  style: TextStyle(
                    color: AppColors.textOnDark,
                    fontSize: AppConstants.fontSm,
                    height: 1.6,
                  ),
                ),

                const SizedBox(height: AppConstants.spacingLg),

                const Divider(height: 1, color: Color(0xFF414958)),

                const SizedBox(height: AppConstants.spacingLg),

                Row(
                  children: [
                    Expanded(
                      child: _buildStatistic(
                        label: 'Upcoming',
                        count: upcomingCount,
                        color: const Color(0xFF93C5FD),
                      ),
                    ),

                    _buildSeparator(),

                    Expanded(
                      child: _buildStatistic(
                        label: 'Due Soon',
                        count: dueCount,
                        color: AppColors.automotiveHighlight,
                      ),
                    ),

                    _buildSeparator(),

                    Expanded(
                      child: _buildStatistic(
                        label: 'Overdue',
                        count: overdueCount,
                        color: const Color(0xFFFCA5A5),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistic({
    required String label,
    required int count,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          '$count',

          style: TextStyle(
            color: color,
            fontSize: 27,
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: AppConstants.spacingXs),

        Text(
          label,
          textAlign: TextAlign.center,

          style: const TextStyle(
            color: AppColors.textOnDark,
            fontSize: AppConstants.fontXs,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildSeparator() {
    return Container(width: 1, height: 38, color: const Color(0xFF414958));
  }
}
