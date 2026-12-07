import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';
import '../../../core/utils/currency_formatter.dart';

import '../../auth/pages/login_page.dart';
import '../../auth/services/auth_service.dart';

import '../../service_orders/widgets/service_status_badge.dart';

import '../models/admin_service_order_model.dart';
import '../services/admin_service_order_service.dart';

import '../widgets/admin_order_action_bar.dart';
import '../widgets/admin_order_payment_action.dart';

import 'admin_inspection_page.dart';
import 'admin_estimate_page.dart';
import 'admin_progress_photo_page.dart';
import 'admin_service_completion_page.dart';

class AdminOrderDetailPage extends StatefulWidget {
  final int orderId;

  const AdminOrderDetailPage({super.key, required this.orderId});

  @override
  State<AdminOrderDetailPage> createState() => _AdminOrderDetailPageState();
}

class _AdminOrderDetailPageState extends State<AdminOrderDetailPage> {
  AdminServiceOrderModel? _serviceOrder;

  bool _isLoading = true;
  bool _isLoadingRequest = false;
  bool _isProcessingAction = false;
  bool _isOpeningInspection = false;
  bool _isOpeningEstimate = false;
  bool _isConfirmingReceive = false;
  bool _isOpeningProgressPhoto = false;
  bool _isConfirmingServiceAction = false;
  bool _isOpeningCompletion = false;
  bool _isProcessingPayment = false;
  bool _isOrderVerified = false;

  String? _errorMessage;

  bool get _isBusy =>
      _isLoadingRequest ||
      _isProcessingAction ||
      _isOpeningInspection ||
      _isOpeningEstimate ||
      _isConfirmingReceive ||
      _isOpeningProgressPhoto ||
      _isConfirmingServiceAction ||
      _isOpeningCompletion ||
      _isProcessingPayment;

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  // ========================================
  // LOAD SERVICE ORDER
  // ========================================

