import '../../../core/network/api_service.dart';

import '../models/reminder_model.dart';

class ReminderService {
  ReminderService._();

  static const String _endpoint = '/api/reminders';

  static Future<List<ReminderModel>> getReminders() async {
    final response = await ApiService.get(_endpoint);

    final data = response['data'] as List<dynamic>;

    final reminders = data
        .map(
          (item) =>
              ReminderModel.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();

    reminders.sort((a, b) => a.daysUntilDue.compareTo(b.daysUntilDue));

    return reminders;
  }
}
