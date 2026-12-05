import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../../service_orders/widgets/service_status_badge.dart';

import '../models/admin_service_order_model.dart';

class AdminOrderCard extends StatelessWidget {
  final AdminServiceOrderModel serviceOrder;
  final VoidCallback onTap;

  const AdminOrderCard({
    super.key,
    required this.serviceOrder,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final order = serviceOrder.order;

    final date = order.createdAt.toUtc().add(const Duration(hours: 7));

    final formattedDate = DateFormat('dd MMM yyyy').format(date);

    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    final total = order.finalTotal ?? order.estimatedTotal;

    return Material(
      color: AppColors.white,
      surfaceTintColor: Colors.transparent,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        side: const BorderSide(color: AppColors.subtleBorder),
      ),

      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: onTap,
        hoverColor: Colors.transparent,
        highlightColor: Colors.transparent,

        splashColor: AppColors.primary.withValues(alpha: 0.06),

        child: Padding(
          padding: const EdgeInsets.all(AppConstants.cardPadding),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,

                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,

                      borderRadius: BorderRadius.circular(
                        AppConstants.iconRadius,
                      ),
                    ),

                    child: const Icon(
                      Icons.assignment_outlined,
                      color: AppColors.primary,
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
                          formattedDate,

                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: AppConstants.fontXs,
                          ),
                        ),
                      ],
                    ),
                  ),

                  ServiceStatusBadge(order: order),
                ],
              ),

              const SizedBox(height: AppConstants.spacingMd),

              const Divider(height: 1, color: AppColors.subtleBorder),

              const SizedBox(height: AppConstants.spacingMd),

              Text(
                serviceOrder.vehicleName,

                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppConstants.fontMd,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: AppConstants.spacingXs),

              Text(
                serviceOrder.plateNumber,

                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppConstants.fontSm,
                ),
              ),

              const SizedBox(height: AppConstants.spacingSmd),

              Row(
                children: [
                  const Icon(
                    Icons.person_outline_rounded,
                    color: AppColors.textSecondary,
                    size: 17,
                  ),

                  const SizedBox(width: AppConstants.spacingSm),

                  Expanded(
                    child: Text(
                      serviceOrder.customerName,

                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppConstants.fontSm,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),

              if (total != null) ...[
                const SizedBox(height: AppConstants.spacingMd),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        order.finalTotal != null
                            ? 'Final Total'
                            : 'Estimated Total',

                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: AppConstants.fontSm,
                        ),
                      ),
                    ),

                    Flexible(
                      child: Text(
                        currencyFormat.format(total),
                        textAlign: TextAlign.right,

                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: AppConstants.fontMd,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: AppConstants.spacingMd),

              Container(
                width: double.infinity,
                height: AppConstants.compactButtonHeight,

                decoration: BoxDecoration(
                  color: AppColors.primarySoft,

                  borderRadius: BorderRadius.circular(AppConstants.smallRadius),
                ),

                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [
                    Text(
                      'View Details',

                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: AppConstants.fontSm,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    SizedBox(width: AppConstants.spacingSm),

                    Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.primary,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
