import '../../profile/models/profile_model.dart';
import '../../vehicles/models/vehicle_model.dart';
import '../../service_orders/models/service_order_model.dart';
import '../../reminders/models/reminder_model.dart';

class DashboardModel {
  final ProfileModel profile;

  // Active vehicles only.
  final List<VehicleModel> vehicles;

  // Active and archived vehicle references.
  final List<VehicleModel> vehicleReferences;

  final List<ServiceOrderModel> serviceOrders;
  final List<ReminderModel> reminders;

  const DashboardModel({
    required this.profile,
    required this.vehicles,
    this.vehicleReferences = const [],
    required this.serviceOrders,
    required this.reminders,
  });

  // ========================================
  // ACTIVE VEHICLES
  // ========================================

  bool get hasVehicles => vehicles.isNotEmpty;

  int get totalVehicles => vehicles.length;

  VehicleModel? get primaryVehicle {
    if (vehicles.isEmpty) return null;

    return vehicles.first;
  }

  // ========================================
  // SERVICE ORDERS
  // ========================================

  List<ServiceOrderModel> get activeServices {
    return serviceOrders.where((order) => order.isActive).toList();
  }

  bool get hasActiveService => activeServices.isNotEmpty;

  int get totalActiveServices => activeServices.length;

  ServiceOrderModel? get latestActiveService {
    final orders = activeServices;

    if (orders.isEmpty) return null;

    return orders.first;
  }

  // ========================================
  // MAINTENANCE REMINDERS
  // ========================================

  bool get hasReminders => reminders.isNotEmpty;

  ReminderModel? get nearestReminder {
    if (reminders.isEmpty) return null;

    return reminders.first;
  }

  int get urgentReminderCount {
    return reminders
        .where((reminder) => reminder.isDue || reminder.isOverdue)
        .length;
  }

  // ========================================
  // VEHICLE LOOKUP
  // ========================================

  VehicleModel? findVehicleById(int vehicleId) {
    // Search active vehicles first.
    for (final vehicle in vehicles) {
      if (vehicle.id == vehicleId) {
        return vehicle;
      }
    }

    // Search archived vehicle references.
    for (final vehicle in vehicleReferences) {
      if (vehicle.id == vehicleId) {
        return vehicle;
      }
    }

    return null;
  }
}
