import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../../customer/widgets/customer_page_header.dart';

class AdminPlaceholderPage extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;
  final IconData icon;
  final String message;

  const AdminPlaceholderPage({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dashboardBackground,

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          CustomerPageHeader(
            eyebrow: eyebrow,
            title: title,
            subtitle: subtitle,
          ),

          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.screenPadding),

                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    Container(
                      width: 84,
                      height: 84,

                      decoration: const BoxDecoration(
                        color: AppColors.primarySoft,
                        shape: BoxShape.circle,
                      ),

                      child: Icon(icon, color: AppColors.primary, size: 38),
                    ),

                    const SizedBox(height: AppConstants.spacingMd),

                    Text(
                      message,
                      textAlign: TextAlign.center,

                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppConstants.fontLg,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingSm),

                    const Text(
                      'This feature is under development.',
                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppConstants.fontSm,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
