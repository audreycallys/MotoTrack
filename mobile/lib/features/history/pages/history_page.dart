import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';

import '../../auth/pages/login_page.dart';
import '../../auth/services/auth_service.dart';

import '../../customer/widgets/customer_page_header.dart';

import '../../payments/pages/invoice_preview_page.dart';

import '../../service_orders/models/service_order_model.dart';
import '../../service_orders/pages/service_detail_page.dart';

import '../../vehicles/models/vehicle_model.dart';
import '../../vehicles/services/vehicle_service.dart';

import '../services/history_service.dart';

import '../widgets/history_card.dart';
import '../widgets/history_empty_state.dart';
import '../widgets/history_overview.dart';

class HistoryPage extends StatefulWidget {
  final bool isActive;

  const HistoryPage({super.key, this.isActive = true});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final TextEditingController _searchController = TextEditingController();

  List<ServiceOrderModel> _history = [];
  List<VehicleModel> _vehicles = [];

  bool _isLoading = true;
  bool _isLoadingRequest = false;
  bool _hasLoaded = false;

  String? _errorMessage;

  String _selectedFilter = 'all';
  String _searchQuery = '';

  // ========================================
  // LIFECYCLE
  // ========================================

  @override
  void initState() {
    super.initState();

    if (widget.isActive) {
      _loadHistory();
    }
  }

  @override
  void didUpdateWidget(covariant HistoryPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isActive && !oldWidget.isActive) {
      _loadHistory(showLoading: !_hasLoaded);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ========================================
  // LOAD HISTORY
  // ========================================

  Future<void> _loadHistory({bool showLoading = true}) async {
    if (_isLoadingRequest) return;

    setState(() {
      _isLoadingRequest = true;

      if (showLoading) {
        _isLoading = true;
      }

      _errorMessage = null;
    });

    try {
      final results = await Future.wait<Object>([
        HistoryService.getServiceHistory(),
        VehicleService.getVehicles(),
      ]);

      final history = results[0] as List<ServiceOrderModel>;

      final activeVehicles = results[1] as List<VehicleModel>;

      // Resolve active and archived vehicle references.
      final vehicleReferences = await VehicleService.getVehiclesForOrders(
        vehicleIds: history.map((order) => order.vehicleId),
        activeVehicles: activeVehicles,
      );

      if (!mounted) return;

      setState(() {
        _history = history;

        _vehicles = vehicleReferences;

        _hasLoaded = true;
        _errorMessage = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        await _handleExpiredSession();
        return;
      }

      _handleError(error.message);
    } catch (_) {
      if (!mounted) return;

      _handleError('Unable to load service history.');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isLoadingRequest = false;
        });
      }
    }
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

