import '../../profile/models/profile_model.dart';
import '../../profile/services/profile_service.dart';

import '../models/admin_dashboard_model.dart';
import '../models/admin_service_order_model.dart';
import '../models/admin_payment_model.dart';

import 'admin_service_order_service.dart';
import 'admin_payment_service.dart';

class AdminDashboardService {
  AdminDashboardService._();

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
    return AdminServiceOrderService.getServiceOrders();
  }

  // ========================================
  // PAYMENTS
  // ========================================

  static Future<List<AdminPaymentModel>> getPayments() async {
    return AdminPaymentService.getPayments();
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
