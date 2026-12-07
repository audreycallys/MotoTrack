import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../models/service_update_model.dart';

import 'service_photo.dart';

class ServiceProgressUpdates extends StatelessWidget {
  final List<ServiceUpdateModel> updates;

  const ServiceProgressUpdates({super.key, required this.updates});

  @override
  Widget build(BuildContext context) {
    if (updates.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int index = 0; index < updates.length; index++) ...[
          _buildUpdateCard(updates[index]),

          if (index < updates.length - 1)
            const SizedBox(height: AppConstants.spacingSmd),
        ],
      ],
    );
  }

  Widget _buildUpdateCard(ServiceUpdateModel update) {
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
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppConstants.iconRadius),
                ),
                child: Icon(
                  update.hasImage
                      ? Icons.photo_camera_outlined
                      : Icons.assignment_outlined,
                  color: AppColors.primary,
                  size: 21,
                ),
              ),

              const SizedBox(width: AppConstants.spacingSmd),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      update.statusLabel,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppConstants.fontMd,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingXs),

                    Text(
                      DateFormat(
                        'dd MMM yyyy, HH:mm',
                      ).format(update.createdAt.toLocal()),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppConstants.fontXs,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (update.hasNotes) ...[
            const SizedBox(height: AppConstants.spacingMd),

            Text(
              update.notes!,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppConstants.fontSm,
                height: 1.7,
              ),
            ),
          ],

          if (update.hasImage) ...[
            const SizedBox(height: AppConstants.spacingMd),

            ServicePhoto(
              imageUrl: update.imageUrl!,
              title: 'Service Progress Photo',
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingLg),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
      ),
      child: const Column(
        children: [
          Icon(Icons.history_rounded, color: AppColors.textSecondary, size: 35),

          SizedBox(height: AppConstants.spacingSmd),

          Text(
            'No progress updates yet',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppConstants.fontMd,
              fontWeight: FontWeight.w600,
            ),
          ),

          SizedBox(height: AppConstants.spacingSm),

          Text(
            'Workshop updates and photos will '
            'appear here when available.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontSm,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
