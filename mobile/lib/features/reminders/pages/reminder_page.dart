import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';

import '../../auth/pages/login_page.dart';
import '../../auth/services/auth_service.dart';

import '../../vehicles/services/vehicle_service.dart';

import '../../service_orders/pages/service_request_page.dart';

import '../models/reminder_model.dart';

import '../services/reminder_service.dart';

import '../widgets/reminder_overview.dart';
import '../widgets/reminder_schedule_card.dart';

class ReminderPage extends StatefulWidget {
  const ReminderPage({super.key});

  @override
  State<ReminderPage> createState() => _ReminderPageState();
}

class _ReminderPageState extends State<ReminderPage> {
  List<ReminderModel> _reminders = [];

  bool _isLoading = true;
  bool _isLoadingRequest = false;
  bool _isOpeningRequest = false;
  bool _hasLoaded = false;

  String? _errorMessage;

  // ========================================
  // LIFECYCLE
  // ========================================

  @override
  void initState() {
    super.initState();

    _loadReminders();
  }

  // ========================================
  // LOAD REMINDERS
  // ========================================

  Future<void> _loadReminders({bool showLoading = true}) async {
    if (_isLoadingRequest) return;

    setState(() {
      _isLoadingRequest = true;

      if (showLoading) {
        _isLoading = true;
      }

      _errorMessage = null;
    });

    try {
      final reminders = await ReminderService.getReminders();

      if (!mounted) return;

      setState(() {
        _reminders = reminders;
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

      _handleError('Unable to load maintenance reminders.');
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
  // STATISTICS
  // ========================================

  int get _upcomingCount =>
      _reminders.where((reminder) => reminder.isUpcoming).length;

  int get _dueCount => _reminders.where((reminder) => reminder.isDue).length;

  int get _overdueCount =>
      _reminders.where((reminder) => reminder.isOverdue).length;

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

    _showMessage(message, isError: true);
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),

        backgroundColor: isError ? AppColors.error : AppColors.success,
      ),
    );
  }

  // ========================================
  // REQUEST SERVICE
  // ========================================

