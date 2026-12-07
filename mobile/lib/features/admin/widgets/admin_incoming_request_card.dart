import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../models/admin_service_order_model.dart';

class AdminIncomingRequestCard extends StatelessWidget {
  final AdminServiceOrderModel request;
  final VoidCallback onTap;

  const AdminIncomingRequestCard({
    super.key,
    required this.request,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final date = request.order.createdAt.toUtc().add(const Duration(hours: 7));

    final formattedDate = DateFormat('dd MMM yyyy').format(date);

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
                          'Service #${request.id}',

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

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.spacingSm,
                      vertical: 5,
                    ),

                    decoration: BoxDecoration(
                      color: AppColors.infoSoft,

                      borderRadius: BorderRadius.circular(
                        AppConstants.pillRadius,
                      ),
                    ),

                    child: Text(
                      request.statusLabel,

                      style: const TextStyle(
                        color: AppColors.info,
                        fontSize: AppConstants.fontXs,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppConstants.spacingMd),

              const Divider(height: 1, color: AppColors.subtleBorder),

              const SizedBox(height: AppConstants.spacingMd),

              Text(
                request.vehicleName,

                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppConstants.fontMd,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: AppConstants.spacingXs),

              Text(
                request.plateNumber,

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
                      request.customerName,

                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppConstants.fontSm,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppConstants.spacingSmd),

              Container(
                width: double.infinity,

                padding: const EdgeInsets.all(AppConstants.spacingSmd),

                decoration: BoxDecoration(
                  color: AppColors.softSurface,

                  borderRadius: BorderRadius.circular(AppConstants.smallRadius),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    const Text(
                      'Complaint',

                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppConstants.fontXs,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingXs),

                    Text(
                      request.order.complaint,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,

                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppConstants.fontSm,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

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
