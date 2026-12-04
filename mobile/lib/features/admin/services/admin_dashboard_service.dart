import '../../../core/network/api_service.dart';

import '../../profile/models/profile_model.dart';
import '../../profile/services/profile_service.dart';

import '../models/admin_dashboard_model.dart';
import '../models/admin_service_order_model.dart';
import '../models/admin_payment_model.dart';

class AdminDashboardService {
  // ========================================
  // PROFILE
  // ========================================

  static Future<ProfileModel> getProfile() async {
    return ProfileService.getProfile();
  }

  // ========================================
  // SERVICE ORDERS
  // ========================================

  static Future<List<AdminServiceOrderModel>> getServiceOrders() async {
    final response = await ApiService.get('/api/admin/service-orders');

    final data = response['data'] as List<dynamic>;

    return data
        .map(
          (item) => AdminServiceOrderModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }

  // ========================================
  // PAYMENTS
  // ========================================

  static Future<List<AdminPaymentModel>> getPayments() async {
    final response = await ApiService.get('/api/admin/payments');

    final data = response['data'] as List<dynamic>;

    return data
        .map(
          (item) => AdminPaymentModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }

  // ========================================
  // DASHBOARD
  // ========================================

  static Future<AdminDashboardModel> getDashboard() async {
    final results = await Future.wait<Object>([
      getProfile(),
      getServiceOrders(),
      getPayments(),
    ]);

    return AdminDashboardModel(
      profile: results[0] as ProfileModel,

      orders: results[1] as List<AdminServiceOrderModel>,

      payments: results[2] as List<AdminPaymentModel>,
    );
  }
}
