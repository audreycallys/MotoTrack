import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';

import '../../auth/pages/login_page.dart';
import '../../auth/services/auth_service.dart';

import '../../service_orders/models/service_order_model.dart';
import '../../service_orders/services/service_order_service.dart';

import '../../vehicles/models/vehicle_model.dart';
import '../../vehicles/services/vehicle_service.dart';

import '../widgets/invoice_card.dart';

import 'invoice_preview_page.dart';

class InvoiceListPage extends StatefulWidget {
  const InvoiceListPage({super.key});

  @override
  State<InvoiceListPage> createState() => _InvoiceListPageState();
}

class _InvoiceListPageState extends State<InvoiceListPage> {
  final _searchController = TextEditingController();

  List<ServiceOrderModel> _invoices = [];
  List<VehicleModel> _vehicles = [];

  bool _isLoading = true;
  bool _isLoadingRequest = false;
  bool _isOpeningInvoice = false;

  String _searchQuery = '';
  String? _errorMessage;

  // ========================================
  // LIFECYCLE
  // ========================================

  @override
  void initState() {
    super.initState();
    _loadInvoices();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ========================================
  // LOAD INVOICES
  // ========================================

  Future<void> _loadInvoices({bool showLoading = true}) async {
    if (_isLoadingRequest) return;

    _isLoadingRequest = true;

    setState(() {
      if (showLoading) {
        _isLoading = true;
      }

      _errorMessage = null;
    });

    try {
      final results = await Future.wait<Object>([
        ServiceOrderService.getServiceOrders(),
        VehicleService.getVehicles(),
      ]);

      final orders = results[0] as List<ServiceOrderModel>;

      final activeVehicles = results[1] as List<VehicleModel>;

      final invoices = orders.where((order) {
        final number = order.invoiceNumber;

        return number != null &&
            number.trim().isNotEmpty &&
            order.invoiceIssuedAt != null;
      }).toList();

      invoices.sort((a, b) => b.invoiceIssuedAt!.compareTo(a.invoiceIssuedAt!));

      // Resolve vehicles associated with issued invoices.
      final vehicleReferences = await VehicleService.getVehiclesForOrders(
        vehicleIds: invoices.map((order) => order.vehicleId),
        activeVehicles: activeVehicles,
      );

      if (!mounted) return;

      setState(() {
        _invoices = invoices;
        _vehicles = vehicleReferences;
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

      _handleError('Unable to load invoices. Please try again.');
    } finally {
      _isLoadingRequest = false;

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ========================================
  // ERROR HANDLING
  // ========================================

  void _handleError(String message) {
    if (_invoices.isEmpty) {
      setState(() {
        _errorMessage = message;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: AppColors.error),
      );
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

      _handleError('Unable to restore your session.');
    }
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
  // SEARCH
  // ========================================

  List<ServiceOrderModel> get _filteredInvoices {
    final query = _searchQuery.trim().toLowerCase();

    if (query.isEmpty) {
      return _invoices;
    }

    return _invoices.where((order) {
      final vehicle = _findVehicle(order.vehicleId);

      final searchableText = [
        order.invoiceNumber ?? '',
        'Service #${order.id}',
        'Vehicle #${order.vehicleId}',
        vehicle?.fullName ?? '',
        vehicle?.plateNumber ?? '',
      ].join(' ').toLowerCase();

      return searchableText.contains(query);
    }).toList();
  }

  // ========================================
  // OPEN INVOICE PDF
  // ========================================

  Future<void> _openInvoice(ServiceOrderModel order) async {
    if (_isOpeningInvoice) return;

    _isOpeningInvoice = true;

    try {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => InvoicePreviewPage(
            serviceOrderId: order.id,
            invoiceNumber: order.invoiceNumber,
          ),
        ),
      );
    } finally {
      _isOpeningInvoice = false;
    }
  }

  // ========================================
  // MAIN UI
  // ========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dashboardBackground,

      appBar: AppBar(
        title: const Text('Invoices'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _isLoadingRequest
                ? null
                : () {
                    _loadInvoices(showLoading: false);
                  },
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),

      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_errorMessage != null && _invoices.isEmpty) {
      return _buildError();
    }

    final invoices = _filteredInvoices;

    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.white,
      onRefresh: () => _loadInvoices(showLoading: false),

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
                _buildHeader(),

                const SizedBox(height: AppConstants.spacingLg),

                _buildSearch(),

                const SizedBox(height: AppConstants.sectionSpacing),

                _buildSectionTitle(invoices.length),

                const SizedBox(height: AppConstants.spacingSmd),

                if (invoices.isEmpty)
                  _buildEmptyState()
                else
                  ...invoices.map(
                    (order) => Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppConstants.spacingSmd,
                      ),

                      child: InvoiceCard(
                        order: order,
                        vehicle: _findVehicle(order.vehicleId),
                        onTap: () => _openInvoice(order),
                      ),
                    ),
                  ),

                const SizedBox(height: AppConstants.spacingLg),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ========================================
  // HEADER
  // ========================================

  Widget _buildHeader() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your invoices',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.5,
          ),
        ),

        SizedBox(height: AppConstants.spacingXs),

        Text(
          'View and download your service invoices.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppConstants.fontSm,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  // ========================================
  // SEARCH FIELD
  // ========================================

  Widget _buildSearch() {
    return TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,

      onChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
      },

      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: AppConstants.fontSm,
      ),

      decoration: InputDecoration(
        hintText: 'Search invoices...',
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.textSecondary,
        ),

        suffixIcon: _searchQuery.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  _searchController.clear();

                  setState(() {
                    _searchQuery = '';
                  });
                },
                icon: const Icon(Icons.close_rounded),
              ),
      ),
    );
  }

  // ========================================
  // SECTION TITLE
  // ========================================

  Widget _buildSectionTitle(int count) {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'All Invoices',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppConstants.fontLg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        Text(
          '$count ${count == 1 ? 'invoice' : 'invoices'}',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppConstants.fontSm,
          ),
        ),
      ],
    );
  }

  // ========================================
  // EMPTY STATE
  // ========================================

  Widget _buildEmptyState() {
    final hasSearch = _searchQuery.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingXl),

      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
      ),

      child: Column(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Icon(
              hasSearch
                  ? Icons.search_off_rounded
                  : Icons.receipt_long_outlined,
              color: AppColors.primary,
              size: 34,
            ),
          ),

          const SizedBox(height: AppConstants.spacingMd),

          Text(
            hasSearch ? 'No invoices found' : 'No invoices yet',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppConstants.fontMd,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: AppConstants.spacingSm),

          Text(
            hasSearch
                ? 'Try searching with another keyword.'
                : 'Your service invoices will appear here '
                      'once they have been issued.',

            textAlign: TextAlign.center,

            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontSm,
              height: 1.6,
            ),
          ),

          if (hasSearch) ...[
            const SizedBox(height: AppConstants.spacingMd),

            TextButton(
              onPressed: () {
                _searchController.clear();

                setState(() {
                  _searchQuery = '';
                });
              },
              child: const Text('Clear Search'),
            ),
          ],
        ],
      ),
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
              color: AppColors.textSecondary,
              size: 52,
            ),

            const SizedBox(height: AppConstants.spacingMd),

            const Text(
              'Something went wrong',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppConstants.fontLg,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: AppConstants.spacingSm),

            Text(
              _errorMessage ?? 'Unable to load invoices.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppConstants.fontSm,
                height: 1.6,
              ),
            ),

            const SizedBox(height: AppConstants.spacingLg),

            ElevatedButton(
              onPressed: _isLoadingRequest ? null : () => _loadInvoices(),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
