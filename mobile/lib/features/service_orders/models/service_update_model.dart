class ServiceUpdateModel {
  final int id;
  final int serviceOrderId;
  final String status;
  final String? notes;
  final String? imageUrl;
  final DateTime createdAt;

  const ServiceUpdateModel({
    required this.id,
    required this.serviceOrderId,
    required this.status,
    this.notes,
    this.imageUrl,
    required this.createdAt,
  });

  factory ServiceUpdateModel.fromJson(Map<String, dynamic> json) {
    return ServiceUpdateModel(
      id: json['id'] as int,
      serviceOrderId: json['serviceOrderId'] as int,
      status: json['status'] as String,
      notes: json['notes'] as String?,
      imageUrl: json['imageUrl'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  bool get hasImage => imageUrl != null && imageUrl!.trim().isNotEmpty;

  bool get hasNotes => notes != null && notes!.trim().isNotEmpty;

  String get statusLabel {
    switch (status) {
      case 'submitted':
        return 'Request Submitted';

      case 'received':
        return 'Vehicle Received';

      case 'inspected':
        return 'Inspection Completed';

      case 'awaiting_approval':
        return 'Estimate Update';

      case 'in_progress':
        return 'Service in Progress';

      case 'final_inspection':
        return 'Final Inspection';

      case 'completed':
        return 'Service Completed';

      case 'handed_over':
        return 'Vehicle Handed Over';

      case 'cancelled':
        return 'Service Cancelled';

      default:
        return status;
    }
  }
}
