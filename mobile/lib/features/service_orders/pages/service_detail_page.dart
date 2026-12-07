import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';

import '../../auth/pages/login_page.dart';
import '../../auth/services/auth_service.dart';
import '../../vehicles/models/vehicle_model.dart';

import '../models/service_order_model.dart';
import '../models/service_update_model.dart';

import '../services/service_order_service.dart';

import '../widgets/service_status_badge.dart';
import '../widgets/service_timeline.dart';
import '../widgets/service_photo.dart';
import '../widgets/service_progress_updates.dart';
import '../widgets/service_estimate_card.dart';

import '../../payments/widgets/payment_section.dart';

class ServiceDetailPage extends StatefulWidget {
  final int orderId;
  final VehicleModel? vehicle;

  const ServiceDetailPage({super.key, required this.orderId, this.vehicle});

  @override
  State<ServiceDetailPage> createState() => _ServiceDetailPageState();
}

class _ServiceDetailPageState extends State<ServiceDetailPage> {
  ServiceOrderModel? _order;

  List<ServiceUpdateModel> _updates = [];

  bool _isLoading = true;
  bool _isLoadingRequest = false;
  bool _isSubmittingDecision = false;
  bool _decisionNeedsRefresh = false;

  String? _errorMessage;
  String? _updatesError;

  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();

