import '../../../core/network/api_service.dart';

import '../models/admin_payment_model.dart';
import '../models/admin_service_order_model.dart';

import 'admin_service_order_service.dart';

class AdminPaymentService {
  AdminPaymentService._();

  static const String _endpoint = '/api/admin/payments';

  // ========================================
  // GET ALL PAYMENTS
  // ========================================

  static Future<List<AdminPaymentModel>> getPayments() async {
    final response = await ApiService.get(_endpoint);

    final data = response['data'] as List<dynamic>;

    final payments = data
        .map(
          (item) => AdminPaymentModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();

    payments.sort((a, b) {
      final result = b.createdAt.compareTo(a.createdAt);

      if (result != 0) return result;

      return b.id.compareTo(a.id);
    });

    return payments;
  }

  // ========================================
  // GET PAYMENT BY ID
  // ========================================

  static Future<AdminPaymentModel?> getPaymentById(int id) async {
    final payments = await getPayments();

    for (final payment in payments) {
      if (payment.id == id) {
        return payment;
      }
    }

    return null;
  }

  // ========================================
  // GET PAYMENTS BY SERVICE ORDER
  // ========================================

  static Future<List<AdminPaymentModel>> getOrderPayments(
    int serviceOrderId,
  ) async {
    final payments = await getPayments();

    return payments
        .where((payment) => payment.serviceOrderId == serviceOrderId)
        .toList();
  }

  // ========================================
  // GET ORDERS ELIGIBLE FOR CASH PAYMENT
  // ========================================

  static Future<List<AdminServiceOrderModel>> getCashEligibleOrders() async {
    final results = await Future.wait([
      AdminServiceOrderService.getServiceOrders(),
      getPayments(),
    ]);

    final orders = results[0] as List<AdminServiceOrderModel>;

    final payments = results[1] as List<AdminPaymentModel>;

    final blockedOrderIds = payments
        .where((payment) => payment.isPaid || payment.isPending)
        .map((payment) => payment.serviceOrderId)
        .toSet();

    return orders.where((serviceOrder) {
      final order = serviceOrder.order;
      final amount = order.finalTotal;

      return order.status == 'completed' &&
          amount != null &&
          amount.isFinite &&
          amount > 0 &&
          !blockedOrderIds.contains(serviceOrder.id);
    }).toList();
  }

  // ========================================
  // RECORD CASH PAYMENT
  // ========================================

  static Future<void> recordCashPayment({required int serviceOrderId}) async {
    await ApiService.post('$_endpoint/cash', {
      'serviceOrderId': serviceOrderId,
    });
  }
}
