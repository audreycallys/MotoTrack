import '../../../core/network/api_service.dart';

import '../models/vehicle_model.dart';

class VehicleService {
  VehicleService._();

  static const String _endpoint = '/api/vehicles';

  // GET ALL ACTIVE VEHICLES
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
  // Supports active and inactive vehicles.
  static Future<VehicleModel> getVehicleById(int id) async {
    final response = await ApiService.get('$_endpoint/$id');

    return VehicleModel.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }

  // GET VEHICLE REFERENCES FOR SERVICE ORDERS
  static Future<List<VehicleModel>> getVehiclesForOrders({
    required Iterable<int> vehicleIds,
    List<VehicleModel>? activeVehicles,
  }) async {
    final vehicles = activeVehicles ?? await getVehicles();

    final vehicleMap = <int, VehicleModel>{
      for (final vehicle in vehicles) vehicle.id: vehicle,
    };

    // Find vehicle IDs that are not available
    // in the active vehicle list.
    final missingIds = vehicleIds
        .toSet()
        .where((id) => !vehicleMap.containsKey(id))
        .toList();

    final archivedVehicles = await Future.wait(
      missingIds.map((id) async {
        try {
          return await getVehicleById(id);
        } on ApiException catch (error) {
          if (error.statusCode == 404) {
            return null;
          }

          rethrow;
        }
      }),
    );

    for (final vehicle in archivedVehicles) {
      if (vehicle != null) {
        vehicleMap[vehicle.id] = vehicle;
      }
    }

    return vehicleMap.values.toList();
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
