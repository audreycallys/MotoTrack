import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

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
    final maintenance = reminder;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Maintenance Reminder',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1C2333),
          ),
        ),

        const SizedBox(height: 16),

        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              Positioned.fill(child: Container(color: const Color(0xFF1C2333))),

              Positioned.fill(
                child: Image.asset(
                  'assets/images/maintenance_banner.jpg',
                  fit: BoxFit.cover,
                  alignment: Alignment.centerRight,
                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox.shrink();
                  },
                ),
              ),

              Positioned.fill(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Color(0xFF1C2333),
                        Color(0xE61C2333),
                        Color(0x701C2333),
                      ],
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.notifications_active_outlined,
                          color: Color(0xFFF56413),
                          size: 19,
                        ),

                        SizedBox(width: 7),

                        Text(
                          'MAINTENANCE',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                            color: Color(0xFFF56413),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 13),

                    Text(
                      maintenance?.serviceName ?? 'Stay Road-Ready',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      maintenance?.vehicleName ??
                          'Your oil change reminders '
                              'will appear after a '
                              'completed oil service.',
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.6,
                        color: Color(0xFFD1D5DB),
                      ),
                    ),

                    if (maintenance != null) ...[
                      const SizedBox(height: 12),

                      Text(
                        maintenance.dueLabel,
                        style: TextStyle(
                          fontSize: 14,
                          color: _reminderColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        DateFormat(
                          'dd MMM yyyy',
                        ).format(maintenance.nextServiceAt.toUtc()),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFFD1D5DB),
                        ),
                      ),
                    ],

                    const SizedBox(height: 15),

                    TextButton(
                      onPressed: onTap,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 0,
                          vertical: 8,
                        ),
                        alignment: Alignment.centerLeft,
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Explore Services',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          SizedBox(width: 6),

                          Icon(Icons.arrow_forward_rounded, size: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
