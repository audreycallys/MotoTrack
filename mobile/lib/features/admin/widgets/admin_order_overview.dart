import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

class AdminOrderOverview extends StatelessWidget {
  final int activeOrders;
  final int completedOrders;

  const AdminOrderOverview({
    super.key,
    required this.activeOrders,
    required this.completedOrders,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildCard(
            title: 'Active Orders',
            value: activeOrders,
            icon: Icons.assignment_outlined,
            color: AppColors.primary,
            backgroundColor: AppColors.primarySoft,
          ),
        ),
        const SizedBox(width: AppConstants.spacingSmd),
        Expanded(
          child: _buildCard(
            title: 'Handed Over',
            value: completedOrders,
            icon: Icons.check_circle_outline_rounded,
            color: AppColors.success,
            backgroundColor: AppColors.successSoft,
          ),
        ),
      ],
    );
  }

  Widget _buildCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
    required Color backgroundColor,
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
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(AppConstants.iconRadius),
                ),
                child: Icon(icon, color: color, size: 21),
              ),
              const SizedBox(width: AppConstants.spacingSm),
              Expanded(
                child: Text(
                  value.toString(),
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMd),
          Text(
            title,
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
