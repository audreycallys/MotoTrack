import 'package:flutter/material.dart';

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
    final hasVehicle = vehicle != null;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1C2333).withValues(alpha: 0.10),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Gradient background
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.white, Color(0xFFE5E8ED)],
                  ),
                ),
              ),
            ),

            // Geometric decoration
            Positioned(
              right: -55,
              top: -45,
              bottom: -45,
              child: Transform.rotate(
                angle: 0.40,
                child: Container(
                  width: 130,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF56413).withValues(alpha: 0.08),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    flex: 6,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'MY MOTORCYCLE',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                            color: Color(0xFF6B7280),
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          hasVehicle
                              ? vehicle!.fullName
                              : 'Add your first bike',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1C2333),
                            height: 1.3,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          hasVehicle
                              ? '${vehicle!.plateNumber} · '
                                    '${vehicle!.year}'
                              : 'Manage your motorcycle '
                                    'in one place.',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF6B7280),
                            height: 1.5,
                          ),
                        ),

                        if (totalVehicles > 1) ...[
                          const SizedBox(height: 5),
                          Text(
                            '+${totalVehicles - 1} more',
                            style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],

                        const SizedBox(height: 16),

                        ElevatedButton(
                          onPressed: onTap,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1C2333),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            minimumSize: const Size(0, 38),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 9,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  hasVehicle
                                      ? 'View My Bike'
                                      : 'Add Motorcycle',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.chevron_right_rounded, size: 16),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    flex: 5,
                    child: Image.asset(
                      'assets/images/motorcycle.jpg',
                      fit: BoxFit.contain,
                      height: 125,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.two_wheeler_rounded,
                          color: Color(0xFF1C2333),
                          size: 80,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
