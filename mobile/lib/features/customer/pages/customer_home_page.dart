import 'package:flutter/material.dart';

import '../../../core/network/api_service.dart';

import '../../auth/pages/login_page.dart';
import '../../auth/services/auth_service.dart';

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

  String? _errorMessage;

  final GlobalKey _reminderKey = GlobalKey();

  @override
  void initState() {
    super.initState();

    _loadDashboard();
  }

  @override
  void didUpdateWidget(covariant CustomerHomePage oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Refresh when returning to the Home tab.
    if (!oldWidget.isActive && widget.isActive) {
      _loadDashboard(showLoading: false);
    }
  }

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
    } catch (error) {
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

  Future<void> _handleExpiredSession() async {
    try {
      await AuthService.logout();

      if (!mounted) return;

      Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;

      _handleDashboardError();
    }
  }

  void _scrollToReminder() {
    final reminderContext = _reminderKey.currentContext;

    if (reminderContext == null) return;

    Scrollable.ensureVisible(
      reminderContext,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
      alignment: 0.15,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: _buildBody(),
    );
  }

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

    final activeService = dashboard.latestActiveService;

    final serviceVehicle = activeService == null
        ? null
        : dashboard.findVehicleById(activeService.vehicleId);

    return RefreshIndicator(
      color: const Color(0xFFF56413),
      backgroundColor: Colors.white,
      onRefresh: () => _loadDashboard(showLoading: false),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with overlapping vehicle card
                Stack(
                  children: [
                    HomeHeader(
                      profile: dashboard.profile,
                      onProfileTap: () {
                        widget.onNavigate(4);
                      },
                    ),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 196, 20, 0),
                      child: HomeVehicleCard(
                        vehicle: dashboard.primaryVehicle,
                        totalVehicles: dashboard.totalVehicles,
                        onTap: () {
                          widget.onNavigate(1);
                        },
                      ),
                    ),
                  ],
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                        onReminderTap: _scrollToReminder,
                      ),

                      const SizedBox(height: 26),

                      HomeActiveService(
                        order: activeService,
                        vehicle: serviceVehicle,
                        totalActiveServices: dashboard.totalActiveServices,
                        onTap: () {
                          widget.onNavigate(2);
                        },
                      ),

                      const SizedBox(height: 26),

                      Container(
                        key: _reminderKey,
                        child: HomeReminderCard(
                          reminder: dashboard.nearestReminder,
                          onTap: () {
                            widget.onNavigate(2);
                          },
                        ),
                      ),

                      const SizedBox(height: 8),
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

  Widget _buildLoading() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: Color(0xFFF56413), strokeWidth: 3),

          SizedBox(height: 18),

          Text(
            'Loading your dashboard...',
            style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: Color(0xFF6B7280),
              size: 58,
            ),

            const SizedBox(height: 20),

            const Text(
              'Something went wrong',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1C2333),
              ),
            ),

            const SizedBox(height: 10),

            Text(
              _errorMessage ?? 'Unable to load your dashboard.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                height: 1.6,
                color: Color(0xFF6B7280),
              ),
            ),

            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: _loadDashboard,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF56413),
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