    _loadDetail();
  }

  // ========================================
  // LOAD SERVICE DETAIL
  // ========================================

  Future<void> _loadDetail({bool showLoading = true}) async {
    if (_isLoadingRequest) return;

    setState(() {
      _isLoadingRequest = true;

      if (showLoading && _order == null) {
        _isLoading = true;
      }

      _errorMessage = null;
      _updatesError = null;
    });

    try {
      final order = await ServiceOrderService.getServiceOrderById(
        widget.orderId,
      );

      if (!mounted) return;

      setState(() {
        _order = order;
        _decisionNeedsRefresh = false;
      });

      // Load progress updates independently.
      try {
        final updates = await ServiceOrderService.getServiceUpdates(
          widget.orderId,
        );

        if (!mounted) return;

        setState(() {
          _updates = updates;
          _updatesError = null;
        });
      } on ApiException catch (error) {
        if (!mounted) return;

        if (error.statusCode == 401) {
          await _handleExpiredSession();
          return;
        }

        setState(() {
          _updatesError = error.message;
        });
      } catch (_) {
        if (!mounted) return;

        setState(() {
          _updatesError = 'Unable to load progress updates.';
        });
      }
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        await _handleExpiredSession();
        return;
      }

      _handleError(error.message);
    } catch (_) {
      if (!mounted) return;

      _handleError('Unable to load service details.');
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

      _handleError('Your session has expired. Please sign in again.');
    }
  }

  void _handleError(String message) {
    if (_order == null) {
      setState(() {
        _errorMessage = message;
      });
    } else {
      _showMessage(message, isError: true);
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

  bool _hasText(String? value) {
    return value != null && value.trim().isNotEmpty;
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy, HH:mm').format(date.toLocal());
  }

  // ========================================
  // CONFIRM ESTIMATE DECISION
  // ========================================

  Future<void> _confirmEstimateDecision(bool approved) async {
    final order = _order;

    if (order == null ||
        !order.needsEstimateApproval ||
        _isSubmittingDecision ||
        _isLoadingRequest ||
        _decisionNeedsRefresh) {
      return;
    }

    if (approved && order.estimatedTotal == null) {
      return;
    }

    final color = approved ? AppColors.primary : AppColors.error;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.white,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.modalRadius),
          ),

          icon: Icon(
            approved
                ? Icons.check_circle_outline_rounded
                : Icons.cancel_outlined,
            color: color,
            size: 42,
          ),

          title: Text(
            approved ? 'Approve Estimate?' : 'Reject Estimate?',
            textAlign: TextAlign.center,
          ),

          content: Text(
            approved
                ? 'Do you agree with the estimated '
                      'service cost of '
                      '${_currencyFormat.format(order.estimatedTotal)}? '
                      'The workshop can proceed after '
                      'your approval.'
                : 'Are you sure you want to reject '
                      'this service estimate? The workshop '
                      'will review your decision.',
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
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                minimumSize: const Size(100, AppConstants.compactButtonHeight),
              ),
              child: Text(approved ? 'Approve' : 'Reject'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    await _submitEstimateDecision(approved);
  }

  // ========================================
  // SUBMIT ESTIMATE DECISION
  // ========================================

  Future<void> _submitEstimateDecision(bool approved) async {
    final order = _order;

    if (order == null ||
        !order.needsEstimateApproval ||
        _isSubmittingDecision ||
        _isLoadingRequest ||
        _decisionNeedsRefresh) {
      return;
    }

    if (approved && order.estimatedTotal == null) {
      return;
    }

    setState(() {
      _isSubmittingDecision = true;
      _decisionNeedsRefresh = true;
    });

    try {
      await ServiceOrderService.submitEstimateDecision(
        orderId: order.id,
        approved: approved,
      );

      if (!mounted) return;

      _showMessage(
        approved
            ? 'Service estimate approved successfully.'
            : 'Service estimate rejected successfully.',
      );

      await _loadDetail(showLoading: false);
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        await _handleExpiredSession();
        return;
      }

      _showMessage(error.message, isError: true);

      await _loadDetail(showLoading: false);
    } catch (_) {
      if (!mounted) return;

      _showMessage(
        'Unable to confirm your decision. '
        'Please refresh the service status.',
        isError: true,
      );

      await _loadDetail(showLoading: false);
    } finally {
      if (mounted) {
        setState(() {
          _isSubmittingDecision = false;
        });
      }
    }
  }

  // ========================================
  // MAIN UI
  // ========================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSubmittingDecision,
      child: Scaffold(
        backgroundColor: AppColors.dashboardBackground,

        appBar: AppBar(
          title: Text('Service #${widget.orderId}'),
          actions: [
            IconButton(
              tooltip: 'Refresh service details',

              onPressed: _isLoadingRequest || _isSubmittingDecision
                  ? null
                  : () => _loadDetail(showLoading: false),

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
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _order == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_order == null) {
      return _buildError();
    }

    final order = _order!;

    return RefreshIndicator(
      color: AppColors.primary,

      onRefresh: () async {
        if (_isSubmittingDecision) return;

        await _loadDetail(showLoading: false);
      },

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
                // SERVICE SUMMARY
                // ====================================
                _buildSummary(order),

                // ====================================
                // INSPECTION REPORT
                // ====================================
                if (_hasText(order.inspectionNotes) ||
                    _hasText(order.inspectionImageUrl)) ...[
                  _sectionSpacing(),

                  _buildSection(
                    title: 'Inspection Report',
                    child: _buildInspectionReport(order),
                  ),
                ],

                // ====================================
                // DETAILED SERVICE ESTIMATE
                // ====================================
                if (order.hasEstimate ||
                    order.hasItems ||
                    order.estimatedCompletionAt != null) ...[
                  _sectionSpacing(),

                  ServiceEstimateCard(
                    order: order,

                    isSubmitting: _isSubmittingDecision,

                    actionsEnabled:
                        !_isLoadingRequest &&
                        !_isSubmittingDecision &&
                        !_decisionNeedsRefresh,

                    onApprove: () {
                      _confirmEstimateDecision(true);
                    },

                    onReject: () {
                      _confirmEstimateDecision(false);
                    },
                  ),

                  if (_decisionNeedsRefresh && !_isSubmittingDecision)
                    Padding(
                      padding: const EdgeInsets.only(
                        top: AppConstants.spacingSm,
                      ),
                      child: TextButton.icon(
                        onPressed: _isLoadingRequest
                            ? null
                            : () => _loadDetail(showLoading: false),

                        icon: const Icon(Icons.refresh_rounded),

                        label: const Text('Refresh estimate status'),
                      ),
                    ),
                ],

                // ====================================
                // PAYMENT & INVOICE
                // ====================================
                if (order.isCompleted || order.isHandedOver) ...[
                  _sectionSpacing(),

                  PaymentSection(
                    key: ValueKey(order.id),

                    order: order,

                    onRefreshOrder: () async {
                      await _loadDetail(showLoading: false);
                    },
                  ),
                ],

                // ====================================
                // SERVICE PROGRESS
                // ====================================
                _sectionSpacing(),

                _buildSectionTitle('Service Progress'),

                _titleSpacing(),

                ServiceTimeline(order: order),

                // ====================================
                // REQUEST INFORMATION
                // ====================================
                _sectionSpacing(),

                _buildSection(
                  title: 'Request Information',
                  child: _buildRequestInformation(order),
                ),

                // ====================================
                // PROGRESS UPDATES
                // ====================================
                _sectionSpacing(),

                _buildSectionTitle('Progress Updates'),

                _titleSpacing(),

                if (_updatesError != null)
                  _buildUpdatesError()
                else if (_isLoadingRequest && _updates.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  )
                else
                  ServiceProgressUpdates(updates: _updates),

                // ====================================
                // FINAL SERVICE NOTES
                // ====================================
                if (_hasText(order.finalNotes)) ...[
                  _sectionSpacing(),

                  _buildSection(
                    title: 'Final Service Notes',
                    child: Text(
                      order.finalNotes!,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppConstants.fontSm,
                        height: 1.7,
                      ),
                    ),
                  ),
                ],

                // ====================================
                // VEHICLE HANDOVER
                // ====================================
                if (order.handedOverAt != null) ...[
                  _sectionSpacing(),

                  _buildSection(
                    title: 'Vehicle Handover',
                    child: _buildInformation(
                      'Handed Over At',
                      _formatDate(order.handedOverAt!),
                    ),
                  ),
                ],

                const SizedBox(height: AppConstants.spacingLg),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ========================================
  // SERVICE SUMMARY
  // ========================================

  Widget _buildSummary(ServiceOrderModel order) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),

      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),

        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.045),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,

                decoration: BoxDecoration(
                  color: AppColors.primarySoft,

                  borderRadius: BorderRadius.circular(AppConstants.iconRadius),
                ),

                child: const Icon(
                  Icons.build_rounded,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),

              const SizedBox(width: AppConstants.spacingSmd),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      'Service #${order.id}',

                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppConstants.fontXl,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingXs),

                    Text(
                      DateFormat(
                        'dd MMM yyyy',
                      ).format(order.createdAt.toLocal()),

                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppConstants.fontXs,
                      ),
                    ),
                  ],
                ),
              ),

              ServiceStatusBadge(order: order),
            ],
          ),

          const SizedBox(height: AppConstants.spacingMd),

          const Divider(height: 1, color: AppColors.subtleBorder),

          const SizedBox(height: AppConstants.spacingMd),

          Row(
            children: [
              Container(
                width: 105,
                height: 90,

                padding: const EdgeInsets.all(AppConstants.spacingSm),

                decoration: BoxDecoration(
                  gradient: AppColors.vehicleGradient,

                  borderRadius: BorderRadius.circular(
                    AppConstants.buttonRadius,
                  ),
                ),

                child: Image.asset(
                  AppConstants.motorcycleImage,
                  fit: BoxFit.contain,

                  semanticLabel: 'Illustrative motorcycle image',

                  errorBuilder: (_, __, ___) {
                    return const Icon(
                      Icons.two_wheeler_rounded,
                      color: AppColors.dark,
                      size: 42,
                    );
                  },
                ),
              ),

              const SizedBox(width: AppConstants.spacingMd),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      widget.vehicle?.fullName ?? 'Vehicle #${order.vehicleId}',

                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppConstants.fontLg,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),

                    if (widget.vehicle != null) ...[
                      const SizedBox(height: AppConstants.spacingSm),

                      Text(
                        '${widget.vehicle!.plateNumber}'
                        ' · ${widget.vehicle!.year}',

                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: AppConstants.fontSm,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppConstants.spacingMd),

          _buildCurrentStatus(order),
        ],
      ),
    );
  }

  // ========================================
  // CURRENT SERVICE STATUS
  // ========================================

  Widget _buildCurrentStatus(ServiceOrderModel order) {
    final color = ServiceStatusBadge.getStatusColor(order);

    String title;
    String subtitle;

    IconData icon = Icons.info_outline_rounded;

    switch (order.status) {
      case 'submitted':
        title = 'Request submitted';
        subtitle = 'Awaiting workshop confirmation.';
        icon = Icons.assignment_outlined;
        break;

      case 'received':
        title = 'Motorcycle received';
        subtitle = 'Your motorcycle is at the workshop.';
        icon = Icons.two_wheeler_rounded;
        break;

      case 'inspected':
        title = 'Inspection completed';
        subtitle = 'Preparing your service estimate.';
        icon = Icons.fact_check_outlined;
        break;

      case 'awaiting_approval':
        if (order.estimateStatus == 'approved') {
          title = 'Estimate approved';
          subtitle = 'Awaiting service commencement.';
          icon = Icons.check_circle_outline_rounded;
        } else if (order.estimateStatus == 'rejected') {
          title = 'Estimate rejected';
          subtitle = 'Awaiting workshop follow-up.';
          icon = Icons.cancel_outlined;
        } else {
          title = 'Estimate available';
          subtitle = 'Your service estimate requires approval.';
          icon = Icons.receipt_long_outlined;
        }
        break;

      case 'in_progress':
        title = 'Service in progress';
        subtitle = 'Your motorcycle is being serviced.';
        icon = Icons.build_outlined;
        break;

      case 'final_inspection':
        title = 'Final inspection';
        subtitle = 'The workshop is checking your motorcycle.';
        icon = Icons.fact_check_outlined;
        break;

      case 'completed':
        title = 'Service completed';
        subtitle = 'Awaiting vehicle handover.';
        icon = Icons.check_circle_outline_rounded;
        break;

      case 'handed_over':
        title = 'Vehicle handed over';
        subtitle = 'Your service order is complete.';
        icon = Icons.check_circle_outline_rounded;
        break;

      case 'cancelled':
        title = 'Service cancelled';
        subtitle = 'This service order has been cancelled.';
        icon = Icons.cancel_outlined;
        break;

      default:
        title = order.statusLabel;
        subtitle = 'Current service status.';
    }

    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingSmd),

      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),

        borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
      ),

      child: Row(
        children: [
          Icon(icon, color: color, size: 24),

          const SizedBox(width: AppConstants.spacingSmd),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  title,

                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppConstants.fontSm,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: AppConstants.spacingXs),

                Text(
                  subtitle,

                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppConstants.fontXs,
                    height: 1.5,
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
  // REQUEST INFORMATION
  // ========================================

  Widget _buildRequestInformation(ServiceOrderModel order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        _buildInformation('Submitted Date', _formatDate(order.createdAt)),

        const SizedBox(height: AppConstants.spacingMd),

        _buildInformation(
          'Current Mileage',

          order.mileage == null
              ? 'Not provided'
              : '${NumberFormat.decimalPattern('id_ID').format(order.mileage)} km',
        ),

        const SizedBox(height: AppConstants.spacingMd),

        _buildInformation('Complaint / Service Notes', order.complaint),
      ],
    );
  }

  // ========================================
  // INSPECTION REPORT
  // ========================================

  Widget _buildInspectionReport(ServiceOrderModel order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        if (_hasText(order.inspectionImageUrl))
          ServicePhoto(
            imageUrl: order.inspectionImageUrl!,
            title: 'Inspection Photo',
          ),

        if (_hasText(order.inspectionImageUrl) &&
            _hasText(order.inspectionNotes))
          const SizedBox(height: AppConstants.spacingMd),

        if (_hasText(order.inspectionNotes))
          _buildInformation('Inspection Notes', order.inspectionNotes!),
      ],
    );
  }

  // ========================================
  // REUSABLE UI
  // ========================================

  Widget _sectionSpacing() {
    return const SizedBox(height: AppConstants.sectionSpacing);
  }

  Widget _titleSpacing() {
    return const SizedBox(height: AppConstants.spacingSmd);
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,

      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: AppConstants.fontLg,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
      ),
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        _buildSectionTitle(title),

        _titleSpacing(),

        Container(
          padding: const EdgeInsets.all(AppConstants.cardPadding),

          decoration: BoxDecoration(
            color: AppColors.white,

            borderRadius: BorderRadius.circular(AppConstants.cardRadius),
          ),

          child: child,
        ),
      ],
    );
  }

  Widget _buildInformation(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          label,

          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppConstants.fontXs,
          ),
        ),

        const SizedBox(height: AppConstants.spacingXs),

        Text(
          value,

          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: AppConstants.fontSm,
            fontWeight: FontWeight.w500,
            height: 1.6,
          ),
        ),
      ],
    );
  }

  // ========================================
  // PROGRESS UPDATES ERROR
  // ========================================

  Widget _buildUpdatesError() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),

      decoration: BoxDecoration(
        color: AppColors.white,

        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
      ),

      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            color: AppColors.textSecondary,
            size: 30,
          ),

          const SizedBox(height: AppConstants.spacingSm),

          Text(
            _updatesError ?? 'Unable to load progress updates.',

            textAlign: TextAlign.center,

            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontSm,
            ),
          ),

          TextButton(
            onPressed: _isLoadingRequest || _isSubmittingDecision
                ? null
                : () => _loadDetail(showLoading: false),

            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  // ========================================
  // MAIN ERROR STATE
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
              size: 50,
            ),

            const SizedBox(height: AppConstants.spacingMd),

            Text(
              _errorMessage ?? 'Unable to load service details.',

              textAlign: TextAlign.center,

              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppConstants.fontSm,
                height: 1.6,
              ),
            ),

            const SizedBox(height: AppConstants.spacingLg),

            ElevatedButton(
              onPressed: _isLoadingRequest ? null : _loadDetail,

              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
