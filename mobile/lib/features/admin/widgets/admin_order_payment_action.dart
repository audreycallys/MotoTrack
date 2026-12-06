import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';
import '../../../core/utils/currency_formatter.dart';

import '../../auth/pages/login_page.dart';
import '../../auth/services/auth_service.dart';

import '../models/admin_payment_model.dart';
import '../models/admin_service_order_model.dart';

import '../services/admin_payment_service.dart';
import '../services/admin_service_order_service.dart';

import '../pages/admin_cash_payment_page.dart';

class AdminOrderPaymentAction extends StatefulWidget {
  final AdminServiceOrderModel serviceOrder;
  final Future<void> Function() onChanged;
  final ValueChanged<bool> onProcessingChanged;

  final bool isProcessing;
  final bool isOrderVerified;

  const AdminOrderPaymentAction({
    super.key,
    required this.serviceOrder,
    required this.onChanged,
    required this.onProcessingChanged,
    this.isProcessing = false,
    this.isOrderVerified = true,
  });

  @override
  State<AdminOrderPaymentAction> createState() =>
      _AdminOrderPaymentActionState();
}

class _AdminOrderPaymentActionState extends State<AdminOrderPaymentAction> {
  List<AdminPaymentModel> _payments = [];

  bool _isLoading = true;
  bool _isLoadingRequest = false;
  bool _isProcessingAction = false;
  bool _isOpeningCashPayment = false;
  bool _isConfirming = false;
  bool _isRefreshingInformation = false;
  bool _needsPaymentRefresh = false;

  String? _errorMessage;

  bool get _isBusy =>
      widget.isProcessing ||
      _isLoadingRequest ||
      _isProcessingAction ||
      _isOpeningCashPayment ||
      _isConfirming ||
      _isRefreshingInformation;

  AdminPaymentModel? get _paidPayment {
    for (final payment in _payments) {
      if (payment.isPaid) {
        return payment;
      }
    }

    return null;
  }

  AdminPaymentModel? get _pendingPayment {
    for (final payment in _payments) {
      if (payment.isPending) {
        return payment;
      }
    }

    return null;
  }

  bool get _hasInvoice {
    final order = widget.serviceOrder.order;

    return order.invoiceNumber != null &&
        order.invoiceNumber!.trim().isNotEmpty &&
        order.invoiceIssuedAt != null;
  }

  bool get _hasValidFinalTotal {
    final total = widget.serviceOrder.order.finalTotal;

    return total != null && total.isFinite && total > 0;
  }

  bool get _hasMatchingPayment {
    final payment = _paidPayment;
    final total = widget.serviceOrder.order.finalTotal;

    if (payment == null ||
        total == null ||
        !total.isFinite ||
        !payment.amount.isFinite) {
      return false;
    }

    return (payment.amount * 100).round() == (total * 100).round();
  }

  @override
  void initState() {
    super.initState();

    _loadPayments();
  }

