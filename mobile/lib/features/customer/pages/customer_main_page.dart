import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

import '../../vehicles/pages/vehicle_list_page.dart';
import '../../service_orders/pages/service_list_page.dart';
import '../../history/pages/history_page.dart';
import '../../profile/pages/profile_page.dart';

import '../widgets/customer_bottom_navigation.dart';

import 'customer_home_page.dart';

class CustomerMainPage extends StatefulWidget {
  const CustomerMainPage({super.key});

  @override
  State<CustomerMainPage> createState() => _CustomerMainPageState();
}

class _CustomerMainPageState extends State<CustomerMainPage> {
  int _currentIndex = 0;

  void _onTabChanged(int index) {
    if (_currentIndex == index) return;

    if (index < 0 || index > 4) return;

    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      body: IndexedStack(
        index: _currentIndex,
        children: [
          CustomerHomePage(
            onNavigate: _onTabChanged,
            isActive: _currentIndex == 0,
          ),

          VehicleListPage(isActive: _currentIndex == 1),

          ServiceListPage(
            isActive: _currentIndex == 2,
            onNavigateToVehicles: () {
              _onTabChanged(1);
            },
          ),

          const HistoryPage(),

          const ProfilePage(),
        ],
      ),

      bottomNavigationBar: CustomerBottomNavigation(
        currentIndex: _currentIndex,
        onTap: _onTabChanged,
      ),
    );
  }
}
