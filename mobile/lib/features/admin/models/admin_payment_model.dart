import '../../vehicles/models/vehicle_model.dart';
import 'admin_service_order_model.dart';

class AdminPaymentModel {
  final int id;
  final int serviceOrderId;

  final String method;
  final double amount;
  final String status;

  final String? externalId;
  final String? paymentSessionId;
  final String? paymentUrl;

  final DateTime? paidAt;
  final DateTime createdAt;

  final int customerId;
  final String serviceStatus;

  final String? invoiceNumber;
  final DateTime? invoiceIssuedAt;

  final AdminCustomerModel? customer;
  final VehicleModel? vehicle;

  const AdminPaymentModel({
    required this.id,
    required this.serviceOrderId,
    required this.method,
    required this.amount,
    required this.status,
    this.externalId,
    this.paymentSessionId,
    this.paymentUrl,
    this.paidAt,
    required this.createdAt,
    required this.customerId,
    required this.serviceStatus,
    this.invoiceNumber,
    this.invoiceIssuedAt,
    this.customer,
    this.vehicle,
  });

  factory AdminPaymentModel.fromJson(Map<String, dynamic> json) {
    return AdminPaymentModel(
      id: json['id'] as int,
      serviceOrderId: json['serviceOrderId'] as int,

      method: json['method'] as String,
      amount: double.parse(json['amount'].toString()),
      status: json['status'] as String,

      externalId: json['externalId'] as String?,
      paymentSessionId: json['paymentSessionId'] as String?,
      paymentUrl: json['paymentUrl'] as String?,

      paidAt: _parseDate(json['paidAt']),

      createdAt: DateTime.parse(json['createdAt'] as String),

      customerId: json['customerId'] as int,
      serviceStatus: json['serviceStatus'] as String,

      invoiceNumber: json['invoiceNumber'] as String?,
      invoiceIssuedAt: _parseDate(json['invoiceIssuedAt']),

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

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;

    return DateTime.parse(value as String);
  }

  bool get isPaid => status == 'paid';

  bool get isPending => status == 'pending';

  bool get isFailed => status == 'failed';

  bool get isCash => method == 'cash';

  bool get isXendit => method == 'xendit';

  bool get hasInvoice {
    return invoiceNumber != null &&
        invoiceNumber!.isNotEmpty &&
        invoiceIssuedAt != null;
  }

  String get methodLabel {
    switch (method) {
      case 'cash':
        return 'Cash';

      case 'xendit':
        return 'Xendit';

      default:
        return method;
    }
  }

  String get statusLabel {
    switch (status) {
      case 'paid':
        return 'Paid';

      case 'pending':
        return 'Pending';

      case 'failed':
        return 'Failed';

      case 'expired':
        return 'Expired';

      case 'cancelled':
        return 'Cancelled';

      default:
        return status;
    }
  }
}
