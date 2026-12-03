import '../../profile/models/profile_model.dart';
import '../../vehicles/models/vehicle_model.dart';
import '../../service_orders/models/service_order_model.dart';
import '../../reminders/models/reminder_model.dart';

class DashboardModel {
  final ProfileModel profile;
  final List<VehicleModel> vehicles;
  final List<ServiceOrderModel> serviceOrders;
  final List<ReminderModel> reminders;

  const DashboardModel({
    required this.profile,
    required this.vehicles,
    required this.serviceOrders,
    required this.reminders,
  });

  bool get hasVehicles => vehicles.isNotEmpty;

  int get totalVehicles => vehicles.length;

  VehicleModel? get primaryVehicle {
    if (vehicles.isEmpty) return null;

    return vehicles.first;
  }

  List<ServiceOrderModel> get activeServices {
    return serviceOrders.where((order) => order.isActive).toList();
  }

  bool get hasActiveService => activeServices.isNotEmpty;

  int get totalActiveServices => activeServices.length;

  ServiceOrderModel? get latestActiveService {
    if (activeServices.isEmpty) return null;

    return activeServices.first;
  }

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

  VehicleModel? findVehicleById(int vehicleId) {
    for (final vehicle in vehicles) {
      if (vehicle.id == vehicleId) {
        return vehicle;
      }
    }

    return null;
  }
}
