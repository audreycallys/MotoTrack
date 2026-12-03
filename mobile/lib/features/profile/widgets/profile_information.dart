import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../models/profile_model.dart';

class ProfileInformation extends StatelessWidget {
  final ProfileModel profile;
  final VoidCallback onEdit;

  const ProfileInformation({
    super.key,
    required this.profile,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final phone = profile.phone;

    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Personal Information',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppConstants.fontLg,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.3,
                  ),
                ),
              ),

              TextButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 17),
                label: const Text(
                  'Edit',
                  style: TextStyle(
                    fontSize: AppConstants.fontSm,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  backgroundColor: AppColors.primarySoft,
                  minimumSize: const Size(0, 34),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppConstants.smallRadius,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppConstants.spacingSmd),

          _buildInformation(
            icon: Icons.person_outline_rounded,
            label: 'Full Name',
            value: profile.name,
          ),

          _buildDivider(),

          _buildInformation(
            icon: Icons.email_outlined,
            label: 'Email Address',
            value: profile.email,
          ),

          _buildDivider(),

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
      padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingSmd),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.softSurface,
              borderRadius: BorderRadius.circular(AppConstants.iconRadius),
            ),
            child: Icon(icon, color: AppColors.textSecondary, size: 21),
          ),

          const SizedBox(width: AppConstants.spacingSmd),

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
                    fontSize: AppConstants.fontMd,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(color: AppColors.subtleBorder, height: 1);
  }
}
