import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../models/profile_model.dart';

import 'profile_avatar.dart';

// ========================================
// PROFILE IDENTITY CARD
// ========================================

class ProfileIdentityCard extends StatelessWidget {
  final ProfileModel profile;
  final VoidCallback? onEdit;
  final VoidCallback? onChangePhoto;

  const ProfileIdentityCard({
    super.key,
    required this.profile,
    required this.onEdit,
    required this.onChangePhoto,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),

      decoration: BoxDecoration(
        color: AppColors.white,

        borderRadius: BorderRadius.circular(AppConstants.cardRadius),

        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.025),

            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          // ========================================
          // PROFILE IDENTITY
          // ========================================
          Row(
            children: [
              ProfileAvatar(
                imageUrl: profile.profileImageUrl,

                size: 76,

                onTap: onChangePhoto,
              ),

              const SizedBox(width: AppConstants.spacingMd),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      profile.name,

                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,

                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppConstants.fontXl,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.4,
                        height: 1.4,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingXs),

                    Text(
                      profile.email,

                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,

                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppConstants.fontSm,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingSm),

                    Text(
                      profile.isAdmin ? 'Administrator' : 'Customer',

                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: AppConstants.fontXs,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppConstants.spacingLg),

          const Divider(height: 1, color: AppColors.subtleBorder),

          const SizedBox(height: AppConstants.spacingSmd),

          // ========================================
          // EDIT PROFILE BUTTON
          // ========================================
          TextButton.icon(
            onPressed: onEdit,

            icon: const Icon(Icons.edit_outlined, size: 18),

            label: const Text(
              'Edit Profile',

              style: TextStyle(
                fontSize: AppConstants.fontSm,
                fontWeight: FontWeight.w600,
              ),
            ),

            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              backgroundColor: AppColors.primarySoft,

              minimumSize: const Size(
                double.infinity,
                AppConstants.compactButtonHeight,
              ),

              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spacingMd,
                vertical: AppConstants.spacingSmd,
              ),

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ========================================
// PERSONAL INFORMATION CARD
// ========================================

class ProfileInformation extends StatelessWidget {
  final ProfileModel profile;

  const ProfileInformation({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final phone = profile.phone;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.cardPadding,
        vertical: AppConstants.spacingXs,
      ),

      decoration: BoxDecoration(
        color: AppColors.white,

        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          _buildInformation(
            icon: Icons.email_outlined,
            label: 'Email Address',
            value: profile.email,
          ),

          const Divider(height: 1, color: AppColors.subtleBorder),

          _buildInformation(
            icon: Icons.phone_outlined,
            label: 'Phone Number',

            value: phone == null || phone.trim().isEmpty
                ? 'Not provided'
                : phone,
          ),
        ],
      ),
    );
  }

  Widget _buildInformation({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingMd),

      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 24),

          const SizedBox(width: AppConstants.spacingMd),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  label,

                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppConstants.fontXs,
                  ),
                ),

                const SizedBox(height: AppConstants.spacingXs),

                Text(
                  value,

                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppConstants.fontSm,
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
