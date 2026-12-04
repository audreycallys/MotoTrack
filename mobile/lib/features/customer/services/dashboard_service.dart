import '../../../core/network/api_service.dart';

import '../../profile/models/profile_model.dart';

import '../../vehicles/models/vehicle_model.dart';
import '../../vehicles/services/vehicle_service.dart';

import '../../service_orders/models/service_order_model.dart';
import '../../reminders/models/reminder_model.dart';

import '../models/dashboard_model.dart';

class DashboardService {
  // ========================================
  // GET PROFILE
  // ========================================

  static Future<ProfileModel> getProfile() async {
    final response = await ApiService.get('/api/profile');

    final data = response['data'] as Map<String, dynamic>;

    return ProfileModel.fromJson(data);
  }

  // ========================================
  // GET ACTIVE VEHICLES
  // ========================================

  static Future<List<VehicleModel>> getVehicles() async {
    final vehicles = await VehicleService.getVehicles();

    vehicles.sort((a, b) {
      final comparison = b.createdAt.compareTo(a.createdAt);

      if (comparison != 0) return comparison;

      return b.id.compareTo(a.id);
    });

    return vehicles;
  }

  // ========================================
  // GET SERVICE ORDERS
  // ========================================

  static Future<List<ServiceOrderModel>> getServiceOrders() async {
    final response = await ApiService.get('/api/service-orders');

    final data = response['data'] as List<dynamic>;

    final orders = data
        .map((item) => ServiceOrderModel.fromJson(item as Map<String, dynamic>))
        .toList();

    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return orders;
  }

  // ========================================
  // GET MAINTENANCE REMINDERS
  // ========================================

  static Future<List<ReminderModel>> getReminders() async {
    final response = await ApiService.get('/api/reminders');

    final data = response['data'] as List<dynamic>;

    final reminders = data
        .map((item) => ReminderModel.fromJson(item as Map<String, dynamic>))
        .toList();

    reminders.sort((a, b) => a.daysUntilDue.compareTo(b.daysUntilDue));

    return reminders;
  }

  // ========================================
  // GET ALL DASHBOARD DATA
  // ========================================

  static Future<DashboardModel> getDashboard() async {
    final results = await Future.wait<Object>([
      getProfile(),
      getVehicles(),
      getServiceOrders(),
      getReminders(),
    ]);

    final profile = results[0] as ProfileModel;

    final vehicles = results[1] as List<VehicleModel>;

    final serviceOrders = results[2] as List<ServiceOrderModel>;

    final reminders = results[3] as List<ReminderModel>;

    // Resolve missing vehicle references for active services.
    final vehicleReferences = await VehicleService.getVehiclesForOrders(
      vehicleIds: serviceOrders
          .where((order) => order.isActive)
          .map((order) => order.vehicleId),

      activeVehicles: vehicles,
    );

    return DashboardModel(
      profile: profile,
      vehicles: vehicles,
      vehicleReferences: vehicleReferences,
      serviceOrders: serviceOrders,
      reminders: reminders,
    );
  }
}
