import '../../service_orders/models/service_order_model.dart';
import '../../service_orders/services/service_order_service.dart';

class HistoryService {
  HistoryService._();

  // GET COMPLETED AND CANCELLED SERVICES
  static Future<List<ServiceOrderModel>> getServiceHistory() async {
    final orders = await ServiceOrderService.getServiceOrders();

    final history = orders
        .where((order) => order.isHandedOver || order.isCancelled)
        .toList();

    history.sort((a, b) {
      final dateA = a.handedOverAt ?? a.completedAt ?? a.createdAt;

      final dateB = b.handedOverAt ?? b.completedAt ?? b.createdAt;

      return dateB.compareTo(dateA);
    });

    return history;
  }
}
