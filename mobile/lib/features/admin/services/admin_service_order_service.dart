import 'dart:typed_data';

import '../../../core/network/api_service.dart';

import '../models/admin_service_order_model.dart';
import '../models/admin_estimate_item_model.dart';

class AdminServiceOrderService {
  AdminServiceOrderService._();

  static const String _endpoint = '/api/admin/service-orders';

  // ========================================
  // GET ALL SERVICE ORDERS
  // ========================================

  static Future<List<AdminServiceOrderModel>> getServiceOrders() async {
    final response = await ApiService.get(_endpoint);

    final data = response['data'] as List<dynamic>;

    final orders = data
        .map(
          (item) => AdminServiceOrderModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();

    orders.sort((a, b) {
      final result = b.order.createdAt.compareTo(a.order.createdAt);

      if (result != 0) return result;

      return b.id.compareTo(a.id);
    });

    return orders;
  }

  // ========================================
  // GET SERVICE ORDER DETAIL
  // ========================================

  static Future<AdminServiceOrderModel> getServiceOrderById(int id) async {
    final response = await ApiService.get('$_endpoint/$id');

    return AdminServiceOrderModel.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }

  // ========================================
  // RECEIVE VEHICLE
  // ========================================

  static Future<void> receiveVehicle(int id) async {
    await ApiService.patch('$_endpoint/$id/receive', <String, dynamic>{});
  }

  // ========================================
  // INSPECT VEHICLE
  // ========================================

  static Future<void> inspectVehicle({
    required int id,
    required String inspectionNotes,
  }) async {
    await ApiService.patch('$_endpoint/$id/inspect', {
      'inspectionNotes': inspectionNotes.trim(),
    });
  }

  // ========================================
  // UPLOAD INSPECTION PHOTO
  // ========================================

  static Future<String> uploadInspectionPhoto({
    required int id,
    required Uint8List photoBytes,
    required String fileName,
    required String mimeType,
  }) async {
    final response = await ApiService.patchMultipart(
      '$_endpoint/$id/inspection-photo',
      fields: {},
      fieldName: 'photo',
      photoBytes: photoBytes,
      fileName: fileName,
      mimeType: mimeType,
    );

    final data = response['data'] as Map;

    return data['imageUrl'] as String;
  }

  // ========================================
  // CREATE DETAILED ESTIMATE
  // ========================================

  static Future<void> createEstimate({
    required int id,
    required List<AdminEstimateItemModel> items,
  }) async {
    await ApiService.patch('$_endpoint/$id/estimate', {
      'items': items.map((item) => item.toJson()).toList(),
    });
  }

  // ========================================
  // START SERVICE
  // ========================================

  static Future<void> startService(int id) async {
    await ApiService.patch('$_endpoint/$id/start', <String, dynamic>{});
  }

  // ========================================
  // UPLOAD PROGRESS PHOTO
  // ========================================

  static Future<void> uploadProgressPhoto({
    required int id,
    required Uint8List photoBytes,
    required String fileName,
    required String mimeType,
  }) async {
    await ApiService.postMultipart(
      '$_endpoint/$id/progress-photo',
      fields: {},
      fieldName: 'photo',
      photoBytes: photoBytes,
      fileName: fileName,
      mimeType: mimeType,
    );
  }

  // ========================================
  // CANCEL REJECTED ORDER
  // ========================================

  static Future<void> cancelRejectedOrder(int id) async {
    await ApiService.patch('$_endpoint/$id/cancel', <String, dynamic>{});
  }

  // ========================================
  // START FINAL INSPECTION
  // ========================================

  static Future<void> startFinalInspection({
    required int id,
    required String notes,
  }) async {
    await ApiService.patch('$_endpoint/$id/final-inspection', {
      'notes': notes.trim(),
    });
  }

  // ========================================
  // COMPLETE SERVICE
  // ========================================

  static Future<void> completeService({
    required int id,
    required String finalNotes,
    required double finalTotal,
  }) async {
    await ApiService.patch('$_endpoint/$id/complete', {
      'finalNotes': finalNotes.trim(),
      'finalTotal': finalTotal,
    });
  }

  // ========================================
  // ISSUE INVOICE
  // ========================================

  static Future<void> issueInvoice(int id) async {
    await ApiService.post('$_endpoint/$id/invoice', <String, dynamic>{});
  }

  // ========================================
  // HAND OVER VEHICLE
  // ========================================

  static Future<void> handOverVehicle(int id) async {
    await ApiService.patch('$_endpoint/$id/handover', <String, dynamic>{});
  }
}
