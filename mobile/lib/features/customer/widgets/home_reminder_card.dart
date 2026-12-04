import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../../reminders/models/reminder_model.dart';

class HomeReminderCard extends StatelessWidget {
  final ReminderModel? reminder;
  final VoidCallback onTap;

  const HomeReminderCard({
    super.key,
    required this.reminder,
    required this.onTap,
  });

  Color get _reminderColor {
    if (reminder?.isOverdue == true) {
      return const Color(0xFFFCA5A5);
    }

    if (reminder?.isDue == true) {
      return const Color(0xFFFCD34D);
    }

    return const Color(0xFF86EFAC);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Maintenance',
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
          decoration: BoxDecoration(
            color: AppColors.automotiveDark,
            borderRadius: BorderRadius.circular(AppConstants.cardRadius),
            boxShadow: [
              BoxShadow(
                color: AppColors.dark.withValues(alpha: 0.06),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppConstants.cardRadius),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: ColoredBox(color: AppColors.automotiveDark),
                ),

                // Automotive background image.
                Positioned.fill(
                  child: Image.asset(
                    AppConstants.maintenanceBanner,
                    fit: BoxFit.cover,
                    alignment: Alignment.centerRight,
                    errorBuilder: (_, __, ___) {
                      return const SizedBox.shrink();
                    },
                  ),
                ),

                // Smooth image blending.
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Color(0xFF12161E),
                          Color(0xED12161E),
                          Color(0x9912161E),
                          Color(0x1A12161E),
                        ],
                        stops: [0, 0.35, 0.72, 1],
                      ),
                    ),
                  ),
                ),

                // Additional depth.
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0x4412161E)],
                      ),
                    ),
                  ),
                ),

                // Banner content.
                SizedBox(
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.all(AppConstants.cardPadding),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: SizedBox(
                            width: constraints.maxWidth * 0.73,
                            child: _buildBannerContent(),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBannerContent() {
    final maintenance = reminder;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          maintenance == null ? 'RIDE WITH CONFIDENCE' : 'MAINTENANCE REMINDER',
          style: const TextStyle(
            color: AppColors.automotiveHighlight,
            fontSize: 9,
            letterSpacing: 0.9,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: AppConstants.spacingSm),

        Text(
          maintenance?.serviceName ?? 'Keep Your Ride in\nPeak Condition',
          style: const TextStyle(
            color: AppColors.white,
            fontSize: 17,
            fontWeight: FontWeight.w700,
            height: 1.35,
            letterSpacing: -0.45,
          ),
        ),

        const SizedBox(height: AppConstants.spacingSm),

        Text(
          maintenance?.vehicleName ?? 'Stay ahead with regular care.',
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textOnDark,
            height: 1.5,
          ),
        ),

        if (maintenance != null) ...[
          const SizedBox(height: AppConstants.spacingSm),

          Text(
            maintenance.dueLabel,
            style: TextStyle(
              color: _reminderColor,
              fontSize: AppConstants.fontSm,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: AppConstants.spacingXs),

          Text(
            DateFormat('dd MMM yyyy').format(maintenance.nextServiceAt.toUtc()),
            style: const TextStyle(
              color: AppColors.textOnDark,
              fontSize: AppConstants.fontXs,
            ),
          ),
        ],

        const SizedBox(height: AppConstants.spacingSmd),

        ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            minimumSize: const Size(0, AppConstants.compactButtonHeight),
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spacingSmd,
              vertical: AppConstants.spacingSm,
            ),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  'Explore Services',
                  style: TextStyle(
                    fontSize: AppConstants.fontXs,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              SizedBox(width: AppConstants.spacingSm),

              Icon(Icons.arrow_forward_rounded, size: 15),
            ],
          ),
        ),
      ],
    );
  }
}
