import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../../vehicles/models/vehicle_model.dart';

class HomeVehicleCard extends StatelessWidget {
  final VehicleModel? vehicle;
  final int totalVehicles;
  final VoidCallback onTap;

  const HomeVehicleCard({
    super.key,
    required this.vehicle,
    required this.totalVehicles,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bike = vehicle;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: const BoxDecoration(gradient: AppColors.vehicleGradient),
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                // Soft orange lighting.
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0.85, 0.9),
                        radius: 0.85,
                        colors: [
                          AppColors.primary.withValues(alpha: 0.33),
                          AppColors.primary.withValues(alpha: 0.05),
                          Colors.transparent,
                        ],
                        stops: const [0, 0.6, 1],
                      ),
                    ),
                  ),
                ),

                // Decorative diagonal lines.
                Positioned(
                  right: -30,
                  top: -45,
                  child: Transform.rotate(
                    angle: 0.52,
                    child: Container(
                      width: 65,
                      height: 240,
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: AppColors.white.withValues(alpha: 0.40),
                            width: 1.2,
                          ),
                          right: BorderSide(
                            color: AppColors.white.withValues(alpha: 0.35),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppConstants.cardPadding,
                    AppConstants.cardPadding,
                    AppConstants.spacingSm,
                    AppConstants.cardPadding,
                  ),
                  child: Row(
                    children: [
                      Expanded(flex: 5, child: _buildVehicleInformation(bike)),

                      Expanded(flex: 6, child: _buildMotorcycleImage()),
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

  Widget _buildVehicleInformation(VehicleModel? bike) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'MY MOTORCYCLE',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppConstants.fontXs,
            letterSpacing: 0.8,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: AppConstants.spacingSm),

        Text(
          bike?.fullName ?? 'Add your first bike',
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: AppConstants.fontXl,
            fontWeight: FontWeight.w700,
            height: 1.3,
            letterSpacing: -0.5,
          ),
        ),

        const SizedBox(height: AppConstants.spacingSm),

        Text(
          bike != null
              ? '${bike.plateNumber} · ${bike.year}'
              : 'Register your motorcycle',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
            height: 1.5,
          ),
        ),

        const SizedBox(height: AppConstants.spacingSmd),

        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                bike == null
                    ? 'Add Motorcycle'
                    : totalVehicles > 1
                    ? 'My Garage ($totalVehicles)'
                    : 'My Garage',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(width: AppConstants.spacingXs),

            const Icon(
              Icons.chevron_right_rounded,
              size: 15,
              color: AppColors.primary,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMotorcycleImage() {
    return SizedBox(
      height: 126,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Motorcycle ground shadow.
          Positioned(
            bottom: 5,
            left: 15,
            right: 15,
            child: Container(
              height: 10,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppConstants.pillRadius),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.10),
                    blurRadius: 9,
                    spreadRadius: 0,
                  ),
                ],
              ),
            ),
          ),

          // Universal motorcycle asset.
          Positioned.fill(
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
        ],
      ),
    );
  }
}
