import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../models/service_order_model.dart';

class ServiceMiniProgress extends StatelessWidget {
  final ServiceOrderModel order;

  const ServiceMiniProgress({super.key, required this.order});

  static const List<String> _steps = [
    'Request',
    'Received',
    'Estimate',
    'Service',
    'Ready',
  ];

  int get _currentStep {
    switch (order.status) {
      case 'submitted':
        return 0;

      case 'received':
        return 1;

      case 'inspected':
      case 'awaiting_approval':
        return 2;

      case 'in_progress':
      case 'final_inspection':
        return 3;

      case 'completed':
      case 'handed_over':
        return 4;

      default:
        return 0;
    }
  }

  bool get _allCompleted => order.isCompleted || order.isHandedOver;

  bool get _estimateRejected =>
      order.estimateStatus == 'rejected' && order.status == 'awaiting_approval';

  @override
  Widget build(BuildContext context) {
    if (order.isCancelled) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Service Progress',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppConstants.fontXs,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            Text(
              'Step ${_currentStep + 1} of ${_steps.length}',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: AppConstants.fontXs,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),

        const SizedBox(height: AppConstants.spacingSmd),

        Row(
          children: [
            for (int index = 0; index < _steps.length; index++)
              Expanded(child: _buildStep(index)),
          ],
        ),
      ],
    );
  }

  Widget _buildStep(int index) {
    final completed = index < _currentStep || _allCompleted;

    final current = index == _currentStep && !_allCompleted;

    final rejected = current && _estimateRejected;

    final color = rejected
        ? AppColors.error
        : completed || current
        ? AppColors.primary
        : AppColors.border;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                height: 2,
                color: index == 0
                    ? Colors.transparent
                    : index <= _currentStep
                    ? AppColors.primary
                    : AppColors.subtleBorder,
              ),
            ),

            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: completed || current ? color : AppColors.softSurface,
                border: Border.all(color: color, width: 1.5),
              ),
              child: rejected
                  ? const Icon(
                      Icons.close_rounded,
                      color: AppColors.white,
                      size: 12,
                    )
                  : completed
                  ? const Icon(
                      Icons.check_rounded,
                      color: AppColors.white,
                      size: 13,
                    )
                  : current
                  ? const Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          shape: BoxShape.circle,
                        ),
                        child: SizedBox(width: 6, height: 6),
                      ),
                    )
                  : null,
            ),

            Expanded(
              child: Container(
                height: 2,
                color: index == _steps.length - 1
                    ? Colors.transparent
                    : index < _currentStep
                    ? AppColors.primary
                    : AppColors.subtleBorder,
              ),
            ),
          ],
        ),

        const SizedBox(height: AppConstants.spacingSm),

        Text(
          _steps[index],
          textAlign: TextAlign.center,
          maxLines: 1,
          style: TextStyle(
            color: current ? color : AppColors.textSecondary,
            fontSize: 9,
            fontWeight: current ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
