import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

class AdminRevenueCard extends StatelessWidget {
  final double todayRevenue;
  final int activeOrders;
  final int completedToday;

  const AdminRevenueCard({
    super.key,
    required this.todayRevenue,
    required this.activeOrders,
    required this.completedToday,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Container(
      width: double.infinity,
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Today's Revenue",
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppConstants.fontSm,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingXs),

                    Text(
                      currencyFormat.format(todayRevenue),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 27,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.8,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                width: AppConstants.quickActionSize,
                height: AppConstants.quickActionSize,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppConstants.iconRadius),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppConstants.spacingMd),

          const Divider(height: 1, color: AppColors.subtleBorder),

          const SizedBox(height: AppConstants.spacingMd),

          Row(
            children: [
              Expanded(
                child: _buildStatistic(
                  value: activeOrders,
                  label: 'Active Orders',
                  color: AppColors.textPrimary,
                ),
              ),

              Container(width: 1, height: 44, color: AppColors.subtleBorder),

              const SizedBox(width: AppConstants.spacingMd),

              Expanded(
                child: _buildStatistic(
                  value: completedToday,
                  label: 'Completed Today',
                  color: AppColors.success,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatistic({
    required int value,
    required String label,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value.toString(),
          style: TextStyle(
            color: color,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: AppConstants.spacingXs),

        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppConstants.fontSm,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
