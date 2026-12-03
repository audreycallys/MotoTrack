import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class ServiceListPage extends StatelessWidget {
  const ServiceListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Service'),
      ),

      body: const Center(child: Text('Service Page')),
    );
  }
}
