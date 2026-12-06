import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';

import '../../auth/pages/login_page.dart';
import '../../auth/services/auth_service.dart';

import '../models/admin_service_order_model.dart';
import '../services/admin_payment_service.dart';

class AdminCashPaymentPage extends StatefulWidget {
  final int? initialServiceOrderId;

  const AdminCashPaymentPage({super.key, this.initialServiceOrderId});

  @override
  State<AdminCashPaymentPage> createState() => _AdminCashPaymentPageState();
}

class _AdminCashPaymentPageState extends State<AdminCashPaymentPage> {
  List<AdminServiceOrderModel> _orders = [];

  int? _selectedOrderId;

  bool _isLoading = true;
  bool _isLoadingRequest = false;
  bool _isSaving = false;
  bool _isConfirming = false;

  String? _errorMessage;
  String _searchQuery = '';

  final _currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  bool get _isBusy => _isLoadingRequest || _isSaving || _isConfirming;

  AdminServiceOrderModel? get _selectedOrder {
    for (final order in _orders) {
      if (order.id == _selectedOrderId) {
        return order;
      }
    }

    return null;
  }

  List<AdminServiceOrderModel> get _filteredOrders {
    final query = _searchQuery.trim().toLowerCase();

    return _orders.where((order) {
      return '${order.id} '
              '${order.customerName} '
              '${order.vehicleName} '
              '${order.plateNumber}'
          .toLowerCase()
          .contains(query);
    }).toList();
  }

  @override
  void initState() {
    super.initState();

    _selectedOrderId = widget.initialServiceOrderId;

    _loadOrders();
  }

  // ========================================
  // LOAD ELIGIBLE ORDERS
  // ========================================

  Future<void> _loadOrders() async {
    if (_isLoadingRequest || !mounted) return;

    setState(() {
      _isLoadingRequest = true;
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final eligibleOrders = await AdminPaymentService.getCashEligibleOrders();

      final initialOrderId = widget.initialServiceOrderId;

      final orders = initialOrderId == null
          ? eligibleOrders
          : eligibleOrders
                .where((order) => order.id == initialOrderId)
                .toList();

      if (!mounted) return;

      setState(() {
        _orders = orders;

        if (!_orders.any((order) => order.id == _selectedOrderId)) {
          _selectedOrderId = null;
        }
      });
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

      debugPrint('Load cash eligible orders error: $error');

      setState(() {
        _errorMessage = 'Unable to load unpaid service orders.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isLoadingRequest = false;
        });
      }
    }
  }

  // ========================================
  // CONFIRM CASH PAYMENT
  // ========================================

