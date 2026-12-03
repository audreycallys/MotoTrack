class ServiceOrderItemModel {
  final int id;
  final int serviceOrderId;
  final int? serviceId;

  final String itemType;
  final String name;

  final int quantity;
  final double unitPrice;
  final double subtotal;

  const ServiceOrderItemModel({
    required this.id,
    required this.serviceOrderId,
    this.serviceId,
    required this.itemType,
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
  });

  factory ServiceOrderItemModel.fromJson(Map<String, dynamic> json) {
    return ServiceOrderItemModel(
      id: json['id'] as int,
      serviceOrderId: json['serviceOrderId'] as int,
      serviceId: json['serviceId'] as int?,
      itemType: json['itemType'] as String,
      name: json['name'] as String,
      quantity: json['quantity'] as int,
      unitPrice: double.parse(json['unitPrice'].toString()),
      subtotal: double.parse(json['subtotal'].toString()),
    );
  }

  bool get isService => itemType == 'service';

  bool get isPart => itemType == 'part';

  String get itemTypeLabel {
    switch (itemType) {
      case 'service':
        return 'Service';

      case 'part':
        return 'Spare Part';

      default:
        return itemType;
    }
  }
}
