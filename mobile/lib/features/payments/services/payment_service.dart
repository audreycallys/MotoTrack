import 'dart:typed_data';

import '../../../core/network/api_service.dart';

import '../models/payment_model.dart';

class PaymentService {
  PaymentService._();

  static const String _endpoint = '/api/payments';

  // ========================================
  // GET CUSTOMER PAYMENTS
  // ========================================

  static Future<List<PaymentModel>> getPayments() async {
    final response = await ApiService.get(_endpoint);

    final data = response['data'] as List<dynamic>;

    final payments = data
        .map(
          (item) =>
              PaymentModel.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();

    payments.sort((a, b) {
      final result = b.createdAt.compareTo(a.createdAt);

      if (result != 0) {
        return result;
      }

      return b.id.compareTo(a.id);
    });

    return payments;
  }

  // ========================================
  // GET PAYMENTS BY SERVICE ORDER
  // ========================================

  static Future<List<PaymentModel>> getPaymentsByServiceOrder(
    int serviceOrderId,
  ) async {
    final payments = await getPayments();

    return payments
        .where((payment) => payment.serviceOrderId == serviceOrderId)
        .toList();
  }

  // ========================================
  // GET PAYMENT DETAIL
  // ========================================

  static Future<PaymentModel> getPaymentById(int paymentId) async {
    final response = await ApiService.get('$_endpoint/$paymentId');

    return PaymentModel.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }

  // ========================================
  // CREATE XENDIT CHECKOUT
  // ========================================

  static Future<PaymentModel> createXenditPayment({
    required int serviceOrderId,
  }) async {
    final response = await ApiService.post('$_endpoint/xendit', {
      'serviceOrderId': serviceOrderId,
    });

    return PaymentModel.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }

  // ========================================
  // DOWNLOAD SERVICE INVOICE
  // ========================================

  static Future<Uint8List> downloadInvoice(int serviceOrderId) async {
    return ApiService.downloadPdf(
      '/api/service-orders/$serviceOrderId/invoice',
    );
  }
}
