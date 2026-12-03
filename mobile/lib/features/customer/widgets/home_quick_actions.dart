import 'package:flutter/material.dart';

class HomeQuickActions extends StatelessWidget {
  final VoidCallback onVehiclesTap;
  final VoidCallback onServiceTap;
  final VoidCallback onHistoryTap;
  final VoidCallback onReminderTap;

  const HomeQuickActions({
    super.key,
    required this.onVehiclesTap,
    required this.onServiceTap,
    required this.onHistoryTap,
    required this.onReminderTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1C2333),
          ),
        ),

        const SizedBox(height: 16),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildAction(
                icon: Icons.two_wheeler_outlined,
                label: 'My Bike',
                onTap: onVehiclesTap,
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: _buildAction(
                icon: Icons.calendar_month_outlined,
                label: 'Service',
                onTap: onServiceTap,
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: _buildAction(
                icon: Icons.history_rounded,
                label: 'History',
                onTap: onHistoryTap,
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: _buildAction(
                icon: Icons.notifications_active_outlined,
                label: 'Reminders',
                onTap: onReminderTap,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Container(
              height: 65,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Icon(icon, color: const Color(0xFFF56413), size: 28),
            ),
          ),
        ),

        const SizedBox(height: 9),

        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1C2333),
          ),
        ),
      ],
    );
  }
}
