import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';

import '../../auth/pages/login_page.dart';
import '../../auth/services/auth_service.dart';

import '../../vehicles/models/vehicle_model.dart';
import '../../vehicles/services/vehicle_service.dart';

import '../models/service_order_model.dart';
import '../services/service_order_service.dart';
import '../widgets/service_order_card.dart';

import 'service_request_page.dart';
import 'service_detail_page.dart';

class ServiceListPage extends StatefulWidget {
  final bool isActive;
  final VoidCallback? onNavigateToVehicles;

  const ServiceListPage({
    super.key,
    this.isActive = true,
    this.onNavigateToVehicles,
  });

  @override
  State<ServiceListPage> createState() => _ServiceListPageState();
}

class _ServiceListPageState extends State<ServiceListPage> {
  List<ServiceOrderModel> _orders = [];

  List<VehicleModel> _vehicles = [];

  bool _isLoading = true;
  bool _isLoadingRequest = false;
  bool _isOpeningRequest = false;

  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _loadData();
  }

  @override
  void didUpdateWidget(covariant ServiceListPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!oldWidget.isActive && widget.isActive) {
      _loadData(showLoading: false);
    }
  }

  // ========================================
  // LOAD DATA
  // ========================================

  Future<void> _loadData({bool showLoading = true}) async {
    if (_isLoadingRequest) return;

    _isLoadingRequest = true;

    if (showLoading) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final results = await Future.wait<Object>([
        ServiceOrderService.getActiveServiceOrders(),
        VehicleService.getVehicles(),
      ]);

      if (!mounted) return;

      setState(() {
        _orders = results[0] as List<ServiceOrderModel>;

        _vehicles = results[1] as List<VehicleModel>;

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

      _handleError('Unable to load service orders. Please try again.');
    } finally {
      _isLoadingRequest = false;

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _handleError(String message) {
    if (_orders.isEmpty) {
      setState(() {
        _errorMessage = message;
      });
    } else {
      _showMessage(message, isError: true);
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

  VehicleModel? _findVehicle(int vehicleId) {
    for (final vehicle in _vehicles) {
      if (vehicle.id == vehicleId) {
        return vehicle;
      }
    }

    return null;
  }

  // ========================================
  // NEW SERVICE REQUEST
  // ========================================

  Future<void> _openServiceRequest() async {
    if (_isOpeningRequest) return;

    setState(() {
      _isOpeningRequest = true;
    });

    try {
      final vehicles = await VehicleService.getVehicles();

      if (!mounted) return;

      setState(() {
        _vehicles = vehicles;
      });

      if (vehicles.isEmpty) {
        await _showNoVehicleDialog();
        return;
      }

      final result = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => ServiceRequestPage(vehicles: vehicles),
        ),
      );

      if (!mounted) return;

      if (result == true) {
        _showMessage('Service request submitted successfully.');

        await _loadData(showLoading: false);
      }
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        await _handleExpiredSession();
        return;
      }

      _showMessage(error.message, isError: true);
    } catch (_) {
      if (!mounted) return;

      _showMessage('Unable to open service request.', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isOpeningRequest = false;
        });
      }
    }
  }

  Future<void> _showNoVehicleDialog() async {
    final goToVehicles = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.modalRadius),
          ),
          icon: const Icon(
            Icons.two_wheeler_outlined,
            color: AppColors.primary,
            size: 40,
          ),
          title: const Text('No Motorcycle Found', textAlign: TextAlign.center),
          content: const Text(
            'Please register a motorcycle before '
            'submitting a service request.',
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

            if (widget.onNavigateToVehicles != null)
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(dialogContext, true);
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, AppConstants.compactButtonHeight),
                ),
                child: const Text('My Bike'),
              ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (goToVehicles == true) {
      widget.onNavigateToVehicles?.call();
    }
  }

  // ========================================
  // SERVICE DETAIL
  // ========================================

  Future<void> _openServiceDetail(ServiceOrderModel order) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => ServiceDetailPage(
          orderId: order.id,
          vehicle: _findVehicle(order.vehicleId),
        ),
      ),
    );

    if (!mounted) return;

    await _loadData(showLoading: false);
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
  // UI
  // ========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dashboardBackground,
      body: Column(
        children: [
          _buildHeader(),

          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Stack(
      children: [
        Positioned.fill(
          child: Stack(
            fit: StackFit.expand,
            children: [
              const ColoredBox(color: AppColors.dark),

              Image.asset(
                AppConstants.automotiveHeader,
                fit: BoxFit.cover,
                alignment: Alignment.center,
                errorBuilder: (_, __, ___) {
                  return const SizedBox.shrink();
                },
              ),

              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xE6111827),
                      Color(0x99111827),
                      Color(0x66111827),
                    ],
                    stops: [0, 0.6, 1],
                  ),
                ),
              ),

              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.transparent,
                      AppColors.dashboardBackground,
                    ],
                    stops: [0, 0.72, 1],
                  ),
                ),
              ),
            ],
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'MOTORCYCLE CARE',
                      style: TextStyle(
                        color: AppColors.automotiveHighlight,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.1,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingSm),

                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Service',
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: AppConstants.fontGreeting,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.6,
                            ),
                          ),
                        ),

                        ElevatedButton.icon(
                          onPressed: _isOpeningRequest
                              ? null
                              : _openServiceRequest,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(
                              0,
                              AppConstants.compactButtonHeight,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppConstants.spacingSmd,
                            ),
                          ),
                          icon: _isOpeningRequest
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    color: AppColors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.add_rounded, size: 19),
                          label: const Text(
                            'New Request',
                            style: TextStyle(
                              fontSize: AppConstants.fontSm,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppConstants.spacingSm),

                    const Text(
                      'Manage and track your motorcycle services.',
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

  Widget _buildBody() {
    if (_isLoading && _orders.isEmpty) {
      return _buildLoading();
    }

    if (_errorMessage != null && _orders.isEmpty) {
      return _buildError();
    }

    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.white,
      onRefresh: () => _loadData(showLoading: false),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: AppConstants.maxContentWidth,
                  minHeight: constraints.maxHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.screenPadding),
                  child: _orders.isEmpty
                      ? _buildEmptyState()
                      : _buildServiceList(),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildServiceList() {
    final count = _orders.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Active Services',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppConstants.fontLg,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.3,
                ),
              ),
            ),

            Text(
              '$count ${count == 1 ? 'service order' : 'service orders'}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppConstants.fontXs,
              ),
            ),
          ],
        ),

        const SizedBox(height: AppConstants.spacingMd),

        ..._orders.map(
          (order) => Padding(
            padding: const EdgeInsets.only(bottom: AppConstants.spacingMd),
            child: ServiceOrderCard(
              order: order,
              vehicle: _findVehicle(order.vehicleId),
              onTap: () => _openServiceDetail(order),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 90,
          height: 90,
          decoration: const BoxDecoration(
            color: AppColors.primarySoft,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.build_outlined,
            color: AppColors.primary,
            size: 43,
          ),
        ),

        const SizedBox(height: AppConstants.spacingLg),

        const Text(
          'No active services',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: AppConstants.fontXl,
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: AppConstants.spacingSm),

        const Text(
          'Submit a service request to start '
          'taking care of your motorcycle.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppConstants.fontSm,
            height: 1.7,
          ),
        ),

        const SizedBox(height: AppConstants.spacingLg),

        ElevatedButton.icon(
          onPressed: _isOpeningRequest ? null : _openServiceRequest,
          icon: const Icon(Icons.add_rounded),
          label: const Text('New Service Request'),
        ),
      ],
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: AppColors.primary, strokeWidth: 3),

          SizedBox(height: AppConstants.spacingMd),

          Text(
            'Loading your service orders...',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontSm,
            ),
          ),
        ],
      ),
    );
  }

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
              size: 55,
            ),

            const SizedBox(height: AppConstants.spacingMd),

            const Text(
              'Something went wrong',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppConstants.fontXl,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: AppConstants.spacingSm),

            Text(
              _errorMessage ?? 'Unable to load service orders.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppConstants.fontSm,
                height: 1.6,
              ),
            ),

            const SizedBox(height: AppConstants.spacingLg),

            ElevatedButton(
              onPressed: _loadData,
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
