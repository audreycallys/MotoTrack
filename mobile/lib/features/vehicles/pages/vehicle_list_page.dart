import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class VehicleListPage extends StatelessWidget {
  const VehicleListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('My Bike'),
      ),

      body: const Center(child: Text('My Bike Page')),
    );
  }
}
