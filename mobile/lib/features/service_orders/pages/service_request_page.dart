import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';

import '../../vehicles/models/vehicle_model.dart';

import '../services/service_order_service.dart';

class ServiceRequestPage extends StatefulWidget {
  final List<VehicleModel> vehicles;
  final int? initialVehicleId;

  const ServiceRequestPage({
    super.key,
    required this.vehicles,
    this.initialVehicleId,
  });

  @override
  State<ServiceRequestPage> createState() => _ServiceRequestPageState();
}

class _ServiceRequestPageState extends State<ServiceRequestPage> {
  final _formKey = GlobalKey<FormState>();

  final _mileageController = TextEditingController();
  final _complaintController = TextEditingController();

  int? _selectedVehicleId;

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();

    final initialId = widget.initialVehicleId;

    if (widget.vehicles.any((vehicle) => vehicle.id == initialId)) {
      _selectedVehicleId = initialId;
    } else if (widget.vehicles.length == 1) {
      _selectedVehicleId = widget.vehicles.first.id;
    }
  }

  @override
  void dispose() {
    _mileageController.dispose();
    _complaintController.dispose();

    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;

    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _isSubmitting = true;
    });

    final mileageText = _mileageController.text.trim();

    try {
      await ServiceOrderService.createServiceOrder(
        vehicleId: _selectedVehicleId!,
        complaint: _complaintController.text.trim(),
        mileage: int.parse(mileageText),
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } on ApiException catch (error) {
      if (!mounted) return;

      _showError(error.message);
    } catch (_) {
      if (!mounted) return;

      _showError('Unable to submit service request. Please try again.');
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

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSubmitting,
      child: Scaffold(
        backgroundColor: AppColors.dashboardBackground,
        appBar: AppBar(title: const Text('New Service Request')),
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

                      _buildVehicleField(),

                      const SizedBox(height: AppConstants.spacingLg),

                      _buildMileageField(),

                      const SizedBox(height: AppConstants.spacingLg),

                      _buildComplaintField(),

                      const SizedBox(height: AppConstants.spacingLg),

                      _buildInformationCard(),

                      const SizedBox(height: AppConstants.spacingXl),

                      ElevatedButton(
                        onPressed: _isSubmitting || widget.vehicles.isEmpty
                            ? null
                            : _submit,
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  color: AppColors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Submit Service Request'),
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
            Icons.build_rounded,
            size: 38,
            color: AppColors.primary,
          ),
        ),

        const SizedBox(height: AppConstants.spacingMd),

        const Text(
          "Let's take care of your ride.",
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
        ),

        const SizedBox(height: AppConstants.spacingSm),

        const Text(
          'Tell us what your motorcycle needs.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppConstants.fontSm,
            height: 1.6,
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: AppConstants.fontSm,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildVehicleField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Select Motorcycle'),

        const SizedBox(height: AppConstants.spacingSm),

        DropdownButtonFormField<int>(
          value: _selectedVehicleId,
          isExpanded: true,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.two_wheeler_outlined),
            hintText: 'Choose motorcycle',
          ),
          items: widget.vehicles.map((vehicle) {
            return DropdownMenuItem<int>(
              value: vehicle.id,
              child: Text(
                '${vehicle.fullName} (${vehicle.plateNumber})',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: AppConstants.fontSm),
              ),
            );
          }).toList(),
          onChanged: _isSubmitting
              ? null
              : (value) {
                  setState(() {
                    _selectedVehicleId = value;
                  });
                },
          validator: (value) {
            if (value == null) {
              return 'Please select a motorcycle';
            }

            return null;
          },
        ),
      ],
    );
  }

  Widget _buildMileageField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Current Mileage (km)'),

        const SizedBox(height: AppConstants.spacingSm),

        TextFormField(
          controller: _mileageController,
          enabled: !_isSubmitting,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(9),
          ],
          decoration: const InputDecoration(
            hintText: 'e.g. 12500',
            prefixIcon: Icon(Icons.speed_outlined),
            suffixText: 'km',
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Mileage is required';
            }

            final mileage = int.tryParse(value.trim());

            if (mileage == null || mileage < 0) {
              return 'Enter a valid mileage';
            }

            return null;
          },
        ),
      ],
    );
  }

  Widget _buildComplaintField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Complaint / Service Notes'),

        const SizedBox(height: AppConstants.spacingSm),

        TextFormField(
          controller: _complaintController,
          enabled: !_isSubmitting,
          minLines: 5,
          maxLines: 7,
          maxLength: 1000,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'Describe your motorcycle issues or maintenance needs...',
            alignLabelWithHint: true,
          ),
          validator: (value) {
            final complaint = value?.trim() ?? '';

            if (complaint.isEmpty) {
              return 'Please enter your complaint';
            }

            if (complaint.length < 5) {
              return 'Complaint must be at least 5 characters';
            }

            if (complaint.length > 1000) {
              return 'Complaint must not exceed 1000 characters';
            }

            return null;
          },
        ),
      ],
    );
  }

  Widget _buildInformationCard() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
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
                  'What happens next?',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppConstants.fontSm,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                SizedBox(height: AppConstants.spacingXs),

                Text(
                  'The workshop will inspect your motorcycle '
                  'and provide a service estimate for your approval.',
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
}
