import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../models/admin_payment_model.dart';

class AdminPaymentCard extends StatelessWidget {
  final AdminPaymentModel payment;
  final VoidCallback onTap;
  final bool invoicesOnly;

  const AdminPaymentCard({
    super.key,
    required this.payment,
    required this.onTap,
    this.invoicesOnly = false,
  });

  // ========================================
  // PAYMENT STATUS COLOR
  // ========================================

  static Color getStatusColor(AdminPaymentModel payment) {
    if (payment.isPaid) {
      return AppColors.success;
    }

    if (payment.isPending) {
      return const Color(0xFFB45309);
    }

    if (payment.isFailed) {
      return AppColors.error;
    }

    return AppColors.textSecondary;
  }

  // ========================================
  // INVOICE STATE
  // ========================================

  bool get _hasIssuedInvoice => payment.isPaid && payment.hasInvoice;

  // ========================================
  // BUILD CARD
  // ========================================

  @override
  Widget build(BuildContext context) {
    final statusColor = getStatusColor(payment);

    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: payment.amount == payment.amount.truncateToDouble()
          ? 0
          : 2,
    );

    final paymentDate = payment.paidAt ?? payment.createdAt;

    final displayDate = invoicesOnly && _hasIssuedInvoice
        ? payment.invoiceIssuedAt ?? paymentDate
        : paymentDate;

    final date = displayDate.toUtc().add(const Duration(hours: 7));

    final dateLabel = '${DateFormat('dd MMM yyyy, HH:mm').format(date)} WIB';

    final customerName = payment.customer?.name ?? 'Unknown Customer';

    final vehicle = payment.vehicle;

    final vehicleName = vehicle == null
        ? 'Unknown Vehicle'
        : '${vehicle.brand} ${vehicle.model}';

    return Material(
      color: AppColors.white,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),

        side: const BorderSide(color: AppColors.subtleBorder),
      ),

      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: onTap,

        child: Padding(
          padding: const EdgeInsets.all(AppConstants.cardPadding),

          child: Column(
            mainAxisSize: MainAxisSize.min,

            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              // ========================================
              // PAYMENT HEADER
              // ========================================
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,

                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,

                      borderRadius: BorderRadius.circular(
                        AppConstants.iconRadius,
                      ),
                    ),

                    child: Icon(
                      invoicesOnly
                          ? Icons.receipt_long_outlined
                          : payment.isCash
                          ? Icons.payments_outlined
                          : Icons.credit_card_rounded,

                      color: AppColors.primary,
                      size: 23,
                    ),
                  ),

                  const SizedBox(width: AppConstants.spacingSmd),

                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,

                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Text(
                          'Service #${payment.serviceOrderId}',

                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: AppConstants.fontMd,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: AppConstants.spacingXs),

                        Text(
                          payment.isCash
                              ? 'Cash Payment'
                              : payment.isXendit
                              ? 'Online Payment'
                              : payment.methodLabel,

                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: AppConstants.fontXs,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: AppConstants.spacingXs),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.spacingSmd,
                      vertical: AppConstants.spacingXs,
                    ),

                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.09),

                      borderRadius: BorderRadius.circular(
                        AppConstants.pillRadius,
                      ),
                    ),

                    child: Text(
                      invoicesOnly && _hasIssuedInvoice
                          ? 'Issued'
                          : payment.statusLabel,

                      style: TextStyle(
                        color: statusColor,
                        fontSize: AppConstants.fontXs,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppConstants.spacingMd),

              // ========================================
              // CUSTOMER INFORMATION
              // ========================================
              Text(
                customerName,

                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppConstants.fontSm,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: AppConstants.spacingXs),

              // ========================================
              // VEHICLE INFORMATION
              // ========================================
              Text(
                '$vehicleName · '
                '${vehicle?.plateNumber ?? '-'}',

                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppConstants.fontXs,
                ),
              ),

              const SizedBox(height: AppConstants.spacingMd),

              const Divider(height: 1, color: AppColors.subtleBorder),

              const SizedBox(height: AppConstants.spacingMd),

              // ========================================
              // PAYMENT AMOUNT
              // ========================================
              Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,

                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Text(
                          invoicesOnly ? 'Invoice Total' : 'Payment Amount',

                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: AppConstants.fontXs,
                          ),
                        ),

                        const SizedBox(height: AppConstants.spacingXs),

                        Text(
                          currency.format(payment.amount),

                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: AppConstants.fontLg,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: AppConstants.spacingSm),

                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),

              const SizedBox(height: AppConstants.spacingSm),

              // ========================================
              // PAYMENT / INVOICE DATE
              // ========================================
              Text(
                invoicesOnly ? 'Issued: $dateLabel' : dateLabel,

                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppConstants.fontXs,
                ),
              ),

              // ========================================
              // INVOICE INFORMATION
              // ========================================
              if (_hasIssuedInvoice) ...[
                const SizedBox(height: AppConstants.spacingSmd),

                _buildInvoiceInformation(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ========================================
  // INVOICE INFORMATION
  // ========================================

  Widget _buildInvoiceInformation() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(AppConstants.spacingSmd),

      decoration: BoxDecoration(
        color: AppColors.successSoft,

        borderRadius: BorderRadius.circular(AppConstants.smallRadius),
      ),

      child: Row(
        children: [
          const Icon(
            Icons.receipt_long_outlined,
            color: AppColors.success,
            size: 20,
          ),

          const SizedBox(width: AppConstants.spacingSm),

          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,

              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Text(
                  'Invoice Number',

                  style: TextStyle(
                    color: AppColors.success,
                    fontSize: AppConstants.fontXs,
                  ),
                ),

                const SizedBox(height: AppConstants.spacingXs),

                Text(
                  payment.invoiceNumber ?? '-',

                  style: const TextStyle(
                    color: AppColors.success,
                    fontSize: AppConstants.fontSm,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          const Icon(
            Icons.check_circle_outline_rounded,
            color: AppColors.success,
            size: 18,
          ),
        ],
      ),
    );
  }
}
