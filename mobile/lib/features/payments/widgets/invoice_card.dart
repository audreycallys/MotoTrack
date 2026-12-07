import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../../service_orders/models/service_order_model.dart';
import '../../vehicles/models/vehicle_model.dart';

class InvoiceCard extends StatelessWidget {
  final ServiceOrderModel order;
  final VehicleModel? vehicle;
  final VoidCallback onTap;

  const InvoiceCard({
    super.key,
    required this.order,
    required this.vehicle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final total = num.tryParse(order.finalTotal.toString());

    final formattedTotal = total == null
        ? 'Not available'
        : NumberFormat.currency(
            locale: 'id_ID',
            symbol: 'Rp ',
            decimalDigits: 0,
          ).format(total);

    final issuedAt = order.invoiceIssuedAt;

    final formattedDate = issuedAt == null
        ? '-'
        : DateFormat('dd MMM yyyy').format(issuedAt.toLocal());

    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.025),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ========================================
          // INVOICE INFORMATION
          // ========================================
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppConstants.iconRadius),
                ),
                child: const Icon(
                  Icons.receipt_long_outlined,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),

              const SizedBox(width: AppConstants.spacingSmd),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.invoiceNumber ?? 'Invoice #${order.id}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppConstants.fontMd,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingXs),

                    Text(
                      'Service #${order.id} • $formattedDate',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppConstants.fontXs,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: AppConstants.spacingSm),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacingSm,
                  vertical: AppConstants.spacingXs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.successSoft,
                  borderRadius: BorderRadius.circular(AppConstants.pillRadius),
                ),
                child: const Text(
                  'Issued',
                  style: TextStyle(
                    color: AppColors.success,
                    fontSize: AppConstants.fontXs,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppConstants.spacingMd),

          // ========================================
          // VEHICLE INFORMATION
          // ========================================
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.two_wheeler_outlined,
                color: AppColors.textSecondary,
                size: 21,
              ),

              const SizedBox(width: AppConstants.spacingSm),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicle?.fullName ?? 'Vehicle #${order.vehicleId}',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppConstants.fontSm,
                        fontWeight: FontWeight.w500,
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
          ),

          const SizedBox(height: AppConstants.spacingMd),

          const Divider(height: 1, color: AppColors.subtleBorder),

          const SizedBox(height: AppConstants.spacingMd),

          // ========================================
          // TOTAL & VIEW INVOICE
          // ========================================
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Invoice Total',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppConstants.fontXs,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingXs),

                    Text(
                      formattedTotal,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppConstants.fontLg,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: AppConstants.spacingSm),

              TextButton.icon(
                onPressed: onTap,
                icon: const Icon(Icons.picture_as_pdf_outlined, size: 16),
                label: const Text(
                  'View Invoice',
                  style: TextStyle(
                    fontSize: AppConstants.fontXs,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  backgroundColor: AppColors.primarySoft,
                  minimumSize: const Size(0, AppConstants.compactButtonHeight),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spacingSmd,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppConstants.smallRadius,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
