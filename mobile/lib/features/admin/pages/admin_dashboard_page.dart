import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';

import '../../auth/pages/login_page.dart';
import '../../auth/services/auth_service.dart';

import '../../services/pages/service_form_page.dart';

import '../models/admin_dashboard_model.dart';
import '../models/admin_service_order_model.dart';

import '../services/admin_dashboard_service.dart';

import '../widgets/admin_home_header.dart';
import '../widgets/admin_revenue_card.dart';
import '../widgets/admin_service_overview.dart';
import '../widgets/admin_quick_actions.dart';
import '../widgets/admin_incoming_request_card.dart';
import '../widgets/admin_order_filter.dart';

import 'admin_order_detail_page.dart';
import 'admin_cash_payment_page.dart';
import 'admin_payment_list_page.dart';

class AdminDashboardPage extends StatefulWidget {
  final bool isActive;
  final ValueChanged<int>? onNavigate;
  final ValueChanged<AdminOrderFilterType>? onOpenOrders;

  const AdminDashboardPage({
    super.key,
    this.isActive = true,
    this.onNavigate,
    this.onOpenOrders,
  });

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  AdminDashboardModel? _dashboard;

  bool _isLoading = true;
  bool _isLoadingRequest = false;

  bool _isOpeningServiceForm = false;
  bool _isOpeningOrderDetail = false;
  bool _isOpeningCashPayment = false;
  bool _isOpeningInvoices = false;

  String? _errorMessage;

  bool get _isOpeningPage =>
      _isOpeningServiceForm ||
      _isOpeningOrderDetail ||
      _isOpeningCashPayment ||
      _isOpeningInvoices;

  @override
  void initState() {
    super.initState();

    if (widget.isActive) {
      _loadDashboard();
    }
  }