  Future<void> _openServiceRequest(ReminderModel reminder) async {
    if (_isOpeningRequest) return;

    setState(() {
      _isOpeningRequest = true;
    });

    try {
      final vehicles = await VehicleService.getVehicles();

      if (!mounted) return;

      final vehicleExists = vehicles.any(
        (vehicle) => vehicle.id == reminder.vehicleId,
      );

      if (!vehicleExists) {
        _showMessage(
          'This motorcycle is no longer available '
          'in your garage.',
          isError: true,
        );

        await _loadReminders(showLoading: false);

        return;
      }

      final result = await Navigator.push<bool>(
        context,

        MaterialPageRoute(
          builder: (_) => ServiceRequestPage(
            vehicles: vehicles,

            initialVehicleId: reminder.vehicleId,
          ),
        ),
      );

      if (!mounted) return;

      if (result == true) {
        _showMessage('Service request submitted successfully.');

        await _loadReminders(showLoading: false);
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

      _showMessage(
        'Unable to open service request. '
        'Please try again.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isOpeningRequest = false;
        });
      }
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
        title: const Text('Maintenance Reminders'),

        actions: [
          IconButton(
            tooltip: 'Refresh reminders',

            onPressed: _isLoadingRequest || _isOpeningRequest
                ? null
                : () => _loadReminders(showLoading: false),

            icon: _isLoadingRequest
                ? const SizedBox(
                    width: 18,
                    height: 18,

                    child: CircularProgressIndicator(
                      color: AppColors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.refresh_rounded),
          ),
        ],
      ),

      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading && !_hasLoaded) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
          strokeWidth: 3,
        ),
      );
    }

    if (_errorMessage != null && !_hasLoaded) {
      return _buildError();
    }

    return RefreshIndicator(
      color: AppColors.primary,

      backgroundColor: AppColors.white,

      onRefresh: () => _loadReminders(showLoading: false),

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
                // ====================================
                // MAINTENANCE OVERVIEW
                // ====================================
                ReminderOverview(
                  upcomingCount: _upcomingCount,
                  dueCount: _dueCount,
                  overdueCount: _overdueCount,
                ),

                const SizedBox(height: AppConstants.sectionSpacing),

                // ====================================
                // SCHEDULE HEADER
                // ====================================
                _buildSectionHeader(),

                const SizedBox(height: AppConstants.spacingMd),

                // ====================================
                // REMINDER SCHEDULE
                // ====================================
                if (_reminders.isEmpty)
                  _buildEmptyState()
                else
                  for (int index = 0; index < _reminders.length; index++) ...[
                    ReminderScheduleCard(
                      reminder: _reminders[index],

                      isLast: index == _reminders.length - 1,

                      onRequestService: _isOpeningRequest
                          ? null
                          : () => _openServiceRequest(_reminders[index]),
                    ),

                    if (index < _reminders.length - 1)
                      const SizedBox(height: AppConstants.spacingMd),
                  ],

                if (_isOpeningRequest) ...[
                  const SizedBox(height: AppConstants.spacingLg),

                  const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                      strokeWidth: 2,
                    ),
                  ),
                ],

                const SizedBox(height: AppConstants.sectionSpacing),

                // ====================================
                // MAINTENANCE INFORMATION
                // ====================================
                _buildMaintenanceTip(),

                const SizedBox(height: AppConstants.spacingLg),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ========================================
  // SECTION HEADER
  // ========================================

  Widget _buildSectionHeader() {
    final count = _reminders.length;

    return Row(
      children: [
        const Expanded(
          child: Text(
            'Maintenance Schedule',

            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppConstants.fontLg,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.3,
            ),
          ),
        ),

        const SizedBox(width: AppConstants.spacingSm),

        Text(
          '$count ${count == 1 ? 'reminder' : 'reminders'}',

          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppConstants.fontXs,
          ),
        ),
      ],
    );
  }

  // ========================================
  // EMPTY STATE
  // ========================================

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingLg,
        vertical: 36,
      ),

      decoration: BoxDecoration(
        color: AppColors.white,

        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
      ),

      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,

            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),

            child: const Icon(
              Icons.event_available_outlined,
              color: AppColors.primary,
              size: 36,
            ),
          ),

          const SizedBox(height: AppConstants.spacingLg),

          const Text(
            'No maintenance reminders yet',

            textAlign: TextAlign.center,

            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppConstants.fontLg,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: AppConstants.spacingSm),

          const Text(
            'Your maintenance schedule will appear here '
            'after a qualifying service has been completed.',

            textAlign: TextAlign.center,

            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontSm,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }

  // ========================================
  // MAINTENANCE TIP
  // ========================================

  Widget _buildMaintenanceTip() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),

      decoration: BoxDecoration(
        color: AppColors.primarySoft,

        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
      ),

      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 24),

          SizedBox(width: AppConstants.spacingSmd),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  'A little care goes a long way.',

                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppConstants.fontSm,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                SizedBox(height: AppConstants.spacingSm),

                Text(
                  'Maintenance reminders are based on '
                  'your recorded service history. '
                  'Regular maintenance helps keep '
                  'your motorcycle in good condition.',

                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppConstants.fontXs,
                    height: 1.7,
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
              size: 48,
            ),

            const SizedBox(height: AppConstants.spacingMd),

            const Text(
              'Something went wrong',

              textAlign: TextAlign.center,

              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppConstants.fontLg,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: AppConstants.spacingSm),

            Text(
              _errorMessage ?? 'Unable to load maintenance reminders.',

              textAlign: TextAlign.center,

              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppConstants.fontSm,
                height: 1.6,
              ),
            ),

            const SizedBox(height: AppConstants.spacingLg),

            ElevatedButton(
              onPressed: _isLoadingRequest ? null : _loadReminders,

              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
