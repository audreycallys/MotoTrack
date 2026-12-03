class PaymentModel {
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

  const PaymentModel({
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
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id'] as int,
      serviceOrderId: json['serviceOrderId'] as int,

      method: json['method'] as String,
      amount: double.parse(json['amount'].toString()),
      status: json['status'] as String,

      externalId: json['externalId'] as String?,
      paymentSessionId: json['paymentSessionId'] as String?,
      paymentUrl: json['paymentUrl'] as String?,

      paidAt: json['paidAt'] == null
          ? null
          : DateTime.parse(json['paidAt'] as String),

      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  bool get isPaid => status == 'paid';

  bool get isPending => status == 'pending';

  bool get isFailed => status == 'failed';

  bool get isExpired => status == 'expired';

  bool get isCancelled => status == 'cancelled';

  bool get isXendit => method == 'xendit';

  bool get isCash => method == 'cash';

  bool get hasPaymentUrl => paymentUrl != null && paymentUrl!.trim().isNotEmpty;

  String get methodLabel {
    switch (method) {
      case 'xendit':
        return 'Online Payment';

      case 'cash':
        return 'Cash Payment';

      default:
        return method;
    }
  }

  String get statusLabel {
    switch (status) {
      case 'pending':
        return 'Pending';

      case 'paid':
        return 'Paid';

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
