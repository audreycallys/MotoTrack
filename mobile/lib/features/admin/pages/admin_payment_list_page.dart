import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';

import '../../auth/pages/login_page.dart';
import '../../auth/services/auth_service.dart';

import '../../customer/widgets/customer_page_header.dart';

import '../models/admin_payment_model.dart';
import '../services/admin_payment_service.dart';

import '../widgets/admin_payment_card.dart';
import '../widgets/admin_payment_filter.dart';
import '../widgets/admin_payment_overview.dart';

import 'admin_cash_payment_page.dart';
import 'admin_payment_detail_page.dart';

class AdminPaymentListPage extends StatefulWidget {
  final bool isActive;
  final bool invoicesOnly;

  const AdminPaymentListPage({
    super.key,
    this.isActive = true,
    this.invoicesOnly = false,
  });

  @override
  State<AdminPaymentListPage> createState() => _AdminPaymentListPageState();
}

class _AdminPaymentListPageState extends State<AdminPaymentListPage> {
  final _searchController = TextEditingController();

  List<AdminPaymentModel> _payments = [];

  bool _isLoading = true;
  bool _isLoadingRequest = false;
  bool _hasLoaded = false;
  bool _isOpeningPage = false;

  String? _errorMessage;

  AdminPaymentStatusFilter _statusFilter = AdminPaymentStatusFilter.all;

  AdminPaymentMethodFilter _methodFilter = AdminPaymentMethodFilter.all;

  // ========================================
  // FILTER STATE
  // ========================================

  bool get _isFiltered =>
      _searchController.text.trim().isNotEmpty ||
      (!widget.invoicesOnly &&
          (_statusFilter != AdminPaymentStatusFilter.all ||
              _methodFilter != AdminPaymentMethodFilter.all));

  List<AdminPaymentModel> get _filteredPayments {
    final query = _searchController.text.trim().toLowerCase();

    return _payments.where((payment) {
      // Invoice mode only displays paid payments
      // with an issued invoice.
      if (widget.invoicesOnly && (!payment.isPaid || !payment.hasInvoice)) {
        return false;
      }

      final customer = payment.customer;
      final vehicle = payment.vehicle;

      final searchText = [
        payment.id.toString(),
        payment.serviceOrderId.toString(),
        'Service #${payment.serviceOrderId}',
        customer?.name ?? '',
        customer?.email ?? '',
        vehicle?.brand ?? '',
        vehicle?.model ?? '',
        vehicle?.plateNumber ?? '',
        payment.methodLabel,
        if (payment.isPaid) payment.invoiceNumber ?? '',
      ].join(' ').toLowerCase();

      if (widget.invoicesOnly) {
        return searchText.contains(query);
      }

      return searchText.contains(query) &&
          _statusFilter.matches(payment) &&
          _methodFilter.matches(payment);
    }).toList();
  }

  // ========================================
  // LIFECYCLE
  // ========================================

  @override
  void initState() {
    super.initState();

    if (widget.isActive) {
      _loadPayments();
    }
  }

  @override
  void didUpdateWidget(covariant AdminPaymentListPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isActive && !oldWidget.isActive) {
      _loadPayments();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();

    super.dispose();
  }

  // ========================================
  // LOAD PAYMENTS
  // ========================================

