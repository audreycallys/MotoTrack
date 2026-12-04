import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

class AdminServiceOverview extends StatelessWidget {
  final int newRequests;
  final int awaitingApproval;
  final int inProgress;
  final int readyForPickup;

  final VoidCallback? onNewRequestsTap;
  final VoidCallback? onAwaitingApprovalTap;
  final VoidCallback? onInProgressTap;
  final VoidCallback? onReadyForPickupTap;

  const AdminServiceOverview({
    super.key,
    required this.newRequests,
    required this.awaitingApproval,
    required this.inProgress,
    required this.readyForPickup,
    this.onNewRequestsTap,
    this.onAwaitingApprovalTap,
    this.onInProgressTap,
    this.onReadyForPickupTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Service Overview',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: AppConstants.fontLg,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
          ),
        ),

        const SizedBox(height: AppConstants.spacingMd),

        GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,

          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: AppConstants.spacingSmd,
            mainAxisSpacing: AppConstants.spacingSmd,
            mainAxisExtent: 108,
          ),

          children: [
            _buildCard(
              title: 'New Requests',
              value: newRequests,
              icon: Icons.assignment_outlined,
              color: AppColors.primary,
              backgroundColor: AppColors.primarySoft,
              onTap: onNewRequestsTap,
            ),

            _buildCard(
              title: 'Awaiting Approval',
              value: awaitingApproval,
              icon: Icons.schedule_rounded,
              color: AppColors.warning,
              backgroundColor: AppColors.warningSoft,
              onTap: onAwaitingApprovalTap,
            ),

            _buildCard(
              title: 'In Progress',
              value: inProgress,
              icon: Icons.build_outlined,
              color: AppColors.info,
              backgroundColor: AppColors.infoSoft,
              onTap: onInProgressTap,
            ),

            _buildCard(
              title: 'Ready for Pickup',
              value: readyForPickup,
              icon: Icons.check_circle_outline_rounded,
              color: AppColors.success,
              backgroundColor: AppColors.successSoft,
              onTap: onReadyForPickupTap,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
    required Color backgroundColor,
    VoidCallback? onTap,
  }) {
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

        splashColor: color.withValues(alpha: 0.06),

        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingSmd),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,

                    decoration: BoxDecoration(
                      color: backgroundColor,

                      borderRadius: BorderRadius.circular(
                        AppConstants.iconRadius,
                      ),
                    ),

                    child: Icon(icon, color: color, size: 22),
                  ),

                  const SizedBox(width: AppConstants.spacingSm),

                  Expanded(
                    child: Text(
                      value.toString(),
                      textAlign: TextAlign.right,

                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),

              const Spacer(),

              Text(
                title,
                maxLines: 2,

                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppConstants.fontSm,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
