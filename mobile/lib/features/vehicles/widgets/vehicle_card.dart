import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../models/vehicle_model.dart';

class VehicleCard extends StatelessWidget {
  final VehicleModel vehicle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final bool isDeleting;

  const VehicleCard({
    super.key,
    required this.vehicle,
    required this.onEdit,
    required this.onDelete,
    this.isDeleting = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppConstants.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.045),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildVehicleImage(),

          const SizedBox(height: AppConstants.spacingMd),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  vehicle.fullName,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppConstants.fontXl,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
              ),

              PopupMenuButton<String>(
                enabled: !isDeleting,
                tooltip: 'Vehicle options',
                padding: EdgeInsets.zero,
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: AppColors.textSecondary,
                ),
                onSelected: (value) {
                  if (value == 'edit') {
                    onEdit();
                  }

                  if (value == 'delete') {
                    onDelete();
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(
                          Icons.edit_outlined,
                          size: 19,
                          color: AppColors.textSecondary,
                        ),

                        SizedBox(width: AppConstants.spacingSmd),

                        Text('Edit motorcycle'),
                      ],
                    ),
                  ),

                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.error,
                          size: 20,
                        ),

                        SizedBox(width: AppConstants.spacingSmd),

                        Text(
                          'Delete motorcycle',
                          style: TextStyle(color: AppColors.error),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: AppConstants.spacingXs),

          Wrap(
            spacing: AppConstants.spacingSm,
            runSpacing: AppConstants.spacingXs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Icon(
                Icons.credit_card_rounded,
                size: 16,
                color: AppColors.textSecondary,
              ),

              Text(
                vehicle.plateNumber,
                style: const TextStyle(
                  fontSize: AppConstants.fontSm,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const Text('·', style: TextStyle(color: AppColors.textSecondary)),

              Text(
                vehicle.year.toString(),
                style: const TextStyle(
                  fontSize: AppConstants.fontSm,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppConstants.spacingMd),

          const Divider(height: 1, color: AppColors.subtleBorder),

          const SizedBox(height: AppConstants.spacingSmd),

          OutlinedButton.icon(
            onPressed: isDeleting ? null : onEdit,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, AppConstants.compactButtonHeight),
            ),
            icon: isDeleting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.edit_outlined, size: 17),
            label: Text(isDeleting ? 'Deleting...' : 'Edit Motorcycle'),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleImage() {
    return Container(
      height: 150,
      decoration: BoxDecoration(
        gradient: AppColors.vehicleGradient,
        borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.8, 0.9),
                  radius: 0.85,
                  colors: [
                    AppColors.primary.withValues(alpha: 0.25),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            top: -35,
            right: 15,
            child: Transform.rotate(
              angle: 0.52,
              child: Container(
                width: 65,
                height: 240,
                decoration: BoxDecoration(
                  border: Border.symmetric(
                    vertical: BorderSide(
                      color: AppColors.white.withValues(alpha: 0.5),
                      width: 1.2,
                    ),
                  ),
                ),
              ),
            ),
          ),

          Positioned(
            bottom: 19,
            left: 65,
            right: 65,
            child: Container(
              height: 8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppConstants.pillRadius),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 14,
                  ),
                ],
              ),
            ),
          ),

          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacingSmd),
              child: Image.asset(
                AppConstants.motorcycleImage,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) {
                  return const Icon(
                    Icons.two_wheeler_rounded,
                    size: 80,
                    color: AppColors.dark,
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
