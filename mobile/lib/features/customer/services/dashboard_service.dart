import '../../../core/network/api_service.dart';

import '../../profile/models/profile_model.dart';
import '../../vehicles/models/vehicle_model.dart';
import '../../service_orders/models/service_order_model.dart';
import '../../reminders/models/reminder_model.dart';

import '../models/dashboard_model.dart';

class DashboardService {
  // GET PROFILE
  static Future<ProfileModel> getProfile() async {
    final response = await ApiService.get('/api/profile');

    final data = response['data'] as Map<String, dynamic>;

    return ProfileModel.fromJson(data);
  }

  // GET VEHICLES
  static Future<List<VehicleModel>> getVehicles() async {
    final response = await ApiService.get('/api/vehicles');

    final data = response['data'] as List<dynamic>;

    final vehicles = data
        .map((item) => VehicleModel.fromJson(item as Map<String, dynamic>))
        .where((vehicle) => vehicle.isActive)
        .toList();

    vehicles.sort((a, b) {
      final comparison = b.createdAt.compareTo(a.createdAt);

      if (comparison != 0) return comparison;

      return b.id.compareTo(a.id);
    });

    return vehicles;
  }

  // GET SERVICE ORDERS
  static Future<List<ServiceOrderModel>> getServiceOrders() async {
    final response = await ApiService.get('/api/service-orders');

    final data = response['data'] as List<dynamic>;

    final orders = data
        .map((item) => ServiceOrderModel.fromJson(item as Map<String, dynamic>))
        .toList();

    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return orders;
  }

  // GET MAINTENANCE REMINDERS
  static Future<List<ReminderModel>> getReminders() async {
    final response = await ApiService.get('/api/reminders');

    final data = response['data'] as List<dynamic>;

    final reminders = data
        .map((item) => ReminderModel.fromJson(item as Map<String, dynamic>))
        .toList();

    reminders.sort((a, b) => a.daysUntilDue.compareTo(b.daysUntilDue));

    return reminders;
  }

  // GET ALL DASHBOARD DATA
  static Future<DashboardModel> getDashboard() async {
    final results = await Future.wait<Object>([
      getProfile(),
      getVehicles(),
      getServiceOrders(),
      getReminders(),
    ]);

    return DashboardModel(
      profile: results[0] as ProfileModel,
      vehicles: results[1] as List<VehicleModel>,
      serviceOrders: results[2] as List<ServiceOrderModel>,
      reminders: results[3] as List<ReminderModel>,
    );
  }
}
