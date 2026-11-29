class AppRoutes {
  AppRoutes._();

  // Onboarding
  static const String splash = '/';
  static const String welcome = '/welcome';

  // Authentication
  static const String login = '/login';
  static const String register = '/register';

  // Customer
  static const String customerHome = '/customer/home';
  static const String vehicles = '/customer/vehicles';
  static const String services = '/customer/services';
  static const String serviceOrders = '/customer/service-orders';
  static const String payments = '/customer/payments';
  static const String reminders = '/customer/reminders';
  static const String profile = '/customer/profile';

  // Admin
  static const String adminDashboard = '/admin/dashboard';
  static const String adminServiceOrders = '/admin/service-orders';
  static const String adminServices = '/admin/services';
  static const String adminPayments = '/admin/payments';
  static const String adminProfile = '/admin/profile';
}
