import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../models/service_order_model.dart';

class ServiceStatusBadge extends StatelessWidget {
  final ServiceOrderModel order;

  const ServiceStatusBadge({super.key, required this.order});

  static Color getStatusColor(ServiceOrderModel order) {
    switch (order.status) {
      case 'completed':
      case 'handed_over':
        return AppColors.success;

      case 'cancelled':
        return AppColors.error;

      case 'awaiting_approval':
        if (order.estimateStatus == 'approved') {
          return AppColors.success;
        }

        if (order.estimateStatus == 'rejected') {
          return AppColors.error;
        }

        return const Color(0xFFB45309);

      case 'in_progress':
      case 'final_inspection':
        return AppColors.primary;

      default:
        return AppColors.info;
    }
  }

  static String getStatusLabel(ServiceOrderModel order) {
    if (order.status == 'awaiting_approval') {
      if (order.estimateStatus == 'approved') {
        return 'Approved';
      }

      if (order.estimateStatus == 'rejected') {
        return 'Rejected';
      }
    }

    return order.statusLabel;
  }

  @override
  Widget build(BuildContext context) {
    final color = getStatusColor(order);

    return Container(
      constraints: const BoxConstraints(maxWidth: 120),
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingSmd,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppConstants.pillRadius),
      ),
      child: Text(
        getStatusLabel(order),
        textAlign: TextAlign.center,
        style: TextStyle(
          color: color,
          fontSize: AppConstants.fontXs,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
