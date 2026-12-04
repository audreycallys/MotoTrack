import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';

import '../models/service_order_model.dart';
import '../models/service_order_item_model.dart';

class ServiceEstimateCard extends StatelessWidget {
  final ServiceOrderModel order;
  final bool isSubmitting;
  final bool actionsEnabled;

  final VoidCallback onApprove;
  final VoidCallback onReject;

  const ServiceEstimateCard({
    super.key,
    required this.order,
    required this.onApprove,
    required this.onReject,
    this.isSubmitting = false,
    this.actionsEnabled = true,
  });

  Color get _statusColor {
    if (order.isEstimateApproved) {
      return AppColors.success;
    }

    if (order.isEstimateRejected) {
      return AppColors.error;
    }

    return const Color(0xFFB45309);
  }

  String get _statusTitle {
    if (order.isEstimateApproved) {
      return 'Estimate approved';
    }

    if (order.isEstimateRejected) {
      return 'Estimate rejected';
    }

    if (order.needsEstimateApproval) {
      return 'Your estimate is ready';
    }

    return 'Service estimate';
  }

  String get _statusDescription {
    if (order.isEstimateApproved) {
      return 'You have approved this service estimate.';
    }

    if (order.isEstimateRejected) {
      return 'You have rejected this service estimate.';
    }

    if (order.needsEstimateApproval) {
      return 'Review and confirm your estimated service cost.';
    }

    return 'Current service estimate information.';
  }

