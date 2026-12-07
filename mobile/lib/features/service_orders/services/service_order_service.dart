import '../../../core/network/api_service.dart';

import '../models/service_order_model.dart';
import '../models/service_update_model.dart';

class ServiceOrderService {
  ServiceOrderService._();

  static const String _endpoint = '/api/service-orders';

  // GET ALL SERVICE ORDERS
  static Future<List<ServiceOrderModel>> getServiceOrders() async {
    final response = await ApiService.get(_endpoint);

    final data = response['data'] as List<dynamic>;

    final orders = data
        .map(
          (item) => ServiceOrderModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();

    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return orders;
  }

  // GET ACTIVE SERVICE ORDERS
  static Future<List<ServiceOrderModel>> getActiveServiceOrders() async {
    final orders = await getServiceOrders();

    return orders.where((order) => order.isActive).toList();
  }

  // GET SERVICE ORDER DETAIL
  static Future<ServiceOrderModel> getServiceOrderById(int id) async {
    final response = await ApiService.get('$_endpoint/$id');

    return ServiceOrderModel.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }

  // SUBMIT SERVICE REQUEST
  static Future<void> createServiceOrder({
    required int vehicleId,
    required String complaint,
    required int mileage,
  }) async {
    await ApiService.post(_endpoint, {
      'vehicleId': vehicleId,
      'complaint': complaint.trim(),
      'mileage': mileage,
    });
  }

  // GET SERVICE PROGRESS UPDATES
  static Future<List<ServiceUpdateModel>> getServiceUpdates(int orderId) async {
    final response = await ApiService.get('$_endpoint/$orderId/updates');

    final data = response['data'] as List<dynamic>;

    final updates = data
        .map(
          (item) => ServiceUpdateModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();

    updates.sort((a, b) {
      final dateComparison = b.createdAt.compareTo(a.createdAt);

      if (dateComparison != 0) {
        return dateComparison;
      }

      return b.id.compareTo(a.id);
    });

    return updates;
  }

  // APPROVE OR REJECT SERVICE ESTIMATE
  static Future<void> submitEstimateDecision({
    required int orderId,
    required bool approved,
  }) async {
    await ApiService.patch('$_endpoint/$orderId/estimate-decision', {
      'decision': approved ? 'approved' : 'rejected',
    });
  }
}
