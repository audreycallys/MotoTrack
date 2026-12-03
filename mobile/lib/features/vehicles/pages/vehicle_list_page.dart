import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';

import '../../auth/pages/login_page.dart';
import '../../auth/services/auth_service.dart';

import '../models/vehicle_model.dart';
import '../services/vehicle_service.dart';

import '../widgets/vehicle_card.dart';
import '../widgets/vehicle_empty_state.dart';

import 'vehicle_form_page.dart';

class VehicleListPage extends StatefulWidget {
  final bool isActive;

  const VehicleListPage({super.key, this.isActive = true});

  @override
  State<VehicleListPage> createState() => _VehicleListPageState();
}

class _VehicleListPageState extends State<VehicleListPage> {
  List<VehicleModel> _vehicles = [];

  bool _isLoading = true;
  bool _isLoadingRequest = false;

  String? _errorMessage;

  int? _deletingVehicleId;

  @override
  void initState() {
    super.initState();

    _loadVehicles();
  }

  @override
  void didUpdateWidget(covariant VehicleListPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!oldWidget.isActive && widget.isActive) {
      _loadVehicles(showLoading: false);
    }
  }

  // ========================================
  // LOAD VEHICLES
  // ========================================

  Future<void> _loadVehicles({bool showLoading = true}) async {
    if (_isLoadingRequest) return;

    _isLoadingRequest = true;

    if (showLoading) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final vehicles = await VehicleService.getVehicles();

      if (!mounted) return;

      setState(() {
        _vehicles = vehicles;
        _errorMessage = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        await _handleExpiredSession();
        return;
      }

      _handleLoadError(error.message);
    } catch (_) {
      if (!mounted) return;

      _handleLoadError('Unable to load motorcycles. Please try again.');
    } finally {
      _isLoadingRequest = false;

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _handleLoadError(String message) {
    if (_vehicles.isEmpty) {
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

      _handleLoadError('Your session has expired. Please sign in again.');
    }
  }

  // ========================================
  // ADD VEHICLE
  // ========================================

  Future<void> _addVehicle() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const VehicleFormPage()),
    );

    if (!mounted) return;

    if (result == true) {
      _showMessage('Motorcycle added successfully.');

      await _loadVehicles(showLoading: false);
    }
  }

  // ========================================
  // EDIT VEHICLE
  // ========================================

  Future<void> _editVehicle(VehicleModel vehicle) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => VehicleFormPage(vehicle: vehicle)),
    );

    if (!mounted) return;

    if (result == true) {
      _showMessage('Motorcycle updated successfully.');

      await _loadVehicles(showLoading: false);
    }
  }

  // ========================================
  // DELETE VEHICLE
  // ========================================

  Future<void> _confirmDelete(VehicleModel vehicle) async {
    if (_deletingVehicleId != null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.modalRadius),
          ),
          icon: const Icon(
            Icons.delete_outline_rounded,
            color: AppColors.error,
            size: 38,
          ),
          title: const Text('Delete Motorcycle?', textAlign: TextAlign.center),
          content: Text(
            'Are you sure you want to remove '
            '${vehicle.fullName} from your garage?',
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
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                minimumSize: const Size(100, AppConstants.compactButtonHeight),
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    await _deleteVehicle(vehicle);
  }

  Future<void> _deleteVehicle(VehicleModel vehicle) async {
    if (_deletingVehicleId != null) return;

    setState(() {
      _deletingVehicleId = vehicle.id;
    });

    try {
      await VehicleService.deleteVehicle(vehicle.id);

      if (!mounted) return;

      setState(() {
        _vehicles.removeWhere((item) => item.id == vehicle.id);
      });

      _showMessage('Motorcycle deleted successfully.');

      await _loadVehicles(showLoading: false);
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        await _handleExpiredSession();
        return;
      }

      _showMessage(error.message, isError: true);
    } catch (_) {
      if (!mounted) return;

      _showMessage(
        'Unable to delete motorcycle. Please try again.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _deletingVehicleId = null;
        });
      }
    }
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
        // ========================================
        // AUTOMOTIVE BACKGROUND
        // ========================================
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

              // Dark overlay for text readability.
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

              // Smooth transition to page background.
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

        // ========================================
        // HEADER CONTENT
        // ========================================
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
                      'YOUR PERSONAL GARAGE',
                      style: TextStyle(
                        color: AppColors.automotiveHighlight,
                        fontSize: 9,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingSm),

                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'My Bike',
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: AppConstants.fontGreeting,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.6,
                            ),
                          ),
                        ),

                        ElevatedButton.icon(
                          onPressed: _deletingVehicleId != null
                              ? null
                              : _addVehicle,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(
                              0,
                              AppConstants.compactButtonHeight,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppConstants.spacingSmd,
                            ),
                          ),
                          icon: const Icon(Icons.add_rounded, size: 19),
                          label: const Text(
                            'Add Bike',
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
                      'Your garage, always within reach.',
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
    if (_isLoading && _vehicles.isEmpty) {
      return _buildLoading();
    }

    if (_errorMessage != null && _vehicles.isEmpty) {
      return _buildError();
    }

    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.white,
      onRefresh: () => _loadVehicles(showLoading: false),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (_vehicles.isEmpty) {
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppConstants.maxContentWidth,
                    ),
                    child: VehicleEmptyState(onAdd: _addVehicle),
                  ),
                ),
              ),
            );
          }

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppConstants.maxContentWidth,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.screenPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildSectionHeader(),

                      const SizedBox(height: AppConstants.spacingMd),

                      ..._vehicles.map(
                        (vehicle) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppConstants.spacingMd,
                          ),
                          child: VehicleCard(
                            vehicle: vehicle,
                            isDeleting: _deletingVehicleId == vehicle.id,
                            onEdit: () => _editVehicle(vehicle),
                            onDelete: () => _confirmDelete(vehicle),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader() {
    final count = _vehicles.length;

    return Row(
      children: [
        const Expanded(
          child: Text(
            'My Garage',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppConstants.fontLg,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.3,
            ),
          ),
        ),

        Text(
          '$count ${count == 1 ? 'motorcycle' : 'motorcycles'}',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppConstants.fontSm,
          ),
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
            'Loading your motorcycles...',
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
              _errorMessage ?? 'Unable to load motorcycles.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppConstants.fontSm,
                height: 1.6,
              ),
            ),

            const SizedBox(height: AppConstants.spacingLg),

            ElevatedButton(
              onPressed: _loadVehicles,
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
