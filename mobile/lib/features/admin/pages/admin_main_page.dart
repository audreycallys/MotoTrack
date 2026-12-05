import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

import '../../profile/pages/profile_page.dart';
import '../../services/pages/admin_service_list_page.dart';

import '../widgets/admin_bottom_navigation.dart';
import '../widgets/admin_placeholder_page.dart';
import '../widgets/admin_order_filter.dart';

import 'admin_dashboard_page.dart';
import 'admin_order_list_page.dart';

class AdminMainPage extends StatefulWidget {
  const AdminMainPage({super.key});

  @override
  State<AdminMainPage> createState() => _AdminMainPageState();
}

class _AdminMainPageState extends State<AdminMainPage> {
  int _currentIndex = 0;

  AdminOrderFilterType _orderFilter = AdminOrderFilterType.all;

  int _filterRequestId = 0;

  // ========================================
  // TAB NAVIGATION
  // ========================================

  void _onTabChanged(int index) {
    if (_currentIndex == index) return;

    setState(() {
      _currentIndex = index;
    });
  }

  // ========================================
  // OPEN FILTERED ORDERS
  // ========================================

  void _openOrders(AdminOrderFilterType filter) {
    setState(() {
      _orderFilter = filter;
      _filterRequestId++;
      _currentIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dashboardBackground,

      body: IndexedStack(
        index: _currentIndex,

        children: [
          // HOME
          AdminDashboardPage(
            isActive: _currentIndex == 0,
            onNavigate: _onTabChanged,
            onOpenOrders: _openOrders,
          ),

          // ORDERS
          AdminOrderListPage(
            isActive: _currentIndex == 1,
            initialFilter: _orderFilter,
            filterRequestId: _filterRequestId,
          ),

          // SERVICES
          AdminServiceListPage(isActive: _currentIndex == 2),

          // PAYMENTS
          const AdminPlaceholderPage(
            eyebrow: 'WORKSHOP FINANCE',
            title: 'Payments',
            subtitle: 'Manage payments and service invoices.',
            icon: Icons.account_balance_wallet_outlined,
            message: 'Payment Management',
          ),

          // PROFILE
          ProfilePage(isActive: _currentIndex == 4),
        ],
      ),

      bottomNavigationBar: AdminBottomNavigation(
        currentIndex: _currentIndex,
        onTap: _onTabChanged,
      ),
    );
  }
}
