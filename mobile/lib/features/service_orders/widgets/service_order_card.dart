import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../../vehicles/models/vehicle_model.dart';

import '../models/service_order_model.dart';

import 'service_status_badge.dart';

class ServiceOrderCard extends StatelessWidget {
  final ServiceOrderModel order;
  final VehicleModel? vehicle;
  final VoidCallback onTap;

  const ServiceOrderCard({
    super.key,
    required this.order,
    required this.vehicle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.045),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildOrderHeader(),

                const SizedBox(height: AppConstants.spacingMd),

                const Divider(height: 1, color: AppColors.subtleBorder),

                const SizedBox(height: AppConstants.spacingMd),

                _buildVehicleInformation(),

                const SizedBox(height: AppConstants.spacingMd),

                _buildStatusInformation(),

                const SizedBox(height: AppConstants.spacingSmd),

                const Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'View Details',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: AppConstants.fontSm,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    SizedBox(width: AppConstants.spacingXs),

                    Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.primary,
                      size: 19,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrderHeader() {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(AppConstants.iconRadius),
          ),
          child: const Icon(
            Icons.build_rounded,
            color: AppColors.primary,
            size: 22,
          ),
        ),

        const SizedBox(width: AppConstants.spacingSmd),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Service #${order.id}',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppConstants.fontLg,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: AppConstants.spacingXs),

              Text(
                DateFormat('dd MMM yyyy').format(order.createdAt.toLocal()),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppConstants.fontXs,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: AppConstants.spacingSm),

        ServiceStatusBadge(order: order),
      ],
    );
  }

  Widget _buildVehicleInformation() {
    return Row(
      children: [
        const Icon(
          Icons.two_wheeler_outlined,
          color: AppColors.textSecondary,
          size: 25,
        ),

        const SizedBox(width: AppConstants.spacingSmd),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                vehicle?.fullName ?? 'Vehicle #${order.vehicleId}',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppConstants.fontMd,
                  fontWeight: FontWeight.w600,
                ),
              ),

              if (vehicle != null) ...[
                const SizedBox(height: AppConstants.spacingXs),

                Text(
                  '${vehicle!.plateNumber} · ${vehicle!.year}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppConstants.fontXs,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusInformation() {
    final color = ServiceStatusBadge.getStatusColor(order);

    String title;
    String subtitle;
    IconData icon;

    switch (order.status) {
      case 'submitted':
        title = 'Request submitted';
        subtitle = 'Awaiting workshop confirmation.';
        icon = Icons.assignment_outlined;
        break;

      case 'received':
        title = 'Motorcycle received';
        subtitle = 'Your motorcycle is at the workshop.';
        icon = Icons.two_wheeler_rounded;
        break;

      case 'inspected':
        title = 'Inspection completed';
        subtitle = 'Preparing your service estimate.';
        icon = Icons.fact_check_outlined;
        break;

      case 'awaiting_approval':
        if (order.estimateStatus == 'approved') {
          title = 'Estimate approved';
          subtitle = 'Awaiting service commencement.';
          icon = Icons.check_circle_outline_rounded;
        } else if (order.estimateStatus == 'rejected') {
          title = 'Estimate rejected';
          subtitle = 'Awaiting workshop follow-up.';
          icon = Icons.info_outline_rounded;
        } else {
          title = 'Estimate available';
          subtitle = 'Review your service estimate.';
          icon = Icons.receipt_long_outlined;
        }
        break;

      case 'in_progress':
        title = 'Service in progress';
        subtitle = 'Your motorcycle is being serviced.';
        icon = Icons.build_outlined;
        break;

      case 'final_inspection':
        title = 'Final inspection';
        subtitle = 'The workshop is checking your motorcycle.';
        icon = Icons.fact_check_outlined;
        break;

      case 'completed':
        title = 'Service completed';
        subtitle = 'Awaiting vehicle handover.';
        icon = Icons.check_circle_outline_rounded;
        break;

      case 'handed_over':
        title = 'Vehicle handed over';
        subtitle = 'Your service order is complete.';
        icon = Icons.check_circle_outline_rounded;
        break;

      case 'cancelled':
        title = 'Service cancelled';
        subtitle = 'This service order has been cancelled.';
        icon = Icons.cancel_outlined;
        break;

      default:
        title = order.statusLabel;
        subtitle = 'View your service details.';
        icon = Icons.info_outline_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingSmd),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 23),

          const SizedBox(width: AppConstants.spacingSmd),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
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
