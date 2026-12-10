import 'package:flutter/material.dart';

import 'package:mobile/core/utils/currency_formatter.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';

import '../../auth/pages/login_page.dart';
import '../../auth/services/auth_service.dart';

import '../../service_orders/widgets/service_status_badge.dart';

import '../models/admin_service_order_model.dart';
import '../services/admin_service_order_service.dart';

enum AdminCompletionMode { finalInspection, completion }

class AdminServiceCompletionPage extends StatefulWidget {
  final AdminServiceOrderModel serviceOrder;
  final AdminCompletionMode mode;

  const AdminServiceCompletionPage({
    super.key,
    required this.serviceOrder,
    required this.mode,
  });

  @override
  State<AdminServiceCompletionPage> createState() =>
      _AdminServiceCompletionPageState();
}

class _AdminServiceCompletionPageState
    extends State<AdminServiceCompletionPage> {
  final _formKey = GlobalKey<FormState>();

  final _notesController = TextEditingController();

  late final TextEditingController _totalController;

  bool _isSaving = false;
  bool _isConfirming = false;

  static const double _maxAmount = 9999999999;

  bool get _isCompletion => widget.mode == AdminCompletionMode.completion;

  bool get _isBusy => _isSaving || _isConfirming;

  double? get _estimatedTotal => widget.serviceOrder.order.estimatedTotal;

  double? get _finalTotal =>
      double.tryParse(_totalController.text.trim().replaceAll(',', '.'));

  int? get _differenceCents {
    final finalTotal = _finalTotal;
    final estimate = _estimatedTotal;

    if (finalTotal == null ||
        !finalTotal.isFinite ||
        finalTotal < 0 ||
        finalTotal > _maxAmount ||
        estimate == null) {
      return null;
    }

    return (finalTotal * 100).round() - (estimate * 100).round();
  }

  String get _pageTitle =>
      _isCompletion ? 'Complete Service' : 'Final Inspection';

  String get _actionLabel =>
      _isCompletion ? 'Complete Service' : 'Start Final Inspection';

  @override
  void initState() {
    super.initState();

    final estimate = _estimatedTotal;

    _totalController = TextEditingController(
      text: estimate == null
          ? ''
          : estimate == estimate.truncateToDouble()
          ? estimate.toStringAsFixed(0)
          : estimate.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _notesController.dispose();
    _totalController.dispose();

    super.dispose();
  }

  // ========================================
  // VALIDATION
  // ========================================

  String? _validateNotes(String? value) {
    final notes = value?.trim() ?? '';

    if (notes.length < 5) {
      return 'Notes must be at least 5 characters';
    }

    if (notes.length > 2000) {
      return 'Notes must not exceed 2000 characters';
    }

    return null;
  }

  String? _validateTotal(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Final total is required';
    }

    final amount = double.tryParse(text);

    if (amount == null || !amount.isFinite) {
      return 'Enter a valid amount';
    }

    if (amount <= 0) {
      return 'Final total must be greater than zero';
    }

    if (!RegExp(r'^\d+$').hasMatch(text)) {
      return 'Enter a whole rupiah amount';
    }

    if (amount > _maxAmount) {
      return 'Amount exceeds the allowed limit';
    }

    return null;
  }

  // ========================================
  // CONFIRM SUBMISSION
  // ========================================

  Future<void> _confirmSubmission() async {
    if (_isBusy) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isConfirming = true;
    });

    bool? confirmed;

    try {
      confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          final difference = _differenceCents;

          return AlertDialog(
            backgroundColor: AppColors.white,
            surfaceTintColor: Colors.transparent,
            scrollable: true,

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.modalRadius),
            ),

            icon: Icon(
              _isCompletion
                  ? Icons.check_circle_outline_rounded
                  : Icons.fact_check_outlined,
              color: AppColors.primary,
              size: 40,
            ),

            title: Text('$_actionLabel?', textAlign: TextAlign.center),

            content: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                Text(
                  _isCompletion
                      ? 'Confirm that all service work '
                            'and final checks have been completed.'
                      : 'Confirm that the motorcycle is '
                            'ready for final inspection.',

                  textAlign: TextAlign.center,

                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppConstants.fontSm,
                    height: 1.6,
                  ),
                ),

                if (_isCompletion) ...[
                  const SizedBox(height: AppConstants.spacingLg),

                  Text(
                    CurrencyFormatter.format(_finalTotal!),

                    textAlign: TextAlign.center,

                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: AppConstants.fontGreeting,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: AppConstants.spacingSm),

                  const Text(
                    'Final Service Cost',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: AppConstants.fontSm,
                    ),
                  ),

                  if (difference != null && difference != 0) ...[
                    const SizedBox(height: AppConstants.spacingMd),

                    Container(
                      padding: const EdgeInsets.all(AppConstants.spacingSmd),

                      decoration: BoxDecoration(
                        color: AppColors.warningSoft,
                        borderRadius: BorderRadius.circular(
                          AppConstants.smallRadius,
                        ),
                      ),

                      child: Text(
                        difference > 0
                            ? 'The final cost is '
                                  '${CurrencyFormatter.format(difference / 100)} '
                                  'higher than the approved estimate. '
                                  'Make sure the customer has agreed '
                                  'to the additional cost.'
                            : 'The final cost is '
                                  '${CurrencyFormatter.format(difference.abs() / 100)} '
                                  'lower than the approved estimate.',

                        textAlign: TextAlign.center,

                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: AppConstants.fontXs,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: AppConstants.spacingMd),

                  const Text(
                    'The service will be marked as '
                    'completed and ready for payment.',

                    textAlign: TextAlign.center,

                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: AppConstants.fontXs,
                      height: 1.5,
                    ),
                  ),
                ],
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
          _isConfirming = false;
        });
      }
    }

    if (!mounted || confirmed != true) return;

    await _submit();
  }

  // ========================================
  // SUBMIT TO BACKEND
  // ========================================

  Future<void> _submit() async {
    if (_isBusy) return;

    if (!_formKey.currentState!.validate()) return;

    final notes = _notesController.text.trim();
    final finalTotal = _finalTotal;

    setState(() {
      _isSaving = true;
    });

    try {
      final latestOrder = await AdminServiceOrderService.getServiceOrderById(
        widget.serviceOrder.id,
      );

      if (!mounted) return;

      final expectedStatus = _isCompletion ? 'final_inspection' : 'in_progress';

      if (latestOrder.order.status != expectedStatus) {
        _showMessage(
          'The service order status has changed. '
          'Please refresh the order.',
          isError: true,
        );

        Navigator.pop(context, false);
        return;
      }

      if (_isCompletion) {
        await AdminServiceOrderService.completeService(
          id: widget.serviceOrder.id,
          finalNotes: notes,
          finalTotal: finalTotal!,
        );
      } else {
        await AdminServiceOrderService.startFinalInspection(
          id: widget.serviceOrder.id,
          notes: notes,
        );
      }

      if (!mounted) return;

      _showMessage(
        _isCompletion
            ? 'Service completed successfully.'
            : 'Final inspection started successfully.',
      );

      Navigator.pop(context, true);
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        await _handleSessionExpired();
        return;
      }

      if (error.statusCode == 409) {
        _showMessage('The service order status has changed.', isError: true);

        Navigator.pop(context, false);
        return;
      }

      _showMessage(error.message, isError: true);
    } catch (error) {
      if (!mounted) return;

      debugPrint('Service completion error: $error');

      _showMessage(
        'Unable to confirm the service update. '
        'Please check the order status before trying again.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // ========================================
  // SESSION & MESSAGES
  // ========================================

  Future<void> _handleSessionExpired() async {
    await AuthService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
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
  // PAGE UI
  // ========================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSaving,

      child: Scaffold(
        backgroundColor: AppColors.dashboardBackground,

        appBar: AppBar(
          title: Text(_pageTitle),
          automaticallyImplyLeading: !_isSaving,
        ),

        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.screenPadding),

            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppConstants.maxContentWidth,
                ),

                child: Form(
                  key: _formKey,

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,

                    children: [
                      _buildVehicleSummary(),

                      const SizedBox(height: AppConstants.sectionSpacing),

                      _buildNotesCard(),

                      if (_isCompletion) ...[
                        const SizedBox(height: AppConstants.sectionSpacing),

                        _buildFinalCostCard(),

                        const SizedBox(height: AppConstants.sectionSpacing),

                        _buildTotalSummary(),
                      ],

                      const SizedBox(height: AppConstants.spacingMd),

                      _buildInformationBanner(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        bottomNavigationBar: _buildBottomAction(),
      ),
    );
  }

  // ========================================
  // VEHICLE SUMMARY
  // ========================================

  Widget _buildVehicleSummary() {
    final serviceOrder = widget.serviceOrder;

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
                Icons.two_wheeler_rounded,
                color: AppColors.primary,
                size: 25,
              ),
            ),

            const SizedBox(width: AppConstants.spacingSmd),

            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    'Service #${serviceOrder.id}',

                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: AppConstants.fontMd,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: AppConstants.spacingXs),

                  Text(
                    serviceOrder.vehicleName,

                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: AppConstants.fontSm,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  Text(
                    serviceOrder.plateNumber,

                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: AppConstants.fontXs,
                    ),
                  ),
                ],
              ),
            ),

            ServiceStatusBadge(order: serviceOrder.order),
          ],
        ),
      ],
    );
  }

  // ========================================
  // NOTES CARD
  // ========================================

  Widget _buildNotesCard() {
    return _buildCard(
      children: [
        _buildSectionTitle(
          _isCompletion ? 'Completion Report' : 'Final Inspection Report',

          _isCompletion
              ? Icons.check_circle_outline_rounded
              : Icons.fact_check_outlined,
        ),

        const SizedBox(height: AppConstants.spacingXs),

        Text(
          _isCompletion
              ? 'Record the completed service and '
                    'final motorcycle condition.'
              : 'Record the checks performed after '
                    'the service work.',

          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppConstants.fontSm,
            height: 1.6,
          ),
        ),

        const SizedBox(height: AppConstants.spacingMd),

        const Divider(height: 1, color: AppColors.subtleBorder),

        const SizedBox(height: AppConstants.spacingLg),

        _buildLabel(_isCompletion ? 'Final Notes *' : 'Inspection Notes *'),

        TextFormField(
          controller: _notesController,
          enabled: !_isBusy,
          maxLength: 2000,
          maxLines: 6,

          textCapitalization: TextCapitalization.sentences,

          decoration: InputDecoration(
            hintText: _isCompletion
                ? 'Describe the completed service...'
                : 'Describe the final inspection results...',

            alignLabelWithHint: true,
          ),

          validator: _validateNotes,
        ),
      ],
    );
  }

  // ========================================
  // FINAL COST CARD
  // ========================================

  Widget _buildFinalCostCard() {
    final estimate = _estimatedTotal;

    return _buildCard(
      children: [
        _buildSectionTitle('Final Service Cost', Icons.receipt_long_outlined),

        const SizedBox(height: AppConstants.spacingLg),

        const Text(
          'Approved Estimate',

          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppConstants.fontSm,
          ),
        ),

        const SizedBox(height: AppConstants.spacingXs),

        Text(
          estimate == null
              ? 'Not available'
              : CurrencyFormatter.format(estimate),

          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: AppConstants.fontXl,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: AppConstants.spacingMd),

        const Divider(color: AppColors.subtleBorder),

        const SizedBox(height: AppConstants.spacingMd),

        _buildLabel('Final Total *'),

        TextFormField(
          controller: _totalController,
          enabled: !_isBusy,

          keyboardType: TextInputType.number,

          decoration: const InputDecoration(
            prefixText: 'Rp ',
            hintText: '150000',
            helperText: 'Enter whole rupiah without separators',
          ),

          autovalidateMode: AutovalidateMode.onUserInteraction,

          validator: _validateTotal,

          onChanged: (_) {
            setState(() {});
          },
        ),

        if (estimate != null) ...[
          const SizedBox(height: AppConstants.spacingSm),

          Align(
            alignment: Alignment.centerRight,

            child: TextButton.icon(
              onPressed: _isBusy
                  ? null
                  : () {
                      setState(() {
                        _totalController.text =
                            estimate == estimate.truncateToDouble()
                            ? estimate.toStringAsFixed(0)
                            : estimate.toStringAsFixed(2);
                      });
                    },

              icon: const Icon(Icons.restart_alt_rounded, size: 18),

              label: const Text('Use Approved Estimate'),
            ),
          ),
        ],
      ],
    );
  }

  // ========================================
  // TOTAL SUMMARY
  // ========================================

  Widget _buildTotalSummary() {
    final amount = _finalTotal;
    final difference = _differenceCents;

    final validAmount =
        amount != null && _validateTotal(_totalController.text) == null;

    String message = 'Enter a valid final total';
    Color messageColor = AppColors.textOnDark;

    if (validAmount && difference != null) {
      if (difference == 0) {
        message = 'Matches approved estimate';
        messageColor = const Color(0xFF86EFAC);
      } else if (difference > 0) {
        message =
            '+ ${CurrencyFormatter.format(difference / 100)} '
            'from approved estimate';

        messageColor = const Color(0xFFFCD34D);
      } else {
        message =
            '- ${CurrencyFormatter.format(difference.abs() / 100)} '
            'from approved estimate';

        messageColor = const Color(0xFF86EFAC);
      }
    } else if (validAmount) {
      message = 'Final service cost';
    }

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(AppConstants.cardPadding),

      decoration: BoxDecoration(
        color: AppColors.dark,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Text(
            'Final Total',

            style: TextStyle(
              color: AppColors.textOnDark,
              fontSize: AppConstants.fontSm,
            ),
          ),

          const SizedBox(height: AppConstants.spacingXs),

          Text(
            validAmount ? CurrencyFormatter.format(amount) : '-',

            style: const TextStyle(
              color: AppColors.white,
              fontSize: AppConstants.fontGreeting,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
            ),
          ),

          const SizedBox(height: AppConstants.spacingSm),

          Text(
            message,

            style: TextStyle(
              color: messageColor,
              fontSize: AppConstants.fontXs,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ========================================
  // INFORMATION BANNER
  // ========================================

  Widget _buildInformationBanner() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),

      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppConstants.inputRadius),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.primary,
            size: 21,
          ),

          const SizedBox(width: AppConstants.spacingSm),

          Expanded(
            child: Text(
              _isCompletion
                  ? 'After completion, the customer '
                        'can review the final service cost '
                        'and proceed with payment.'
                  : 'Make sure the service work has '
                        'been finished before proceeding '
                        'to final inspection.',

              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppConstants.fontSm,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ========================================
  // BOTTOM ACTION
  // ========================================

  Widget _buildBottomAction() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,

        border: Border(top: BorderSide(color: AppColors.subtleBorder)),
      ),

      child: SafeArea(
        top: false,

        child: Padding(
          padding: const EdgeInsets.all(AppConstants.screenPadding),

          child: Center(
            heightFactor: 1,

            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.maxContentWidth,
              ),

              child: SizedBox(
                width: double.infinity,

                child: ElevatedButton(
                  onPressed: _isBusy ? null : _confirmSubmission,

                  child: _isSaving
                      ? const Row(
                          mainAxisSize: MainAxisSize.min,

                          children: [
                            SizedBox(
                              width: 19,
                              height: 19,

                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.white,
                              ),
                            ),

                            SizedBox(width: AppConstants.spacingSm),

                            Text('Saving...'),
                          ],
                        )
                      : Text(_actionLabel),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ========================================
  // SHARED WIDGETS
  // ========================================

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 22),

        const SizedBox(width: AppConstants.spacingSm),

        Expanded(
          child: Text(
            title,

            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppConstants.fontLg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.spacingSm),

      child: Text(
        label,

        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: AppConstants.fontSm,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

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
        mainAxisSize: MainAxisSize.min,

        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: children,
      ),
    );
  }
}
