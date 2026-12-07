import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../models/admin_estimate_item_model.dart';

class AdminEstimateTotalCard extends StatelessWidget {
  final List<AdminEstimateItemModel> items;

  const AdminEstimateTotalCard({super.key, required this.items});

  int get _servicesSubtotal {
    return items
        .where((item) => item.isService)
        .fold<int>(0, (total, item) => total + item.subtotalCents);
  }

  int get _partsSubtotal {
    return items
        .where((item) => item.isPart)
        .fold<int>(0, (total, item) => total + item.subtotalCents);
  }

  int get _total => _servicesSubtotal + _partsSubtotal;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 2,
    );

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(AppConstants.cardPadding),

      decoration: BoxDecoration(
        color: AppColors.dark,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Text(
            'Estimate Summary',
            style: TextStyle(
              color: AppColors.white,
              fontSize: AppConstants.fontMd,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: AppConstants.spacingLg),

          _buildRow(
            'Services Subtotal',
            currency.format(_servicesSubtotal / 100),
          ),

          const SizedBox(height: AppConstants.spacingSmd),

          _buildRow('Parts Subtotal', currency.format(_partsSubtotal / 100)),

          const SizedBox(height: AppConstants.spacingMd),

          Divider(color: AppColors.white.withValues(alpha: 0.16)),

          const SizedBox(height: AppConstants.spacingSm),

          const Text(
            'Estimated Total',
            style: TextStyle(
              color: AppColors.textOnDark,
              fontSize: AppConstants.fontSm,
            ),
          ),

          const SizedBox(height: AppConstants.spacingXs),

          Text(
            currency.format(_total / 100),
            style: const TextStyle(
              color: AppColors.white,
              fontSize: AppConstants.fontGreeting,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
            ),
          ),

          const SizedBox(height: AppConstants.spacingSm),

          Text(
            '${items.length} '
            '${items.length == 1 ? 'item' : 'items'}',
            style: const TextStyle(
              color: AppColors.textOnDark,
              fontSize: AppConstants.fontXs,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textOnDark,
              fontSize: AppConstants.fontSm,
            ),
          ),
        ),

        const SizedBox(width: AppConstants.spacingSm),

        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: AppConstants.fontSm,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