  Future<void> _loadOrder() async {
    if (_isLoadingRequest || !mounted) return;

    setState(() {
      _isLoadingRequest = true;
      _isLoading = _serviceOrder == null;
      _isOrderVerified = false;
      _errorMessage = null;
    });

    try {
      final serviceOrder = await AdminServiceOrderService.getServiceOrderById(
        widget.orderId,
      );

      if (!mounted) return;

      setState(() {
        _serviceOrder = serviceOrder;
        _isOrderVerified = true;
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

      debugPrint('Admin order detail error: $error');

      _handleError('Failed to load service order. Please try again.');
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
  // ERROR HANDLING
  // ========================================

  void _handleError(String message) {
    if (_serviceOrder == null) {
      setState(() {
        _errorMessage = message;
      });

      return;
    }

    _showMessage(message, isError: true);
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isError ? AppColors.error : AppColors.success,

        content: Text(message),
      ),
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
  // RECEIVE VEHICLE CONFIRMATION
  // ========================================

  Future<void> _confirmReceiveVehicle() async {
    if (_isBusy) return;

    final serviceOrder = _serviceOrder;

    if (serviceOrder == null || serviceOrder.order.status != 'submitted') {
      return;
    }

    setState(() {
      _isConfirmingReceive = true;
    });

    bool? confirmed;

    try {
      confirmed = await showDialog<bool>(
        context: context,

        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: AppColors.white,
            surfaceTintColor: Colors.transparent,

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.modalRadius),
            ),

            icon: const Icon(
              Icons.two_wheeler_rounded,
              color: AppColors.primary,
              size: 40,
            ),

            title: const Text('Receive Vehicle?', textAlign: TextAlign.center),

            content: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                Text(
                  'Confirm that ${serviceOrder.vehicleName} '
                  'has arrived at the workshop.',

                  textAlign: TextAlign.center,

                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppConstants.fontSm,
                    height: 1.6,
                  ),
                ),

                const SizedBox(height: AppConstants.spacingMd),

                Container(
                  width: double.infinity,

                  padding: const EdgeInsets.all(AppConstants.spacingSmd),

                  decoration: BoxDecoration(
                    color: AppColors.softSurface,

                    borderRadius: BorderRadius.circular(
                      AppConstants.smallRadius,
                    ),
                  ),

                  child: const Text(
                    'The service status will change to '
                    'Received and the vehicle will be ready '
                    'for inspection.',

                    textAlign: TextAlign.center,

                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: AppConstants.fontXs,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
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
                  minimumSize: const Size(
                    100,
                    AppConstants.compactButtonHeight,
                  ),
                ),

                child: const Text('Confirm'),
              ),
            ],
          );
        },
      );
    } finally {
      if (mounted) {
        setState(() {
          _isConfirmingReceive = false;
        });
      }
    }

    if (!mounted || confirmed != true) return;

    await _receiveVehicle();
  }

  // ========================================
  // RECEIVE VEHICLE API
  // ========================================

  Future<void> _receiveVehicle() async {
    if (_isBusy) return;

    if (_serviceOrder?.order.status != 'submitted') {
      return;
    }

    setState(() {
      _isProcessingAction = true;
    });

    try {
      await AdminServiceOrderService.receiveVehicle(widget.orderId);

      if (!mounted) return;

      _showMessage('Vehicle received successfully.');

      await _loadOrder();
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        await _handleSessionExpired();
        return;
      }

      _handleError(error.message);

      if (error.statusCode == 400 || error.statusCode == 409) {
        await _loadOrder();
      }
    } catch (error) {
      if (!mounted) return;

      debugPrint('Receive vehicle error: $error');

      _handleError('Unable to receive vehicle. Please try again.');

      await _loadOrder();
    } finally {
      if (mounted) {
        setState(() {
          _isProcessingAction = false;
        });
      }
    }
  }

  // ========================================
  // OPEN INSPECTION FORM
  // ========================================

  Future<void> _openInspection() async {
    if (_isBusy) return;

    final serviceOrder = _serviceOrder;

    if (serviceOrder == null) return;

    final status = serviceOrder.order.status;

    if (status != 'received' && status != 'inspected') {
      return;
    }

    setState(() {
      _isOpeningInspection = true;
    });

    try {
      await Navigator.push<bool>(
        context,

        MaterialPageRoute(
          builder: (_) => AdminInspectionPage(serviceOrder: serviceOrder),
        ),
      );

      if (!mounted) return;

      // Refresh even if the inspection form was cancelled.
      // A photo may have been uploaded before leaving.
      await _loadOrder();
    } finally {
      if (mounted) {
        setState(() {
          _isOpeningInspection = false;
        });
      }
    }
  }

  // ========================================
  // OPEN ESTIMATE FORM
  // ========================================

  Future<void> _openEstimate() async {
    if (_isBusy) return;

    final serviceOrder = _serviceOrder;

    if (serviceOrder == null) return;

    final order = serviceOrder.order;

    if (order.status != 'inspected' || order.estimateStatus != 'draft') {
      return;
    }

    setState(() {
      _isOpeningEstimate = true;
    });

    try {
      await Navigator.push<bool>(
        context,

        MaterialPageRoute(
          builder: (_) => AdminEstimatePage(serviceOrder: serviceOrder),
        ),
      );

      if (!mounted) return;

      await _loadOrder();
    } finally {
      if (mounted) {
        setState(() {
          _isOpeningEstimate = false;
        });
      }
    }
  }

  // ========================================
  // CONFIRM SERVICE ACTION
  // ========================================

  Future<bool> _confirmServiceAction({
    required String title,
    required String description,
    required String confirmLabel,
    required IconData icon,
    required Color color,
  }) async {
    if (_isBusy) return false;

    setState(() {
      _isConfirmingServiceAction = true;
    });

    try {
      final confirmed = await showDialog<bool>(
        context: context,

        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: AppColors.white,
            surfaceTintColor: Colors.transparent,

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.modalRadius),
            ),

            icon: Icon(icon, color: color, size: 40),

            title: Text(title, textAlign: TextAlign.center),

            content: Text(
              description,
              textAlign: TextAlign.center,

              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppConstants.fontSm,
                height: 1.6,
              ),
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
                  foregroundColor: AppColors.white,

                  minimumSize: const Size(
                    100,
                    AppConstants.compactButtonHeight,
                  ),
                ),

                child: Text(confirmLabel),
              ),
            ],
          );
        },
      );

      return mounted && confirmed == true;
    } finally {
      if (mounted) {
        setState(() {
          _isConfirmingServiceAction = false;
        });
      }
    }
  }

  // ========================================
  // EXECUTE SERVICE ACTION
  // ========================================

  Future<void> _executeServiceAction({
    required Future<void> Function() action,
    required String successMessage,
    required String errorMessage,
  }) async {
    if (_isBusy || !mounted) return;

    setState(() {
      _isProcessingAction = true;
    });

    try {
      await action();

      if (!mounted) return;

      _showMessage(successMessage);

      await _loadOrder();
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        await _handleSessionExpired();
        return;
      }

      _handleError(error.message);

      await _loadOrder();
    } catch (error) {
      if (!mounted) return;

      debugPrint('Service action error: $error');

      _handleError(errorMessage);

      await _loadOrder();
    } finally {
      if (mounted) {
        setState(() {
          _isProcessingAction = false;
        });
      }
    }
  }

  // ========================================
  // START SERVICE
  // ========================================

  Future<void> _startService() async {
    if (_isBusy) return;

    final order = _serviceOrder?.order;

    if (order == null ||
        order.status != 'awaiting_approval' ||
        !order.isEstimateApproved) {
      return;
    }

    final confirmed = await _confirmServiceAction(
      title: 'Start Service?',
      description:
          'The customer has approved the estimate. '
          'Confirm that the motorcycle service '
          'is ready to begin.',
      confirmLabel: 'Start Service',
      icon: Icons.play_circle_outline_rounded,
      color: AppColors.primary,
    );

    if (!mounted || !confirmed) return;

    await _executeServiceAction(
      action: () {
        return AdminServiceOrderService.startService(widget.orderId);
      },

      successMessage: 'Service started successfully.',

      errorMessage: 'Unable to start service. Please try again.',
    );
  }

  // ========================================
  // CANCEL REJECTED ORDER
  // ========================================

  Future<void> _cancelRejectedOrder() async {
    if (_isBusy) return;

    final order = _serviceOrder?.order;

    if (order == null ||
        order.status != 'awaiting_approval' ||
        !order.isEstimateRejected) {
      return;
    }

    final confirmed = await _confirmServiceAction(
      title: 'Cancel & Return Vehicle?',
      description:
          'The customer has rejected the service estimate. '
          'Only confirm after the motorcycle has been '
          'returned to the customer. '
          'This action will cancel the service order.',
      confirmLabel: 'Confirm Return',
      icon: Icons.assignment_return_outlined,
      color: AppColors.error,
    );

    if (!mounted || !confirmed) return;

    await _executeServiceAction(
      action: () {
        return AdminServiceOrderService.cancelRejectedOrder(widget.orderId);
      },

      successMessage: 'Vehicle returned and service order cancelled.',

      errorMessage: 'Unable to cancel service order. Please try again.',
    );
  }

  // ========================================
  // OPEN PROGRESS PHOTO FORM
  // ========================================

  Future<void> _openProgressPhoto() async {
    if (_isBusy) return;

    final serviceOrder = _serviceOrder;

    if (serviceOrder == null) return;

    final status = serviceOrder.order.status;

    if (status != 'in_progress' && status != 'final_inspection') {
      return;
    }

    setState(() {
      _isOpeningProgressPhoto = true;
    });

    try {
      await Navigator.push<bool>(
        context,

        MaterialPageRoute(
          builder: (_) => AdminProgressPhotoPage(serviceOrder: serviceOrder),
        ),
      );

      if (!mounted) return;

      await _loadOrder();
    } finally {
      if (mounted) {
        setState(() {
          _isOpeningProgressPhoto = false;
        });
      }
    }
  }

  // ========================================
  // OPEN SERVICE COMPLETION FORM
  // ========================================

  Future<void> _openCompletionForm(AdminCompletionMode mode) async {
    if (_isBusy) return;

    final serviceOrder = _serviceOrder;

    if (serviceOrder == null) return;

    final expectedStatus = mode == AdminCompletionMode.completion
        ? 'final_inspection'
        : 'in_progress';

    if (serviceOrder.order.status != expectedStatus) {
      return;
    }

    setState(() {
      _isOpeningCompletion = true;
    });

    try {
      await Navigator.push<bool>(
        context,

        MaterialPageRoute(
          builder: (_) => AdminServiceCompletionPage(
            serviceOrder: serviceOrder,
            mode: mode,
          ),
        ),
      );

      if (!mounted) return;

      await _loadOrder();
    } finally {
      if (mounted) {
        setState(() {
          _isOpeningCompletion = false;
        });
      }
    }
  }

  // ========================================
  // START FINAL INSPECTION
  // ========================================

  Future<void> _openFinalInspection() async {
    await _openCompletionForm(AdminCompletionMode.finalInspection);
  }

  // ========================================
  // COMPLETE SERVICE
  // ========================================

  Future<void> _openCompleteService() async {
    await _openCompletionForm(AdminCompletionMode.completion);
  }

  // ========================================
  // PAYMENT PROCESSING STATE
  // ========================================

  void _onPaymentProcessingChanged(bool isProcessing) {
    if (!mounted || _isProcessingPayment == isProcessing) {
      return;
    }

    setState(() {
      _isProcessingPayment = isProcessing;
    });
  }

  // ========================================
  // REFRESH AFTER PAYMENT ACTION
  // ========================================

  Future<void> _refreshAfterPaymentAction() async {
    if (!mounted) return;

    await _loadOrder();
  }

  // ========================================
  // REFRESH
  // ========================================

  Future<void> _refreshOrder() async {
    if (_isBusy) return;

    await _loadOrder();
  }

  // ========================================
  // FORMAT HELPERS
  // ========================================

  String _formatDate(DateTime? date) {
    if (date == null) return '-';

    final wib = date.toUtc().add(const Duration(hours: 7));

    return '${DateFormat('dd MMM yyyy, HH:mm').format(wib)} WIB';
  }

  String _formatMoney(double? amount) {
    return CurrencyFormatter.format(amount);
  }

  String _displayText(String? value) {
    if (value == null || value.trim().isEmpty) {
      return '-';
    }

    return value;
  }

  String _getCurrentStage(AdminServiceOrderModel serviceOrder) {
    final order = serviceOrder.order;

    switch (order.status) {
      case 'submitted':
        return 'Waiting for vehicle arrival';

      case 'received':
        return 'Vehicle received. Inspection required.';

      case 'inspected':
        return 'Inspection completed. Prepare an estimate.';

      case 'awaiting_approval':
        if (order.isEstimateApproved) {
          return 'Estimate approved. Ready to start service.';
        }

        if (order.isEstimateRejected) {
          return 'Customer has rejected the estimate.';
        }

        return 'Waiting for customer approval';

      case 'in_progress':
        return 'Motorcycle service is in progress';

      case 'final_inspection':
        return 'Performing final vehicle inspection';

      case 'completed':
        return 'Service completed. Pending handover.';

      case 'handed_over':
        return 'Vehicle has been handed over';

      case 'cancelled':
        return 'Service order has been cancelled';

      default:
        return order.statusLabel;
    }
  }

  // ========================================
  // BUILD PAGE
  // ========================================

  @override
  Widget build(BuildContext context) {
    final serviceOrder = _serviceOrder;

    return PopScope(
      canPop: !_isProcessingAction && !_isProcessingPayment,

      child: Scaffold(
        backgroundColor: AppColors.dashboardBackground,

        appBar: AppBar(
          title: Text('Service #${widget.orderId}'),

          automaticallyImplyLeading:
              !_isProcessingAction && !_isProcessingPayment,

          actions: [
            IconButton(
              tooltip: 'Refresh',

              onPressed: _isBusy ? null : _refreshOrder,

              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),

        body: SafeArea(
          child: Column(
            children: [
              if (_isLoadingRequest && serviceOrder != null)
                const LinearProgressIndicator(
                  minHeight: 2,
                  color: AppColors.primary,
                ),

              Expanded(child: _buildBody()),
            ],
          ),
        ),

        // ACTIONS BASED ON SERVICE STATUS
        bottomNavigationBar: serviceOrder == null
            ? null
            : serviceOrder.order.status == 'completed' ||
                  serviceOrder.order.status == 'handed_over'
            ? AdminOrderPaymentAction(
                key: ValueKey(serviceOrder.id),
                serviceOrder: serviceOrder,

                isProcessing:
                    _isLoadingRequest ||
                    _isProcessingAction ||
                    _isOpeningCompletion,

                isOrderVerified: _isOrderVerified,

                onChanged: _refreshAfterPaymentAction,

                onProcessingChanged: _onPaymentProcessingChanged,
              )
            : AdminOrderActionBar(
                serviceOrder: serviceOrder,
                isProcessing: _isBusy || !_isOrderVerified,

                onReceiveVehicle: _confirmReceiveVehicle,

                onInspectVehicle: _openInspection,

                onUpdateInspectionPhoto: _openInspection,

                onCreateEstimate: _openEstimate,

                onStartService: _startService,

                onUploadProgressPhoto: _openProgressPhoto,

                onCancelOrder: _cancelRejectedOrder,

                onFinalInspection: _openFinalInspection,

                onCompleteService: _openCompleteService,
              ),
      ),
    );
  }

  // ========================================
  // PAGE BODY
  // ========================================

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    final serviceOrder = _serviceOrder;

    if (serviceOrder == null) {
      return _buildErrorState();
    }

    final order = serviceOrder.order;

    return RefreshIndicator(
      onRefresh: _refreshOrder,
      color: AppColors.primary,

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
                // ORDER SUMMARY
                _buildOrderSummary(serviceOrder),

                const SizedBox(height: AppConstants.spacingMd),

                // CUSTOMER INFORMATION
                _buildCustomerInformation(serviceOrder),

                const SizedBox(height: AppConstants.spacingMd),

                // VEHICLE INFORMATION
                _buildVehicleInformation(serviceOrder),

                const SizedBox(height: AppConstants.spacingMd),

                // CUSTOMER COMPLAINT
                _buildSection(
                  title: 'Customer Complaint',
                  icon: Icons.assignment_outlined,

                  children: [
                    Text(
                      order.complaint,

                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppConstants.fontSm,
                        height: 1.7,
                      ),
                    ),
                  ],
                ),

                // INSPECTION REPORT
                if (order.inspectionNotes != null ||
                    order.inspectionImageUrl != null) ...[
                  const SizedBox(height: AppConstants.spacingMd),

                  _buildInspection(serviceOrder),
                ],

                const SizedBox(height: AppConstants.spacingMd),

                // SERVICE ESTIMATE
                _buildEstimate(serviceOrder),

                // COMPLETION INFORMATION
                if (order.finalNotes != null ||
                    order.finalTotal != null ||
                    order.invoiceNumber != null) ...[
                  const SizedBox(height: AppConstants.spacingMd),

                  _buildCompletionInformation(serviceOrder),
                ],

                const SizedBox(height: AppConstants.spacingMd),

                // SERVICE TIMELINE
                _buildOrderDates(serviceOrder),

                const SizedBox(height: AppConstants.spacingLg),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ========================================
  // ORDER SUMMARY
  // ========================================

  Widget _buildOrderSummary(AdminServiceOrderModel serviceOrder) {
    final order = serviceOrder.order;

    final statusColor = ServiceStatusBadge.getStatusColor(order);

    return _buildCard(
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
                Icons.assignment_outlined,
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
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: AppConstants.spacingXs),

                  Text(
                    _formatDate(order.createdAt),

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

        Container(
          padding: const EdgeInsets.all(AppConstants.spacingSmd),

          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.08),

            borderRadius: BorderRadius.circular(AppConstants.smallRadius),
          ),

          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Icon(Icons.info_outline_rounded, color: statusColor, size: 20),

              const SizedBox(width: AppConstants.spacingSm),

              Expanded(
                child: Text(
                  _getCurrentStage(serviceOrder),

                  style: TextStyle(
                    color: statusColor,
                    fontSize: AppConstants.fontSm,
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ========================================
  // CUSTOMER INFORMATION
  // ========================================

  Widget _buildCustomerInformation(AdminServiceOrderModel serviceOrder) {
    final customer = serviceOrder.customer;

    return _buildSection(
      title: 'Customer Information',
      icon: Icons.person_outline_rounded,

      children: [
        _buildInformation('Full Name', serviceOrder.customerName),

        _buildInformation('Email Address', _displayText(customer?.email)),

        _buildInformation('Phone Number', _displayText(customer?.phone)),
      ],
    );
  }

  // ========================================
  // VEHICLE INFORMATION
  // ========================================

  Widget _buildVehicleInformation(AdminServiceOrderModel serviceOrder) {
    final vehicle = serviceOrder.vehicle;
    final order = serviceOrder.order;

    return _buildSection(
      title: 'Vehicle Information',
      icon: Icons.two_wheeler_rounded,

      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    serviceOrder.vehicleName,

                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: AppConstants.fontLg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: AppConstants.spacingXs),

                  Text(
                    serviceOrder.plateNumber,

                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: AppConstants.fontSm,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: AppConstants.spacingSm),

            SizedBox(
              width: 100,
              height: 85,

              child: Image.asset(
                AppConstants.motorcycleImage,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),

        const SizedBox(height: AppConstants.spacingMd),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Expanded(
              child: _buildInformation('Year', vehicle?.year.toString() ?? '-'),
            ),

            Expanded(
              child: _buildInformation(
                'Mileage',

                order.mileage == null
                    ? '-'
                    : '${NumberFormat.decimalPattern('id_ID').format(order.mileage)} km',
              ),
            ),
          ],
        ),

        // ARCHIVED VEHICLE INFORMATION
        if (vehicle != null && !vehicle.isActive)
          Container(
            width: double.infinity,

            padding: const EdgeInsets.all(AppConstants.spacingSmd),

            decoration: BoxDecoration(
              color: AppColors.softSurface,

              borderRadius: BorderRadius.circular(AppConstants.smallRadius),
            ),

            child: const Text(
              'This vehicle is archived in the '
              "customer's motorcycle list.",

              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppConstants.fontXs,
                height: 1.5,
              ),
            ),
          ),
      ],
    );
  }

  // ========================================
  // INSPECTION REPORT
  // ========================================

  Widget _buildInspection(AdminServiceOrderModel serviceOrder) {
    final order = serviceOrder.order;

    return _buildSection(
      title: 'Inspection Report',
      icon: Icons.fact_check_outlined,

      children: [
        _buildInformation(
          'Inspection Notes',
          _displayText(order.inspectionNotes),
        ),

        if (order.inspectionImageUrl != null &&
            order.inspectionImageUrl!.isNotEmpty)
          ClipRRect(
            borderRadius: BorderRadius.circular(AppConstants.smallRadius),

            child: Image.network(
              order.inspectionImageUrl!,
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,

              errorBuilder: (_, __, ___) {
                return const SizedBox(
                  height: 120,

                  child: Center(child: Text('Unable to load inspection photo')),
                );
              },
            ),
          ),
      ],
    );
  }

  // ========================================
  // SERVICE ESTIMATE
  // ========================================

  Widget _buildEstimate(AdminServiceOrderModel serviceOrder) {
    final order = serviceOrder.order;

    return _buildSection(
      title: 'Service Estimate',
      icon: Icons.receipt_long_outlined,

      children: [
        if (!order.hasEstimate)
          const Text(
            'No estimate has been created yet.',

            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontSm,
            ),
          )
        else ...[
          _buildInformation('Estimate Status', order.estimateStatusLabel),

          _buildInformation(
            'Estimated Completion',
            _formatDate(order.estimatedCompletionAt),
          ),

          if (order.items.isNotEmpty) ...[
            const Divider(color: AppColors.subtleBorder),

            ...order.items.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppConstants.spacingSm,
                ),

                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Text(
                            item.name,

                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: AppConstants.fontSm,
                              fontWeight: FontWeight.w500,
                            ),
                          ),

                          const SizedBox(height: AppConstants.spacingXs),

                          Text(
                            '${item.quantity} × '
                            '${CurrencyFormatter.format(item.unitPrice)}',

                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: AppConstants.fontXs,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: AppConstants.spacingSm),

                    Text(
                      CurrencyFormatter.format(item.subtotal),

                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppConstants.fontSm,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const Divider(color: AppColors.subtleBorder),

          const SizedBox(height: AppConstants.spacingSm),

          _buildTotalRow('Estimated Total', _formatMoney(order.estimatedTotal)),
        ],
      ],
    );
  }

  // ========================================
  // COMPLETION INFORMATION
  // ========================================

  Widget _buildCompletionInformation(AdminServiceOrderModel serviceOrder) {
    final order = serviceOrder.order;

    return _buildSection(
      title: 'Completion Information',
      icon: Icons.check_circle_outline_rounded,

      children: [
        if (order.finalNotes != null)
          _buildInformation('Final Notes', _displayText(order.finalNotes)),

        if (order.finalTotal != null)
          _buildTotalRow('Final Total', _formatMoney(order.finalTotal)),

        const SizedBox(height: AppConstants.spacingMd),

        _buildInformation('Invoice Number', _displayText(order.invoiceNumber)),

        if (order.invoiceIssuedAt != null)
          _buildInformation(
            'Invoice Issued At',
            _formatDate(order.invoiceIssuedAt),
          ),
      ],
    );
  }

  // ========================================
  // SERVICE TIMELINE
  // ========================================

  Widget _buildOrderDates(AdminServiceOrderModel serviceOrder) {
    final order = serviceOrder.order;

    return _buildSection(
      title: 'Service Timeline',
      icon: Icons.history_rounded,

      children: [
        _buildInformation('Submitted At', _formatDate(order.createdAt)),

        if (order.receivedAt != null)
          _buildInformation('Vehicle Received', _formatDate(order.receivedAt)),

        if (order.estimateApprovedAt != null)
          _buildInformation(
            'Estimate Approved',
            _formatDate(order.estimateApprovedAt),
          ),

        if (order.completedAt != null)
          _buildInformation(
            'Service Completed',
            _formatDate(order.completedAt),
          ),

        if (order.handedOverAt != null)
          _buildInformation(
            'Vehicle Handed Over',
            _formatDate(order.handedOverAt),
          ),

        if (order.returnedAt != null)
          _buildInformation('Vehicle Returned', _formatDate(order.returnedAt)),
      ],
    );
  }

  // ========================================
  // SHARED CARD
  // ========================================

  Widget _buildCard({required List<Widget> children}) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(AppConstants.cardPadding),

      decoration: BoxDecoration(
        color: AppColors.white,

        borderRadius: BorderRadius.circular(AppConstants.cardRadius),

        border: Border.all(color: AppColors.subtleBorder),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: children,
      ),
    );
  }

  // ========================================
  // SHARED SECTION
  // ========================================

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return _buildCard(
      children: [
        Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 22),

            const SizedBox(width: AppConstants.spacingSm),

            Expanded(
              child: Text(
                title,

                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppConstants.fontMd,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: AppConstants.spacingMd),

        const Divider(height: 1, color: AppColors.subtleBorder),

        const SizedBox(height: AppConstants.spacingMd),

        ...children,
      ],
    );
  }

  // ========================================
  // INFORMATION ROW
  // ========================================

  Widget _buildInformation(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.spacingSmd),

      child: Column(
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
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ========================================
  // TOTAL ROW
  // ========================================

  Widget _buildTotalRow(String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,

            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppConstants.fontSm,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,

            style: const TextStyle(
              color: AppColors.primary,
              fontSize: AppConstants.fontLg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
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
              color: AppColors.error,
              size: 52,
            ),

            const SizedBox(height: AppConstants.spacingMd),

            const Text(
              'Unable to Load Service Order',

              textAlign: TextAlign.center,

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
              onPressed: _isBusy ? null : _refreshOrder,

              icon: const Icon(Icons.refresh_rounded),

              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
