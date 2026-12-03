import 'package:flutter/material.dart';

import '../../features/admin/pages/admin_dashboard_page.dart';
import '../../features/customer/pages/customer_home_page.dart';

class AuthNavigation {
  static Widget pageForRole(String role) {
    switch (role) {
      case 'admin':
        return const AdminDashboardPage();

      case 'customer':
        return const CustomerHomePage();

      default:
        throw Exception('Invalid user role');
    }
  }

  static void navigateByRole(BuildContext context, String role) {
    final page = pageForRole(role);

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => page),
      (route) => false,
    );
  }
}
