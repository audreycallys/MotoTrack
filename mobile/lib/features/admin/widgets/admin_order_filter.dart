import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../models/admin_service_order_model.dart';

enum AdminOrderFilterType {
  all,
  submitted,
  received,
  inspected,
  awaitingApproval,
  approved,
  rejected,
  inProgress,
  finalInspection,
  readyForPickup,
  handedOver,
  cancelled,
}

extension AdminOrderFilterExtension on AdminOrderFilterType {
  String get label {
    switch (this) {
      case AdminOrderFilterType.all:
        return 'All';

      case AdminOrderFilterType.submitted:
        return 'Submitted';

      case AdminOrderFilterType.received:
        return 'Received';

      case AdminOrderFilterType.inspected:
        return 'Inspected';

      case AdminOrderFilterType.awaitingApproval:
        return 'Awaiting Approval';

      case AdminOrderFilterType.approved:
        return 'Approved';

      case AdminOrderFilterType.rejected:
        return 'Rejected';

      case AdminOrderFilterType.inProgress:
        return 'In Progress';

      case AdminOrderFilterType.finalInspection:
        return 'Final Inspection';

      case AdminOrderFilterType.readyForPickup:
        return 'Ready for Pickup';

      case AdminOrderFilterType.handedOver:
        return 'Handed Over';

      case AdminOrderFilterType.cancelled:
        return 'Cancelled';
    }
  }

  bool matches(AdminServiceOrderModel item) {
    final order = item.order;

    switch (this) {
      case AdminOrderFilterType.all:
        return true;

      case AdminOrderFilterType.submitted:
        return order.status == 'submitted';

      case AdminOrderFilterType.received:
        return order.status == 'received';

      case AdminOrderFilterType.inspected:
        return order.status == 'inspected';

      case AdminOrderFilterType.awaitingApproval:
        return order.needsEstimateApproval;

      case AdminOrderFilterType.approved:
        return order.status == 'awaiting_approval' && order.isEstimateApproved;

      case AdminOrderFilterType.rejected:
        return order.status == 'awaiting_approval' && order.isEstimateRejected;

      case AdminOrderFilterType.inProgress:
        return item.isInProgress;

      case AdminOrderFilterType.finalInspection:
        return order.status == 'final_inspection';

      case AdminOrderFilterType.readyForPickup:
        return order.isCompleted;

      case AdminOrderFilterType.handedOver:
        return order.isHandedOver;

      case AdminOrderFilterType.cancelled:
        return order.isCancelled;
    }
  }
}

class AdminOrderFilter extends StatelessWidget {
  final AdminOrderFilterType selectedFilter;

  final ValueChanged<AdminOrderFilterType> onChanged;

  const AdminOrderFilter({
    super.key,
    required this.selectedFilter,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),

      child: Row(
        children: AdminOrderFilterType.values.map((filter) {
          final isSelected = selectedFilter == filter;

          return Padding(
            padding: const EdgeInsets.only(right: AppConstants.spacingSm),

            child: ChoiceChip(
              label: Text(filter.label),
              selected: isSelected,
              showCheckmark: false,

              backgroundColor: AppColors.white,
              selectedColor: AppColors.primary,

              side: BorderSide(
                color: isSelected ? AppColors.primary : AppColors.subtleBorder,
              ),

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.pillRadius),
              ),

              labelStyle: TextStyle(
                color: isSelected ? AppColors.white : AppColors.textSecondary,
                fontSize: AppConstants.fontSm,
                fontWeight: FontWeight.w500,
              ),

              onSelected: (_) => onChanged(filter),
            ),
          );
        }).toList(),
      ),
    );
  }
}
