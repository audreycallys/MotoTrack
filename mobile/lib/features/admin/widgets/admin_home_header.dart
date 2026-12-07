import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../../profile/models/profile_model.dart';

class AdminHomeHeader extends StatelessWidget {
  final ProfileModel profile;
  final VoidCallback onProfileTap;
  final Widget child;

  const AdminHomeHeader({
    super.key,
    required this.profile,
    required this.onProfileTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // ========================================
        // BACKGROUND
        // ========================================
        Positioned.fill(
          child: Stack(
            fit: StackFit.expand,
            children: [
              const ColoredBox(color: AppColors.dark),

              Image.asset(
                AppConstants.automotiveHeader,
                fit: BoxFit.cover,
                alignment: Alignment.center,
                errorBuilder: (_, __, ___) {
                  return const SizedBox.shrink();
                },
              ),

              // DARK OVERLAY
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xD9111827),
                      Color(0x66111827),
                      Color(0x33111827),
                    ],
                    stops: [0, 0.6, 1],
                  ),
                ),
              ),

              // BOTTOM FADE
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.transparent,
                      AppColors.dashboardBackground.withValues(alpha: 0.5),
                      AppColors.dashboardBackground,
                    ],
                    stops: const [0, 0.45, 0.82, 1],
                  ),
                ),
              ),
            ],
          ),
        ),

        // ========================================
        // HEADER CONTENT
        // ========================================
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.screenPadding,
              AppConstants.spacingMd,
              AppConstants.screenPadding,
              AppConstants.homeHeaderBottomSpacing,
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                // LOGO & PROFILE
                Row(
                  children: [
                    Image.asset(
                      AppConstants.logoDarkVariant,
                      width: 30,
                      height: 25,
                      fit: BoxFit.contain,
                    ),

                    const SizedBox(width: AppConstants.spacingSm),

                    const Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Moto',
                              style: TextStyle(color: AppColors.white),
                            ),

                            TextSpan(
                              text: 'Track',
                              style: TextStyle(color: AppColors.primary),
                            ),
                          ],
                        ),

                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.6,
                        ),
                      ),
                    ),

                    _buildAvatar(),
                  ],
                ),

                const SizedBox(height: AppConstants.spacingLg),

                // WORKSHOP LABEL
                const Text(
                  'WORKSHOP MANAGEMENT',

                  style: TextStyle(
                    color: AppColors.automotiveHighlight,
                    fontSize: AppConstants.fontXs,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                  ),
                ),

                const SizedBox(height: AppConstants.spacingSm),

                // GREETING
                Text(
                  'Hello, ${profile.firstName}!',

                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: AppConstants.fontGreeting,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.7,
                  ),
                ),

                const SizedBox(height: AppConstants.spacingXs),

                // SUBTITLE
                const Text(
                  'Manage your workshop operations.',

                  style: TextStyle(
                    color: AppColors.textOnDark,
                    fontSize: AppConstants.fontSm,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: AppConstants.spacingMlg),

                // REVENUE CARD
                child,
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ========================================
  // PROFILE AVATAR
  // ========================================

  Widget _buildAvatar() {
    final imageUrl = profile.profileImageUrl;

    return Semantics(
      button: true,
      label: 'Open profile',

      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,

        child: InkWell(
          onTap: onProfileTap,
          customBorder: const CircleBorder(),

          child: Container(
            width: AppConstants.avatarSize,
            height: AppConstants.avatarSize,

            padding: const EdgeInsets.all(3.5),

            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary, width: 1.5),
            ),

            child: ClipOval(
              child: imageUrl != null && imageUrl.isNotEmpty
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) {
                        return _avatarFallback();
                      },
                    )
                  : _avatarFallback(),
            ),
          ),
        ),
      ),
    );
  }

  // ========================================
  // AVATAR FALLBACK
  // ========================================

  Widget _avatarFallback() {
    return ColoredBox(
      color: AppColors.white.withValues(alpha: 0.14),

      child: const Icon(
        Icons.person_outline_rounded,
        color: AppColors.white,
        size: 21,
      ),
    );
  }
}
