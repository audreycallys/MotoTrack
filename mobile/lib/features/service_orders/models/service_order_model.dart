import 'service_order_item_model.dart';

class ServiceOrderModel {
  final int id;
  final int userId;
  final int vehicleId;

  final String complaint;
  final int? mileage;

  final String? inspectionNotes;
  final String? inspectionImageUrl;

  final double? estimatedTotal;
  final double? finalTotal;

  final String estimateStatus;
  final String status;

  final String? finalNotes;
  final String? invoiceNumber;

  final DateTime createdAt;
  final DateTime? receivedAt;
  final DateTime? estimatedCompletionAt;
  final DateTime? estimateApprovedAt;
  final DateTime? completedAt;
  final DateTime? invoiceIssuedAt;
  final DateTime? handedOverAt;
  final DateTime? returnedAt;

  final List<ServiceOrderItemModel> items;

  const ServiceOrderModel({
    required this.id,
    required this.userId,
    required this.vehicleId,
    required this.complaint,
    this.mileage,
    this.inspectionNotes,
    this.inspectionImageUrl,
    this.estimatedTotal,
    this.finalTotal,
    required this.estimateStatus,
    required this.status,
    this.finalNotes,
    this.invoiceNumber,
    required this.createdAt,
    this.receivedAt,
    this.estimatedCompletionAt,
    this.estimateApprovedAt,
    this.completedAt,
    this.invoiceIssuedAt,
    this.handedOverAt,
    this.returnedAt,
    this.items = const [],
  });

  factory ServiceOrderModel.fromJson(Map<String, dynamic> json) {
    final itemData = json['items'] as List<dynamic>? ?? [];

    return ServiceOrderModel(
      id: json['id'] as int,
      userId: json['userId'] as int,
      vehicleId: json['vehicleId'] as int,

      complaint: json['complaint'] as String,
      mileage: json['mileage'] as int?,

      inspectionNotes: json['inspectionNotes'] as String?,
      inspectionImageUrl: json['inspectionImageUrl'] as String?,

      estimatedTotal: _parseDouble(json['estimatedTotal']),
      finalTotal: _parseDouble(json['finalTotal']),

      estimateStatus: json['estimateStatus'] as String,
      status: json['status'] as String,

      finalNotes: json['finalNotes'] as String?,
      invoiceNumber: json['invoiceNumber'] as String?,

      createdAt: DateTime.parse(json['createdAt'] as String),

      receivedAt: _parseDate(json['receivedAt']),

      estimatedCompletionAt: _parseDate(json['estimatedCompletionAt']),

      estimateApprovedAt: _parseDate(json['estimateApprovedAt']),

      completedAt: _parseDate(json['completedAt']),

      invoiceIssuedAt: _parseDate(json['invoiceIssuedAt']),

      handedOverAt: _parseDate(json['handedOverAt']),

      returnedAt: _parseDate(json['returnedAt']),

      items: itemData
          .map(
            (item) => ServiceOrderItemModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
    );
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;

    return double.parse(value.toString());
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;

    return DateTime.parse(value as String);
  }

  // ========================================
  // SERVICE STATUS
  // ========================================

  bool get isActive {
    return const [
      'submitted',
      'received',
      'inspected',
      'awaiting_approval',
      'in_progress',
      'final_inspection',
      'completed',
    ].contains(status);
  }

  bool get isCompleted => status == 'completed';

  bool get isHandedOver => status == 'handed_over';

  bool get isCancelled => status == 'cancelled';

  bool get needsEstimateApproval {
    return status == 'awaiting_approval' && estimateStatus == 'pending';
  }

  bool get hasEstimate {
    return estimateStatus != 'draft' ||
        estimatedTotal != null ||
        finalTotal != null;
  }

  bool get isEstimateApproved => estimateStatus == 'approved';

  bool get isEstimateRejected => estimateStatus == 'rejected';

  // ========================================
  // SERVICE ITEMS
  // ========================================

  List<ServiceOrderItemModel> get serviceItems {
    return items.where((item) => item.isService).toList();
  }

  List<ServiceOrderItemModel> get partItems {
    return items.where((item) => item.isPart).toList();
  }

  List<ServiceOrderItemModel> get otherItems {
    return items.where((item) => !item.isService && !item.isPart).toList();
  }

  bool get hasItems => items.isNotEmpty;

  // ========================================
  // STATUS LABELS
  // ========================================

  String get statusLabel {
    switch (status) {
      case 'submitted':
        return 'Submitted';

      case 'received':
        return 'Vehicle Received';

      case 'inspected':
        return 'Inspected';

      case 'awaiting_approval':
        return 'Awaiting Approval';

      case 'in_progress':
        return 'In Progress';

      case 'final_inspection':
        return 'Final Inspection';

      case 'completed':
        return 'Completed';

      case 'handed_over':
        return 'Handed Over';

      case 'cancelled':
        return 'Cancelled';

      default:
        return status;
    }
  }

  String get estimateStatusLabel {
    switch (estimateStatus) {
      case 'draft':
        return 'Draft';

      case 'pending':
        return 'Pending Approval';

      case 'approved':
        return 'Approved';

      case 'rejected':
        return 'Rejected';

      default:
        return estimateStatus;
    }
  }
}
