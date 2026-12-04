class ReminderModel {
  final int serviceOrderId;
  final int vehicleId;

  final String brand;
  final String model;
  final String plateNumber;

  final int serviceId;
  final String serviceName;

  final DateTime lastServiceAt;
  final int reminderIntervalDays;
  final DateTime nextServiceAt;

  final int daysUntilDue;
  final String status;
  final String message;

  const ReminderModel({
    required this.serviceOrderId,
    required this.vehicleId,
    required this.brand,
    required this.model,
    required this.plateNumber,
    required this.serviceId,
    required this.serviceName,
    required this.lastServiceAt,
    required this.reminderIntervalDays,
    required this.nextServiceAt,
    required this.daysUntilDue,
    required this.status,
    required this.message,
  });

  factory ReminderModel.fromJson(Map<String, dynamic> json) {
    final vehicle = json['vehicle'] as Map<String, dynamic>;

    return ReminderModel(
      serviceOrderId: json['serviceOrderId'] as int,
      vehicleId: json['vehicleId'] as int,

      brand: vehicle['brand'] as String,
      model: vehicle['model'] as String,
      plateNumber: vehicle['plateNumber'] as String,

      serviceId: json['serviceId'] as int,
      serviceName: json['serviceName'] as String,

      lastServiceAt: DateTime.parse(json['lastServiceAt'] as String),

      reminderIntervalDays: json['reminderIntervalDays'] as int,

      nextServiceAt: DateTime.parse(json['nextServiceAt'] as String),

      daysUntilDue: json['daysUntilDue'] as int,
      status: json['status'] as String,
      message: json['message'] as String,
    );
  }

  String get vehicleName => '$brand $model';

  bool get isUpcoming => status == 'upcoming';

  bool get isDue => status == 'due';

  bool get isOverdue => status == 'overdue';

  String get statusLabel {
    switch (status) {
      case 'upcoming':
        return 'Upcoming';

      case 'due':
        return 'Due Soon';

      case 'overdue':
        return 'Overdue';

      default:
        return status;
    }
  }

  String get dueLabel {
    if (daysUntilDue < 0) {
      return '${daysUntilDue.abs()} days overdue';
    }

    if (daysUntilDue == 0) {
      return 'Due today';
    }

    if (daysUntilDue == 1) {
      return 'Due tomorrow';
    }

    return 'Due in $daysUntilDue days';
  }
}