      _handleError('Your session has expired. Please sign in again.');
    }
  }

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

  // ========================================
  // STATISTICS
  // ========================================

  int get _completedCount =>
      _history.where((order) => order.isHandedOver).length;

  int get _cancelledCount =>
      _history.where((order) => order.isCancelled).length;

  // ========================================
  // VEHICLE LOOKUP
  // ========================================

  VehicleModel? _findVehicle(int vehicleId) {
    for (final vehicle in _vehicles) {
      if (vehicle.id == vehicleId) {
        return vehicle;
      }
    }

    return null;
  }

  // ========================================
  // SEARCH & FILTER
  // ========================================

  bool get _isFiltered =>
      _selectedFilter != 'all' || _searchQuery.trim().isNotEmpty;

  List<ServiceOrderModel> get _filteredHistory {
    final query = _searchQuery.trim().toLowerCase();

    return _history.where((order) {
      if (_selectedFilter == 'completed' && !order.isHandedOver) {
        return false;
      }

      if (_selectedFilter == 'cancelled' && !order.isCancelled) {
        return false;
      }

      if (query.isEmpty) {
        return true;
      }

      final vehicle = _findVehicle(order.vehicleId);

      final searchableText = [
        '${order.id}',
        'Service #${order.id}',
        'Vehicle #${order.vehicleId}',
        vehicle?.fullName ?? '',
        vehicle?.plateNumber ?? '',
        order.complaint,
        order.invoiceNumber ?? '',
        order.statusLabel,
        order.isHandedOver ? 'completed' : 'cancelled',
      ].join(' ').toLowerCase();

      return searchableText.contains(query);
    }).toList();
  }

  void _clearFilters() {
    _searchController.clear();

    setState(() {
      _selectedFilter = 'all';
      _searchQuery = '';
    });
  }

  // ========================================
  // MONTHLY GROUPING
  // ========================================

  DateTime _historyDate(ServiceOrderModel order) {
    return (order.handedOverAt ?? order.completedAt ?? order.createdAt)
        .toLocal();
  }

  Map<String, List<ServiceOrderModel>> _groupHistoryByMonth(
    List<ServiceOrderModel> history,
  ) {
    final sorted = [...history];

    sorted.sort((a, b) {
      final result = _historyDate(b).compareTo(_historyDate(a));

      if (result != 0) return result;

      return b.id.compareTo(a.id);
    });

    final groups = <String, List<ServiceOrderModel>>{};

    for (final order in sorted) {
      final month = DateFormat(
        'MMMM yyyy',
      ).format(_historyDate(order)).toUpperCase();

      groups.putIfAbsent(month, () => []);

      groups[month]!.add(order);
    }

    return groups;
  }

  // ========================================
  // NAVIGATION
  // ========================================

  Future<void> _openServiceDetail(ServiceOrderModel order) async {
    FocusScope.of(context).unfocus();

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ServiceDetailPage(
          orderId: order.id,
          vehicle: _findVehicle(order.vehicleId),
        ),
      ),
    );

    if (!mounted) return;

    await _loadHistory(showLoading: false);
  }

  void _openInvoice(ServiceOrderModel order) {
    if (!order.isHandedOver ||
        order.invoiceNumber == null ||
        order.invoiceNumber!.trim().isEmpty ||
        order.invoiceIssuedAt == null) {
      return;
    }

    FocusScope.of(context).unfocus();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InvoicePreviewPage(
          serviceOrderId: order.id,
          invoiceNumber: order.invoiceNumber,
        ),
      ),
    );
  }

  // ========================================
  // MAIN UI
  // ========================================

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.dashboardBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CustomerPageHeader(
            eyebrow: 'YOUR SERVICE JOURNEY',
            title: 'History',
            subtitle: 'Keep track of your past motorcycle services.',
          ),

          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading && !_hasLoaded) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_errorMessage != null && !_hasLoaded) {
      return _buildError();
    }

    final history = _filteredHistory;

    final groupedHistory = _groupHistoryByMonth(history);

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => _loadHistory(showLoading: false),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
                // OVERVIEW
                HistoryOverview(
                  completedCount: _completedCount,
                  cancelledCount: _cancelledCount,
                ),

                const SizedBox(height: AppConstants.spacingLg),

                // SEARCH
                _buildSearchField(),

                const SizedBox(height: AppConstants.spacingSmd),

                // FILTER
                _buildFilters(),

                const SizedBox(height: AppConstants.sectionSpacing),

                // SECTION HEADING
                _buildSectionHeader(history.length),

                const SizedBox(height: AppConstants.spacingMd),

                // EMPTY STATE
                if (history.isEmpty)
                  HistoryEmptyState(
                    isFiltered: _isFiltered,
                    onClearFilters: _clearFilters,
                  )
                else
                  // MONTHLY HISTORY
                  for (final group in groupedHistory.entries) ...[
                    _buildMonthHeading(group.key),

                    const SizedBox(height: AppConstants.spacingSmd),

                    for (final order in group.value)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppConstants.spacingSmd,
                        ),
                        child: HistoryCard(
                          key: ValueKey(order.id),
                          order: order,
                          vehicle: _findVehicle(order.vehicleId),
                          onTap: () => _openServiceDetail(order),
                          onInvoice: () => _openInvoice(order),
                        ),
                      ),

                    const SizedBox(height: AppConstants.spacingSm),
                  ],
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
      onChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
      },
      style: const TextStyle(
        fontSize: AppConstants.fontSm,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: 'Search service history...',
        hintStyle: const TextStyle(
          fontSize: AppConstants.fontSm,
          color: AppColors.textSecondary,
        ),
        filled: true,
        fillColor: AppColors.white,
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.textSecondary,
          size: 21,
        ),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                onPressed: () {
                  _searchController.clear();

                  setState(() {
                    _searchQuery = '';
                  });
                },
                icon: const Icon(Icons.close_rounded, size: 18),
              )
            : null,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingMd,
          vertical: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.inputRadius),
          borderSide: const BorderSide(color: AppColors.subtleBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.inputRadius),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.inputRadius),
        ),
      ),
    );
  }

  // ========================================
  // FILTER CHIPS
  // ========================================

  Widget _buildFilters() {
    return Wrap(
      spacing: AppConstants.spacingSm,
      runSpacing: AppConstants.spacingSm,
      children: [
        _buildFilter(label: 'All', value: 'all'),
        _buildFilter(label: 'Completed', value: 'completed'),
        _buildFilter(label: 'Cancelled', value: 'cancelled'),
      ],
    );
  }

  Widget _buildFilter({required String label, required String value}) {
    final selected = _selectedFilter == value;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.white,
      labelStyle: TextStyle(
        color: selected ? AppColors.white : AppColors.textSecondary,
        fontSize: AppConstants.fontSm,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
      side: BorderSide(
        color: selected ? AppColors.primary : AppColors.subtleBorder,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.pillRadius),
      ),
      labelPadding: const EdgeInsets.symmetric(horizontal: 6),
      onSelected: (_) {
        setState(() {
          _selectedFilter = value;
        });
      },
    );
  }

  // ========================================
  // HEADINGS
  // ========================================

  Widget _buildSectionHeader(int count) {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Service History',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppConstants.fontLg,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.3,
            ),
          ),
        ),

        Text(
          '$count ${count == 1 ? 'record' : 'records'}',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppConstants.fontXs,
          ),
        ),
      ],
    );
  }

  Widget _buildMonthHeading(String title) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppConstants.fontXs,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
          ),
        ),

        const SizedBox(width: AppConstants.spacingSmd),

        const Expanded(
          child: Divider(color: AppColors.subtleBorder, height: 1),
        ),
      ],
    );
  }

  // ========================================
  // ERROR STATE
  // ========================================

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 48,
              color: AppColors.textSecondary,
            ),

            const SizedBox(height: AppConstants.spacingMd),

            Text(
              _errorMessage ?? 'Unable to load service history.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppConstants.fontSm,
              ),
            ),

            const SizedBox(height: AppConstants.spacingLg),

            ElevatedButton(
              onPressed: _isLoadingRequest ? null : _loadHistory,
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
