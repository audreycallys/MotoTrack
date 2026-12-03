import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../models/reminder_model.dart';

class ReminderScheduleCard extends StatelessWidget {
  final ReminderModel reminder;
  final VoidCallback? onRequestService;
  final bool isLast;

  const ReminderScheduleCard({
    super.key,
    required this.reminder,
    required this.onRequestService,
    this.isLast = false,
  });

  Color get _statusColor {
    if (reminder.isOverdue) {
      return AppColors.error;
    }

    if (reminder.isDue) {
      return const Color(0xFFB45309);
    }

    return AppColors.info;
  }

  Color get _statusBackground {
    if (reminder.isOverdue) {
      return AppColors.errorSoft;
    }

    if (reminder.isDue) {
      return AppColors.primarySoft;
    }

    return AppColors.infoSoft;
  }

  String get _dueLabel {
    final days = reminder.daysUntilDue;

    if (days < 0) {
      final overdueDays = days.abs();

      return 'Overdue by $overdueDays '
          '${overdueDays == 1 ? 'day' : 'days'}';
    }

    if (days == 0) {
      return 'Due today';
    }

    return 'Due in $days ${days == 1 ? 'day' : 'days'}';
  }

  DateTime _parseDate(Object value) {
    if (value is DateTime) {
      return value;
    }

    return DateTime.parse(value.toString());
  }

  @override
  Widget build(BuildContext context) {
    final nextDate = _parseDate(reminder.nextServiceAt);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          _buildDateColumn(nextDate),

          const SizedBox(width: AppConstants.spacingSmd),

          Expanded(child: _buildCard(nextDate)),
        ],
      ),
    );
  }

  // ========================================
  // DATE COLUMN
  // ========================================

  Widget _buildDateColumn(DateTime date) {
    return SizedBox(
      width: 44,

      child: Column(
        children: [
          const SizedBox(height: AppConstants.spacingSm),

          Text(
            DateFormat('MMM').format(date).toUpperCase(),

            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontXs,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),

          Text(
            DateFormat('dd').format(date),

            style: TextStyle(
              color: _statusColor,
              fontSize: 27,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),

          Text(
            DateFormat('yyyy').format(date),

            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontXs,
            ),
          ),

          const SizedBox(height: AppConstants.spacingSmd),

          Container(
            width: 10,
            height: 10,

            decoration: BoxDecoration(
              color: _statusColor,
              shape: BoxShape.circle,
            ),
          ),

          if (!isLast)
            Expanded(child: Container(width: 2, color: AppColors.subtleBorder)),
        ],
      ),
    );
  }

  // ========================================
  // MAINTENANCE CARD
  // ========================================

  Widget _buildCard(DateTime nextDate) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),

      decoration: BoxDecoration(
        color: AppColors.white,

        borderRadius: BorderRadius.circular(AppConstants.cardRadius),

        border: Border.all(color: AppColors.subtleBorder),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          _buildServiceHeader(),

          const SizedBox(height: AppConstants.spacingMd),

          _buildVehicleInformation(),

          const SizedBox(height: AppConstants.spacingMd),

          const Divider(height: 1, color: AppColors.subtleBorder),

          const SizedBox(height: AppConstants.spacingMd),

          _buildInformation(
            'Last Service',
            DateFormat(
              'dd MMM yyyy',
            ).format(_parseDate(reminder.lastServiceAt).toLocal()),
          ),

          const SizedBox(height: AppConstants.spacingSm),

          _buildInformation(
            'Next Service',
            DateFormat('dd MMM yyyy').format(nextDate),
          ),

          const SizedBox(height: AppConstants.spacingSm),

          _buildInformation(
            'Service Interval',
            '${reminder.reminderIntervalDays} days',
          ),

          const SizedBox(height: AppConstants.spacingMd),

          _buildRequestButton(),
        ],
      ),
    );
  }

  // ========================================
  // SERVICE HEADER
  // ========================================

  Widget _buildServiceHeader() {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,

          decoration: BoxDecoration(
            color: _statusBackground,

            borderRadius: BorderRadius.circular(AppConstants.iconRadius),
          ),

          child: Icon(Icons.oil_barrel_outlined, color: _statusColor, size: 23),
        ),

        const SizedBox(width: AppConstants.spacingSmd),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                reminder.serviceName,

                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppConstants.fontMd,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: AppConstants.spacingXs),

              Text(
                _dueLabel,

                style: TextStyle(
                  color: _statusColor,
                  fontSize: AppConstants.fontXs,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ========================================
  // VEHICLE INFORMATION
  // ========================================

  Widget _buildVehicleInformation() {
    return Row(
      children: [
        const Icon(
          Icons.two_wheeler_rounded,
          color: AppColors.textSecondary,
          size: 23,
        ),

        const SizedBox(width: AppConstants.spacingSm),

        Expanded(
          child: Text(
            reminder.vehicleName,

            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppConstants.fontSm,
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInformation(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Expanded(
          child: Text(
            label,

            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontXs,
            ),
          ),
        ),

        const SizedBox(width: AppConstants.spacingSm),

        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,

            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppConstants.fontXs,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  // ========================================
  // REQUEST SERVICE
  // ========================================

  Widget _buildRequestButton() {
    return TextButton(
      onPressed: onRequestService,

      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        backgroundColor: AppColors.primarySoft,
        minimumSize: const Size(0, 42),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
        ),
      ),

      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,

        children: [
          Icon(Icons.build_outlined, size: 17),

          SizedBox(width: AppConstants.spacingSm),

          Flexible(
            child: Text(
              'Request Service',

              textAlign: TextAlign.center,

              style: TextStyle(
                fontSize: AppConstants.fontSm,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          SizedBox(width: AppConstants.spacingXs),

          Icon(Icons.chevron_right_rounded, size: 18),
        ],
      ),
    );
  }
}
