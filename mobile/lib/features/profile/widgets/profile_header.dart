import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../models/profile_model.dart';
import 'profile_avatar.dart';

class ProfileHeader extends StatelessWidget {
  final ProfileModel profile;
  final VoidCallback? onChangePhoto;

  const ProfileHeader({super.key, required this.profile, this.onChangePhoto});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            AppConstants.automotiveHeader,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) {
              return const ColoredBox(color: AppColors.dark);
            },
          ),
        ),

        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xEB111827), Color(0xEB1C2333)],
              ),
            ),
          ),
        ),

        SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.maxContentWidth,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.screenPadding,
                  AppConstants.spacingLg,
                  AppConstants.screenPadding,
                  AppConstants.spacingXl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'YOUR PERSONAL ACCOUNT',
                      style: TextStyle(
                        color: AppColors.automotiveHighlight,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingSm),

                    const SizedBox(
                      height: 40,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Profile',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.8,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingSm),

                    const Text(
                      'Manage your account and preferences.',
                      style: TextStyle(
                        color: AppColors.textOnDark,
                        fontSize: AppConstants.fontSm,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingXl),

                    Center(
                      child: ProfileAvatar(
                        imageUrl: profile.profileImageUrl,
                        size: 94,
                        isDark: true,
                        onTap: onChangePhoto,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingMd),

                    Text(
                      profile.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.4,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingXs),

                    Text(
                      profile.email,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textOnDark,
                        fontSize: AppConstants.fontSm,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingSmd),

                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(
                            AppConstants.pillRadius,
                          ),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          profile.isAdmin ? 'Administrator' : 'Customer',
                          style: const TextStyle(
                            color: AppColors.automotiveHighlight,
                            fontSize: AppConstants.fontXs,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
