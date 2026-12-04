import '../../profile/models/profile_model.dart';

import 'admin_service_order_model.dart';
import 'admin_payment_model.dart';

class AdminDashboardModel {
  final ProfileModel profile;
  final List<AdminServiceOrderModel> orders;
  final List<AdminPaymentModel> payments;

  const AdminDashboardModel({
    required this.profile,
    required this.orders,
    required this.payments,
  });

  // ========================================
  // DATE HELPERS (WIB)
  // ========================================

  DateTime _toWib(DateTime date) {
    return date.toUtc().add(const Duration(hours: 7));
  }

  bool _isToday(DateTime? date) {
    if (date == null) return false;

    final target = _toWib(date);
    final today = _toWib(DateTime.now());

    return target.year == today.year &&
        target.month == today.month &&
        target.day == today.day;
  }

  // ========================================
  // WORKSHOP STATISTICS
  // ========================================

  int get activeOrders {
    return orders.where((item) => item.isActive).length;
  }

  int get completedToday {
    return orders.where((item) {
      return _isToday(item.order.completedAt) && !item.order.isCancelled;
    }).length;
  }

  int get newRequests {
    return orders.where((item) => item.isNewRequest).length;
  }

  int get awaitingApproval {
    return orders.where((item) => item.isAwaitingApproval).length;
  }

  int get inProgress {
    return orders.where((item) => item.isInProgress).length;
  }

  int get readyForPickup {
    return orders.where((item) => item.isReadyForPickup).length;
  }

  // ========================================
  // REVENUE
  // ========================================

  double get todayRevenue {
    return payments
        .where((payment) => payment.isPaid && _isToday(payment.paidAt))
        .fold<double>(0, (total, payment) => total + payment.amount);
  }

  double get totalRevenue {
    return payments
        .where((payment) => payment.isPaid)
        .fold<double>(0, (total, payment) => total + payment.amount);
  }

  // ========================================
  // INCOMING REQUESTS
  // ========================================

  List<AdminServiceOrderModel> get incomingRequests {
    final requests = orders.where((item) => item.isNewRequest).toList();

    requests.sort((a, b) {
      final result = b.order.createdAt.compareTo(a.order.createdAt);

      if (result != 0) return result;

      return b.id.compareTo(a.id);
    });

    return requests.take(3).toList();
  }
}
