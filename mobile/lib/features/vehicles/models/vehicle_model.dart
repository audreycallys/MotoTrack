class VehicleModel {
  final int id;
  final int userId;
  final String brand;
  final String model;
  final String plateNumber;
  final int year;
  final bool isActive;
  final DateTime createdAt;

  const VehicleModel({
    required this.id,
    required this.userId,
    required this.brand,
    required this.model,
    required this.plateNumber,
    required this.year,
    required this.isActive,
    required this.createdAt,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      id: json['id'] as int,
      userId: json['userId'] as int,
      brand: json['brand'] as String,
      model: json['model'] as String,
      plateNumber: json['plateNumber'] as String,
      year: json['year'] as int,
      isActive: json['isActive'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  String get fullName => '$brand $model';

  Map<String, dynamic> toJson() {
    return {
      'brand': brand,
      'model': model,
      'plateNumber': plateNumber,
      'year': year,
    };
  }
}
