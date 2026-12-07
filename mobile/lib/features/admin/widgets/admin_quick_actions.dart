import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

class AdminQuickActions extends StatelessWidget {
  final VoidCallback onRequestsTap;
  final VoidCallback onAddServiceTap;
  final VoidCallback onRecordCashTap;
  final VoidCallback onInvoicesTap;

  const AdminQuickActions({
    super.key,
    required this.onRequestsTap,
    required this.onAddServiceTap,
    required this.onRecordCashTap,
    required this.onInvoicesTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: AppConstants.fontLg,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
          ),
        ),

        const SizedBox(height: AppConstants.spacingMd),

        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingSm,
            vertical: AppConstants.spacingMd,
          ),

          decoration: BoxDecoration(
            color: AppColors.white,

            borderRadius: BorderRadius.circular(AppConstants.cardRadius),

            border: Border.all(color: AppColors.subtleBorder),
          ),

          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Expanded(
                child: _buildAction(
                  icon: Icons.assignment_outlined,
                  label: 'Requests',
                  onTap: onRequestsTap,
                ),
              ),

              Expanded(
                child: _buildAction(
                  icon: Icons.playlist_add_rounded,
                  label: 'Add Service',
                  onTap: onAddServiceTap,
                ),
              ),

              Expanded(
                child: _buildAction(
                  icon: Icons.payments_outlined,
                  label: 'Record Cash',
                  onTap: onRecordCashTap,
                ),
              ),

              Expanded(
                child: _buildAction(
                  icon: Icons.receipt_long_outlined,
                  label: 'Invoices',
                  onTap: onInvoicesTap,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,

      child: InkWell(
        onTap: onTap,

        borderRadius: BorderRadius.circular(AppConstants.iconRadius),

        hoverColor: Colors.transparent,
        highlightColor: Colors.transparent,

        splashColor: AppColors.primary.withValues(alpha: 0.06),

        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingXs),

          child: Column(
            children: [
              Container(
                width: AppConstants.quickActionSize,
                height: AppConstants.quickActionSize,

                decoration: BoxDecoration(
                  color: AppColors.primarySoft,

                  borderRadius: BorderRadius.circular(AppConstants.iconRadius),
                ),

                child: Icon(icon, color: AppColors.primary, size: 24),
              ),

              const SizedBox(height: AppConstants.spacingSm),

              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,

                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppConstants.fontXs,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
