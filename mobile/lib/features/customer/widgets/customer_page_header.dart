import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

class CustomerPageHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;

  final String? actionLabel;
  final IconData actionIcon;
  final VoidCallback? onAction;

  const CustomerPageHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.actionIcon = Icons.add_rounded,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // BACKGROUND
        Positioned.fill(
          child: Image.asset(
            AppConstants.automotiveHeader,
            fit: BoxFit.cover,
            alignment: Alignment.center,
            errorBuilder: (_, __, ___) {
              return const ColoredBox(color: AppColors.dark);
            },
          ),
        ),

        // DARK OVERLAY
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xE6111827),
                  Color(0x99111827),
                  Color(0x66111827),
                ],
                stops: [0.0, 0.6, 1.0],
              ),
            ),
          ),
        ),

        // BOTTOM FADE
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.transparent,
                  AppColors.dashboardBackground,
                ],
                stops: [0.0, 0.72, 1.0],
              ),
            ),
          ),
        ),

        // HEADER CONTENT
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
                    Text(
                      eyebrow,
                      style: const TextStyle(
                        color: AppColors.automotiveHighlight,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingSm),

                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 40),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.8,
                              ),
                            ),
                          ),

                          if (actionLabel != null) ...[
                            const SizedBox(width: AppConstants.spacingSm),

                            _buildActionButton(),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingSm),

                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.textOnDark,
                        fontSize: AppConstants.fontSm,
                        fontWeight: FontWeight.w400,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingLg),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton() {
    return ElevatedButton.icon(
      onPressed: onAction,
      icon: Icon(actionIcon, size: 19),
      label: Text(
        actionLabel!,
        style: const TextStyle(
          fontSize: AppConstants.fontSm,
          fontWeight: FontWeight.w600,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
        ),
      ),
    );
  }
}