  @override
  void didUpdateWidget(covariant AdminDashboardPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isActive && !oldWidget.isActive) {
      _loadDashboard();
    }
  }

  // ========================================
  // LOAD DASHBOARD
  // ========================================

  Future<void> _loadDashboard() async {
    if (_isLoadingRequest || !mounted) return;

    setState(() {
      _isLoadingRequest = true;
      _isLoading = _dashboard == null;
      _errorMessage = null;
    });

    try {
      final dashboard = await AdminDashboardService.getDashboard();

      if (!mounted) return;

      setState(() {
        _dashboard = dashboard;
      });
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        await _handleSessionExpired();
        return;
      }

      _handleLoadError(error.message);
    } catch (error) {
      if (!mounted) return;

      debugPrint('Admin dashboard error: $error');

      _handleLoadError('Failed to load dashboard. Please try again.');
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

  void _handleLoadError(String message) {
    if (_dashboard == null) {
      setState(() {
        _errorMessage = message;
      });

      return;
    }

    _showMessage(message, isError: true);
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isError ? AppColors.error : AppColors.success,

        content: Text(message),
      ),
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
  // TAB NAVIGATION
  // ========================================

  void _navigateTo(int index) {
    if (_isOpeningPage) return;

    widget.onNavigate?.call(index);
  }

  // ========================================
  // OPEN FILTERED ORDERS
  // ========================================

  void _openFilteredOrders(AdminOrderFilterType filter) {
    if (_isOpeningPage) return;

    if (widget.onOpenOrders != null) {
      widget.onOpenOrders!(filter);
    } else {
      _navigateTo(1);
    }
  }

  // ========================================
  // OPEN ORDER DETAIL
  // ========================================

  Future<void> _openOrderDetail(AdminServiceOrderModel item) async {
    if (_isOpeningPage) return;

    _isOpeningOrderDetail = true;

    try {
      await Navigator.push(
        context,

        MaterialPageRoute(
          builder: (_) => AdminOrderDetailPage(orderId: item.id),
        ),
      );

      if (!mounted) return;

      await _loadDashboard();
    } finally {
      _isOpeningOrderDetail = false;
    }
  }

  // ========================================
  // QUICK ACTION - ADD SERVICE
  // ========================================

  Future<void> _openAddService() async {
    if (_isOpeningPage) return;

    _isOpeningServiceForm = true;

    try {
      final result = await Navigator.push<bool>(
        context,

        MaterialPageRoute(builder: (_) => const ServiceFormPage()),
      );

      if (!mounted) return;

      if (result == true) {
        _showMessage('Service created successfully');
      }
    } finally {
      _isOpeningServiceForm = false;
    }
  }

  // ========================================
  // QUICK ACTION - RECORD CASH PAYMENT
  // ========================================

  Future<void> _openCashPayment() async {
    if (_isOpeningPage) return;

    _isOpeningCashPayment = true;

    try {
      await Navigator.push<bool>(
        context,

        MaterialPageRoute(builder: (_) => const AdminCashPaymentPage()),
      );

      if (!mounted) return;

      // Refresh dashboard after returning from
      // the cash payment page.
      await _loadDashboard();
    } finally {
      _isOpeningCashPayment = false;
    }
  }

  // ========================================
  // QUICK ACTION - INVOICES
  // ========================================

  Future<void> _openInvoices() async {
    if (_isOpeningPage) return;

    _isOpeningInvoices = true;

    try {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const AdminPaymentListPage(invoicesOnly: true),
        ),
      );

      if (!mounted) return;

      await _loadDashboard();
    } finally {
      _isOpeningInvoices = false;
    }
  }

  // ========================================
  // BUILD PAGE
  // ========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dashboardBackground,

      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _dashboard == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_errorMessage != null && _dashboard == null) {
      return _buildErrorState();
    }

    final dashboard = _dashboard;

    if (dashboard == null) {
      return _buildErrorState();
    }

    return RefreshIndicator(
      color: AppColors.primary,

      onRefresh: _loadDashboard,

      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),

        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxContentWidth,
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                // ========================================
                // HEADER & REVENUE
                // ========================================
                AdminHomeHeader(
                  profile: dashboard.profile,

                  onProfileTap: () => _navigateTo(4),

                  child: AdminRevenueCard(
                    todayRevenue: dashboard.todayRevenue,

                    activeOrders: dashboard.activeOrders,

                    completedToday: dashboard.completedToday,
                  ),
                ),

                // ========================================
                // DASHBOARD CONTENT
                // ========================================
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppConstants.screenPadding,
                    AppConstants.homeContentTopSpacing,
                    AppConstants.screenPadding,
                    AppConstants.sectionSpacing,
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,

                    children: [
                      // SERVICE OVERVIEW
                      AdminServiceOverview(
                        newRequests: dashboard.newRequests,

                        awaitingApproval: dashboard.awaitingApproval,

                        inProgress: dashboard.inProgress,

                        readyForPickup: dashboard.readyForPickup,

                        onNewRequestsTap: () =>
                            _openFilteredOrders(AdminOrderFilterType.submitted),

                        onAwaitingApprovalTap: () => _openFilteredOrders(
                          AdminOrderFilterType.awaitingApproval,
                        ),

                        onInProgressTap: () => _openFilteredOrders(
                          AdminOrderFilterType.inProgress,
                        ),

                        onReadyForPickupTap: () => _openFilteredOrders(
                          AdminOrderFilterType.readyForPickup,
                        ),
                      ),

                      const SizedBox(height: AppConstants.sectionSpacing),

                      // QUICK ACTIONS
                      AdminQuickActions(
                        onRequestsTap: () =>
                            _openFilteredOrders(AdminOrderFilterType.submitted),

                        onAddServiceTap: _openAddService,

                        onRecordCashTap: _openCashPayment,

                        onInvoicesTap: _openInvoices,
                      ),

                      const SizedBox(height: AppConstants.sectionSpacing),

                      // INCOMING REQUESTS
                      _buildIncomingRequests(dashboard),

                      const SizedBox(height: AppConstants.spacingSm),
                    ],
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
  // INCOMING REQUESTS
  // ========================================

  Widget _buildIncomingRequests(AdminDashboardModel dashboard) {
    final requests = dashboard.incomingRequests;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Incoming Requests',

                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppConstants.fontLg,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.3,
                ),
              ),
            ),

            TextButton(
              onPressed: () =>
                  _openFilteredOrders(AdminOrderFilterType.submitted),

              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,

                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacingSm,
                ),

                minimumSize: const Size(0, 36),
              ),

              child: const Text(
                'View All',

                style: TextStyle(
                  fontSize: AppConstants.fontSm,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: AppConstants.spacingSm),

        if (requests.isEmpty)
          _buildEmptyRequests()
        else
          ...requests.map(
            (request) => Padding(
              padding: const EdgeInsets.only(bottom: AppConstants.spacingSmd),

              child: AdminIncomingRequestCard(
                request: request,

                onTap: () => _openOrderDetail(request),
              ),
            ),
          ),
      ],
    );
  }

  // ========================================
  // EMPTY REQUESTS
  // ========================================

  Widget _buildEmptyRequests() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(AppConstants.spacingLg),

      decoration: BoxDecoration(
        color: AppColors.white,

        borderRadius: BorderRadius.circular(AppConstants.cardRadius),

        border: Border.all(color: AppColors.subtleBorder),
      ),

      child: Column(
        mainAxisSize: MainAxisSize.min,

        children: [
          Container(
            width: 56,
            height: 56,

            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),

            child: const Icon(
              Icons.inbox_outlined,
              color: AppColors.primary,
              size: 28,
            ),
          ),

          const SizedBox(height: AppConstants.spacingMd),

          const Text(
            'No New Requests',

            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppConstants.fontMd,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: AppConstants.spacingSm),

          const Text(
            'New service requests from customers '
            'will appear here.',

            textAlign: TextAlign.center,

            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontSm,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ========================================
  // ERROR STATE
  // ========================================

  Widget _buildErrorState() {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              Container(
                width: 72,
                height: 72,

                decoration: const BoxDecoration(
                  color: AppColors.errorSoft,
                  shape: BoxShape.circle,
                ),

                child: const Icon(
                  Icons.cloud_off_outlined,
                  color: AppColors.error,
                  size: 34,
                ),
              ),

              const SizedBox(height: AppConstants.spacingMd),

              const Text(
                'Unable to Load Dashboard',

                textAlign: TextAlign.center,

                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppConstants.fontLg,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: AppConstants.spacingSm),

              Text(
                _errorMessage ?? 'Something went wrong. Please try again.',

                textAlign: TextAlign.center,

                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppConstants.fontSm,
                  height: 1.6,
                ),
              ),

              const SizedBox(height: AppConstants.spacingLg),

              ElevatedButton.icon(
                onPressed: _isLoadingRequest ? null : _loadDashboard,

                icon: const Icon(Icons.refresh_rounded),

                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