  Future<void> _confirmPayment() async {
    if (_isBusy) return;

    final order = _selectedOrder;

    if (order == null) return;

    final amount = order.order.finalTotal;

    if (amount == null || amount <= 0) return;

    setState(() {
      _isConfirming = true;
    });

    bool? confirmed;

    try {
      confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: AppColors.white,
            surfaceTintColor: Colors.transparent,
            scrollable: true,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.modalRadius),
            ),
            icon: const Icon(
              Icons.payments_outlined,
              size: 40,
              color: AppColors.primary,
            ),
            title: const Text(
              'Confirm Cash Payment?',
              textAlign: TextAlign.center,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Service #${order.id}\n'
                  '${order.customerName}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppConstants.fontSm,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingLg),
                Text(
                  _currency.format(amount),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: AppConstants.fontGreeting,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingMd),
                const Text(
                  'Confirm only if you have received '
                  'the full cash payment from the customer. '
                  'The transaction will be recorded as Paid.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppConstants.fontSm,
                    height: 1.6,
                  ),
                ),
              ],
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
                child: const Text('Confirm'),
              ),
            ],
          );
        },
      );
    } finally {
      if (mounted) {
        setState(() {
          _isConfirming = false;
        });
      }
    }

    if (!mounted || confirmed != true) return;

    await _recordPayment(order.id);
  }

  // ========================================
  // RECORD CASH PAYMENT
  // ========================================

  Future<void> _recordPayment(int orderId) async {
    if (_isBusy) return;

    setState(() {
      _isSaving = true;
    });

    try {
      // Recheck eligibility before recording.
      final latestOrders = await AdminPaymentService.getCashEligibleOrders();

      if (!mounted) return;

      final eligible = latestOrders.any((order) => order.id == orderId);

      if (!eligible) {
        _showMessage(
          'This order is no longer eligible for cash payment.',
          isError: true,
        );

        await _loadOrders();
        return;
      }

      await AdminPaymentService.recordCashPayment(serviceOrderId: orderId);

      if (!mounted) return;

      _showMessage('Cash payment recorded successfully.');

      Navigator.pop(context, true);
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        await _handleSessionExpired();
        return;
      }

      _showMessage(error.message, isError: true);

      await _loadOrders();
    } catch (error) {
      if (!mounted) return;

      debugPrint('Record cash payment error: $error');

      _showMessage(
        'Unable to confirm payment. '
        'Check the payment history before retrying.',
        isError: true,
      );

      await _loadOrders();
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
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

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
      ),
    );
  }

  // ========================================
  // PAGE UI
  // ========================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSaving,
      child: Scaffold(
        backgroundColor: AppColors.dashboardBackground,
        appBar: AppBar(
          title: const Text('Record Cash Payment'),
          automaticallyImplyLeading: !_isSaving,
          actions: [
            IconButton(
              tooltip: 'Refresh',
              onPressed: _isBusy ? null : _loadOrders,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: SafeArea(child: _buildBody()),
        bottomNavigationBar:
            _selectedOrder == null || _isLoading || _errorMessage != null
            ? null
            : _buildBottomAction(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_errorMessage != null) {
      return _buildEmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'Unable to Load Orders',
        description: _errorMessage!,
      );
    }

    if (_orders.isEmpty) {
      return _buildEmptyState(
        icon: Icons.payments_outlined,
        title: 'No Unpaid Orders',
        description:
            'There are no completed orders eligible '
            'for cash payment.',
      );
    }

    final selectedOrder = _selectedOrder;

    return RefreshIndicator(
      onRefresh: () async {
        if (!_isBusy) await _loadOrders();
      },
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
                _buildOrderSelection(),
                if (selectedOrder != null) ...[
                  const SizedBox(height: AppConstants.sectionSpacing),
                  _buildAmountSummary(selectedOrder),
                  const SizedBox(height: AppConstants.spacingMd),
                  _buildInformationBanner(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrderSelection() {
    final orders = _filteredOrders;

    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        border: Border.all(color: AppColors.subtleBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Select Service Order',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppConstants.fontLg,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppConstants.spacingXs),
          const Text(
            'Only completed and unpaid orders are available.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontSm,
              height: 1.5,
            ),
          ),
          const SizedBox(height: AppConstants.spacingMd),
          TextField(
            enabled: !_isBusy,
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
            decoration: const InputDecoration(
              hintText: 'Search service orders...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: AppConstants.spacingMd),
          if (orders.isEmpty)
            const Padding(
              padding: EdgeInsets.all(AppConstants.spacingMd),
              child: Text(
                'No matching service orders found.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppConstants.fontSm,
                ),
              ),
            )
          else
            ...orders.map(
              (order) => Padding(
                padding: const EdgeInsets.only(bottom: AppConstants.spacingSm),
                child: _buildOrderCard(order),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(AdminServiceOrderModel serviceOrder) {
    final selected = _selectedOrderId == serviceOrder.id;

    return Material(
      color: selected ? AppColors.primarySoft : AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.inputRadius),
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.subtleBorder,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _isBusy
            ? null
            : () {
                setState(() {
                  _selectedOrderId = serviceOrder.id;
                });
              },
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingSmd),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: selected ? AppColors.primary : AppColors.textSecondary,
                size: 22,
              ),
              const SizedBox(width: AppConstants.spacingSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Service #${serviceOrder.id}',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppConstants.fontMd,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingXs),
                    Text(
                      serviceOrder.customerName,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppConstants.fontSm,
                      ),
                    ),
                    Text(
                      '${serviceOrder.vehicleName}\n'
                      '${serviceOrder.plateNumber}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppConstants.fontXs,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingSm),
                    Text(
                      _currency.format(serviceOrder.order.finalTotal),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: AppConstants.fontMd,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAmountSummary(AdminServiceOrderModel order) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.dark,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Amount Due',
            style: TextStyle(
              color: AppColors.textOnDark,
              fontSize: AppConstants.fontSm,
            ),
          ),
          const SizedBox(height: AppConstants.spacingXs),
          Text(
            _currency.format(order.order.finalTotal),
            style: const TextStyle(
              color: AppColors.white,
              fontSize: AppConstants.fontGreeting,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppConstants.spacingSm),
          Text(
            'Service #${order.id} · Cash Payment',
            style: const TextStyle(
              color: AppColors.textOnDark,
              fontSize: AppConstants.fontXs,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInformationBanner() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppConstants.inputRadius),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: AppColors.primary),
          SizedBox(width: AppConstants.spacingSm),
          Expanded(
            child: Text(
              'Only record the payment after the full cash '
              'amount has been received from the customer.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppConstants.fontSm,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: AppColors.textSecondary),
            const SizedBox(height: AppConstants.spacingMd),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppConstants.fontLg,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppConstants.spacingSm),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppConstants.fontSm,
                height: 1.5,
              ),
            ),
            const SizedBox(height: AppConstants.spacingLg),
            OutlinedButton.icon(
              onPressed: _isBusy ? null : _loadOrders,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Refresh Orders'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomAction() {
    return Container(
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
                child: ElevatedButton(
                  onPressed: _isBusy ? null : _confirmPayment,
                  child: _isSaving
                      ? const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: AppColors.white,
                                strokeWidth: 2,
                              ),
                            ),
                            SizedBox(width: AppConstants.spacingSm),
                            Text('Recording payment...'),
                          ],
                        )
                      : const Text('Confirm Cash Payment'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
