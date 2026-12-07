import 'package:flutter/material.dart';

import '../../customer/widgets/customer_page_header.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const CustomerPageHeader(
      eyebrow: 'YOUR PERSONAL ACCOUNT',

      title: 'Profile',

      subtitle: 'Manage your account and preferences.',
    );
  }
}
