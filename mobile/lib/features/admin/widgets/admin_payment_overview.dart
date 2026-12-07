import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../models/admin_payment_model.dart';

class AdminPaymentOverview extends StatelessWidget {
  final List<AdminPaymentModel> payments;

  const AdminPaymentOverview({super.key, required this.payments});

  double get _totalRevenue => payments
      .where((payment) => payment.isPaid)
      .fold<double>(0, (total, payment) => total + payment.amount);

  int get _paidCount => payments.where((payment) => payment.isPaid).length;

  int get _pendingCount =>
      payments.where((payment) => payment.isPending).length;

  int get _failedCount => payments.where((payment) => payment.isFailed).length;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppConstants.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.dark,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total Revenue',
                  style: TextStyle(
                    color: AppColors.textOnDark,
                    fontSize: AppConstants.fontSm,
                  ),
                ),
              ),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppConstants.iconRadius),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingSm),
          Text(
            currency.format(_totalRevenue),
            style: const TextStyle(
              color: AppColors.white,
              fontSize: AppConstants.fontGreeting,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: AppConstants.spacingXs),
          const Text(
            'All-time successful payments',
            style: TextStyle(
              color: AppColors.textOnDark,
              fontSize: AppConstants.fontXs,
            ),
          ),
          const SizedBox(height: AppConstants.spacingMd),
          Divider(color: AppColors.white.withValues(alpha: 0.16)),
          const SizedBox(height: AppConstants.spacingSm),
          Row(
            children: [
              Expanded(
                child: _buildMetric(
                  'Paid',
                  _paidCount,
                  const Color(0xFF86EFAC),
                ),
              ),
              Expanded(
                child: _buildMetric(
                  'Pending',
                  _pendingCount,
                  const Color(0xFFFCD34D),
                ),
              ),
              Expanded(
                child: _buildMetric(
                  'Failed',
                  _failedCount,
                  const Color(0xFFFCA5A5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetric(String label, int count, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textOnDark,
            fontSize: AppConstants.fontXs,
          ),
        ),
        const SizedBox(height: AppConstants.spacingXs),
        Text(
          count.toString(),
          style: TextStyle(
            color: color,
            fontSize: AppConstants.fontXl,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
