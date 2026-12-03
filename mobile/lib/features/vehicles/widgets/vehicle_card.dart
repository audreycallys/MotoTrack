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
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(flex: 4, child: _buildVehicleImage()),

              const SizedBox(width: AppConstants.spacingMd),

              Expanded(flex: 6, child: _buildVehicleInformation()),
            ],
          ),

          const SizedBox(height: AppConstants.spacingMd),

          const Divider(height: 1, color: AppColors.subtleBorder),

          const SizedBox(height: AppConstants.spacingSmd),

          Row(
            children: [
              Expanded(child: _buildEditButton()),

              const SizedBox(width: AppConstants.spacingSm),

              Expanded(child: _buildDeleteButton()),
            ],
          ),
        ],
      ),
    );
  }

  // ========================================
  // VEHICLE IMAGE
  // ========================================

  Widget _buildVehicleImage() {
    return Container(
      height: 112,
      decoration: BoxDecoration(
        gradient: AppColors.vehicleGradient,
        borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft orange lighting.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.85, 0.9),
                  radius: 0.9,
                  colors: [
                    AppColors.primary.withValues(alpha: 0.22),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Decorative automotive lines.
          Positioned(
            right: -15,
            top: -25,
            child: Transform.rotate(
              angle: 0.52,
              child: Container(
                width: 42,
                height: 180,
                decoration: BoxDecoration(
                  border: Border.symmetric(
                    vertical: BorderSide(
                      color: AppColors.white.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Ground shadow.
          Positioned(
            bottom: 17,
            left: 12,
            right: 12,
            child: Container(
              height: 5,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppConstants.pillRadius),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 10,
                  ),
                ],
              ),
            ),
          ),

          // Universal motorcycle asset.
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacingSm),
              child: Image.asset(
                AppConstants.motorcycleImage,
                fit: BoxFit.contain,
                semanticLabel: 'Illustrative motorcycle image',
                errorBuilder: (_, __, ___) {
                  return const Icon(
                    Icons.two_wheeler_rounded,
                    size: 48,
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

  // ========================================
  // VEHICLE INFORMATION
  // ========================================

  Widget _buildVehicleInformation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          vehicle.fullName,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: AppConstants.fontLg,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            height: 1.35,
          ),
        ),

        const SizedBox(height: AppConstants.spacingSmd),

        _buildInformationRow(
          icon: Icons.credit_card_rounded,
          value: vehicle.plateNumber,
        ),

        const SizedBox(height: AppConstants.spacingSm),

        _buildInformationRow(
          icon: Icons.calendar_today_outlined,
          value: vehicle.year.toString(),
        ),
      ],
    );
  }

  Widget _buildInformationRow({required IconData icon, required String value}) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textSecondary, size: 15),

        const SizedBox(width: AppConstants.spacingSm),

        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontSm,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }

  // ========================================
  // EDIT BUTTON
  // ========================================

  Widget _buildEditButton() {
    return TextButton.icon(
      onPressed: isDeleting ? null : onEdit,
      style: TextButton.styleFrom(
        backgroundColor: AppColors.primarySoft,
        foregroundColor: AppColors.primary,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingSm),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
        ),
      ),
      icon: const Icon(Icons.edit_outlined, size: 17),
      label: const Text(
        'Edit',
        style: TextStyle(
          fontSize: AppConstants.fontSm,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ========================================
  // DELETE BUTTON
  // ========================================

  Widget _buildDeleteButton() {
    return TextButton.icon(
      onPressed: isDeleting ? null : onDelete,
      style: TextButton.styleFrom(
        backgroundColor: AppColors.errorSoft,
        foregroundColor: AppColors.error,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingSm),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
        ),
      ),
      icon: isDeleting
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                color: AppColors.error,
                strokeWidth: 2,
              ),
            )
          : const Icon(Icons.delete_outline_rounded, size: 18),
      label: Text(
        isDeleting ? 'Deleting...' : 'Delete',
        style: const TextStyle(
          fontSize: AppConstants.fontSm,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
