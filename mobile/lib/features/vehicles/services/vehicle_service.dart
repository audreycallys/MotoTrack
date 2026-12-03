import '../../../core/network/api_service.dart';

import '../models/vehicle_model.dart';

class VehicleService {
  VehicleService._();

  static const String _endpoint = '/api/vehicles';

  // GET ALL VEHICLES
  static Future<List<VehicleModel>> getVehicles() async {
    final response = await ApiService.get(_endpoint);

    final data = response['data'] as List<dynamic>;

    final vehicles = data
        .map(
          (item) =>
              VehicleModel.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .where((vehicle) => vehicle.isActive)
        .toList();

    vehicles.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return vehicles;
  }

  // GET VEHICLE BY ID
  static Future<VehicleModel> getVehicleById(int id) async {
    final response = await ApiService.get('$_endpoint/$id');

    return VehicleModel.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }

  // CREATE VEHICLE
  static Future<void> createVehicle({
    required String brand,
    required String model,
    required String plateNumber,
    required int year,
  }) async {
    await ApiService.post(_endpoint, {
      'brand': brand.trim(),
      'model': model.trim(),
      'plateNumber': plateNumber.trim().toUpperCase(),
      'year': year,
    });
  }

  // UPDATE VEHICLE
  static Future<void> updateVehicle({
    required int id,
    required String brand,
    required String model,
    required String plateNumber,
    required int year,
  }) async {
    await ApiService.patch('$_endpoint/$id', {
      'brand': brand.trim(),
      'model': model.trim(),
      'plateNumber': plateNumber.trim().toUpperCase(),
      'year': year,
    });
  }

  // DEACTIVATE VEHICLE
  static Future<void> deleteVehicle(int id) async {
    await ApiService.delete('$_endpoint/$id');
  }
}
