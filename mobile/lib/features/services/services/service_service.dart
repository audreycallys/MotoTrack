import '../../../core/network/api_service.dart';

import '../models/service_model.dart';

class ServiceService {
  ServiceService._();

  static const String _endpoint = '/api/services';

  // ========================================
  // GET ALL SERVICES
  // ========================================

  static Future<List<ServiceModel>> getServices() async {
    final response = await ApiService.get(_endpoint);

    final data = response['data'] as List<dynamic>;

    final services = data
        .map(
          (item) =>
              ServiceModel.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .where((service) => service.isActive)
        .toList();

    services.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return services;
  }

  // ========================================
  // GET SERVICE BY ID
  // ========================================

  static Future<ServiceModel> getServiceById(int id) async {
    final response = await ApiService.get('$_endpoint/$id');

    return ServiceModel.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }

  // ========================================
  // CREATE SERVICE
  // ========================================

  static Future<void> createService({
    required String code,
    required String name,
    required String description,
    required double basePrice,
    int? reminderIntervalDays,
  }) async {
    await ApiService.post(_endpoint, {
      'code': code.trim().toUpperCase(),
      'name': name.trim(),
      'description': description.trim(),
      'basePrice': basePrice,
      'reminderIntervalDays': reminderIntervalDays,
    });
  }

  // ========================================
  // UPDATE SERVICE
  // ========================================

  static Future<void> updateService({
    required int id,
    required String code,
    required String name,
    required String description,
    required double basePrice,
    int? reminderIntervalDays,
  }) async {
    await ApiService.patch('$_endpoint/$id', {
      'code': code.trim().toUpperCase(),
      'name': name.trim(),
      'description': description.trim(),
      'basePrice': basePrice,
      'reminderIntervalDays': reminderIntervalDays,
    });
  }

  // ========================================
  // DELETE SERVICE
  // ========================================

  static Future<void> deleteService(int id) async {
    await ApiService.delete('$_endpoint/$id');
  }
}
