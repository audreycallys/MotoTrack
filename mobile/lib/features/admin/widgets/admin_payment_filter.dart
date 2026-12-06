import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../models/admin_payment_model.dart';

enum AdminPaymentStatusFilter { all, paid, pending, failed }

enum AdminPaymentMethodFilter { all, cash, xendit }

extension AdminPaymentStatusFilterExtension on AdminPaymentStatusFilter {
  String get label {
    switch (this) {
      case AdminPaymentStatusFilter.all:
        return 'All';
      case AdminPaymentStatusFilter.paid:
        return 'Paid';
      case AdminPaymentStatusFilter.pending:
        return 'Pending';
      case AdminPaymentStatusFilter.failed:
        return 'Failed';
    }
  }

  bool matches(AdminPaymentModel payment) {
    switch (this) {
      case AdminPaymentStatusFilter.all:
        return true;
      case AdminPaymentStatusFilter.paid:
        return payment.isPaid;
      case AdminPaymentStatusFilter.pending:
        return payment.isPending;
      case AdminPaymentStatusFilter.failed:
        return payment.isFailed;
    }
  }
}

extension AdminPaymentMethodFilterExtension on AdminPaymentMethodFilter {
  String get label {
    switch (this) {
      case AdminPaymentMethodFilter.all:
        return 'All Methods';
      case AdminPaymentMethodFilter.cash:
        return 'Cash';
      case AdminPaymentMethodFilter.xendit:
        return 'Xendit';
    }
  }

  bool matches(AdminPaymentModel payment) {
    switch (this) {
      case AdminPaymentMethodFilter.all:
        return true;
      case AdminPaymentMethodFilter.cash:
        return payment.isCash;
      case AdminPaymentMethodFilter.xendit:
        return payment.isXendit;
    }
  }
}

class AdminPaymentFilter extends StatelessWidget {
  final AdminPaymentStatusFilter statusFilter;
  final AdminPaymentMethodFilter methodFilter;

  final ValueChanged<AdminPaymentStatusFilter> onStatusChanged;

  final ValueChanged<AdminPaymentMethodFilter> onMethodChanged;

  const AdminPaymentFilter({
    super.key,
    required this.statusFilter,
    required this.methodFilter,
    required this.onStatusChanged,
    required this.onMethodChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: AdminPaymentStatusFilter.values
                .map(
                  (filter) => Padding(
                    padding: const EdgeInsets.only(
                      right: AppConstants.spacingSm,
                    ),
                    child: _buildChip(
                      label: filter.label,
                      selected: statusFilter == filter,
                      onTap: () => onStatusChanged(filter),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: AppConstants.spacingSm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: AdminPaymentMethodFilter.values
                .map(
                  (filter) => Padding(
                    padding: const EdgeInsets.only(
                      right: AppConstants.spacingSm,
                    ),
                    child: _buildChip(
                      label: filter.label,
                      selected: methodFilter == filter,
                      onTap: () => onMethodChanged(filter),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.white,
      side: BorderSide(
        color: selected ? AppColors.primary : AppColors.subtleBorder,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.pillRadius),
      ),
      labelStyle: TextStyle(
        color: selected ? AppColors.white : AppColors.textSecondary,
        fontSize: AppConstants.fontSm,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
