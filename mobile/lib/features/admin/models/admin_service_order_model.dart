import '../../service_orders/models/service_order_model.dart';
import '../../vehicles/models/vehicle_model.dart';

class AdminServiceOrderModel {
  final ServiceOrderModel order;
  final AdminCustomerModel? customer;
  final VehicleModel? vehicle;

  const AdminServiceOrderModel({
    required this.order,
    this.customer,
    this.vehicle,
  });

  factory AdminServiceOrderModel.fromJson(Map<String, dynamic> json) {
    return AdminServiceOrderModel(
      order: ServiceOrderModel.fromJson(json),

      customer: json['customer'] == null
          ? null
          : AdminCustomerModel.fromJson(
              Map<String, dynamic>.from(json['customer'] as Map),
            ),

      vehicle: json['vehicle'] == null
          ? null
          : VehicleModel.fromJson(
              Map<String, dynamic>.from(json['vehicle'] as Map),
            ),
    );
  }

  int get id => order.id;

  String get status => order.status;

  String get statusLabel => order.statusLabel;

  bool get isActive => order.isActive;

  String get customerName {
    return customer?.name ?? 'Customer #${order.userId}';
  }

  String get vehicleName {
    return vehicle?.fullName ?? 'Vehicle #${order.vehicleId}';
  }

  String get plateNumber {
    return vehicle?.plateNumber ?? '-';
  }

  bool get isNewRequest => status == 'submitted';

  bool get isAwaitingApproval => order.needsEstimateApproval;

  bool get isInProgress {
    return status == 'in_progress' || status == 'final_inspection';
  }

  bool get isReadyForPickup => order.isCompleted;
}

class AdminCustomerModel {
  final int id;
  final String name;
  final String email;
  final String? phone;

  const AdminCustomerModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
  });

  factory AdminCustomerModel.fromJson(Map<String, dynamic> json) {
    return AdminCustomerModel(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
    );
  }
}
