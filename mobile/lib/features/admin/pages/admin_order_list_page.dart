import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';

import '../../auth/pages/login_page.dart';
import '../../auth/services/auth_service.dart';
import '../../customer/widgets/customer_page_header.dart';

import '../models/admin_service_order_model.dart';
import '../services/admin_service_order_service.dart';

import '../widgets/admin_order_card.dart';
import '../widgets/admin_order_overview.dart';
import '../widgets/admin_order_filter.dart';
import '../widgets/admin_order_empty_state.dart';

import 'admin_order_detail_page.dart';

class AdminOrderListPage extends StatefulWidget {
  final bool isActive;
  final AdminOrderFilterType initialFilter;
  final int filterRequestId;

  const AdminOrderListPage({
    super.key,
    this.isActive = true,
    this.initialFilter = AdminOrderFilterType.all,
    this.filterRequestId = 0,
  });

  @override
  State<AdminOrderListPage> createState() => _AdminOrderListPageState();
}

class _AdminOrderListPageState extends State<AdminOrderListPage> {
  final _searchController = TextEditingController();

  List<AdminServiceOrderModel> _orders = [];

  late AdminOrderFilterType _selectedFilter;

  String _searchQuery = '';
  String? _errorMessage;

  bool _isLoading = true;
  bool _isLoadingRequest = false;
  bool _isOpeningDetail = false;
  bool _hasLoaded = false;

  @override
  void initState() {
    super.initState();

    _selectedFilter = widget.initialFilter;

    if (widget.isActive) {
      _loadOrders();
    }
  }

  @override
  void didUpdateWidget(covariant AdminOrderListPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.filterRequestId != oldWidget.filterRequestId) {
      _searchController.clear();
      _searchQuery = '';
      _selectedFilter = widget.initialFilter;
    }

    if (widget.isActive && !oldWidget.isActive) {
      _loadOrders();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ========================================
  // LOAD ORDERS
  // ========================================

  Future<void> _loadOrders() async {
    if (_isLoadingRequest) return;

    setState(() {
      _isLoadingRequest = true;
      _isLoading = !_hasLoaded;
      _errorMessage = null;
    });

    try {
      final orders = await AdminServiceOrderService.getServiceOrders();

      if (!mounted) return;

      setState(() {
        _orders = orders;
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

      _handleError('Failed to load service orders. Please try again.');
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
  // FILTER & SEARCH
  // ========================================

  List<AdminServiceOrderModel> get _filteredOrders {
    final query = _searchQuery.trim().toLowerCase();

    return _orders.where((item) {
      if (!_selectedFilter.matches(item)) {
        return false;
      }

      if (query.isEmpty) return true;

      return 'service #${item.id}'.contains(query) ||
          item.id.toString().contains(query) ||
          item.customerName.toLowerCase().contains(query) ||
          item.vehicleName.toLowerCase().contains(query) ||
          item.plateNumber.toLowerCase().contains(query) ||
          item.order.complaint.toLowerCase().contains(query) ||
          (item.order.invoiceNumber ?? '').toLowerCase().contains(query);
    }).toList();
  }

  int get _activeOrders {
    return _orders.where((item) => item.isActive).length;
  }

  int get _completedOrders {
    return _orders.where((item) => item.order.isHandedOver).length;
  }

  bool get _isFiltered {
    return _selectedFilter != AdminOrderFilterType.all ||
        _searchQuery.trim().isNotEmpty;
  }

  void _clearFilters() {
    _searchController.clear();

    setState(() {
      _searchQuery = '';
      _selectedFilter = AdminOrderFilterType.all;
    });
  }

  // ========================================
  // ORDER DETAIL
  // ========================================

  Future<void> _openOrderDetail(AdminServiceOrderModel item) async {
    if (_isOpeningDetail) return;

    _isOpeningDetail = true;

    try {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AdminOrderDetailPage(orderId: item.id),
        ),
      );

      if (!mounted) return;

      await _loadOrders();
    } finally {
      _isOpeningDetail = false;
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
      SnackBar(backgroundColor: AppColors.error, content: Text(message)),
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
  // BUILD PAGE
  // ========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dashboardBackground,

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          const CustomerPageHeader(
            eyebrow: 'WORKSHOP OPERATIONS',
            title: 'Orders',
            subtitle: 'Manage and monitor all service orders.',
          ),

          if (_isLoadingRequest && _hasLoaded)
            const LinearProgressIndicator(
              minHeight: 2,
              color: AppColors.primary,
              backgroundColor: AppColors.primarySoft,
            ),

          Expanded(child: _buildBody()),
        ],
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
      return _buildErrorState();
    }

    final orders = _filteredOrders;

    return RefreshIndicator(
      onRefresh: _loadOrders,
      color: AppColors.primary,

      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),

        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxContentWidth,
            ),

            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.screenPadding,
                AppConstants.pageContentTopSpacing,
                AppConstants.screenPadding,
                AppConstants.sectionSpacing,
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,

                children: [
                  AdminOrderOverview(
                    activeOrders: _activeOrders,
                    completedOrders: _completedOrders,
                  ),

                  const SizedBox(height: AppConstants.sectionSpacing),

                  _buildSearchField(),

                  const SizedBox(height: AppConstants.spacingSmd),

                  AdminOrderFilter(
                    selectedFilter: _selectedFilter,

                    onChanged: (filter) {
                      setState(() {
                        _selectedFilter = filter;
                      });
                    },
                  ),

                  const SizedBox(height: AppConstants.sectionSpacing),

                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Service Orders',

                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: AppConstants.fontLg,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),

                      Text(
                        '${orders.length} ${orders.length == 1 ? 'order' : 'orders'}',

                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: AppConstants.fontSm,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppConstants.spacingMd),

                  if (orders.isEmpty)
                    AdminOrderEmptyState(
                      isFiltered: _isFiltered,
                      onClearFilter: _clearFilters,
                    )
                  else
                    ...orders.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppConstants.spacingMd,
                        ),

                        child: AdminOrderCard(
                          serviceOrder: item,

                          onTap: () => _openOrderDetail(item),
                        ),
                      ),
                    ),
                ],
              ),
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

      onChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
      },

      decoration: InputDecoration(
        hintText: 'Search orders...',

        filled: true,
        fillColor: AppColors.white,

        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.textSecondary,
        ),

        suffixIcon: _searchQuery.isEmpty
            ? null
            : IconButton(
                onPressed: () {
                  _searchController.clear();

                  setState(() {
                    _searchQuery = '';
                  });
                },

                icon: const Icon(
                  Icons.close_rounded,
                  color: AppColors.textSecondary,
                ),
              ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.inputRadius),

          borderSide: const BorderSide(color: AppColors.subtleBorder),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.inputRadius),

          borderSide: const BorderSide(color: AppColors.primary),
        ),
      ),
    );
  }

  // ========================================
  // ERROR STATE
  // ========================================

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 52,
              color: AppColors.error,
            ),

            const SizedBox(height: AppConstants.spacingMd),

            const Text(
              'Unable to Load Orders',

              style: TextStyle(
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
              ),
            ),

            const SizedBox(height: AppConstants.spacingLg),

            ElevatedButton.icon(
              onPressed: _loadOrders,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
