import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';

import '../../auth/pages/login_page.dart';
import '../../auth/services/auth_service.dart';

import '../../services/models/service_model.dart';
import '../../services/services/service_service.dart';

import '../../service_orders/widgets/service_status_badge.dart';

import '../models/admin_estimate_item_model.dart';
import '../models/admin_service_order_model.dart';

import '../services/admin_service_order_service.dart';

import '../widgets/admin_estimate_item_card.dart';
import '../widgets/admin_estimate_total_card.dart';

class AdminEstimatePage extends StatefulWidget {
  final AdminServiceOrderModel serviceOrder;

  const AdminEstimatePage({super.key, required this.serviceOrder});

  @override
  State<AdminEstimatePage> createState() => _AdminEstimatePageState();
}

class _AdminEstimatePageState extends State<AdminEstimatePage> {
  final List<AdminEstimateItemModel> _items = [];

  List<ServiceModel> _services = [];

  bool _isLoadingServices = true;
  bool _isSaving = false;
  bool _isOpeningDialog = false;

  String? _catalogError;

  static const int _maxAmountCents = 999999999999;

  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 2,
  );

  bool get _isBusy => _isSaving || _isOpeningDialog;

  int get _totalCents =>
      _items.fold<int>(0, (total, item) => total + item.subtotalCents);

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  // ========================================
  // LOAD SERVICE CATALOG
  // ========================================

  Future<void> _loadServices() async {
    setState(() {
      _isLoadingServices = true;
      _catalogError = null;
    });

    try {
      final services = await ServiceService.getServices();

      if (!mounted) return;

      setState(() {
        _services = services.where((service) => service.isActive).toList();

        _services.sort((a, b) => a.name.compareTo(b.name));
      });
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        await _handleSessionExpired();
        return;
      }

      setState(() {
        _catalogError = error.message;
      });
    } catch (error) {
      if (!mounted) return;

      debugPrint('Load service catalog error: $error');

      setState(() {
        _catalogError = 'Unable to load the service catalog.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingServices = false;
        });
      }
    }
  }

  // ========================================
  // ADD SERVICE
  // ========================================

  Future<void> _addService() async {
    if (_isBusy || _isLoadingServices) return;

    if (_services.isEmpty) {
      _showMessage(
        'No active services are available. '
        'Please add a service to the catalog first.',
        isError: true,
      );

      return;
    }

    setState(() {
      _isOpeningDialog = true;
    });

    try {
      final selectedService = await showModalBottomSheet<ServiceModel>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.white,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppConstants.modalRadius),
          ),
        ),

        builder: (sheetContext) {
          return _ServiceSelectionSheet(services: _services);
        },
      );

      if (!mounted || selectedService == null) return;

      final existingIndex = _items.indexWhere(
        (item) => item.isService && item.serviceId == selectedService.id,
      );

      if (existingIndex != -1) {
        _showMessage(
          'This service has already been added. '
          'Edit its quantity if needed.',
          isError: true,
        );

        return;
      }

      final draft = AdminEstimateItemModel(
        serviceId: selectedService.id,
        itemType: 'service',
        name: selectedService.name,
        quantity: 1,
        unitPrice: selectedService.basePrice,
      );

      final result = await showDialog<AdminEstimateItemModel>(
        context: context,
        builder: (_) => _EstimateItemDialog(item: draft, title: 'Add Service'),
      );

      if (!mounted || result == null) return;

      _applyItem(result);
    } finally {
      if (mounted) {
        setState(() {
          _isOpeningDialog = false;
        });
      }
    }
  }

  // ========================================
  // ADD SPARE PART
  // ========================================

  Future<void> _addPart() async {
    if (_isBusy) return;

    setState(() {
      _isOpeningDialog = true;
    });

    try {
      final result = await showDialog<AdminEstimateItemModel>(
        context: context,

        builder: (_) => const _EstimateItemDialog(
          title: 'Add Spare Part',

          item: AdminEstimateItemModel(
            itemType: 'part',
            name: '',
            quantity: 1,
            unitPrice: 0,
          ),
        ),
      );

      if (!mounted || result == null) return;

      _applyItem(result);
    } finally {
      if (mounted) {
        setState(() {
          _isOpeningDialog = false;
        });
      }
    }
  }

  // ========================================
  // EDIT ITEM
  // ========================================

  Future<void> _editItem(int index) async {
    if (_isBusy) return;

    final item = _items[index];

    setState(() {
      _isOpeningDialog = true;
    });

    try {
      final result = await showDialog<AdminEstimateItemModel>(
        context: context,

        builder: (_) => _EstimateItemDialog(
          item: item,
          title: item.isService ? 'Edit Service' : 'Edit Spare Part',
        ),
      );

      if (!mounted || result == null) return;

      _applyItem(result, index: index);
    } finally {
      if (mounted) {
        setState(() {
          _isOpeningDialog = false;
        });
      }
    }
  }

  // ========================================
  // APPLY ITEM
  // ========================================

  void _applyItem(AdminEstimateItemModel item, {int? index}) {
    final previousSubtotal = index == null ? 0 : _items[index].subtotalCents;

    final newTotal = _totalCents - previousSubtotal + item.subtotalCents;

    if (newTotal > _maxAmountCents) {
      _showMessage('Estimate amount exceeds the allowed limit.', isError: true);

      return;
    }

    setState(() {
      if (index == null) {
        _items.add(item);
      } else {
        _items[index] = item;
      }
    });
  }

  // ========================================
  // DELETE ITEM
  // ========================================

  void _removeItem(int index) {
    if (_isBusy) return;

    setState(() {
      _items.removeAt(index);
    });
  }

  // ========================================
  // CONFIRM SEND ESTIMATE
  // ========================================

  Future<void> _confirmSendEstimate() async {
    if (_isBusy) return;

    if (_items.isEmpty) {
      _showMessage(
        'Please add at least one service or spare part.',
        isError: true,
      );

      return;
    }

    if (_totalCents > _maxAmountCents) {
      _showMessage('Estimate amount exceeds the allowed limit.', isError: true);

      return;
    }

    setState(() {
      _isOpeningDialog = true;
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
              Icons.receipt_long_outlined,
              color: AppColors.primary,
              size: 40,
            ),

            title: const Text('Send Estimate?', textAlign: TextAlign.center),

            content: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                const Text(
                  'The following estimate will be '
                  'sent to the customer for approval.',

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppConstants.fontSm,
                    height: 1.6,
                  ),
                ),

                const SizedBox(height: AppConstants.spacingLg),

                Text(
                  _currencyFormat.format(_totalCents / 100),

                  textAlign: TextAlign.center,

                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: AppConstants.fontGreeting,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: AppConstants.spacingSm),

                Text(
                  '${_items.length} '
                  '${_items.length == 1 ? 'item' : 'items'}',

                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppConstants.fontSm,
                  ),
                ),

                const SizedBox(height: AppConstants.spacingMd),

                Container(
                  padding: const EdgeInsets.all(AppConstants.spacingSmd),

                  decoration: BoxDecoration(
                    color: AppColors.softSurface,

                    borderRadius: BorderRadius.circular(
                      AppConstants.smallRadius,
                    ),
                  ),

                  child: const Text(
                    'The estimate cannot be edited '
                    'after it has been submitted.',

                    textAlign: TextAlign.center,

                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: AppConstants.fontXs,
                      height: 1.6,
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

                child: const Text('Send Estimate'),
              ),
            ],
          );
        },
      );
    } finally {
      if (mounted) {
        setState(() {
          _isOpeningDialog = false;
        });
      }
    }

    if (!mounted || confirmed != true) return;

    await _sendEstimate();
  }

  // ========================================
  // SUBMIT ESTIMATE
  // ========================================

  Future<void> _sendEstimate() async {
    if (_isBusy || _items.isEmpty) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final latestOrder = await AdminServiceOrderService.getServiceOrderById(
        widget.serviceOrder.id,
      );

      if (!mounted) return;

      if (latestOrder.order.status != 'inspected' ||
          latestOrder.order.estimateStatus != 'draft') {
        _showMessage(
          'This service order is no longer ready '
          'for estimation.',
          isError: true,
        );

        Navigator.pop(context, false);
        return;
      }

      await AdminServiceOrderService.createEstimate(
        id: widget.serviceOrder.id,
        items: List<AdminEstimateItemModel>.of(_items),
      );

      if (!mounted) return;

      _showMessage('Estimate submitted successfully.');

      Navigator.pop(context, true);
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        await _handleSessionExpired();
        return;
      }

      if (error.statusCode == 409) {
        _showMessage(
          'Service order status has changed. '
          'Please refresh the order.',
          isError: true,
        );

        Navigator.pop(context, false);
        return;
      }

      _showMessage(error.message, isError: true);
    } catch (error) {
      if (!mounted) return;

      debugPrint('Submit estimate error: $error');

      _showMessage(
        'Unable to confirm estimate submission. '
        'Please try again.',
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
  // SESSION HANDLING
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
          title: const Text('Create Estimate'),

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

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  children: [
                    _buildVehicleSummary(),

                    const SizedBox(height: AppConstants.sectionSpacing),

                    _buildItemsSection(
                      title: 'Service Items',
                      description: 'Select services from your catalog.',
                      itemType: 'service',
                      buttonLabel: 'Add Service',
                      icon: Icons.build_outlined,

                      onAdd:
                          _isBusy || _isLoadingServices || _catalogError != null
                          ? null
                          : _addService,
                    ),

                    const SizedBox(height: AppConstants.sectionSpacing),

                    _buildItemsSection(
                      title: 'Spare Parts',
                      description: 'Add replacement parts required.',
                      itemType: 'part',
                      buttonLabel: 'Add Spare Part',
                      icon: Icons.settings_outlined,
                      onAdd: _isBusy ? null : _addPart,
                    ),

                    const SizedBox(height: AppConstants.sectionSpacing),

                    AdminEstimateTotalCard(items: _items),

                    const SizedBox(height: AppConstants.spacingMd),

                    _buildInformationBanner(),

                    const SizedBox(height: AppConstants.spacingSm),
                  ],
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

        if (serviceOrder.order.inspectionNotes != null &&
            serviceOrder.order.inspectionNotes!.isNotEmpty) ...[
          const SizedBox(height: AppConstants.spacingMd),

          const Divider(color: AppColors.subtleBorder),

          const SizedBox(height: AppConstants.spacingSm),

          const Text(
            'Inspection Notes',

            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontXs,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: AppConstants.spacingXs),

          Text(
            serviceOrder.order.inspectionNotes!,

            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppConstants.fontSm,
              height: 1.6,
            ),
          ),
        ],
      ],
    );
  }

  // ========================================
  // ITEMS SECTION
  // ========================================

  Widget _buildItemsSection({
    required String title,
    required String description,
    required String itemType,
    required String buttonLabel,
    required IconData icon,
    required VoidCallback? onAdd,
  }) {
    final entries = _items
        .asMap()
        .entries
        .where((entry) => entry.value.itemType == itemType)
        .toList();

    final isServiceSection = itemType == 'service';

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
                  fontSize: AppConstants.fontLg,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: AppConstants.spacingXs),

        Text(
          description,

          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppConstants.fontSm,
            height: 1.5,
          ),
        ),

        const SizedBox(height: AppConstants.spacingMd),

        const Divider(height: 1, color: AppColors.subtleBorder),

        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppConstants.spacingLg,
            ),

            child: Text(
              isServiceSection
                  ? 'No services added yet.'
                  : 'No spare parts added yet.',

              textAlign: TextAlign.center,

              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppConstants.fontSm,
              ),
            ),
          )
        else
          ...entries.map(
            (entry) => AdminEstimateItemCard(
              item: entry.value,

              onEdit: _isBusy ? null : () => _editItem(entry.key),

              onDelete: _isBusy ? null : () => _removeItem(entry.key),
            ),
          ),

        const SizedBox(height: AppConstants.spacingMd),

        if (isServiceSection && _isLoadingServices)
          const Padding(
            padding: EdgeInsets.all(AppConstants.spacingMd),

            child: Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
                strokeWidth: 2.5,
              ),
            ),
          )
        else if (isServiceSection && _catalogError != null)
          Column(
            children: [
              Text(
                _catalogError!,

                textAlign: TextAlign.center,

                style: const TextStyle(
                  color: AppColors.error,
                  fontSize: AppConstants.fontSm,
                ),
              ),

              TextButton(
                onPressed: _isBusy ? null : _loadServices,

                child: const Text('Retry'),
              ),
            ],
          )
        else
          SizedBox(
            width: double.infinity,

            child: OutlinedButton.icon(
              onPressed: onAdd,

              icon: const Icon(Icons.add_rounded, size: 20),

              label: Text(buttonLabel),
            ),
          ),
      ],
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

      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 21),

          SizedBox(width: AppConstants.spacingSm),

          Expanded(
            child: Text(
              'The estimate will be sent to the '
              'customer for approval before '
              'service work begins.',

              style: TextStyle(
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
                  onPressed: _isBusy || _items.isEmpty
                      ? null
                      : _confirmSendEstimate,

                  child: _isSaving
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,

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

                            Text('Sending estimate...'),
                          ],
                        )
                      : const Text('Send Estimate'),
                ),
              ),
            ),
          ),
        ),
      ),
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
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: children,
      ),
    );
  }
}

