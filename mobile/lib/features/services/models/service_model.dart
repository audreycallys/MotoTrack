class ServiceModel {
  final int id;
  final String code;
  final String name;
  final String? description;
  final double basePrice;
  final int? reminderIntervalDays;
  final bool isActive;
  final DateTime createdAt;

  const ServiceModel({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    required this.basePrice,
    this.reminderIntervalDays,
    required this.isActive,
    required this.createdAt,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'] as int,

      code: json['code'] as String,

      name: json['name'] as String,

      description: json['description'] as String?,

      basePrice: double.parse(json['basePrice'].toString()),

      reminderIntervalDays: json['reminderIntervalDays'] as int?,

      isActive: json['isActive'] as bool,

      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  bool get hasReminder {
    return reminderIntervalDays != null && reminderIntervalDays! > 0;
  }

  String get statusLabel {
    return isActive ? 'Active' : 'Inactive';
  }

  String get reminderLabel {
    if (!hasReminder) {
      return 'No reminder';
    }

    final days = reminderIntervalDays!;

    return days == 1 ? 'Every day' : 'Every $days days';
  }
}