  Future<void> _loadPayments() async {
    if (_isLoadingRequest || !mounted) return;

    setState(() {
      _isLoadingRequest = true;
      _isLoading = !_hasLoaded;
      _errorMessage = null;
    });

    try {
      final payments = await AdminPaymentService.getPayments();

      if (!mounted) return;

      setState(() {
        _payments = payments;
        _hasLoaded = true;
      });
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        await _handleSessionExpired();
        return;
      }

      _handleError(error.message);
    } catch (error) {
      if (!mounted) return;

      debugPrint('Admin payments error: $error');

      _handleError(
        widget.invoicesOnly
            ? 'Unable to load invoices. Please try again.'
            : 'Unable to load payments. Please try again.',
      );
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
  // ERROR HANDLING
  // ========================================

  void _handleError(String message) {
    if (!_hasLoaded) {
      setState(() {
        _errorMessage = message;
      });

      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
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

  // ========================================
  // OPEN CASH PAYMENT FORM
  // ========================================

  Future<void> _openCashPayment() async {
    if (_isOpeningPage || widget.invoicesOnly) {
      return;
    }

    setState(() {
      _isOpeningPage = true;
    });

    try {
      await Navigator.push<bool>(
        context,

        MaterialPageRoute(builder: (_) => const AdminCashPaymentPage()),
      );

      if (!mounted) return;

      await _loadPayments();
    } finally {
      if (mounted) {
        setState(() {
          _isOpeningPage = false;
        });
      }
    }
  }

  // ========================================
  // OPEN PAYMENT DETAIL
  // ========================================

  Future<void> _openPaymentDetail(AdminPaymentModel payment) async {
    if (_isOpeningPage) return;

    setState(() {
      _isOpeningPage = true;
    });

    try {
      await Navigator.push(
        context,

        MaterialPageRoute(
          builder: (_) => AdminPaymentDetailPage(payment: payment),
        ),
      );

      if (!mounted) return;

      await _loadPayments();
    } finally {
      if (mounted) {
        setState(() {
          _isOpeningPage = false;
        });
      }
    }
  }

  // ========================================
  // RESET FILTERS
  // ========================================

  void _clearFilters() {
    setState(() {
      _searchController.clear();

      _statusFilter = AdminPaymentStatusFilter.all;

      _methodFilter = AdminPaymentMethodFilter.all;
    });
  }

  // ========================================
  // PAGE UI
  // ========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dashboardBackground,

      appBar: widget.invoicesOnly
          ? AppBar(
              title: const Text('Invoices'),

              actions: [
                IconButton(
                  tooltip: 'Refresh invoices',

                  onPressed: _isLoadingRequest ? null : _loadPayments,

                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            )
          : null,

      body: Column(
        children: [
          if (!widget.invoicesOnly)
            const CustomerPageHeader(
              eyebrow: 'FINANCIAL MANAGEMENT',
              title: 'Payments',
              subtitle: 'Manage and monitor service payments.',
            ),

          if (_isLoadingRequest && _hasLoaded)
            const LinearProgressIndicator(
              minHeight: 2,
              color: AppColors.primary,
            ),

          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  // ========================================
  // BUILD BODY
  // ========================================

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_errorMessage != null) {
      return _buildErrorState();
    }

    final payments = _filteredPayments;

    return RefreshIndicator(
      onRefresh: _loadPayments,
      color: AppColors.primary,

      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),

        padding: const EdgeInsets.fromLTRB(
          AppConstants.screenPadding,
          AppConstants.pageContentTopSpacing,
          AppConstants.screenPadding,
          AppConstants.sectionSpacing,
        ),

        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxContentWidth,
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                // ========================================
                // PAYMENT OVERVIEW
                // ========================================
                if (!widget.invoicesOnly) ...[
                  AdminPaymentOverview(payments: _payments),

                  const SizedBox(height: AppConstants.spacingMd),

                  ElevatedButton.icon(
                    onPressed: _isOpeningPage ? null : _openCashPayment,

                    icon: const Icon(Icons.add_rounded),

                    label: const Text('Record Cash Payment'),
                  ),

                  const SizedBox(height: AppConstants.sectionSpacing),
                ],

                // ========================================
                // SEARCH FIELD
                // ========================================
                _buildSearchField(),

                // ========================================
                // PAYMENT FILTERS
                // ========================================
                if (!widget.invoicesOnly) ...[
                  const SizedBox(height: AppConstants.spacingMd),

                  AdminPaymentFilter(
                    statusFilter: _statusFilter,

                    methodFilter: _methodFilter,

                    onStatusChanged: (filter) {
                      setState(() {
                        _statusFilter = filter;
                      });
                    },

                    onMethodChanged: (filter) {
                      setState(() {
                        _methodFilter = filter;
                      });
                    },
                  ),
                ],

                const SizedBox(height: AppConstants.sectionSpacing),

                // ========================================
                // SECTION TITLE
                // ========================================
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.invoicesOnly
                            ? 'Issued Invoices'
                            : 'Payment History',

                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: AppConstants.fontLg,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    Text(
                      widget.invoicesOnly
                          ? '${payments.length} invoices'
                          : '${payments.length} transactions',

                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppConstants.fontXs,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppConstants.spacingMd),

                // ========================================
                // PAYMENT / INVOICE LIST
                // ========================================
                if (payments.isEmpty)
                  _buildEmptyState()
                else
                  ...payments.map(
                    (payment) => Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppConstants.spacingSmd,
                      ),

                      child: AdminPaymentCard(
                        payment: payment,

                        invoicesOnly: widget.invoicesOnly,

                        onTap: () {
                          _openPaymentDetail(payment);
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ========================================
  // SEARCH FIELD
  // ========================================

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,

      onChanged: (_) {
        setState(() {});
      },

      decoration: InputDecoration(
        hintText: widget.invoicesOnly
            ? 'Search invoices...'
            : 'Search payments...',

        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.textSecondary,
        ),

        suffixIcon: _searchController.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',

                onPressed: () {
                  setState(() {
                    _searchController.clear();
                  });
                },

                icon: const Icon(Icons.close_rounded),
              ),

        filled: true,
        fillColor: AppColors.white,
      ),
    );
  }

  // ========================================
  // EMPTY STATE
  // ========================================

  Widget _buildEmptyState() {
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
          Icon(
            widget.invoicesOnly
                ? Icons.receipt_long_outlined
                : Icons.account_balance_wallet_outlined,

            color: AppColors.textSecondary,
            size: 48,
          ),

          const SizedBox(height: AppConstants.spacingMd),

          Text(
            widget.invoicesOnly
                ? _isFiltered
                      ? 'No Matching Invoices'
                      : 'No Invoices Yet'
                : _isFiltered
                ? 'No Matching Payments'
                : 'No Payments Yet',

            textAlign: TextAlign.center,

            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppConstants.fontMd,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: AppConstants.spacingSm),

          Text(
            _isFiltered
                ? widget.invoicesOnly
                      ? 'Try changing your search.'
                      : 'Try changing the search or filters.'
                : widget.invoicesOnly
                ? 'Issued invoices will appear here.'
                : 'Recorded payments will appear here.',

            textAlign: TextAlign.center,

            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontSm,
              height: 1.5,
            ),
          ),

          if (_isFiltered) ...[
            const SizedBox(height: AppConstants.spacingMd),

            OutlinedButton(
              onPressed: _clearFilters,

              child: Text(
                widget.invoicesOnly ? 'Clear Search' : 'Clear Filters',
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ========================================
  // ERROR STATE
  // ========================================

  Widget _buildErrorState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            const Icon(
              Icons.cloud_off_outlined,
              color: AppColors.error,
              size: 52,
            ),

            const SizedBox(height: AppConstants.spacingMd),

            Text(
              widget.invoicesOnly
                  ? 'Unable to Load Invoices'
                  : 'Unable to Load Payments',

              textAlign: TextAlign.center,

              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppConstants.fontLg,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: AppConstants.spacingSm),

            Text(
              _errorMessage ?? 'Please try again.',

              textAlign: TextAlign.center,

              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppConstants.fontSm,
                height: 1.5,
              ),
            ),

            const SizedBox(height: AppConstants.spacingLg),

            ElevatedButton.icon(
              onPressed: _isLoadingRequest ? null : _loadPayments,

              icon: const Icon(Icons.refresh_rounded),

              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
