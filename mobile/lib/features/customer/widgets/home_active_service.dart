import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../../service_orders/models/service_order_model.dart';
import '../../vehicles/models/vehicle_model.dart';

class HomeActiveService extends StatelessWidget {
  final ServiceOrderModel? order;
  final VehicleModel? vehicle;
  final int totalActiveServices;
  final VoidCallback onTap;

  const HomeActiveService({
    super.key,
    required this.order,
    required this.vehicle,
    required this.totalActiveServices,
    required this.onTap,
  });

  Color get _statusColor {
    if (order?.status == 'completed') {
      return AppColors.success;
    }

    if (order?.status == 'awaiting_approval') {
      switch (order?.estimateStatus) {
        case 'approved':
          return AppColors.success;
        case 'rejected':
          return AppColors.error;
        default:
          return const Color(0xFFD97706);
      }
    }

    if (order?.status == 'in_progress' || order?.status == 'final_inspection') {
      return AppColors.primary;
    }

    return AppColors.info;
  }

  String get _statusLabel {
    final service = order;

    if (service == null) return '';

    if (service.status == 'awaiting_approval') {
      if (service.estimateStatus == 'approved') {
        return 'Approved';
      }

      if (service.estimateStatus == 'rejected') {
        return 'Rejected';
      }
    }

    return service.statusLabel;
  }

  int get _currentStep {
    switch (order?.status) {
      case 'received':
        return 0;

      case 'inspected':
      case 'awaiting_approval':
        return 1;

      case 'in_progress':
        return 2;

      case 'final_inspection':
        return 3;

      case 'completed':
        return 5;

      default:
        return -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(),

        const SizedBox(height: AppConstants.spacingSm),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppConstants.cardPadding),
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
          child: order == null ? _buildEmptyState() : _buildServiceContent(),
        ),
      ],
    );
  }

  Widget _buildSectionHeader() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Active Service',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppConstants.fontLg,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.3,
            ),
          ),
        ),

        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppConstants.smallRadius),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
            child: Row(
              children: [
                Text(
                  totalActiveServices > 1
                      ? 'View All ($totalActiveServices)'
                      : 'View All',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.primary,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildServiceIcon() {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppConstants.iconRadius),
      ),
      child: const Icon(
        Icons.build_rounded,
        color: AppColors.primary,
        size: 19,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildServiceIcon(),

            const SizedBox(width: AppConstants.spacingSmd),

            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'No Active Service',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: AppConstants.fontMd,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  SizedBox(height: AppConstants.spacingXs),

                  Text(
                    'Your service updates will appear here.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: AppConstants.spacingMd),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(0, AppConstants.compactButtonHeight),
            ),
            child: const Text(
              'Explore Services',
              style: TextStyle(
                fontSize: AppConstants.fontSm,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildServiceContent() {
    final service = order!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildServiceIcon(),

            const SizedBox(width: AppConstants.spacingSmd),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Service #${service.id}',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: AppConstants.spacingXs),

                  Text(
                    vehicle?.fullName ?? 'Vehicle #${service.vehicleId}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: AppConstants.fontXs,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: AppConstants.spacingSm),

            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 100),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _statusColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppConstants.pillRadius),
                ),
                child: Text(
                  _statusLabel,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _statusColor,
                    fontSize: AppConstants.fontXs,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: AppConstants.spacingMlg),

        _buildTimeline(),

        const SizedBox(height: AppConstants.spacingMd),

        _buildCompletionInfo(),
      ],
    );
  }

  Widget _buildTimeline() {
    const labels = [
      'Received',
      'Inspection',
      'Servicing',
      'Final Check',
      'Ready',
    ];

    final currentStep = _currentStep;

    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: constraints.maxWidth / 10,
                  ),
                  child: Row(
                    children: List.generate(labels.length - 1, (index) {
                      return Expanded(
                        child: Container(
                          height: 1.8,
                          color: currentStep > index
                              ? AppColors.success
                              : AppColors.border,
                        ),
                      );
                    }),
                  ),
                ),

                Row(
                  children: List.generate(labels.length, (index) {
                    final done = index < currentStep;
                    final current = index == currentStep;

                    return Expanded(
                      child: Center(
                        child: Container(
                          width: 21,
                          height: 21,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: done
                                ? AppColors.success
                                : current
                                ? AppColors.primary
                                : AppColors.white,
                            border: Border.all(
                              width: 1.7,
                              color: done
                                  ? AppColors.success
                                  : current
                                  ? AppColors.primary
                                  : AppColors.border,
                            ),
                          ),
                          child: done
                              ? const Icon(
                                  Icons.check_rounded,
                                  color: AppColors.white,
                                  size: 14,
                                )
                              : current
                              ? const Icon(
                                  Icons.circle,
                                  color: AppColors.white,
                                  size: 7,
                                )
                              : null,
                        ),
                      ),
                    );
                  }),
                ),
              ],
            );
          },
        ),

        const SizedBox(height: AppConstants.spacingSm),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(labels.length, (index) {
            return Expanded(
              child: Text(
                labels[index],
                maxLines: 2,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: index == currentStep
                      ? AppColors.primary
                      : AppColors.textSecondary,
                  fontSize: 9,
                  height: 1.4,
                  fontWeight: index == currentStep
                      ? FontWeight.w600
                      : FontWeight.w400,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildCompletionInfo() {
    final service = order!;
    final completed = service.isCompleted;

    final String title;
    final String subtitle;
    final IconData icon;

    if (completed) {
      title = 'Service completed';
      subtitle = 'Awaiting vehicle handover';
      icon = Icons.check_circle_outline_rounded;
    } else if (service.needsEstimateApproval) {
      title = 'Estimate approval required';
      subtitle = 'Review your service estimate';
      icon = Icons.assignment_outlined;
    } else if (service.status == 'awaiting_approval' &&
        service.estimateStatus == 'rejected') {
      title = 'Estimate rejected';
      subtitle = 'Awaiting workshop follow-up';
      icon = Icons.info_outline_rounded;
    } else {
      title = 'Est. Completion';

      subtitle = service.estimatedCompletionAt != null
          ? DateFormat(
              'dd MMM yyyy, HH:mm',
            ).format(service.estimatedCompletionAt!.toLocal())
          : 'Not scheduled yet';

      icon = Icons.schedule_rounded;
    }

    return Material(
      color: completed ? AppColors.successSoft : AppColors.softSurface,
      borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingSmd),
          child: Row(
            children: [
              Icon(
                icon,
                color: completed ? AppColors.success : AppColors.textSecondary,
                size: 21,
              ),

              const SizedBox(width: AppConstants.spacingSm),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingXs),

                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppConstants.fontXs,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
