import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

class ProfileMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;

  final VoidCallback? onTap;

  const ProfileMenuTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,

      surfaceTintColor: Colors.transparent,

      child: InkWell(
        onTap: onTap,

        hoverColor: Colors.transparent,

        highlightColor: Colors.transparent,

        focusColor: AppColors.primary.withValues(alpha: 0.08),

        splashColor: AppColors.primary.withValues(alpha: 0.05),

        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingMd),

          child: Row(
            children: [
              // ========================================
              // MENU ICON
              // ========================================
              Icon(icon, color: AppColors.textSecondary, size: 24),

              const SizedBox(width: AppConstants.spacingMd),

              // ========================================
              // MENU INFORMATION
              // ========================================
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      title,

                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppConstants.fontSm,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: AppConstants.spacingXs),

                      Text(
                        subtitle!,

                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: AppConstants.fontXs,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(width: AppConstants.spacingSm),

              // ========================================
              // NAVIGATION ICON
              // ========================================
              const Icon(
                Icons.chevron_right_rounded,

                color: AppColors.textSecondary,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
