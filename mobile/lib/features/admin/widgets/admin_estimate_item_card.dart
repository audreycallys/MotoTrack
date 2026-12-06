import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../models/admin_estimate_item_model.dart';

class AdminEstimateItemCard extends StatelessWidget {
  final AdminEstimateItemModel item;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const AdminEstimateItemCard({
    super.key,
    required this.item,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 2,
    );

    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingMd),

      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.subtleBorder)),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Container(
            width: 40,
            height: 40,

            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(AppConstants.iconRadius),
            ),

            child: Icon(
              item.isService ? Icons.build_outlined : Icons.settings_outlined,
              color: AppColors.primary,
              size: 21,
            ),
          ),

          const SizedBox(width: AppConstants.spacingSmd),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppConstants.fontSm,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: AppConstants.spacingXs),

                Text(
                  '${item.quantity} × '
                  '${currency.format(item.unitPrice)}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppConstants.fontXs,
                  ),
                ),

                const SizedBox(height: AppConstants.spacingSm),

                Text(
                  currency.format(item.subtotal),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: AppConstants.fontMd,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          IconButton(
            onPressed: onEdit,
            tooltip: 'Edit item',
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.edit_outlined,
              color: AppColors.primary,
              size: 19,
            ),
          ),

          IconButton(
            onPressed: onDelete,
            tooltip: 'Remove item',
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.error,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
