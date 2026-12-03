import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';

import '../../auth/pages/login_page.dart';
import '../../auth/services/auth_service.dart';

import '../../reminders/pages/reminder_page.dart';

import '../models/dashboard_model.dart';
import '../services/dashboard_service.dart';

import '../widgets/home_header.dart';
import '../widgets/home_vehicle_card.dart';
import '../widgets/home_quick_actions.dart';
import '../widgets/home_active_service.dart';
import '../widgets/home_reminder_card.dart';

class CustomerHomePage extends StatefulWidget {
  final ValueChanged<int> onNavigate;
  final bool isActive;

  const CustomerHomePage({
    super.key,
    required this.onNavigate,
    this.isActive = true,
  });

  @override
  State<CustomerHomePage> createState() => _CustomerHomePageState();
}

class _CustomerHomePageState extends State<CustomerHomePage> {
  DashboardModel? _dashboard;

  bool _isLoading = true;
  bool _isLoadingRequest = false;
  bool _isOpeningReminders = false;

  String? _errorMessage;

  // ========================================
  // LIFECYCLE
  // ========================================

  @override
  void initState() {
    super.initState();

    _loadDashboard();
  }

  @override
  void didUpdateWidget(covariant CustomerHomePage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!oldWidget.isActive && widget.isActive) {
      _loadDashboard(showLoading: false);
    }
  }

  // ========================================
  // DASHBOARD DATA
  // ========================================

  Future<void> _loadDashboard({bool showLoading = true}) async {
    if (_isLoadingRequest) return;

    _isLoadingRequest = true;

    if (showLoading) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final dashboard = await DashboardService.getDashboard();

      if (!mounted) return;

      setState(() {
        _dashboard = dashboard;
        _errorMessage = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        await _handleExpiredSession();
        return;
      }

      _handleDashboardError();
    } catch (_) {
      if (!mounted) return;

      _handleDashboardError();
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

  void _handleDashboardError() {
    const message = 'Unable to load dashboard. Please try again.';

    if (_dashboard == null) {
      setState(() {
        _errorMessage = message;
      });
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(message)));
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

      _handleDashboardError();
    }
  }

  // ========================================
  // REMINDER NAVIGATION
  // ========================================

  Future<void> _openReminders() async {
    if (_isOpeningReminders) return;

    _isOpeningReminders = true;

    try {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ReminderPage()),
      );

      if (!mounted) return;

      // Refresh dashboard after returning
      // from maintenance reminders.
      await _loadDashboard(showLoading: false);
    } finally {
      _isOpeningReminders = false;
    }
  }

  // ========================================
  // MAIN UI
  // ========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dashboardBackground,
      body: _buildBody(),
    );
  }

  // ========================================
  // PAGE BODY
  // ========================================

  Widget _buildBody() {
    if (_isLoading && _dashboard == null) {
      return _buildLoading();
    }

    if (_errorMessage != null && _dashboard == null) {
      return _buildError();
    }

    final dashboard = _dashboard;

    if (dashboard == null) {
      return _buildError();
    }

    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.white,

      onRefresh: () => _loadDashboard(showLoading: false),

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

                child: SizedBox(
                  width: double.infinity,

                  child: _buildDashboard(dashboard),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ========================================
  // DASHBOARD CONTENT
  // ========================================

  Widget _buildDashboard(DashboardModel dashboard) {
    final activeService = dashboard.latestActiveService;

    final serviceVehicle = activeService == null
        ? null
        : dashboard.findVehicleById(activeService.vehicleId);

    return ColoredBox(
      color: AppColors.dashboardBackground,

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          // ====================================
          // HEADER & VEHICLE CARD
          // ====================================
          HomeHeader(
            profile: dashboard.profile,

            onProfileTap: () {
              widget.onNavigate(4);
            },

            vehicleCard: HomeVehicleCard(
              vehicle: dashboard.primaryVehicle,

              totalVehicles: dashboard.totalVehicles,

              onTap: () {
                widget.onNavigate(1);
              },
            ),
          ),

          // ====================================
          // MAIN CONTENT
          // ====================================
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.screenPadding,
              AppConstants.spacingSmd,
              AppConstants.screenPadding,
              AppConstants.sectionSpacing,
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                // ==================================
                // ACTIVE SERVICE
                // ==================================
                HomeActiveService(
                  order: activeService,

                  vehicle: serviceVehicle,

                  totalActiveServices: dashboard.totalActiveServices,

                  onTap: () {
                    widget.onNavigate(2);
                  },
                ),

                const SizedBox(height: AppConstants.sectionSpacing),

                // ==================================
                // QUICK ACTIONS
                // ==================================
                HomeQuickActions(
                  onVehiclesTap: () {
                    widget.onNavigate(1);
                  },

                  onServiceTap: () {
                    widget.onNavigate(2);
                  },

                  onHistoryTap: () {
                    widget.onNavigate(3);
                  },

                  onReminderTap: _openReminders,
                ),

                const SizedBox(height: AppConstants.sectionSpacing),

                // ==================================
                // MAINTENANCE REMINDER
                // ==================================
                SizedBox(
                  width: double.infinity,

                  child: HomeReminderCard(
                    reminder: dashboard.nearestReminder,

                    onTap: _openReminders,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ========================================
  // LOADING STATE
  // ========================================

  Widget _buildLoading() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,

        children: [
          CircularProgressIndicator(color: AppColors.primary, strokeWidth: 3),

          SizedBox(height: AppConstants.spacingMd),

          Text(
            'Loading your dashboard...',

            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontSm,
            ),
          ),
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
              size: 55,
            ),

            const SizedBox(height: AppConstants.spacingMlg),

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
              _errorMessage ?? 'Unable to load your dashboard.',

              textAlign: TextAlign.center,

              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.6,
              ),
            ),

            const SizedBox(height: AppConstants.spacingLg),

            ElevatedButton(
              onPressed: _loadDashboard,

              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
