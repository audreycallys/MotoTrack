import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';

import '../../auth/pages/login_page.dart';
import '../../auth/services/auth_service.dart';

import '../models/service_model.dart';
import '../services/service_service.dart';

class ServiceFormPage extends StatefulWidget {
  final ServiceModel? service;

  const ServiceFormPage({super.key, this.service});

  @override
  State<ServiceFormPage> createState() => _ServiceFormPageState();
}

class _ServiceFormPageState extends State<ServiceFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _codeController;
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _reminderController;

  bool _enableReminder = false;
  bool _isSaving = false;

  bool get _isEditing => widget.service != null;

  @override
  void initState() {
    super.initState();

    final service = widget.service;

    _codeController = TextEditingController(text: service?.code ?? '');

    _nameController = TextEditingController(text: service?.name ?? '');

    _descriptionController = TextEditingController(
      text: service?.description ?? '',
    );

    _priceController = TextEditingController(
      text: service == null
          ? ''
          : service.basePrice == service.basePrice.roundToDouble()
          ? service.basePrice.toStringAsFixed(0)
          : service.basePrice.toStringAsFixed(2),
    );

    _reminderController = TextEditingController(
      text: service?.reminderIntervalDays?.toString() ?? '',
    );

    _enableReminder = service?.hasReminder ?? false;
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _reminderController.dispose();

    super.dispose();
  }

  // ========================================
  // SAVE SERVICE
  // ========================================

  Future<void> _saveService() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isSaving = true;
    });

    final code = _codeController.text.trim().toUpperCase();
    final name = _nameController.text.trim();
    final description = _descriptionController.text.trim();

    final basePrice = double.parse(_priceController.text.trim());

    final reminderIntervalDays = _enableReminder
        ? int.parse(_reminderController.text.trim())
        : null;

    try {
      if (_isEditing) {
        await ServiceService.updateService(
          id: widget.service!.id,
          code: code,
          name: name,
          description: description,
          basePrice: basePrice,
          reminderIntervalDays: reminderIntervalDays,
        );
      } else {
        await ServiceService.createService(
          code: code,
          name: name,
          description: description,
          basePrice: basePrice,
          reminderIntervalDays: reminderIntervalDays,
        );
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        await _handleSessionExpired();
        return;
      }

      _showError(error.message);
    } catch (error) {
      if (!mounted) return;

      _showError('Failed to save service. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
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

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: AppColors.error, content: Text(message)),
    );
  }

  // ========================================
  // VALIDATION
  // ========================================

  String? _validateCode(String? value) {
    final code = value?.trim().toUpperCase() ?? '';

    if (code.length < 2) {
      return 'Code must be at least 2 characters';
    }

    if (code.length > 50) {
      return 'Code must not exceed 50 characters';
    }

    if (!RegExp(r'^[A-Z0-9_]+$').hasMatch(code)) {
      return 'Use letters, numbers, or underscores only';
    }

    return null;
  }

  String? _validateName(String? value) {
    final name = value?.trim() ?? '';

    if (name.length < 3) {
      return 'Name must be at least 3 characters';
    }

    if (name.length > 100) {
      return 'Name must not exceed 100 characters';
    }

    return null;
  }

  String? _validateDescription(String? value) {
    if ((value?.trim().length ?? 0) > 500) {
      return 'Description must not exceed 500 characters';
    }

    return null;
  }

  String? _validatePrice(String? value) {
    final input = value?.trim() ?? '';
    final price = double.tryParse(input);

    if (price == null || !price.isFinite) {
      return 'Enter a valid base price';
    }

    if (price < 0) {
      return 'Base price must not be negative';
    }

    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(input)) {
      return 'Enter a number with up to 2 decimal places';
    }

    return null;
  }

  String? _validateReminder(String? value) {
    if (!_enableReminder) return null;

    final days = int.tryParse(value?.trim() ?? '');

    if (days == null || days <= 0) {
      return 'Enter a valid interval greater than zero';
    }

    if (days > 2147483647) {
      return 'Reminder interval is too large';
    }

    return null;
  }

  // ========================================
  // BUILD PAGE
  // ========================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSaving,
      child: Scaffold(
        backgroundColor: AppColors.dashboardBackground,

        appBar: AppBar(
          title: Text(_isEditing ? 'Edit Service' : 'Add Service'),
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
                      _buildServiceInformation(),

                      const SizedBox(height: AppConstants.spacingLg),

                      _buildReminderSettings(),

                      const SizedBox(height: AppConstants.spacingLg),

                      ElevatedButton(
                        onPressed: _isSaving ? null : _saveService,

                        child: _isSaving
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.white,
                                ),
                              )
                            : Text(
                                _isEditing ? 'Save Changes' : 'Save Service',
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ========================================
  // SERVICE INFORMATION
  // ========================================

  Widget _buildServiceInformation() {
    return _buildSection(
      children: [
        _buildSectionTitle('Service Information'),

        const SizedBox(height: AppConstants.spacingXs),

        const Text(
          'Enter the details of your workshop service.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppConstants.fontSm,
            height: 1.5,
          ),
        ),

        const SizedBox(height: AppConstants.spacingLg),

        _buildLabel('Service Code *'),

        TextFormField(
          controller: _codeController,
          enabled: !_isSaving,
          textCapitalization: TextCapitalization.characters,
          autocorrect: false,

          decoration: const InputDecoration(
            hintText: 'e.g. OIL_CHANGE',
            prefixIcon: Icon(Icons.tag_rounded),
          ),

          validator: _validateCode,
        ),

        const SizedBox(height: AppConstants.spacingSm),

        const Text(
          'Use uppercase letters, numbers, and underscores.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppConstants.fontXs,
          ),
        ),

        const SizedBox(height: AppConstants.spacingMd),

        _buildLabel('Service Name *'),

        TextFormField(
          controller: _nameController,
          enabled: !_isSaving,

          decoration: const InputDecoration(
            hintText: 'Enter service name',
            prefixIcon: Icon(Icons.build_outlined),
          ),

          validator: _validateName,
        ),

        const SizedBox(height: AppConstants.spacingMd),

        _buildLabel('Description'),

        TextFormField(
          controller: _descriptionController,
          enabled: !_isSaving,
          maxLines: 4,
          maxLength: 500,

          decoration: const InputDecoration(
            hintText: 'Enter service description',
            alignLabelWithHint: true,
          ),

          validator: _validateDescription,
        ),

        const SizedBox(height: AppConstants.spacingMd),

        _buildLabel('Base Price *'),

        TextFormField(
          controller: _priceController,
          enabled: !_isSaving,

          keyboardType: const TextInputType.numberWithOptions(decimal: true),

          decoration: const InputDecoration(
            hintText: 'e.g. 85000',
            prefixText: 'Rp ',
          ),

          validator: _validatePrice,
        ),

        const SizedBox(height: AppConstants.spacingSm),

        const Text(
          'Enter the price without thousand separators.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppConstants.fontXs,
          ),
        ),
      ],
    );
  }

  // ========================================
  // REMINDER SETTINGS
  // ========================================

  Widget _buildReminderSettings() {
    return _buildSection(
      children: [
        _buildSectionTitle('Maintenance Reminder'),

        const SizedBox(height: AppConstants.spacingMd),

        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          activeColor: AppColors.primary,

          title: const Text(
            'Enable Reminder',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppConstants.fontMd,
              fontWeight: FontWeight.w500,
            ),
          ),

          subtitle: const Text(
            'Set the next maintenance interval.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontSm,
            ),
          ),

          value: _enableReminder,

          onChanged: _isSaving
              ? null
              : (value) {
                  setState(() {
                    _enableReminder = value;
                  });
                },
        ),

        if (_enableReminder) ...[
          const Divider(color: AppColors.subtleBorder),

          const SizedBox(height: AppConstants.spacingMd),

          _buildLabel('Reminder Interval (Days) *'),

          TextFormField(
            controller: _reminderController,
            enabled: !_isSaving,
            keyboardType: TextInputType.number,

            inputFormatters: [FilteringTextInputFormatter.digitsOnly],

            decoration: const InputDecoration(
              hintText: 'e.g. 90',
              prefixIcon: Icon(Icons.calendar_today_outlined),
              suffixText: 'days',
            ),

            validator: _validateReminder,
          ),

          const SizedBox(height: AppConstants.spacingMd),

          Container(
            padding: const EdgeInsets.all(AppConstants.spacingSmd),

            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(AppConstants.smallRadius),
            ),

            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),

                SizedBox(width: AppConstants.spacingSm),

                Expanded(
                  child: Text(
                    'The reminder is calculated from the '
                    "customer's completed maintenance history.",
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: AppConstants.fontSm,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  // ========================================
  // SHARED FORM WIDGETS
  // ========================================

  Widget _buildSection({required List<Widget> children}) {
    return Container(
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

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: AppConstants.fontLg,
        fontWeight: FontWeight.w600,
      ),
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
