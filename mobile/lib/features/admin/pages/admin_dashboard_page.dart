import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

class AdminDashboardPage extends StatelessWidget {
  final bool isActive;
  final ValueChanged<int>? onNavigate;

  const AdminDashboardPage({super.key, this.isActive = true, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dashboardBackground,

      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),

        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxContentWidth,
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                _buildHeader(),

                Padding(
                  padding: const EdgeInsets.all(AppConstants.screenPadding),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,

                    children: [
                      const Text(
                        'Workshop Management',

                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: AppConstants.fontLg,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.3,
                        ),
                      ),

                      const SizedBox(height: AppConstants.spacingMd),

                      _buildManagementCard(
                        icon: Icons.assignment_outlined,
                        title: 'Service Orders',
                        subtitle:
                            'Manage incoming requests and service progress.',
                        onTap: () => onNavigate?.call(1),
                      ),

                      const SizedBox(height: AppConstants.spacingSmd),

                      _buildManagementCard(
                        icon: Icons.build_outlined,
                        title: 'Master Services',
                        subtitle: 'Manage service catalog and pricing.',
                        onTap: () => onNavigate?.call(2),
                      ),

                      const SizedBox(height: AppConstants.spacingSmd),

                      _buildManagementCard(
                        icon: Icons.account_balance_wallet_outlined,
                        title: 'Payments',
                        subtitle: 'Manage transactions and invoices.',
                        onTap: () => onNavigate?.call(3),
                      ),

                      const SizedBox(height: AppConstants.sectionSpacing),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ========================================
  // ADMIN HEADER
  // ========================================

  Widget _buildHeader() {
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
                alignment: Alignment.center,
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
                      Color(0xD9111827),
                      Color(0x66111827),
                      Color(0x33111827),
                    ],

                    stops: [0, 0.6, 1],
                  ),
                ),
              ),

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

        SafeArea(
          bottom: false,

          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.screenPadding,
              AppConstants.spacingMd,
              AppConstants.screenPadding,
              AppConstants.spacingXl,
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

                    _buildProfileButton(),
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

                const Text(
                  'Hello, Admin!',

                  style: TextStyle(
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
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ========================================
  // PROFILE BUTTON
  // ========================================

  Widget _buildProfileButton() {
    return Semantics(
      button: true,
      label: 'Open profile',

      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,

        child: InkWell(
          onTap: onNavigate == null ? null : () => onNavigate!(4),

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
              child: ColoredBox(
                color: AppColors.white.withValues(alpha: 0.14),

                child: const Icon(
                  Icons.person_outline_rounded,
                  color: AppColors.white,
                  size: 21,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ========================================
  // MANAGEMENT CARD
  // ========================================

  Widget _buildManagementCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.white,
      surfaceTintColor: Colors.transparent,

      borderRadius: BorderRadius.circular(AppConstants.cardRadius),

      child: InkWell(
        onTap: onTap,

        borderRadius: BorderRadius.circular(AppConstants.cardRadius),

        hoverColor: Colors.transparent,
        highlightColor: Colors.transparent,

        splashColor: AppColors.primary.withValues(alpha: 0.06),

        child: Padding(
          padding: const EdgeInsets.all(AppConstants.cardPadding),

          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,

                decoration: BoxDecoration(
                  color: AppColors.primarySoft,

                  borderRadius: BorderRadius.circular(AppConstants.iconRadius),
                ),

                child: Icon(icon, color: AppColors.primary, size: 24),
              ),

              const SizedBox(width: AppConstants.spacingSmd),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      title,

                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppConstants.fontMd,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingXs),

                    Text(
                      subtitle,

                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppConstants.fontXs,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: AppConstants.spacingSm),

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
