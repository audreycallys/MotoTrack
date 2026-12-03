import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../service_orders/models/service_order_model.dart';
import '../../vehicles/models/vehicle_model.dart';

class HomeActiveService extends StatelessWidget {
  final ServiceOrderModel? order;
  final VehicleModel? vehicle;
  final int totalActiveServices;
  final VoidCallback onTap;

  const HomeActiveService({
    super.key,
    required this.order,
    required this.vehicle,
    required this.totalActiveServices,
    required this.onTap,
  });

  Color get _statusColor {
    switch (order?.status) {
      case 'completed':
        return const Color(0xFF16A34A);

      case 'awaiting_approval':
        return const Color(0xFFD97706);

      case 'in_progress':
      case 'final_inspection':
        return const Color(0xFFF56413);

      default:
        return const Color(0xFF2563EB);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Active Service',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1C2333),
                ),
              ),
            ),

            TextButton(
              onPressed: onTap,
              child: Text(
                totalActiveServices > 1
                    ? 'View All ($totalActiveServices)'
                    : 'View All',
                style: const TextStyle(
                  color: Color(0xFFF56413),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: order == null ? _buildEmptyState() : _buildServiceContent(),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Column(
      children: [
        const SizedBox(height: 8),

        Container(
          width: 58,
          height: 58,
          decoration: const BoxDecoration(
            color: Color(0xFFF4F5F7),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.build_circle_outlined,
            color: Color(0xFF6B7280),
            size: 31,
          ),
        ),

        const SizedBox(height: 15),

        const Text(
          'No Active Service',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1C2333),
          ),
        ),

        const SizedBox(height: 6),

        const Text(
          'Keep your motorcycle in top condition '
          'with regular maintenance.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, height: 1.6, color: Color(0xFF6B7280)),
        ),

        const SizedBox(height: 12),

        TextButton(
          onPressed: onTap,
          child: const Text(
            'Explore Services',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFFF56413),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildServiceContent() {
    final service = order!;

    final completionDate = service.estimatedCompletionAt;

    final completionLabel = completionDate == null
        ? 'Not scheduled yet'
        : DateFormat('dd MMM yyyy, HH:mm').format(completionDate.toLocal());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xFFF4F5F7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.build_outlined,
                color: Color(0xFF1C2333),
                size: 23,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Service #${service.id}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1C2333),
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    vehicle?.fullName ?? 'Vehicle #${service.vehicleId}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Real service status
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: _statusColor.withValues(alpha: 0.09),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Text(
            service.statusLabel,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: _statusColor,
            ),
          ),
        ),

        const SizedBox(height: 12),

        Text(
          service.complaint,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF6B7280),
            height: 1.5,
          ),
        ),

        const SizedBox(height: 15),

        const Divider(color: Color(0xFFE5E7EB), height: 1),

        const SizedBox(height: 15),

        Row(
          children: [
            const Icon(
              Icons.schedule_rounded,
              color: Color(0xFF6B7280),
              size: 22,
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Estimated completion',
                    style: TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    completionLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1C2333),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 15),

        Material(
          color: const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'View Services',
                      style: TextStyle(
                        color: Color(0xFFF56413),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  Icon(
                    Icons.arrow_forward_rounded,
                    color: Color(0xFFF56413),
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
