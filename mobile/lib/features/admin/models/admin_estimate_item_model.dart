class AdminEstimateItemModel {
  final int? serviceId;
  final String itemType;
  final String name;
  final int quantity;
  final double unitPrice;

  const AdminEstimateItemModel({
    this.serviceId,
    required this.itemType,
    required this.name,
    required this.quantity,
    required this.unitPrice,
  });

  // ========================================
  // COMPUTED PROPERTIES
  // ========================================

  bool get isService => itemType == 'service';

  bool get isPart => itemType == 'part';

  bool get isCatalogService => serviceId != null;

  int get unitPriceCents => (unitPrice * 100).round();

  int get subtotalCents => unitPriceCents * quantity;

  double get subtotal => subtotalCents / 100;

  // ========================================
  // COPY WITH
  // ========================================

  AdminEstimateItemModel copyWith({
    String? name,
    int? quantity,
    double? unitPrice,
  }) {
    return AdminEstimateItemModel(
      serviceId: serviceId,
      itemType: itemType,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
    );
  }

  // ========================================
  // REQUEST BODY
  // ========================================

  Map<String, dynamic> toJson() {
    return {
      'serviceId': serviceId,
      'itemType': itemType,
      'name': name.trim(),
      'quantity': quantity,
      'unitPrice': unitPriceCents / 100,
    };
  }
}
