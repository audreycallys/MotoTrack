import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';

import '../../auth/pages/login_page.dart';
import '../../auth/services/auth_service.dart';

import '../../service_orders/models/service_order_model.dart';

import '../models/payment_model.dart';
import '../services/payment_service.dart';
import '../pages/invoice_preview_page.dart';

class PaymentSection extends StatefulWidget {
  final ServiceOrderModel order;
  final Future<void> Function() onRefreshOrder;

  const PaymentSection({
    super.key,
    required this.order,
    required this.onRefreshOrder,
  });

  @override
  State<PaymentSection> createState() => _PaymentSectionState();
}

class _PaymentSectionState extends State<PaymentSection>
    with WidgetsBindingObserver {
  List<PaymentModel> _payments = [];

  bool _isLoading = true;
  bool _isRefreshing = false;
  bool _isCreatingPayment = false;

  String? _errorMessage;

  String _selectedMethod = 'xendit';

  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  // ========================================
  // PAYMENT GETTERS
  // ========================================

  PaymentModel? get _paidPayment {
    for (final payment in _payments) {
      if (payment.isPaid) {
        return payment;
      }
    }

    return null;
  }

  PaymentModel? get _pendingPayment {
    for (final payment in _payments) {
      if (payment.isPending) {
        return payment;
      }
    }

    return null;
  }

  PaymentModel? get _latestPayment {
    if (_payments.isEmpty) return null;

    return _payments.first;
  }

  bool get _isPaid => _paidPayment != null;

  bool get _isPending => _pendingPayment != null;

  bool get _isBusy => _isLoading || _isRefreshing || _isCreatingPayment;

  bool get _canCreatePayment {
    return widget.order.isCompleted &&
        widget.order.finalTotal != null &&
        widget.order.finalTotal! > 0 &&
        !_isPaid &&
        !_isPending &&
        !_isBusy &&
        _errorMessage == null;
  }

  bool get _hasInvoice {
    return widget.order.invoiceNumber != null &&
        widget.order.invoiceNumber!.trim().isNotEmpty &&
        widget.order.invoiceIssuedAt != null;
  }

  // ========================================
  // LIFECYCLE
  // ========================================

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _loadPayments();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    super.dispose();
  }

  @override
  void didUpdateWidget(covariant PaymentSection oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.order.id != widget.order.id) {
      _payments = [];
      _loadPayments();
      return;
    }

    if (oldWidget.order.status != widget.order.status ||
        oldWidget.order.invoiceNumber != widget.order.invoiceNumber) {
      _loadPayments(showLoading: false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_isBusy && _isPending) {
      _refreshAll();
    }
  }

  // ========================================
  // LOAD PAYMENT DATA
  // ========================================

  Future<void> _loadPayments({bool showLoading = true}) async {
    if (_isRefreshing) return;

    setState(() {
      _isRefreshing = true;

      if (showLoading) {
        _isLoading = true;
      }
    });

    try {
      final payments = await PaymentService.getPaymentsByServiceOrder(
        widget.order.id,
      );

      if (!mounted) return;

      setState(() {
        _payments = payments;
        _errorMessage = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        await _handleExpiredSession();
        return;
      }

      setState(() {
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Unable to load payment information.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isRefreshing = false;
        });
      }
    }
  }

  Future<void> _refreshAll() async {
    if (_isBusy) return;

    await _loadPayments(showLoading: false);

    if (!mounted) return;

    await widget.onRefreshOrder();
  }

  Future<void> _handleExpiredSession() async {
    try {
      await AuthService.logout();

      if (!mounted) return;

      Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (_) => false,
      );
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Your session has expired. Please sign in again.';
      });
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),

        backgroundColor: isError ? AppColors.error : AppColors.success,
      ),
    );
  }

  // ========================================
  // PAYMENT CONFIRMATION
  // ========================================

  Future<void> _confirmPayment() async {
    if (!_canCreatePayment) return;

    if (_selectedMethod == 'cash') {
      await _showCashInformation();
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.white,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.modalRadius),
          ),

          icon: const Icon(
            Icons.account_balance_wallet_outlined,
            size: 42,
            color: AppColors.primary,
          ),

          title: const Text('Confirm Payment', textAlign: TextAlign.center),

          content: Text(
            'Continue to Xendit to complete your '
            'payment of '
            '${_currencyFormat.format(widget.order.finalTotal)}?',
            textAlign: TextAlign.center,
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

              style: ElevatedButton.styleFrom(minimumSize: const Size(100, 40)),

              child: const Text('Continue'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    await _createPayment();
  }

  // ========================================
  // CREATE XENDIT PAYMENT
  // ========================================

  Future<void> _createPayment() async {
    if (!_canCreatePayment) return;

    setState(() {
      _isCreatingPayment = true;
    });

    PaymentModel? createdPayment;

    try {
      final payment = await PaymentService.createXenditPayment(
        serviceOrderId: widget.order.id,
      );

      if (!mounted) return;

      createdPayment = payment;

      setState(() {
        _payments = [
          payment,
          ..._payments.where((item) => item.id != payment.id),
        ];

        _errorMessage = null;
      });

      _showMessage('Payment checkout is ready.');
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        await _handleExpiredSession();
        return;
      }

      _showMessage(error.message, isError: true);

      await _loadPayments(showLoading: false);
    } catch (_) {
      if (!mounted) return;

      _showMessage(
        'Unable to create payment. '
        'Please check the latest payment status.',
        isError: true,
      );

      await _loadPayments(showLoading: false);
    } finally {
      if (mounted) {
        setState(() {
          _isCreatingPayment = false;
        });
      }
    }

    if (!mounted) return;

    if (createdPayment != null &&
        createdPayment.isPending &&
        createdPayment.hasPaymentUrl) {
      await _openCheckout(createdPayment);
    }
  }

  // ========================================
  // OPEN XENDIT CHECKOUT
  // ========================================

  Future<void> _openCheckout(PaymentModel payment) async {
    if (!payment.isPending || !payment.isXendit || !payment.hasPaymentUrl) {
      _showMessage('Payment checkout is not available.', isError: true);

      return;
    }

    final uri = Uri.tryParse(payment.paymentUrl!);

    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      _showMessage('Invalid payment URL.', isError: true);

      return;
    }

    try {
      final opened = await launchUrl(
        uri,

        mode: LaunchMode.externalApplication,

        webOnlyWindowName: '_blank',
      );

      if (!mounted) return;

      if (!opened) {
        _showMessage(
          'Unable to open checkout. '
          'Use Continue Payment to try again.',
          isError: true,
        );

        return;
      }

      _showMessage(
        'After payment, return to MotoTrack '
        'and refresh your payment status.',
      );
    } catch (_) {
      _showMessage(
        'Unable to open payment checkout. '
        'Please try Continue Payment.',
        isError: true,
      );
    }
  }

  // ========================================
  // CASH PAYMENT INFORMATION
  // ========================================

  Future<void> _showCashInformation() async {
    await showDialog<void>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.white,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.modalRadius),
          ),

          icon: const Icon(
            Icons.payments_outlined,
            size: 44,
            color: AppColors.primary,
          ),

          title: const Text('Cash Payment', textAlign: TextAlign.center),

          content: Text(
            'Please pay '
            '${_currencyFormat.format(widget.order.finalTotal)} '
            'directly at the workshop. '
            'Your payment will be confirmed '
            'by the workshop administrator.',

            textAlign: TextAlign.center,
          ),

          actionsAlignment: MainAxisAlignment.center,

          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },

              style: ElevatedButton.styleFrom(minimumSize: const Size(120, 44)),

              child: const Text('Understood'),
            ),
          ],
        );
      },
    );
  }

  // ========================================
  // OPEN INVOICE
  // ========================================

  void _openInvoice() {
    if (!_hasInvoice) return;

    Navigator.push(
      context,

      MaterialPageRoute(
        builder: (_) => InvoicePreviewPage(
          serviceOrderId: widget.order.id,
          invoiceNumber: widget.order.invoiceNumber,
        ),
      ),
    );
  }

  // ========================================
  // MAIN UI
  // ========================================

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        _buildSectionTitle('Payment'),

        const SizedBox(height: AppConstants.spacingSmd),

        _buildCard(child: _buildPaymentContent()),

        const SizedBox(height: AppConstants.sectionSpacing),

        _buildSectionTitle('Invoice'),

        const SizedBox(height: AppConstants.spacingSmd),

        _buildInvoiceCard(),
      ],
    );
  }

  Widget _buildPaymentContent() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(24),

        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (_errorMessage != null) {
      return _buildPaymentError();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        _buildStatusHeader(),

        const SizedBox(height: AppConstants.spacingMd),

        _buildAmount(),

        if (_isPaid) ...[
          const SizedBox(height: AppConstants.spacingMd),

          _buildPaidInformation(_paidPayment!),
        ] else if (_isPending) ...[
          const SizedBox(height: AppConstants.spacingMd),

          _buildPendingInformation(_pendingPayment!),
        ] else if (widget.order.isCompleted) ...[
          const SizedBox(height: AppConstants.spacingMd),

          _buildPaymentMethods(),

          const SizedBox(height: AppConstants.spacingMd),

          _buildPayButton(),
        ] else ...[
          const SizedBox(height: AppConstants.spacingMd),

          const Text(
            'Payment information is not available.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontSm,
            ),
          ),
        ],

        const SizedBox(height: AppConstants.spacingSmd),

        _buildRefreshButton(),
      ],
    );
  }

  // ========================================
  // PAYMENT STATUS HEADER
  // ========================================

  Widget _buildStatusHeader() {
    String title;
    String subtitle;

    Color color;
    IconData icon;

    if (_isPaid) {
      title = 'Payment Successful';
      subtitle = 'Your service has been paid.';

      color = AppColors.success;
      icon = Icons.check_circle_outline_rounded;
    } else if (_isPending) {
      title = 'Payment Pending';
      subtitle = 'Awaiting payment confirmation.';

      color = const Color(0xFFB45309);
      icon = Icons.schedule_rounded;
    } else if (_latestPayment?.isExpired == true) {
      title = 'Payment Expired';
      subtitle = 'You can start a new payment.';

      color = AppColors.error;
      icon = Icons.timer_off_outlined;
    } else if (_latestPayment?.isFailed == true) {
      title = 'Payment Failed';
      subtitle = 'Please try another payment.';

      color = AppColors.error;
      icon = Icons.error_outline_rounded;
    } else if (_latestPayment?.isCancelled == true) {
      title = 'Payment Cancelled';
      subtitle = 'Your previous payment was cancelled.';

      color = AppColors.error;
      icon = Icons.cancel_outlined;
    } else {
      title = widget.order.isCompleted
          ? 'Payment Required'
          : 'Payment Information';

      subtitle = widget.order.isCompleted
          ? 'Complete your service payment.'
          : 'View your service payment status.';

      color = AppColors.primary;
      icon = Icons.account_balance_wallet_outlined;
    }

    return Row(
      children: [
        Container(
          width: 44,
          height: 44,

          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),

            borderRadius: BorderRadius.circular(AppConstants.iconRadius),
          ),

          child: Icon(icon, color: color, size: 24),
        ),

        const SizedBox(width: AppConstants.spacingSmd),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                title,

                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppConstants.fontMd,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: AppConstants.spacingXs),

              Text(
                subtitle,

                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppConstants.fontXs,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ========================================
  // PAYMENT AMOUNT
  // ========================================

  Widget _buildAmount() {
    final amount =
        _paidPayment?.amount ??
        _pendingPayment?.amount ??
        widget.order.finalTotal;

    final color = _isPaid ? AppColors.success : AppColors.primary;

    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),

      decoration: BoxDecoration(
        color: _isPaid ? AppColors.successSoft : AppColors.primarySoft,

        borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            _isPaid ? 'Amount Paid' : 'Total Payment',

            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontSm,
            ),
          ),

          const SizedBox(height: AppConstants.spacingSm),

          Text(
            amount == null ? 'Not available' : _currencyFormat.format(amount),

            style: TextStyle(
              color: color,
              fontSize: 26,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }

  // ========================================
  // PAYMENT METHODS
  // ========================================

  Widget _buildPaymentMethods() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        const Text(
          'Payment Method',

          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: AppConstants.fontSm,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: AppConstants.spacingSmd),

        _buildMethodOption(
          value: 'xendit',
          icon: Icons.credit_card_rounded,
          title: 'Online Payment',
          subtitle: 'Secure payment via Xendit',
        ),

        const SizedBox(height: AppConstants.spacingSmd),

        _buildMethodOption(
          value: 'cash',
          icon: Icons.payments_outlined,
          title: 'Cash Payment',
          subtitle: 'Pay directly at the workshop',
        ),
      ],
    );
  }

  Widget _buildMethodOption({
    required String value,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final selected = _selectedMethod == value;

    final color = selected ? AppColors.primary : AppColors.textSecondary;

    return Material(
      color: selected
          ? AppColors.primarySoft.withValues(alpha: 0.4)
          : AppColors.white,

      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.subtleBorder,
        ),

        borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
      ),

      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: _isBusy
            ? null
            : () {
                setState(() {
                  _selectedMethod = value;
                });
              },

        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingSmd),

          child: Row(
            children: [
              Icon(icon, color: color, size: 27),

              const SizedBox(width: AppConstants.spacingSmd),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      title,

                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppConstants.fontSm,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingXs),

                    Text(
                      subtitle,

                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppConstants.fontXs,
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,

                color: color,
                size: 21,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ========================================
  // PAY BUTTON
  // ========================================

  Widget _buildPayButton() {
    return ElevatedButton.icon(
      onPressed: _canCreatePayment ? _confirmPayment : null,

      icon: _isCreatingPayment
          ? const SizedBox(
              width: 18,
              height: 18,

              child: CircularProgressIndicator(
                color: AppColors.white,
                strokeWidth: 2,
              ),
            )
          : Icon(
              _selectedMethod == 'cash'
                  ? Icons.payments_outlined
                  : Icons.lock_outline_rounded,

              size: 20,
            ),

      label: Text(
        _isCreatingPayment
            ? 'Preparing Payment...'
            : _selectedMethod == 'cash'
            ? 'Cash Payment Instructions'
            : 'Pay Now',
      ),
    );
  }

  // ========================================
  // PAID INFORMATION
  // ========================================

  Widget _buildPaidInformation(PaymentModel payment) {
    return Column(
      children: [
        _buildInfoRow('Payment ID', '#${payment.id}'),

        const SizedBox(height: AppConstants.spacingSmd),

        _buildInfoRow('Payment Method', payment.methodLabel),

        const SizedBox(height: AppConstants.spacingSmd),

        _buildInfoRow('Payment Status', 'Paid', valueColor: AppColors.success),

        if (payment.paidAt != null) ...[
          const SizedBox(height: AppConstants.spacingSmd),

          _buildInfoRow(
            'Paid At',

            DateFormat('dd MMM yyyy, HH:mm').format(payment.paidAt!.toLocal()),
          ),
        ],
      ],
    );
  }

  // ========================================
  // PENDING INFORMATION
  // ========================================

  Widget _buildPendingInformation(PaymentModel payment) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        _buildInfoRow('Payment ID', '#${payment.id}'),

        const SizedBox(height: AppConstants.spacingSmd),

        _buildInfoRow('Payment Method', payment.methodLabel),

        const SizedBox(height: AppConstants.spacingMd),

        if (payment.isXendit && payment.hasPaymentUrl)
          ElevatedButton.icon(
            onPressed: _isBusy ? null : () => _openCheckout(payment),

            icon: const Icon(Icons.open_in_new_rounded, size: 19),

            label: const Text('Continue Payment'),
          )
        else
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingSmd),

            decoration: BoxDecoration(
              color: AppColors.warningSoft,

              borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
            ),

            child: const Text(
              'Payment confirmation is pending. '
              'Refresh your payment status or contact '
              'the workshop if this issue continues.',

              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppConstants.fontSm,
                height: 1.6,
              ),
            ),
          ),
      ],
    );
  }

  // ========================================
  // REFRESH PAYMENT STATUS
  // ========================================

  Widget _buildRefreshButton() {
    return TextButton.icon(
      onPressed: _isBusy ? null : _refreshAll,

      icon: _isRefreshing
          ? const SizedBox(
              width: 16,
              height: 16,

              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            )
          : const Icon(Icons.refresh_rounded, size: 20),

      label: const Text('Refresh Payment Status'),
    );
  }

  // ========================================
  // INVOICE CARD
  // ========================================

  Widget _buildInvoiceCard() {
    final available = _hasInvoice;

    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,

                decoration: BoxDecoration(
                  color: available
                      ? AppColors.primarySoft
                      : AppColors.softSurface,

                  borderRadius: BorderRadius.circular(AppConstants.iconRadius),
                ),

                child: Icon(
                  Icons.receipt_long_outlined,

                  color: available
                      ? AppColors.primary
                      : AppColors.textSecondary,

                  size: 25,
                ),
              ),

              const SizedBox(width: AppConstants.spacingSmd),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      available ? 'Service Invoice' : 'Invoice not available',

                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppConstants.fontMd,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingXs),

                    Text(
                      available
                          ? widget.order.invoiceNumber!
                          : _isPaid
                          ? 'Awaiting invoice issuance '
                                'by the workshop.'
                          : 'Your invoice will be '
                                'available once issued '
                                'by the workshop.',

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

          if (available) ...[
            const SizedBox(height: AppConstants.spacingMd),

            if (widget.order.invoiceIssuedAt != null)
              _buildInfoRow(
                'Issued At',

                DateFormat(
                  'dd MMM yyyy, HH:mm',
                ).format(widget.order.invoiceIssuedAt!.toLocal()),
              ),

            const SizedBox(height: AppConstants.spacingMd),

            OutlinedButton.icon(
              onPressed: _openInvoice,

              icon: const Icon(Icons.picture_as_pdf_outlined, size: 20),

              label: const Text('View Invoice PDF'),
            ),
          ],
        ],
      ),
    );
  }

  // ========================================
  // ERROR STATE
  // ========================================

  Widget _buildPaymentError() {
    return Column(
      children: [
        const Icon(
          Icons.cloud_off_rounded,
          color: AppColors.textSecondary,
          size: 35,
        ),

        const SizedBox(height: AppConstants.spacingSmd),

        Text(
          _errorMessage ?? 'Unable to load payments.',

          textAlign: TextAlign.center,

          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppConstants.fontSm,
          ),
        ),

        TextButton.icon(
          onPressed: _isBusy ? null : _refreshAll,

          icon: const Icon(Icons.refresh_rounded),

          label: const Text('Try Again'),
        ),
      ],
    );
  }

  // ========================================
  // REUSABLE UI
  // ========================================

  Widget _buildSectionTitle(String title) {
    return Text(
      title,

      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: AppConstants.fontLg,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),

      decoration: BoxDecoration(
        color: AppColors.white,

        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
      ),

      child: child,
    );
  }

  Widget _buildInfoRow(
    String label,
    String value, {
    Color valueColor = AppColors.textPrimary,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Expanded(
          child: Text(
            label,

            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontSm,
            ),
          ),
        ),

        const SizedBox(width: AppConstants.spacingSm),

        Flexible(
          child: Text(
            value,

            textAlign: TextAlign.end,

            style: TextStyle(
              color: valueColor,
              fontSize: AppConstants.fontSm,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