// ========================================
// SERVICE SELECTION SHEET
// ========================================

class _ServiceSelectionSheet extends StatefulWidget {
  final List<ServiceModel> services;

  const _ServiceSelectionSheet({required this.services});

  @override
  State<_ServiceSelectionSheet> createState() => _ServiceSelectionSheetState();
}

class _ServiceSelectionSheetState extends State<_ServiceSelectionSheet> {
  String _searchQuery = '';

  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 2,
  );

  @override
  Widget build(BuildContext context) {
    final query = _searchQuery.trim().toLowerCase();

    final filteredServices = widget.services.where((service) {
      return service.name.toLowerCase().contains(query) ||
          service.code.toLowerCase().contains(query);
    }).toList();

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),

        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.55,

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
                    Center(
                      child: Container(
                        width: 38,
                        height: 4,

                        decoration: BoxDecoration(
                          color: AppColors.border,

                          borderRadius: BorderRadius.circular(
                            AppConstants.pillRadius,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingLg),

                    const Text(
                      'Select Service',

                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppConstants.fontXl,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingXs),

                    const Text(
                      'Choose an active service from the catalog.',

                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppConstants.fontSm,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingMd),

                    TextField(
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },

                      decoration: const InputDecoration(
                        hintText: 'Search services...',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingMd),

                    Expanded(
                      child: filteredServices.isEmpty
                          ? const Center(
                              child: Text(
                                'No matching services found.',

                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: AppConstants.fontSm,
                                ),
                              ),
                            )
                          : ListView.separated(
                              itemCount: filteredServices.length,

                              separatorBuilder: (_, __) =>
                                  const Divider(color: AppColors.subtleBorder),

                              itemBuilder: (context, index) {
                                final service = filteredServices[index];

                                return ListTile(
                                  contentPadding: EdgeInsets.zero,

                                  leading: Container(
                                    width: 42,
                                    height: 42,

                                    decoration: BoxDecoration(
                                      color: AppColors.primarySoft,

                                      borderRadius: BorderRadius.circular(
                                        AppConstants.iconRadius,
                                      ),
                                    ),

                                    child: const Icon(
                                      Icons.build_outlined,
                                      color: AppColors.primary,
                                      size: 21,
                                    ),
                                  ),

                                  title: Text(
                                    service.name,

                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: AppConstants.fontMd,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),

                                  subtitle: Text(
                                    '${service.code}\n'
                                    '${_currencyFormat.format(service.basePrice)}',

                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: AppConstants.fontXs,
                                      height: 1.7,
                                    ),
                                  ),

                                  trailing: const Icon(
                                    Icons.chevron_right_rounded,
                                    color: AppColors.primary,
                                  ),

                                  onTap: () {
                                    Navigator.pop(context, service);
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ========================================
// ADD / EDIT ESTIMATE ITEM DIALOG
// ========================================

class _EstimateItemDialog extends StatefulWidget {
  final String title;
  final AdminEstimateItemModel item;

  const _EstimateItemDialog({required this.title, required this.item});

  @override
  State<_EstimateItemDialog> createState() => _EstimateItemDialogState();
}

class _EstimateItemDialogState extends State<_EstimateItemDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;
  late final TextEditingController _priceController;

  static const int _maxAmountCents = 999999999999;

  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 2,
  );

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.item.name);

    _quantityController = TextEditingController(
      text: widget.item.quantity.toString(),
    );

    final price = widget.item.unitPrice;

    _priceController = TextEditingController(
      text: price == price.truncateToDouble()
          ? price.toStringAsFixed(0)
          : price.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _priceController.dispose();

    super.dispose();
  }

  int? get _quantity => int.tryParse(_quantityController.text.trim());

  double? get _price =>
      double.tryParse(_priceController.text.trim().replaceAll(',', '.'));

  int? get _subtotalCents {
    final quantity = _quantity;
    final price = _price;

    if (quantity == null ||
        quantity <= 0 ||
        quantity > 2147483647 ||
        price == null ||
        !price.isFinite ||
        price < 0 ||
        price > _maxAmountCents / 100) {
      return null;
    }

    final cents = (price * 100).round();

    if (cents > _maxAmountCents ~/ quantity) {
      return null;
    }

    return cents * quantity;
  }

  void _saveItem() {
    if (!_formKey.currentState!.validate()) return;

    if (_subtotalCents == null) return;

    final result = widget.item.copyWith(
      name: _nameController.text.trim(),
      quantity: _quantity!,
      unitPrice: _price!,
    );

    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final subtotalCents = _subtotalCents;

    return AlertDialog(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.modalRadius),
      ),

      title: Text(
        widget.title,

        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: AppConstants.fontXl,
          fontWeight: FontWeight.w600,
        ),
      ),

      content: SizedBox(
        width: 340,

        child: SingleChildScrollView(
          child: Form(
            key: _formKey,

            child: Column(
              mainAxisSize: MainAxisSize.min,

              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                _buildLabel(
                  widget.item.isService ? 'Service Name' : 'Spare Part Name *',
                ),

                TextFormField(
                  controller: _nameController,

                  readOnly: widget.item.isCatalogService,

                  maxLength: 100,

                  textCapitalization: TextCapitalization.sentences,

                  decoration: InputDecoration(
                    hintText: widget.item.isService
                        ? 'Service name'
                        : 'e.g. Kampas Rem',
                    counterText: '',
                  ),

                  validator: (value) {
                    final name = value?.trim() ?? '';

                    if (name.length < 3 || name.length > 100) {
                      return 'Enter 3–100 characters';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: AppConstants.spacingMd),

                _buildLabel('Quantity *'),

                TextFormField(
                  controller: _quantityController,

                  keyboardType: TextInputType.number,

                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],

                  decoration: const InputDecoration(hintText: '1'),

                  onChanged: (_) {
                    setState(() {});
                  },

                  validator: (value) {
                    final quantity = int.tryParse(value?.trim() ?? '');

                    if (quantity == null ||
                        quantity <= 0 ||
                        quantity > 2147483647) {
                      return 'Enter a valid positive quantity';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: AppConstants.spacingMd),

                _buildLabel('Unit Price *'),

                TextFormField(
                  controller: _priceController,

                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),

                  decoration: const InputDecoration(
                    hintText: '85000',
                    prefixText: 'Rp ',
                    helperText: 'Without thousands separators',
                  ),

                  onChanged: (_) {
                    setState(() {});
                  },

                  validator: (value) {
                    final text = value?.trim() ?? '';

                    if (!RegExp(r'^\d+([.,]\d{1,2})?$').hasMatch(text)) {
                      return 'Enter a valid price (max 2 decimals)';
                    }

                    final price = _price;

                    if (price == null ||
                        !price.isFinite ||
                        price < 0 ||
                        price > _maxAmountCents / 100) {
                      return 'Invalid price amount';
                    }

                    // Match the current backend decimal rule.
                    final scaledPrice = price * 100;

                    if (scaledPrice != scaledPrice.truncateToDouble()) {
                      return 'Price rejected by decimal rule';
                    }

                    if (_subtotalCents == null &&
                        _quantity != null &&
                        _quantity! > 0) {
                      return 'Subtotal exceeds allowed limit';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: AppConstants.spacingLg),

                Container(
                  padding: const EdgeInsets.all(AppConstants.cardPadding),

                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,

                    borderRadius: BorderRadius.circular(
                      AppConstants.inputRadius,
                    ),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      const Text(
                        'Item Subtotal',

                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: AppConstants.fontSm,
                        ),
                      ),

                      const SizedBox(height: AppConstants.spacingXs),

                      Text(
                        subtotalCents == null
                            ? '-'
                            : _currencyFormat.format(subtotalCents / 100),

                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: AppConstants.fontXl,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },

          child: const Text(
            'Cancel',

            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),

        ElevatedButton(
          onPressed: _saveItem,

          style: ElevatedButton.styleFrom(
            minimumSize: const Size(100, AppConstants.compactButtonHeight),
          ),

          child: const Text('Save Item'),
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
}
