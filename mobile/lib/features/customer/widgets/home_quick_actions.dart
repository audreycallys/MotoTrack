import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

class HomeQuickActions extends StatelessWidget {
  final VoidCallback onAddBikeTap;
  final VoidCallback onNewServiceTap;
  final VoidCallback onInvoicesTap;
  final VoidCallback onReminderTap;

  const HomeQuickActions({
    super.key,
    required this.onAddBikeTap,
    required this.onNewServiceTap,
    required this.onInvoicesTap,
    required this.onReminderTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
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

        const SizedBox(height: AppConstants.spacingSmd),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingSm,
            vertical: AppConstants.cardPadding,
          ),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppConstants.cardRadius),
            boxShadow: [
              BoxShadow(
                color: AppColors.dark.withValues(alpha: 0.035),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildAction(
                  icon: Icons.post_add_rounded,
                  label: 'New Service',
                  onTap: onNewServiceTap,
                ),
              ),

              Expanded(
                child: _buildAction(
                  icon: Icons.two_wheeler_outlined,
                  label: 'Add Bike',
                  onTap: onAddBikeTap,
                ),
              ),

              Expanded(
                child: _buildAction(
                  icon: Icons.receipt_long_outlined,
                  label: 'Invoices',
                  onTap: onInvoicesTap,
                ),
              ),

              Expanded(
                child: _buildAction(
                  icon: Icons.notifications_active_outlined,
                  label: 'Reminders',
                  onTap: onReminderTap,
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
      borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
        hoverColor: Colors.transparent,
        highlightColor: Colors.transparent,
        splashColor: AppColors.primary.withValues(alpha: 0.08),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 2,
            vertical: AppConstants.spacingXs,
          ),
          child: Column(
            children: [
              Container(
                width: AppConstants.quickActionSize,
                height: AppConstants.quickActionSize,
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.primary, size: 23),
              ),

              const SizedBox(height: AppConstants.spacingSm),

              Text(
                label,
                maxLines: 2,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppConstants.fontXs,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
