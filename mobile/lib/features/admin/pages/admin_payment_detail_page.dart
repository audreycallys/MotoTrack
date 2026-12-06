import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';

import '../../auth/pages/login_page.dart';
import '../../auth/services/auth_service.dart';

import '../models/admin_payment_model.dart';
import '../services/admin_payment_service.dart';
import '../widgets/admin_payment_card.dart';

import 'admin_order_detail_page.dart';

class AdminPaymentDetailPage extends StatefulWidget {
  final AdminPaymentModel payment;

  const AdminPaymentDetailPage({super.key, required this.payment});

  @override
  State<AdminPaymentDetailPage> createState() => _AdminPaymentDetailPageState();
}

class _AdminPaymentDetailPageState extends State<AdminPaymentDetailPage> {
  late AdminPaymentModel _payment;

  bool _isLoading = false;
  bool _isOpeningOrder = false;

  final _currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _payment = widget.payment;
    _refreshPayment();
  }

  // ========================================
  // REFRESH PAYMENT
  // ========================================

  Future<void> _refreshPayment() async {
    if (_isLoading || !mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final payment = await AdminPaymentService.getPaymentById(_payment.id);

      if (!mounted) return;

      if (payment == null) {
        _showError('Payment not found.');
        return;
      }

      setState(() {
        _payment = payment;
      });
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        await _handleSessionExpired();
        return;
      }

      _showError(error.message);
    } catch (error) {
      if (!mounted) return;

      debugPrint('Payment detail error: $error');

      _showError('Unable to refresh payment information.');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ========================================
  // OPEN RELATED SERVICE ORDER
  // ========================================

  Future<void> _openServiceOrder() async {
    if (_isOpeningOrder || _isLoading) return;

    setState(() {
      _isOpeningOrder = true;
    });

    try {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              AdminOrderDetailPage(orderId: _payment.serviceOrderId),
        ),
      );

      if (!mounted) return;

      await _refreshPayment();
    } finally {
      if (mounted) {
        setState(() {
          _isOpeningOrder = false;
        });
      }
    }
  }

  Future<void> _handleSessionExpired() async {
    await AuthService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '-';

    final wib = date.toUtc().add(const Duration(hours: 7));

    return '${DateFormat('dd MMM yyyy, HH:mm').format(wib)} WIB';
  }

  String _displayText(String? value) {
    if (value == null || value.trim().isEmpty) {
      return '-';
    }

    return value;
  }

  // ========================================
  // PAGE UI
  // ========================================

  @override
  Widget build(BuildContext context) {
    final customer = _payment.customer;
    final vehicle = _payment.vehicle;

    return Scaffold(
      backgroundColor: AppColors.dashboardBackground,
      appBar: AppBar(
        title: Text('Payment #${_payment.id}'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _isLoading ? null : _refreshPayment,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (_isLoading)
              const LinearProgressIndicator(
                minHeight: 2,
                color: AppColors.primary,
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshPayment,
                color: AppColors.primary,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppConstants.screenPadding),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppConstants.maxContentWidth,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildPaymentSummary(),
                          const SizedBox(height: AppConstants.spacingMd),
                          _buildSection(
                            title: 'Transaction Information',
                            icon: Icons.receipt_long_outlined,
                            children: [
                              _buildInformation(
                                'Payment ID',
                                '#${_payment.id}',
                              ),
                              _buildInformation(
                                'Service Order',
                                '#${_payment.serviceOrderId}',
                              ),
                              _buildInformation(
                                'Payment Method',
                                _payment.methodLabel,
                              ),
                              _buildInformation(
                                'Payment Status',
                                _payment.statusLabel,
                              ),
                              _buildInformation(
                                'Created At',
                                _formatDate(_payment.createdAt),
                              ),
                              _buildInformation(
                                'Paid At',
                                _formatDate(_payment.paidAt),
                              ),
                              if (_payment.isXendit)
                                _buildInformation(
                                  'Payment Reference',
                                  _displayText(_payment.externalId),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppConstants.spacingMd),
                          _buildSection(
                            title: 'Customer Information',
                            icon: Icons.person_outline_rounded,
                            children: [
                              _buildInformation(
                                'Full Name',
                                _displayText(customer?.name),
                              ),
                              _buildInformation(
                                'Email',
                                _displayText(customer?.email),
                              ),
                              _buildInformation(
                                'Phone Number',
                                _displayText(customer?.phone),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppConstants.spacingMd),
                          _buildSection(
                            title: 'Vehicle Information',
                            icon: Icons.two_wheeler_rounded,
                            children: [
                              _buildInformation(
                                'Motorcycle',
                                vehicle == null
                                    ? '-'
                                    : '${vehicle.brand} ${vehicle.model}',
                              ),
                              _buildInformation(
                                'Plate Number',
                                _displayText(vehicle?.plateNumber),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppConstants.spacingMd),
                          _buildSection(
                            title: 'Invoice Information',
                            icon: Icons.description_outlined,
                            children: [
                              _buildInformation(
                                'Invoice Number',
                                _displayText(_payment.invoiceNumber),
                              ),
                              _buildInformation(
                                'Issued At',
                                _formatDate(_payment.invoiceIssuedAt),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppConstants.spacingLg),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(top: BorderSide(color: AppColors.subtleBorder)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.screenPadding),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppConstants.maxContentWidth,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isOpeningOrder || _isLoading
                        ? null
                        : _openServiceOrder,
                    icon: const Icon(Icons.assignment_outlined),
                    label: const Text('View Service Order'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentSummary() {
    final color = AdminPaymentCard.getStatusColor(_payment);

    return Container(
      padding: const EdgeInsets.all(AppConstants.sectionSpacing),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        border: Border.all(color: AppColors.subtleBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.09),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _payment.isPaid
                  ? Icons.check_circle_outline_rounded
                  : _payment.isPending
                  ? Icons.hourglass_top_rounded
                  : Icons.error_outline_rounded,
              color: color,
              size: 32,
            ),
          ),
          const SizedBox(height: AppConstants.spacingMd),
          const Text(
            'Payment Amount',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontSm,
            ),
          ),
          const SizedBox(height: AppConstants.spacingXs),
          Text(
            _currency.format(_payment.amount),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppConstants.fontGreeting,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppConstants.spacingSmd),
          Text(
            _payment.statusLabel,
            style: TextStyle(
              color: color,
              fontSize: AppConstants.fontMd,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        border: Border.all(color: AppColors.subtleBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 22),
              const SizedBox(width: AppConstants.spacingSm),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppConstants.fontMd,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMd),
          const Divider(height: 1, color: AppColors.subtleBorder),
          const SizedBox(height: AppConstants.spacingMd),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInformation(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.spacingSmd),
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
          SelectableText(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppConstants.fontSm,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
