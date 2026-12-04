import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';

import '../models/vehicle_model.dart';
import '../services/vehicle_service.dart';

class VehicleFormPage extends StatefulWidget {
  final VehicleModel? vehicle;

  const VehicleFormPage({super.key, this.vehicle});

  @override
  State<VehicleFormPage> createState() => _VehicleFormPageState();
}

class _VehicleFormPageState extends State<VehicleFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _plateController = TextEditingController();
  final _yearController = TextEditingController();

  bool _isSubmitting = false;

  bool get _isEditing => widget.vehicle != null;

  @override
  void initState() {
    super.initState();

    final vehicle = widget.vehicle;

    if (vehicle != null) {
      _brandController.text = vehicle.brand;
      _modelController.text = vehicle.model;
      _plateController.text = vehicle.plateNumber;
      _yearController.text = vehicle.year.toString();
    }
  }

  @override
  void dispose() {
    _brandController.dispose();
    _modelController.dispose();
    _plateController.dispose();
    _yearController.dispose();

    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;

    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _isSubmitting = true;
    });

    final brand = _brandController.text.trim();
    final model = _modelController.text.trim();
    final plateNumber = _plateController.text.trim().toUpperCase();

    final year = int.parse(_yearController.text.trim());

    try {
      if (_isEditing) {
        await VehicleService.updateVehicle(
          id: widget.vehicle!.id,
          brand: brand,
          model: model,
          plateNumber: plateNumber,
          year: year,
        );
      } else {
        await VehicleService.createVehicle(
          brand: brand,
          model: model,
          plateNumber: plateNumber,
          year: year,
        );
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } on ApiException catch (error) {
      if (!mounted) return;

      _showError(error.message);
    } catch (_) {
      if (!mounted) return;

      _showError('Unable to save motorcycle. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  String? _validateRequired(String? value, String field) {
    if (value == null || value.trim().isEmpty) {
      return '$field is required';
    }

    return null;
  }

  String? _validateYear(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Year is required';
    }

    final year = int.tryParse(value.trim());

    if (year == null) {
      return 'Enter a valid year';
    }

    final currentYear = DateTime.now().year;

    if (year < 1900 || year > currentYear + 1) {
      return 'Enter a valid motorcycle year';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSubmitting,
      child: Scaffold(
        backgroundColor: AppColors.dashboardBackground,
        appBar: AppBar(
          title: Text(_isEditing ? 'Edit Motorcycle' : 'Add Motorcycle'),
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
                      _buildHeader(),

                      const SizedBox(height: AppConstants.spacingXl),

                      _buildField(
                        label: 'Brand',
                        hint: 'e.g. Honda',
                        controller: _brandController,
                        icon: Icons.business_outlined,
                        validator: (value) => _validateRequired(value, 'Brand'),
                      ),

                      const SizedBox(height: AppConstants.spacingMd),

                      _buildField(
                        label: 'Model',
                        hint: 'e.g. Vario 160 ABS',
                        controller: _modelController,
                        icon: Icons.two_wheeler_outlined,
                        validator: (value) => _validateRequired(value, 'Model'),
                      ),

                      const SizedBox(height: AppConstants.spacingMd),

                      _buildField(
                        label: 'Plate Number',
                        hint: 'e.g. B 1234 ABC',
                        controller: _plateController,
                        icon: Icons.credit_card_rounded,
                        capitalization: TextCapitalization.characters,
                        validator: (value) =>
                            _validateRequired(value, 'Plate number'),
                      ),

                      const SizedBox(height: AppConstants.spacingMd),

                      _buildField(
                        label: 'Year',
                        hint: 'e.g. 2024',
                        controller: _yearController,
                        icon: Icons.calendar_today_outlined,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(4),
                        ],
                        validator: _validateYear,
                      ),

                      const SizedBox(height: AppConstants.spacingXl),

                      ElevatedButton(
                        onPressed: _isSubmitting ? null : _submit,
                        child: _isSubmitting
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  color: AppColors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                _isEditing ? 'Save Changes' : 'Add Motorcycle',
                              ),
                      ),

                      const SizedBox(height: AppConstants.spacingMd),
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

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 78,
          height: 78,
          decoration: const BoxDecoration(
            color: AppColors.primarySoft,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.two_wheeler_rounded,
            size: 42,
            color: AppColors.primary,
          ),
        ),

        const SizedBox(height: AppConstants.spacingMd),

        Text(
          _isEditing ? 'Update your motorcycle' : 'Register your motorcycle',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -0.4,
          ),
        ),

        const SizedBox(height: AppConstants.spacingSm),

        Text(
          _isEditing
              ? 'Update your motorcycle information below.'
              : 'Enter your motorcycle information below.',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: AppConstants.fontSm,
            color: AppColors.textSecondary,
            height: 1.6,
          ),
        ),
      ],
    );
  }

  Widget _buildField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    TextCapitalization capitalization = TextCapitalization.words,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: AppConstants.fontSm,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),

        const SizedBox(height: AppConstants.spacingSm),

        TextFormField(
          controller: controller,
          enabled: !_isSubmitting,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          textCapitalization: capitalization,
          textInputAction: TextInputAction.next,
          validator: validator,
          decoration: InputDecoration(hintText: hint, prefixIcon: Icon(icon)),
        ),
      ],
    );
  }
}
