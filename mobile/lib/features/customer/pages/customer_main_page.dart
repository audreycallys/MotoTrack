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

  // Customer navigation pages
  final List<Widget> _pages = const [
    CustomerHomePage(),
    VehicleListPage(),
    ServiceListPage(),
    HistoryPage(),
    ProfilePage(),
  ];

  // Change selected page
  void _onTabChanged(int index) {
    if (_currentIndex == index) return;

    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      body: IndexedStack(index: _currentIndex, children: _pages),

      bottomNavigationBar: CustomerBottomNavigation(
        currentIndex: _currentIndex,
        onTap: _onTabChanged,
      ),
    );
  }
}
