import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';

import '../../auth/pages/login_page.dart';
import '../../auth/services/auth_service.dart';

import '../../service_orders/models/service_order_model.dart';
import '../../service_orders/pages/service_detail_page.dart';

import '../../vehicles/models/vehicle_model.dart';
import '../../vehicles/services/vehicle_service.dart';

import '../services/history_service.dart';

import '../widgets/history_card.dart';
import '../widgets/history_empty_state.dart';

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

      if (!mounted) return;

      setState(() {
        _history = results[0] as List<ServiceOrderModel>;

        _vehicles = results[1] as List<VehicleModel>;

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

  // ========================================
  // SESSION HANDLING
  // ========================================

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

      _handleError(
        'Your session has expired. '
        'Please sign in again.',
      );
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
  // SEARCH AND FILTER
  // ========================================

  bool get _isFiltered =>
      _selectedFilter != 'all' || _searchQuery.trim().isNotEmpty;

  List<ServiceOrderModel> get _filteredHistory {
    final query = _searchQuery.trim().toLowerCase();

    return _history.where((order) {
      // STATUS FILTER
      if (_selectedFilter == 'completed' && !order.isHandedOver) {
        return false;
      }

      if (_selectedFilter == 'cancelled' && !order.isCancelled) {
        return false;
      }

      // SEARCH FILTER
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
  // OPEN SERVICE DETAILS
  // ========================================

  Future<void> _openServiceDetail(ServiceOrderModel order) async {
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
          _buildHeader(),

          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  // ========================================
  // AUTOMOTIVE HEADER
  // ========================================

  Widget _buildHeader() {
    return Stack(
      children: [
        // BACKGROUND IMAGE
        Positioned.fill(
          child: Image.asset(
            AppConstants.automotiveHeader,

            fit: BoxFit.cover,
            alignment: Alignment.center,

            errorBuilder: (_, __, ___) {
              return const ColoredBox(color: AppColors.dark);
            },
          ),
        ),

        // DARK OVERLAY
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,

                colors: [
                  Color(0xE6111827),
                  Color(0x99111827),
                  Color(0x66111827),
                ],

                stops: [0.0, 0.6, 1.0],
              ),
            ),
          ),
        ),

        // BOTTOM FADE
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,

                colors: [
                  Colors.transparent,
                  Colors.transparent,
                  AppColors.dashboardBackground,
                ],

                stops: [0.0, 0.72, 1.0],
              ),
            ),
          ),
        ),

        SafeArea(
          bottom: false,

          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.maxContentWidth,
              ),

              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.screenPadding,
                  AppConstants.spacingLg,
                  AppConstants.screenPadding,
                  AppConstants.spacingXl,
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  children: [
                    const Text(
                      'YOUR SERVICE JOURNEY',

                      style: TextStyle(
                        color: AppColors.automotiveHighlight,

                        fontSize: AppConstants.fontXs,

                        fontWeight: FontWeight.w600,

                        letterSpacing: 1.2,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingSm),

                    const Text(
                      'History',

                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.8,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingSm),

                    const Text(
                      'Keep track of your past '
                      'motorcycle services.',

                      style: TextStyle(
                        color: AppColors.textOnDark,

                        fontSize: AppConstants.fontSm,

                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingLg),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ========================================
  // PAGE BODY
  // ========================================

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

    return RefreshIndicator(
      color: AppColors.primary,

      onRefresh: () => _loadHistory(showLoading: false),

      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),

        padding: const EdgeInsets.fromLTRB(
          AppConstants.screenPadding,
          AppConstants.spacingLg,
          AppConstants.screenPadding,
          AppConstants.spacingLg,
        ),

        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxContentWidth,
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                _buildSearchField(),

                const SizedBox(height: AppConstants.spacingMd),

                _buildFilters(),

                const SizedBox(height: AppConstants.sectionSpacing),

                _buildSectionHeader(history.length),

                const SizedBox(height: AppConstants.spacingMd),

                if (history.isEmpty)
                  HistoryEmptyState(
                    isFiltered: _isFiltered,

                    onClearFilters: _clearFilters,
                  )
                else
                  for (int index = 0; index < history.length; index++) ...[
                    HistoryCard(
                      order: history[index],

                      vehicle: _findVehicle(history[index].vehicleId),

                      onTap: () {
                        _openServiceDetail(history[index]);
                      },
                    ),

                    if (index < history.length - 1)
                      const SizedBox(height: AppConstants.spacingMd),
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
        hintText: 'Search service or motorcycle...',

        hintStyle: const TextStyle(
          fontSize: AppConstants.fontSm,
          color: AppColors.textSecondary,
        ),

        filled: true,
        fillColor: AppColors.white,

        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.textSecondary,
          size: 22,
        ),

        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                onPressed: () {
                  _searchController.clear();

                  setState(() {
                    _searchQuery = '';
                  });
                },

                icon: const Icon(Icons.close_rounded, size: 19),
              )
            : null,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingMd,
          vertical: 15,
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
  // FILTER OPTIONS
  // ========================================

  Widget _buildFilters() {
    return Row(
      children: [
        Expanded(
          child: _buildFilter(label: 'All', value: 'all'),
        ),

        const SizedBox(width: AppConstants.spacingSm),

        Expanded(
          flex: 2,

          child: _buildFilter(label: 'Completed', value: 'completed'),
        ),

        const SizedBox(width: AppConstants.spacingSm),

        Expanded(
          flex: 2,

          child: _buildFilter(label: 'Cancelled', value: 'cancelled'),
        ),
      ],
    );
  }

  Widget _buildFilter({required String label, required String value}) {
    final selected = _selectedFilter == value;

    return Material(
      color: selected ? AppColors.primary : AppColors.white,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.buttonRadius),

        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.subtleBorder,
        ),
      ),

      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: () {
          setState(() {
            _selectedFilter = value;
          });
        },

        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 12),

          child: Text(
            label,

            textAlign: TextAlign.center,

            style: TextStyle(
              color: selected ? AppColors.white : AppColors.textSecondary,

              fontSize: AppConstants.fontSm,

              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  // ========================================
  // SECTION HEADER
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