  String _currency(double value) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(value);
  }

  String _date(DateTime value) {
    return DateFormat('dd MMM yyyy, HH:mm').format(value.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Service Estimate',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: AppConstants.fontLg,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
          ),
        ),

        const SizedBox(height: AppConstants.spacingSmd),

        Container(
          padding: const EdgeInsets.all(AppConstants.cardPadding),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppConstants.cardRadius),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildStatusHeader(),

              _divider(),

              // SERVICE ITEMS
              if (order.serviceItems.isNotEmpty) ...[
                _buildItemGroup(
                  title: 'SERVICE & LABOR',
                  icon: Icons.build_outlined,
                  items: order.serviceItems,
                ),

                _divider(),
              ],

              // SPARE PARTS
              if (order.partItems.isNotEmpty) ...[
                _buildItemGroup(
                  title: 'SPARE PARTS',
                  icon: Icons.inventory_2_outlined,
                  items: order.partItems,
                ),

                _divider(),
              ],

              // OTHER ITEMS
              if (order.otherItems.isNotEmpty) ...[
                _buildItemGroup(
                  title: 'OTHER ITEMS',
                  icon: Icons.list_alt_outlined,
                  items: order.otherItems,
                ),

                _divider(),
              ],

              // EMPTY ITEM STATE
              if (!order.hasItems) ...[
                const Text(
                  'No detailed service items available.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppConstants.fontSm,
                    height: 1.6,
                  ),
                ),

                const SizedBox(height: AppConstants.spacingMd),
              ],

              _buildEstimatedTotal(),

              const SizedBox(height: AppConstants.spacingMd),

              _buildInformationRow(
                icon: Icons.calendar_today_outlined,
                label: 'Estimated Completion',
                value: order.estimatedCompletionAt == null
                    ? 'Not scheduled yet'
                    : _date(order.estimatedCompletionAt!),
              ),

              if (order.estimateApprovedAt != null) ...[
                const SizedBox(height: AppConstants.spacingMd),

                _buildInformationRow(
                  icon: Icons.check_circle_outline_rounded,
                  label: 'Approved At',
                  value: _date(order.estimateApprovedAt!),
                ),
              ],

              if (order.finalTotal != null) ...[
                const SizedBox(height: AppConstants.spacingMd),

                _buildFinalTotal(),
              ],

              if (order.needsEstimateApproval) ...[
                _divider(),

                _buildApprovalNotice(),

                const SizedBox(height: AppConstants.spacingMd),

                _buildActionButtons(),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // ========================================
  // STATUS HEADER
  // ========================================

  Widget _buildStatusHeader() {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: _statusColor.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(AppConstants.iconRadius),
          ),
          child: Icon(
            order.isEstimateApproved
                ? Icons.check_circle_outline_rounded
                : order.isEstimateRejected
                ? Icons.cancel_outlined
                : Icons.receipt_long_outlined,
            color: _statusColor,
            size: 24,
          ),
        ),

        const SizedBox(width: AppConstants.spacingSmd),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _statusTitle,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppConstants.fontMd,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: AppConstants.spacingXs),

              Text(
                _statusDescription,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppConstants.fontXs,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ========================================
  // ITEM GROUP
  // ========================================

  Widget _buildItemGroup({
    required String title,
    required IconData icon,
    required List<ServiceOrderItemModel> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(icon, color: AppColors.textSecondary, size: 17),

            const SizedBox(width: AppConstants.spacingSm),

            Text(
              title,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppConstants.fontXs,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),

        const SizedBox(height: AppConstants.spacingMd),

        for (int index = 0; index < items.length; index++) ...[
          _buildItem(items[index]),

          if (index < items.length - 1)
            const SizedBox(height: AppConstants.spacingMd),
        ],
      ],
    );
  }

  // ========================================
  // ITEM ROW
  // ========================================

  Widget _buildItem(ServiceOrderItemModel item) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 6,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppConstants.fontSm,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: AppConstants.spacingXs),

              Text(
                '${item.quantity} × '
                '${_currency(item.unitPrice)}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppConstants.fontXs,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: AppConstants.spacingSm),

        Flexible(
          flex: 4,
          child: Text(
            _currency(item.subtotal),
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppConstants.fontSm,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // ========================================
  // ESTIMATED TOTAL
  // ========================================

  Widget _buildEstimatedTotal() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Estimated Total',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontSm,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: AppConstants.spacingSm),

          Text(
            order.estimatedTotal == null
                ? 'Not available'
                : _currency(order.estimatedTotal!),
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 26,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),

          const SizedBox(height: AppConstants.spacingXs),

          const Text(
            'Estimated service cost',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontXs,
            ),
          ),
        ],
      ),
    );
  }

  // ========================================
  // INFORMATION ROW
  // ========================================

  Widget _buildInformationRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textSecondary, size: 22),

        const SizedBox(width: AppConstants.spacingSmd),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppConstants.fontXs,
                ),
              ),

              const SizedBox(height: AppConstants.spacingXs),

              Text(
                value,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppConstants.fontSm,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ========================================
  // FINAL TOTAL
  // ========================================

  Widget _buildFinalTotal() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.successSoft,
        borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Final Total',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppConstants.fontSm,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          Flexible(
            child: Text(
              _currency(order.finalTotal!),
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: AppColors.success,
                fontSize: AppConstants.fontXl,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ========================================
  // APPROVAL NOTICE
  // ========================================

  Widget _buildApprovalNotice() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingSmd),
      decoration: BoxDecoration(
        color: AppColors.softSurface,
        borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: AppColors.textSecondary,
            size: 22,
          ),

          SizedBox(width: AppConstants.spacingSm),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Before approving',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppConstants.fontSm,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                SizedBox(height: AppConstants.spacingXs),

                Text(
                  'Review the service items, inspection '
                  'report, and estimated cost before '
                  'confirming your decision.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppConstants.fontXs,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ========================================
  // ACTION BUTTONS
  // ========================================

  Widget _buildActionButtons() {
    if (isSubmitting) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AppConstants.spacingSm),
          child: CircularProgressIndicator(
            color: AppColors.primary,
            strokeWidth: 3,
          ),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: TextButton.icon(
            onPressed: actionsEnabled ? onReject : null,
            style: TextButton.styleFrom(
              backgroundColor: AppColors.errorSoft,
              foregroundColor: AppColors.error,
              minimumSize: const Size(0, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
              ),
            ),
            icon: const Icon(Icons.close_rounded, size: 18),
            label: const Text('Reject'),
          ),
        ),

        const SizedBox(width: AppConstants.spacingSmd),

        Expanded(
          child: ElevatedButton.icon(
            onPressed: !actionsEnabled || order.estimatedTotal == null
                ? null
                : onApprove,
            style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44)),
            icon: const Icon(Icons.check_rounded, size: 18),
            label: const Text('Approve'),
          ),
        ),
      ],
    );
  }

  Widget _divider() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppConstants.spacingMd),
      child: Divider(height: 1, color: AppColors.subtleBorder),
    );
  }
}
