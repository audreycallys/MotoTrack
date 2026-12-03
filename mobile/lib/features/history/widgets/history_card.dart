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

  const HistoryCard({
    super.key,
    required this.order,
    required this.onTap,
    this.vehicle,
  });

  bool get _isCompleted => order.isHandedOver;

  Color get _statusColor => _isCompleted ? AppColors.success : AppColors.error;

  Color get _statusBackground =>
      _isCompleted ? AppColors.successSoft : AppColors.errorSoft;

  String _formatCurrency(double amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),

      decoration: BoxDecoration(
        color: AppColors.white,

        borderRadius: BorderRadius.circular(AppConstants.cardRadius),

        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.035),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          _buildHeader(),

          const SizedBox(height: AppConstants.spacingMd),

          const Divider(height: 1, color: AppColors.subtleBorder),

          const SizedBox(height: AppConstants.spacingMd),

          _buildVehicleInformation(),

          const SizedBox(height: AppConstants.spacingMd),

          _buildStatusInformation(),

          if (_isCompleted &&
              order.invoiceNumber != null &&
              order.invoiceNumber!.trim().isNotEmpty) ...[
            const SizedBox(height: AppConstants.spacingSmd),

            _buildInvoiceInformation(),
          ],

          const SizedBox(height: AppConstants.spacingSm),

          _buildDetailsButton(),
        ],
      ),
    );
  }

  // ========================================
  // CARD HEADER
  // ========================================

  Widget _buildHeader() {
    final date = order.handedOverAt ?? order.completedAt ?? order.createdAt;

    return Row(
      children: [
        Container(
          width: 42,
          height: 42,

          decoration: BoxDecoration(
            color: _statusBackground,

            borderRadius: BorderRadius.circular(AppConstants.iconRadius),
          ),

          child: Icon(
            _isCompleted
                ? Icons.check_circle_outline_rounded
                : Icons.cancel_outlined,

            color: _statusColor,
            size: 24,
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
                _formatDate(date),

                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppConstants.fontXs,
                ),
              ),
            ],
          ),
        ),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),

          decoration: BoxDecoration(
            color: _statusBackground,

            borderRadius: BorderRadius.circular(AppConstants.pillRadius),
          ),

          child: Text(
            _isCompleted ? 'Completed' : 'Cancelled',

            style: TextStyle(
              color: _statusColor,
              fontSize: AppConstants.fontXs,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // ========================================
  // VEHICLE INFORMATION
  // ========================================

  Widget _buildVehicleInformation() {
    return Row(
      children: [
        const Icon(
          Icons.two_wheeler_rounded,
          color: AppColors.textSecondary,
          size: 27,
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
                  height: 1.4,
                ),
              ),

              if (vehicle != null) ...[
                const SizedBox(height: AppConstants.spacingXs),

                Text(
                  '${vehicle!.plateNumber}'
                  ' · ${vehicle!.year}',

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
  // STATUS INFORMATION
  // ========================================

  Widget _buildStatusInformation() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingSmd),

      decoration: BoxDecoration(
        color: _statusBackground,

        borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
      ),

      child: Row(
        children: [
          Icon(
            _isCompleted ? Icons.task_alt_rounded : Icons.cancel_outlined,

            color: _statusColor,
            size: 24,
          ),

          const SizedBox(width: AppConstants.spacingSmd),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  _isCompleted ? 'Service completed' : 'Service cancelled',

                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppConstants.fontSm,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: AppConstants.spacingXs),

                Text(
                  _isCompleted
                      ? 'Vehicle handed over successfully.'
                      : 'This service order has been cancelled.',

                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppConstants.fontXs,
                    height: 1.5,
                  ),
                ),

                if (_isCompleted && order.finalTotal != null) ...[
                  const SizedBox(height: AppConstants.spacingSm),

                  const Text(
                    'Total Paid',

                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: AppConstants.fontXs,
                    ),
                  ),

                  const SizedBox(height: AppConstants.spacingXs),

                  Text(
                    _formatCurrency(order.finalTotal!),

                    style: const TextStyle(
                      color: AppColors.success,
                      fontSize: AppConstants.fontXl,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ========================================
  // INVOICE INFORMATION
  // ========================================

  Widget _buildInvoiceInformation() {
    return Row(
      children: [
        const Icon(
          Icons.receipt_long_outlined,
          color: AppColors.textSecondary,
          size: 17,
        ),

        const SizedBox(width: AppConstants.spacingSm),

        Expanded(
          child: Text(
            order.invoiceNumber!,

            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontXs,
            ),
          ),
        ),

        const Icon(
          Icons.check_circle_outline_rounded,
          color: AppColors.success,
          size: 15,
        ),

        const SizedBox(width: AppConstants.spacingXs),

        const Text(
          'Invoice available',

          style: TextStyle(
            color: AppColors.success,
            fontSize: AppConstants.fontXs,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // ========================================
  // VIEW DETAILS
  // ========================================

  Widget _buildDetailsButton() {
    return Align(
      alignment: Alignment.centerRight,

      child: TextButton(
        onPressed: onTap,

        child: const Row(
          mainAxisSize: MainAxisSize.min,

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
              size: 21,
            ),
          ],
        ),
      ),
    );
  }
}
