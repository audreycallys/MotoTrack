import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../models/service_order_model.dart';

class ServiceTimeline extends StatelessWidget {
  final ServiceOrderModel order;

  const ServiceTimeline({super.key, required this.order});

  static const _stages = [
    'Request Submitted',
    'Vehicle Received',
    'Inspection Completed',
    'Estimate Review',
    'Estimate Approved',
    'Service in Progress',
    'Final Inspection',
    'Service Completed',
    'Vehicle Handover',
  ];

  int get _currentStep {
    switch (order.status) {
      case 'submitted':
        return 0;

      case 'received':
        return 1;

      case 'inspected':
        return 2;

      case 'awaiting_approval':
        return order.estimateStatus == 'approved' ? 4 : 3;

      case 'in_progress':
        return 5;

      case 'final_inspection':
        return 6;

      case 'completed':
        return 7;

      case 'handed_over':
        return 8;

      default:
        return -1;
    }
  }

  bool get _isRejected => order.estimateStatus == 'rejected';

  @override
  Widget build(BuildContext context) {
    if (order.isCancelled) {
      return _buildNotice(
        icon: Icons.cancel_outlined,
        title: 'Service Cancelled',
        subtitle: 'This service order has been cancelled.',
        color: AppColors.error,
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...List.generate(_stages.length, (index) => _buildStep(index)),

          if (_isRejected) ...[
            const SizedBox(height: AppConstants.spacingMd),

            _buildNotice(
              icon: Icons.info_outline_rounded,
              title: 'Estimate Rejected',
              subtitle: 'Awaiting workshop follow-up.',
              color: AppColors.error,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStep(int index) {
    final currentStep = _currentStep;

    final isRejectedStep = _isRejected && index == 3;

    final reached = index <= currentStep;

    final isInProgress =
        index == currentStep && const [3, 5, 6].contains(index);

    final isCompleted = reached && !isInProgress && !isRejectedStep;

    final isLast = index == _stages.length - 1;

    final Color color;

    if (isRejectedStep) {
      color = AppColors.error;
    } else if (isCompleted) {
      color = AppColors.success;
    } else if (isInProgress) {
      color = AppColors.primary;
    } else {
      color = AppColors.border;
    }

    String subtitle;

    if (isRejectedStep) {
      subtitle = 'Rejected';
    } else if (isCompleted) {
      subtitle = 'Completed';
    } else if (isInProgress) {
      subtitle = 'In progress';
    } else {
      subtitle = 'Pending';
    }

    final IconData? icon;

    if (isRejectedStep) {
      icon = Icons.close_rounded;
    } else if (isCompleted) {
      icon = Icons.check_rounded;
    } else if (isInProgress) {
      icon = Icons.circle;
    } else {
      icon = null;
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: reached ? color : AppColors.white,
                    border: Border.all(color: color, width: 1.8),
                  ),
                  child: icon == null
                      ? null
                      : Icon(
                          icon,
                          color: AppColors.white,
                          size: isInProgress ? 10 : 16,
                        ),
                ),

                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      color: index < currentStep
                          ? AppColors.success
                          : AppColors.border,
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(width: AppConstants.spacingSmd),

          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: isLast ? 0 : AppConstants.spacingLg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _stages[index],
                    style: TextStyle(
                      color: reached
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                      fontSize: AppConstants.fontSm,
                      fontWeight: reached ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),

                  const SizedBox(height: AppConstants.spacingXs),

                  Text(
                    subtitle,
                    style: TextStyle(
                      color: reached ? color : AppColors.textSecondary,
                      fontSize: AppConstants.fontXs,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotice({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),

          const SizedBox(width: AppConstants.spacingSmd),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontSize: AppConstants.fontSm,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: AppConstants.spacingXs),

                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppConstants.fontXs,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
