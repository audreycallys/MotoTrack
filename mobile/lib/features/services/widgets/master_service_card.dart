import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../models/service_model.dart';

class MasterServiceCard extends StatelessWidget {
  final ServiceModel service;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const MasterServiceCard({
    super.key,
    required this.service,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),

      decoration: BoxDecoration(
        color: AppColors.white,

        borderRadius: BorderRadius.circular(AppConstants.cardRadius),

        border: Border.all(color: AppColors.subtleBorder),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Container(
                width: 46,
                height: 46,

                decoration: BoxDecoration(
                  color: AppColors.primarySoft,

                  borderRadius: BorderRadius.circular(AppConstants.iconRadius),
                ),

                child: const Icon(
                  Icons.build_outlined,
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
                      service.code,

                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppConstants.fontXs,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.4,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingXs),

                    Text(
                      service.name,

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

              _buildStatusBadge(),
            ],
          ),

          if (service.description != null &&
              service.description!.trim().isNotEmpty) ...[
            const SizedBox(height: AppConstants.spacingSmd),

            Text(
              service.description!,

              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppConstants.fontSm,
                height: 1.6,
              ),
            ),
          ],

          const SizedBox(height: AppConstants.spacingMd),

          const Text(
            'Base Price',

            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontXs,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: AppConstants.spacingXs),

          Text(
            currencyFormat.format(service.basePrice),

            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),

          const SizedBox(height: AppConstants.spacingMd),

          _buildReminder(),

          const SizedBox(height: AppConstants.spacingMd),

          const Divider(height: 1, color: AppColors.subtleBorder),

          const SizedBox(height: AppConstants.spacingSmd),

          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  label: 'Edit',
                  icon: Icons.edit_outlined,
                  color: AppColors.primary,
                  backgroundColor: AppColors.primarySoft,
                  onTap: onEdit,
                ),
              ),

              const SizedBox(width: AppConstants.spacingSmd),

              Expanded(
                child: _buildActionButton(
                  label: 'Delete',
                  icon: Icons.delete_outline_rounded,
                  color: AppColors.error,
                  backgroundColor: AppColors.errorSoft,
                  onTap: onDelete,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingSm,
        vertical: 5,
      ),

      decoration: BoxDecoration(
        color: service.isActive ? AppColors.successSoft : AppColors.softSurface,

        borderRadius: BorderRadius.circular(AppConstants.pillRadius),
      ),

      child: Text(
        service.statusLabel,

        style: TextStyle(
          color: service.isActive ? AppColors.success : AppColors.textSecondary,

          fontSize: AppConstants.fontXs,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildReminder() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(AppConstants.spacingSmd),

      decoration: BoxDecoration(
        color: AppColors.softSurface,

        borderRadius: BorderRadius.circular(AppConstants.smallRadius),
      ),

      child: Row(
        children: [
          Icon(
            service.hasReminder
                ? Icons.notifications_none_rounded
                : Icons.notifications_off_outlined,

            color: AppColors.textSecondary,
            size: 21,
          ),

          const SizedBox(width: AppConstants.spacingSmd),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Text(
                  'Maintenance Reminder',

                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppConstants.fontXs,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: AppConstants.spacingXs),

                Text(
                  service.reminderLabel,

                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppConstants.fontSm,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required Color backgroundColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: backgroundColor,

      borderRadius: BorderRadius.circular(AppConstants.smallRadius),

      child: InkWell(
        onTap: onTap,

        borderRadius: BorderRadius.circular(AppConstants.smallRadius),

        hoverColor: Colors.transparent,
        highlightColor: Colors.transparent,

        splashColor: color.withValues(alpha: 0.06),

        child: SizedBox(
          height: AppConstants.compactButtonHeight,

          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              Icon(icon, color: color, size: 17),

              const SizedBox(width: AppConstants.spacingSm),

              Text(
                label,

                style: TextStyle(
                  color: color,
                  fontSize: AppConstants.fontSm,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
