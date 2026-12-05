import '../../../core/network/api_service.dart';

import '../models/admin_service_order_model.dart';

class AdminServiceOrderService {
  AdminServiceOrderService._();

  static const String _endpoint = '/api/admin/service-orders';

  // ========================================
  // GET ALL SERVICE ORDERS
  // ========================================

  static Future<List<AdminServiceOrderModel>> getServiceOrders() async {
    final response = await ApiService.get(_endpoint);

    final data = response['data'] as List<dynamic>;

    final orders = data
        .map(
          (item) => AdminServiceOrderModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();

    orders.sort((a, b) {
      final result = b.order.createdAt.compareTo(a.order.createdAt);

      if (result != 0) return result;

      return b.id.compareTo(a.id);
    });

    return orders;
  }

  // ========================================
  // GET SERVICE ORDER DETAIL
  // ========================================

  static Future<AdminServiceOrderModel> getServiceOrderById(int id) async {
    final response = await ApiService.get('$_endpoint/$id');

    return AdminServiceOrderModel.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }
}
