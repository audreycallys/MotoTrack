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
        Positioned.fill(
          child: Stack(
            fit: StackFit.expand,
            children: [
              const ColoredBox(color: AppColors.dark),

              Image.asset(
                AppConstants.automotiveHeader,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                errorBuilder: (_, __, ___) {
                  return const SizedBox.shrink();
                },
              ),

              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xE6111827),
                      Color(0x99111827),
                      Color(0x66111827),
                    ],
                    stops: [0, 0.6, 1],
                  ),
                ),
              ),

              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.transparent,
                      AppColors.dashboardBackground,
                    ],
                    stops: [0, 0.70, 1],
                  ),
                ),
              ),
            ],
          ),
        ),

        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.screenPadding,
              AppConstants.spacingMd,
              AppConstants.screenPadding,
              AppConstants.spacingLg,
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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

                const Text(
                  'Manage your workshop operations.',
                  style: TextStyle(
                    color: AppColors.textOnDark,
                    fontSize: AppConstants.fontSm,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: AppConstants.spacingLg),

                child,
              ],
            ),
          ),
        ),
      ],
    );
  }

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
