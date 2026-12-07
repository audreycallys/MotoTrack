import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../models/admin_service_order_model.dart';

class AdminOrderActionBar extends StatelessWidget {
  final AdminServiceOrderModel serviceOrder;

  final bool isProcessing;

  final VoidCallback onReceiveVehicle;
  final VoidCallback onInspectVehicle;
  final VoidCallback onUpdateInspectionPhoto;
  final VoidCallback onCreateEstimate;
  final VoidCallback onStartService;
  final VoidCallback onUploadProgressPhoto;
  final VoidCallback onCancelOrder;
  final VoidCallback onFinalInspection;
  final VoidCallback onCompleteService;

  const AdminOrderActionBar({
    super.key,
    required this.serviceOrder,
    this.isProcessing = false,
    required this.onReceiveVehicle,
    required this.onInspectVehicle,
    required this.onUpdateInspectionPhoto,
    required this.onCreateEstimate,
    required this.onStartService,
    required this.onUploadProgressPhoto,
    required this.onCancelOrder,
    required this.onFinalInspection,
    required this.onCompleteService,
  });

  @override
  Widget build(BuildContext context) {
    final order = serviceOrder.order;

    switch (order.status) {
      // ========================================
      // SUBMITTED
      // ========================================

      case 'submitted':
        return _buildAction(
          title: 'Receive Vehicle',
          description: 'Confirm vehicle arrival at the workshop.',
          icon: Icons.two_wheeler_rounded,
          onPressed: onReceiveVehicle,
        );

      // ========================================
      // RECEIVED
      // ========================================

      case 'received':
        return _buildAction(
          title: 'Inspect Vehicle',
          description: 'Record the vehicle inspection results.',
          icon: Icons.fact_check_outlined,
          onPressed: onInspectVehicle,
        );

      // ========================================
      // INSPECTED
      // ========================================

      case 'inspected':
        if (order.estimateStatus == 'draft') {
          return _buildAction(
            title: 'Create Estimate',
            description:
                'Prepare the estimated service cost '
                'for customer approval.',
            icon: Icons.receipt_long_outlined,
            onPressed: onCreateEstimate,
            secondaryTitle: 'Update Inspection Photo',
            secondaryIcon: Icons.camera_alt_outlined,
            onSecondaryPressed: onUpdateInspectionPhoto,
          );
        }

        return _buildAction(
          title: 'Update Inspection Photo',
          description: 'Manage inspection documentation.',
          icon: Icons.camera_alt_outlined,
          onPressed: onUpdateInspectionPhoto,
        );

      // ========================================
      // AWAITING APPROVAL
      // ========================================

      case 'awaiting_approval':
        if (order.estimateStatus == 'pending') {
          return _buildStatusInformation(
            title: 'Waiting for Approval',
            description:
                'The estimate has been sent to the '
                'customer. Service can begin after approval.',
            icon: Icons.hourglass_top_rounded,
            color: AppColors.warning,
          );
        }

        if (order.isEstimateApproved) {
          return _buildAction(
            title: 'Start Service',
            description:
                'The customer has approved the estimate. '
                'Begin the service work.',
            icon: Icons.play_arrow_rounded,
            onPressed: onStartService,
          );
        }

        if (order.isEstimateRejected) {
          return _buildAction(
            title: 'Cancel & Return Vehicle',
            description:
                'Confirm the vehicle has been returned '
                'before cancelling this order.',
            icon: Icons.assignment_return_outlined,
            onPressed: onCancelOrder,
            actionColor: AppColors.error,
          );
        }

        return const SizedBox.shrink();

      // ========================================
      // IN PROGRESS
      // ========================================

      case 'in_progress':
        return _buildAction(
          title: 'Start Final Inspection',
          description:
              'Proceed to final inspection when '
              'the service work is finished.',
          icon: Icons.fact_check_outlined,
          onPressed: onFinalInspection,
          secondaryTitle: 'Upload Progress Photo',
          secondaryIcon: Icons.camera_alt_outlined,
          onSecondaryPressed: onUploadProgressPhoto,
        );

      // ========================================
      // FINAL INSPECTION
      // ========================================

      case 'final_inspection':
        return _buildAction(
          title: 'Complete Service',
          description:
              'Confirm the final service results '
              'and determine the final cost.',
          icon: Icons.check_circle_outline_rounded,
          onPressed: onCompleteService,
          secondaryTitle: 'Upload Progress Photo',
          secondaryIcon: Icons.camera_alt_outlined,
          onSecondaryPressed: onUploadProgressPhoto,
        );

      // ========================================
      // COMPLETED
      // ========================================

      case 'completed':
        return _buildStatusInformation(
          title: 'Service Completed',
          description:
              'The service work is complete. '
              'Proceed with payment and vehicle handover.',
          icon: Icons.check_circle_outline_rounded,
          color: AppColors.success,
        );

      // ========================================
      // HANDED OVER
      // ========================================

      case 'handed_over':
        return _buildStatusInformation(
          title: 'Vehicle Handed Over',
          description: 'The service order has been finalized.',
          icon: Icons.check_circle_outline_rounded,
          color: AppColors.success,
        );

      // ========================================
      // CANCELLED
      // ========================================

      case 'cancelled':
        return _buildStatusInformation(
          title: 'Service Cancelled',
          description: 'This service order has been cancelled.',
          icon: Icons.cancel_outlined,
          color: AppColors.error,
        );

      default:
        return const SizedBox.shrink();
    }
  }

