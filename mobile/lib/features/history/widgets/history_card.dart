import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../../service_orders/models/service_order_model.dart';
import '../../vehicles/models/vehicle_model.dart';

class HistoryCard extends StatelessWidget {
  final ServiceOrderModel order;
  final VehicleModel? vehicle;

  final VoidCallback onTap;
  final VoidCallback? onInvoice;

  const HistoryCard({
    super.key,
    required this.order,
    required this.onTap,
    this.vehicle,
    this.onInvoice,
  });

  bool get _isCompleted => order.isHandedOver;

  bool get _hasInvoice =>
      _isCompleted &&
      order.invoiceNumber != null &&
      order.invoiceNumber!.trim().isNotEmpty &&
      order.invoiceIssuedAt != null &&
      onInvoice != null;

  Color get _statusColor => _isCompleted ? AppColors.success : AppColors.error;

  Color get _statusBackground =>
      _isCompleted ? AppColors.successSoft : AppColors.errorSoft;

  DateTime get _historyDate =>
      order.handedOverAt ?? order.completedAt ?? order.createdAt;

  String _currency(double amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      surfaceTintColor: Colors.transparent,
      borderRadius: BorderRadius.circular(AppConstants.cardRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        hoverColor: Colors.transparent,
        focusColor: Colors.transparent,
        highlightColor: Colors.transparent,
        splashColor: AppColors.primary.withValues(alpha: 0.05),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(),

              const SizedBox(height: AppConstants.spacingMd),

              _buildVehicleInformation(),

              const SizedBox(height: AppConstants.spacingMd),

              const Divider(height: 1, color: AppColors.subtleBorder),

              const SizedBox(height: AppConstants.spacingSmd),

              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  // ========================================
  // HEADER
  // ========================================

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _statusBackground,
            borderRadius: BorderRadius.circular(AppConstants.iconRadius),
          ),
          child: Icon(
            _isCompleted
                ? Icons.check_circle_outline_rounded
                : Icons.cancel_outlined,
            color: _statusColor,
            size: 23,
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
                  fontSize: AppConstants.fontMd,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: AppConstants.spacingXs),

              Text(
                DateFormat('dd MMM yyyy').format(_historyDate.toLocal()),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppConstants.fontXs,
                ),
              ),
            ],
          ),
        ),

        Text(
          _isCompleted ? 'Completed' : 'Cancelled',
          style: TextStyle(
            color: _statusColor,
            fontSize: AppConstants.fontXs,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(width: AppConstants.spacingXs),

        const Icon(
          Icons.chevron_right_rounded,
          color: AppColors.textSecondary,
          size: 20,
        ),
      ],
    );
  }

  // ========================================
  // VEHICLE
  // ========================================

  Widget _buildVehicleInformation() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Icon(
          Icons.two_wheeler_rounded,
          color: AppColors.textSecondary,
          size: 23,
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
                  fontSize: AppConstants.fontSm,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),

              if (vehicle != null) ...[
                const SizedBox(height: AppConstants.spacingXs),

                Text(
                  vehicle!.plateNumber,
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

  // ========================================
  // FOOTER
  // ========================================

  Widget _buildFooter() {
    if (!_isCompleted) {
      return const Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: AppColors.textSecondary,
            size: 17,
          ),

          SizedBox(width: AppConstants.spacingSm),

          Expanded(
            child: Text(
              'This service order has been cancelled.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppConstants.fontXs,
                height: 1.5,
              ),
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Total Paid',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppConstants.fontXs,
                ),
              ),

              const SizedBox(height: AppConstants.spacingXs),

              Text(
                order.finalTotal == null
                    ? 'Not available'
                    : _currency(order.finalTotal!),
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppConstants.fontLg,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),

        if (_hasInvoice)
          TextButton.icon(
            onPressed: onInvoice,
            icon: const Icon(Icons.receipt_long_outlined, size: 17),
            label: const Text(
              'Invoice',
              style: TextStyle(
                fontSize: AppConstants.fontXs,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              backgroundColor: AppColors.primarySoft,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: const Size(0, 36),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.smallRadius),
              ),
            ),
          ),
      ],
    );
  }
}