  @override
  void didUpdateWidget(covariant AdminOrderPaymentAction oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.serviceOrder != widget.serviceOrder) {
      if (_isLoadingRequest) {
        _needsPaymentRefresh = true;
      } else {
        _loadPayments();
      }
    }
  }

  // ========================================
  // LOAD ORDER PAYMENTS
  // ========================================

  Future<void> _loadPayments() async {
    if (!mounted) return;

    if (_isLoadingRequest) {
      _needsPaymentRefresh = true;
      return;
    }

    setState(() {
      _isLoadingRequest = true;
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      do {
        _needsPaymentRefresh = false;

        final payments = await AdminPaymentService.getOrderPayments(
          widget.serviceOrder.id,
        );

        if (!mounted) return;

        setState(() {
          _payments = payments;
        });
      } while (_needsPaymentRefresh && mounted);
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        await _handleSessionExpired();
        return;
      }

      setState(() {
        _errorMessage = error.message;
      });
    } catch (error) {
      if (!mounted) return;

      debugPrint('Order payment error: $error');

      setState(() {
        _errorMessage = 'Unable to verify payment information.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isLoadingRequest = false;
          _needsPaymentRefresh = false;
        });
      }
    }
  }

  // ========================================
  // OPEN CASH PAYMENT
  // ========================================

  Future<void> _openCashPayment() async {
    if (_isBusy ||
        _paidPayment != null ||
        _pendingPayment != null ||
        !_hasValidFinalTotal) {
      return;
    }

    setState(() {
      _isOpeningCashPayment = true;
    });

    try {
      await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => AdminCashPaymentPage(
            initialServiceOrderId: widget.serviceOrder.id,
          ),
        ),
      );

      if (!mounted) return;

      await _loadPayments();

      if (!mounted) return;

      await widget.onChanged();
    } finally {
      if (mounted) {
        setState(() {
          _isOpeningCashPayment = false;
        });
      }
    }
  }

  // ========================================
  // ISSUE INVOICE
  // ========================================

  Future<void> _issueInvoice() async {
    if (_isBusy ||
        !_hasMatchingPayment ||
        _hasInvoice ||
        widget.serviceOrder.order.status != 'completed') {
      return;
    }

    final confirmed = await _confirmAction(
      title: 'Issue Invoice?',
      description:
          'Confirm that the customer has completed '
          'the payment. The invoice will become '
          'available in the customer application.',
      confirmLabel: 'Issue Invoice',
      icon: Icons.receipt_long_outlined,
    );

    if (!confirmed || !mounted) return;

    await _executeAction(
      action: () =>
          AdminServiceOrderService.issueInvoice(widget.serviceOrder.id),
      successMessage: 'Invoice issued successfully.',
    );
  }

  // ========================================
  // HAND OVER VEHICLE
  // ========================================

  Future<void> _handOverVehicle() async {
    if (_isBusy ||
        !_hasMatchingPayment ||
        !_hasInvoice ||
        widget.serviceOrder.order.status != 'completed') {
      return;
    }

    final confirmed = await _confirmAction(
      title: 'Hand Over Vehicle?',
      description:
          'Confirm only after the motorcycle has '
          'been physically handed over to '
          '${widget.serviceOrder.customerName}. '
          'This will finalize the service order.',
      confirmLabel: 'Confirm Handover',
      icon: Icons.key_rounded,
    );

    if (!confirmed || !mounted) return;

    await _executeAction(
      action: () =>
          AdminServiceOrderService.handOverVehicle(widget.serviceOrder.id),
      successMessage: 'Vehicle handed over successfully.',
    );
  }

  // ========================================
  // CONFIRM ACTION
  // ========================================

  Future<bool> _confirmAction({
    required String title,
    required String description,
    required String confirmLabel,
    required IconData icon,
  }) async {
    if (_isBusy) return false;

    setState(() {
      _isConfirming = true;
    });

    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: AppColors.white,
            surfaceTintColor: Colors.transparent,
            scrollable: true,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.modalRadius),
            ),
            icon: Icon(icon, size: 40, color: AppColors.primary),
            title: Text(title, textAlign: TextAlign.center),
            content: Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppConstants.fontSm,
                height: 1.6,
              ),
            ),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext, false);
                },
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(dialogContext, true);
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(
                    100,
                    AppConstants.compactButtonHeight,
                  ),
                ),
                child: Text(confirmLabel),
              ),
            ],
          );
        },
      );

      return mounted && confirmed == true;
    } finally {
      if (mounted) {
        setState(() {
          _isConfirming = false;
        });
      }
    }
  }

  // ========================================
  // EXECUTE ACTION
  // ========================================

  Future<void> _executeAction({
    required Future<void> Function() action,
    required String successMessage,
  }) async {
    if (_isBusy ||
        !mounted ||
        !widget.isOrderVerified ||
        _errorMessage != null) {
      return;
    }

    setState(() {
      _isProcessingAction = true;
    });

    widget.onProcessingChanged(true);

    try {
      await action();

      if (!mounted) return;

      _showMessage(successMessage);

      await widget.onChanged();

      if (!mounted) return;

      await _loadPayments();
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        await _handleSessionExpired();
        return;
      }

      _showMessage(error.message, isError: true);

      await widget.onChanged();

      if (!mounted) return;

      await _loadPayments();
    } catch (error) {
      if (!mounted) return;

      debugPrint('Payment action error: $error');

      _showMessage(
        'Unable to confirm the operation. '
        'Please check the latest order status.',
        isError: true,
      );

      await widget.onChanged();

      if (!mounted) return;

      await _loadPayments();
    } finally {
      if (mounted) {
        setState(() {
          _isProcessingAction = false;
        });

        widget.onProcessingChanged(false);
      }
    }
  }

  // ========================================
  // SESSION MANAGEMENT
  // ========================================

  Future<void> _handleSessionExpired() async {
    await AuthService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
      ),
    );
  }

  // ========================================
  // REFRESH ORDER AND PAYMENT
  // ========================================

  Future<void> _refreshInformation() async {
    if (_isBusy || !mounted) return;

    setState(() {
      _isRefreshingInformation = true;
    });

    try {
      await widget.onChanged();

      if (!mounted) return;

      await _loadPayments();
    } finally {
      if (mounted) {
        setState(() {
          _isRefreshingInformation = false;
        });
      }
    }
  }

  // ========================================
  // BUILD
  // ========================================

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.subtleBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.screenPadding,
            AppConstants.spacingSmd,
            AppConstants.screenPadding,
            AppConstants.spacingMd,
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.maxContentWidth,
              ),
              child: _buildContent(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    final order = widget.serviceOrder.order;

    // ========================================
    // ALREADY HANDED OVER
    // ========================================

    if (order.status == 'handed_over') {
      return _buildInformation(
        title: 'Vehicle Handed Over',
        description: 'This service order has been finalized.',
        icon: Icons.check_circle_outline_rounded,
        color: AppColors.success,
      );
    }

    if (!widget.isOrderVerified && !widget.isProcessing) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildInformation(
            title: 'Order Verification Required',
            description:
                'Refresh the service order before '
                'continuing with payment or handover.',
            icon: Icons.warning_amber_rounded,
            color: AppColors.warning,
          ),

          const SizedBox(height: AppConstants.spacingSm),

          OutlinedButton.icon(
            onPressed: _isBusy ? null : _refreshInformation,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Refresh Order'),
          ),
        ],
      );
    }

    // ========================================
    // LOADING
    // ========================================

    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppConstants.spacingMd),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
            SizedBox(width: AppConstants.spacingSmd),
            Flexible(
              child: Text(
                'Checking payment status...',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppConstants.fontSm,
                ),
              ),
            ),
          ],
        ),
      );
    }

    // ========================================
    // ERROR
    // ========================================

    if (_errorMessage != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildInformation(
            title: 'Unable to Verify Payment',
            description: _errorMessage!,
            icon: Icons.error_outline_rounded,
            color: AppColors.error,
          ),
          const SizedBox(height: AppConstants.spacingSm),
          OutlinedButton.icon(
            onPressed: _isBusy ? null : _refreshInformation,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try Again'),
          ),
        ],
      );
    }

    // ========================================
    // INVALID FINAL TOTAL
    // ========================================

    if (!_hasValidFinalTotal) {
      return _buildInformation(
        title: 'Invalid Final Service Cost',
        description:
            'This order does not have a valid '
            'positive final total.',
        icon: Icons.error_outline_rounded,
        color: AppColors.error,
      );
    }

    // ========================================
    // PAID
    // ========================================

    if (_paidPayment != null) {
      if (!_hasMatchingPayment) {
        return _buildInformation(
          title: 'Payment Amount Mismatch',
          description:
              'The paid amount does not match '
              'the final service cost.',
          icon: Icons.warning_amber_rounded,
          color: AppColors.error,
        );
      }

      if (_pendingPayment != null) {
        return _buildInformation(
          title: 'Payment Review Required',
          description:
              'This order has both paid and pending '
              'payments. Verify the payment records '
              'before proceeding.',
          icon: Icons.warning_amber_rounded,
          color: AppColors.warning,
        );
      }

      if (!_hasInvoice) {
        return _buildAction(
          title: 'Issue Invoice',
          description:
              'Payment received. Issue the invoice '
              'for the customer.',
          icon: Icons.receipt_long_outlined,
          onPressed: _issueInvoice,
          statusLabel: 'Paid',
          statusColor: AppColors.success,
        );
      }

      return _buildAction(
        title: 'Hand Over Vehicle',
        description:
            'Invoice ${order.invoiceNumber} has '
            'been issued. Confirm vehicle handover.',
        icon: Icons.key_rounded,
        onPressed: _handOverVehicle,
        statusLabel: 'Invoice Issued',
        statusColor: AppColors.success,
      );
    }

    // ========================================
    // PENDING PAYMENT
    // ========================================

    if (_pendingPayment != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildInformation(
            title: 'Waiting for Payment',
            description:
                'An online payment is still pending. '
                'Cash payment and invoice issuance '
                'are temporarily unavailable.',
            icon: Icons.hourglass_top_rounded,
            color: const Color(0xFFB45309),
          ),
          const SizedBox(height: AppConstants.spacingSm),
          OutlinedButton.icon(
            onPressed: _isBusy ? null : _refreshInformation,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Refresh Payment Status'),
          ),
        ],
      );
    }

    // ========================================
    // UNPAID
    // ========================================

    return _buildAction(
      title: 'Record Cash Payment',
      description:
          'Record cash after receiving the full '
          'payment from the customer.',
      icon: Icons.payments_outlined,
      onPressed: _openCashPayment,
      statusLabel: 'Unpaid',
      statusColor: AppColors.error,
    );
  }

  // ========================================
  // ACTION BUTTON
  // ========================================

  Widget _buildAction({
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onPressed,
    required String statusLabel,
    required Color statusColor,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Final Total',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: AppConstants.fontXs,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingXs),
                  Text(
                    CurrencyFormatter.format(
                      widget.serviceOrder.order.finalTotal,
                    ),
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: AppConstants.fontXl,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spacingSmd,
                vertical: AppConstants.spacingSm,
              ),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppConstants.pillRadius),
              ),
              child: Text(
                statusLabel,
                style: TextStyle(
                  color: statusColor,
                  fontSize: AppConstants.fontXs,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spacingSm),
        Text(
          description,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppConstants.fontXs,
            height: 1.5,
          ),
        ),
        const SizedBox(height: AppConstants.spacingSmd),
        ElevatedButton(
          onPressed: _isBusy || !widget.isOrderVerified || _errorMessage != null
              ? null
              : onPressed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_isBusy)
                const SizedBox(
                  width: 19,
                  height: 19,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.white,
                  ),
                )
              else
                Icon(icon, size: 21),
              const SizedBox(width: AppConstants.spacingSm),
              Flexible(
                child: Text(
                  _isBusy ? 'Please wait...' : title,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ========================================
  // STATUS INFORMATION
  // ========================================

  Widget _buildInformation({
    required String title,
    required String description,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppConstants.inputRadius),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: AppConstants.spacingSmd),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontSize: AppConstants.fontSm,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingXs),
                Text(
                  description,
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
      ),
    );
  }
}