  // ========================================
  // PRIMARY & SECONDARY ACTIONS
  // ========================================

  Widget _buildAction({
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onPressed,
    Color actionColor = AppColors.primary,
    String? secondaryTitle,
    IconData? secondaryIcon,
    VoidCallback? onSecondaryPressed,
  }) {
    return _buildContainer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          const Text(
            'Next Action',

            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppConstants.fontSm,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: AppConstants.spacingXs),

          Text(
            description,

            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontXs,
              height: 1.5,
            ),
          ),

          const SizedBox(height: AppConstants.spacingSmd),

          if (secondaryTitle != null && onSecondaryPressed != null) ...[
            OutlinedButton.icon(
              onPressed: isProcessing ? null : onSecondaryPressed,

              icon: Icon(secondaryIcon ?? Icons.edit_outlined, size: 19),

              label: Text(secondaryTitle),
            ),

            const SizedBox(height: AppConstants.spacingSm),
          ],

          ElevatedButton(
            onPressed: isProcessing ? null : onPressed,

            style: ElevatedButton.styleFrom(
              backgroundColor: actionColor,
              foregroundColor: AppColors.white,
            ),

            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,

              children: [
                if (isProcessing)
                  const SizedBox(
                    width: 20,
                    height: 20,

                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.white,
                    ),
                  )
                else
                  Icon(icon, size: 21),

                const SizedBox(width: AppConstants.spacingSm),

                Flexible(
                  child: Text(
                    isProcessing ? 'Please wait...' : title,

                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ========================================
  // STATUS INFORMATION
  // ========================================

  Widget _buildStatusInformation({
    required String title,
    required String description,
    required IconData icon,
    required Color color,
  }) {
    return _buildContainer(
      child: Container(
        padding: const EdgeInsets.all(AppConstants.cardPadding),

        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),

          borderRadius: BorderRadius.circular(AppConstants.inputRadius),
        ),

        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Icon(icon, color: color, size: 24),

            const SizedBox(width: AppConstants.spacingSmd),

            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                    description,

                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: AppConstants.fontXs,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ========================================
  // SHARED ACTION CONTAINER
  // ========================================

  Widget _buildContainer({required Widget child}) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,

        border: Border(top: BorderSide(color: AppColors.subtleBorder)),
      ),

      child: SafeArea(
        top: false,

        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.screenPadding,
            AppConstants.spacingSmd,
            AppConstants.screenPadding,
            AppConstants.spacingMd,
          ),

          child: Center(
            heightFactor: 1,

            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.maxContentWidth,
              ),

              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
