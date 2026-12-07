import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';

import '../../auth/pages/login_page.dart';
import '../../auth/services/auth_service.dart';

import '../../service_orders/widgets/service_status_badge.dart';

import '../models/admin_service_order_model.dart';
import '../services/admin_service_order_service.dart';

class AdminInspectionPage extends StatefulWidget {
  final AdminServiceOrderModel serviceOrder;

  const AdminInspectionPage({super.key, required this.serviceOrder});

  @override
  State<AdminInspectionPage> createState() => _AdminInspectionPageState();
}

class _AdminInspectionPageState extends State<AdminInspectionPage> {
  final _formKey = GlobalKey<FormState>();

  final _imagePicker = ImagePicker();

  late final TextEditingController _notesController;

  Uint8List? _photoBytes;
  String? _photoName;
  String? _photoMimeType;
  String? _uploadedImageUrl;

  bool _isPickingImage = false;
  bool _isSaving = false;
  bool _photoOnly = false;

  String _savingLabel = 'Saving inspection...';

  static const int _maxPhotoSize = 5 * 1024 * 1024;

  @override
  void initState() {
    super.initState();

    final order = widget.serviceOrder.order;

    _notesController = TextEditingController(text: order.inspectionNotes ?? '');

    _uploadedImageUrl = order.inspectionImageUrl;

    _photoOnly = order.status == 'inspected';
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  // ========================================
  // IMAGE PICKER
  // ========================================

  Future<void> _selectPhoto() async {
    if (_isSaving || _isPickingImage) return;

    setState(() {
      _isPickingImage = true;
    });

    try {
      final source = await showModalBottomSheet<ImageSource>(
        context: context,
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppConstants.modalRadius),
          ),
        ),
        builder: (sheetContext) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.screenPadding),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Select Inspection Photo',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: AppConstants.fontLg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: AppConstants.spacingMd),

                  ListTile(
                    leading: const Icon(
                      Icons.camera_alt_outlined,
                      color: AppColors.primary,
                    ),
                    title: const Text('Take Photo'),
                    onTap: () {
                      Navigator.pop(sheetContext, ImageSource.camera);
                    },
                  ),

                  ListTile(
                    leading: const Icon(
                      Icons.photo_library_outlined,
                      color: AppColors.primary,
                    ),
                    title: const Text('Choose from Gallery'),
                    onTap: () {
                      Navigator.pop(sheetContext, ImageSource.gallery);
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );

      if (!mounted || source == null) return;

      final image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );

      if (!mounted || image == null) return;

      final mimeType = _resolveMimeType(image.name);

      if (mimeType == null) {
        _showMessage(
          'Only JPG, PNG, and WEBP images are allowed.',
          isError: true,
        );
        return;
      }

      final size = await image.length();

      if (!mounted) return;

      if (size > _maxPhotoSize) {
        _showMessage('Image must not exceed 5 MB.', isError: true);
        return;
      }

      if (size == 0) {
        _showMessage('The selected image is empty.', isError: true);
        return;
      }

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        _photoBytes = bytes;
        _photoName = image.name;
        _photoMimeType = mimeType;
      });
    } catch (error) {
      if (!mounted) return;

      debugPrint('Inspection image picker error: $error');

      _showMessage('Unable to select photo. Please try again.', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isPickingImage = false;
        });
      }
    }
  }

  String? _resolveMimeType(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();

    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';

      case 'png':
        return 'image/png';

      case 'webp':
        return 'image/webp';

      default:
        return null;
    }
  }

  void _removeSelectedPhoto() {
    if (_isSaving) return;

    setState(() {
      _photoBytes = null;
      _photoName = null;
      _photoMimeType = null;
    });
  }

  // ========================================
  // VALIDATION
  // ========================================

  String? _validateNotes(String? value) {
    final notes = value?.trim() ?? '';

    if (notes.length < 5) {
      return 'Inspection notes must be at least 5 characters';
    }

    if (notes.length > 2000) {
      return 'Inspection notes must not exceed 2000 characters';
    }

    return null;
  }

  // ========================================
  // SAVE INSPECTION
  // ========================================

  Future<void> _saveInspection() async {
    if (_isSaving || _isPickingImage) return;

    if (!_photoOnly && !_formKey.currentState!.validate()) {
      return;
    }

    if (_photoOnly && _photoBytes == null) {
      _showMessage('Please select a new inspection photo.', isError: true);
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isSaving = true;
      _savingLabel = 'Checking service order...';
    });

    final orderId = widget.serviceOrder.id;

    try {
      // Check the latest order status before updating.
      final latestOrder = await AdminServiceOrderService.getServiceOrderById(
        orderId,
      );

      if (!mounted) return;

      final status = latestOrder.order.status;

      if (status != 'received' && status != 'inspected') {
        _showMessage(
          'Inspection is no longer available at this stage.',
          isError: true,
        );

        Navigator.pop(context, false);
        return;
      }

      if (!_photoOnly && status == 'inspected') {
        _showMessage(
          'This inspection has already been completed.',
          isError: true,
        );

        Navigator.pop(context, false);
        return;
      }

      // Upload the selected photo before changing status.
      if (_photoBytes != null && _photoName != null && _photoMimeType != null) {
        setState(() {
          _savingLabel = 'Uploading inspection photo...';
        });

        final imageUrl = await AdminServiceOrderService.uploadInspectionPhoto(
          id: orderId,
          photoBytes: _photoBytes!,
          fileName: _photoName!,
          mimeType: _photoMimeType!,
        );

        if (!mounted) return;

        // Keep the uploaded URL if saving notes fails later.
        setState(() {
          _uploadedImageUrl = imageUrl;
          _photoBytes = null;
          _photoName = null;
          _photoMimeType = null;
        });
      }

      // Save notes only for received orders.
      if (!_photoOnly) {
        setState(() {
          _savingLabel = 'Saving inspection report...';
        });

        await AdminServiceOrderService.inspectVehicle(
          id: orderId,
          inspectionNotes: _notesController.text,
        );
      }

      if (!mounted) return;

      _showMessage(
        _photoOnly
            ? 'Inspection photo updated successfully.'
            : 'Inspection completed successfully.',
      );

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

      debugPrint('Save inspection error: $error');

      _showMessage(
        'Unable to save inspection. Please try again.',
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
  // BUILD PAGE
  // ========================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSaving && !_isPickingImage,
      child: Scaffold(
        backgroundColor: AppColors.dashboardBackground,

        appBar: AppBar(
          title: Text(_photoOnly ? 'Inspection Photo' : 'Vehicle Inspection'),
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

                      _buildInspectionForm(),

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
  // INSPECTION FORM
  // ========================================

  Widget _buildInspectionForm() {
    return _buildCard(
      children: [
        const Text(
          'Inspection Report',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: AppConstants.fontLg,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: AppConstants.spacingXs),

        Text(
          _photoOnly
              ? 'Update the vehicle inspection documentation.'
              : 'Record the condition of the motorcycle '
                    'before servicing.',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppConstants.fontSm,
            height: 1.5,
          ),
        ),

        const SizedBox(height: AppConstants.spacingMd),

        const Divider(height: 1, color: AppColors.subtleBorder),

        const SizedBox(height: AppConstants.spacingLg),

        _buildLabel(_photoOnly ? 'Inspection Notes' : 'Inspection Notes *'),

        TextFormField(
          controller: _notesController,
          enabled: !_isSaving,
          readOnly: _photoOnly,
          maxLines: 6,
          maxLength: 2000,
          textCapitalization: TextCapitalization.sentences,

          decoration: const InputDecoration(
            hintText:
                'Describe the vehicle condition '
                'and recommended repairs...',
            alignLabelWithHint: true,
          ),

          validator: _photoOnly ? null : _validateNotes,
        ),

        const SizedBox(height: AppConstants.spacingMd),

        _buildLabel(
          _photoOnly ? 'New Inspection Photo *' : 'Inspection Photo (Optional)',
        ),

        _buildPhotoPicker(),
      ],
    );
  }

  // ========================================
  // PHOTO PICKER
  // ========================================

  Widget _buildPhotoPicker() {
    final hasLocalPhoto = _photoBytes != null;

    final hasUploadedPhoto =
        _uploadedImageUrl != null && _uploadedImageUrl!.isNotEmpty;

    if (hasLocalPhoto || hasUploadedPhoto) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppConstants.inputRadius),

            child: SizedBox(
              height: 220,
              width: double.infinity,

              child: hasLocalPhoto
                  ? Image.memory(
                      _photoBytes!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) {
                        return const Center(
                          child: Text('Unable to preview image'),
                        );
                      },
                    )
                  : Image.network(
                      _uploadedImageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) {
                        return const Center(
                          child: Text('Unable to load photo'),
                        );
                      },
                    ),
            ),
          ),

          const SizedBox(height: AppConstants.spacingSmd),

          if (hasLocalPhoto)
            Text(
              _photoName ?? 'Selected photo',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppConstants.fontXs,
              ),
            )
          else
            const Row(
              children: [
                Icon(
                  Icons.check_circle_outline_rounded,
                  color: AppColors.success,
                  size: 17,
                ),

                SizedBox(width: AppConstants.spacingSm),

                Expanded(
                  child: Text(
                    'Photo uploaded successfully',
                    style: TextStyle(
                      color: AppColors.success,
                      fontSize: AppConstants.fontSm,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),

          const SizedBox(height: AppConstants.spacingSmd),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isSaving || _isPickingImage ? null : _selectPhoto,

                  icon: const Icon(Icons.photo_library_outlined, size: 18),

                  label: const Text('Change Photo'),
                ),
              ),

              if (hasLocalPhoto) ...[
                const SizedBox(width: AppConstants.spacingSm),

                IconButton(
                  tooltip: 'Remove selected photo',

                  onPressed: _isSaving ? null : _removeSelectedPhoto,

                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.error,
                  ),
                ),
              ],
            ],
          ),
        ],
      );
    }

    return Material(
      color: AppColors.softSurface,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.inputRadius),
        side: const BorderSide(color: AppColors.border),
      ),

      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: _isSaving || _isPickingImage ? null : _selectPhoto,

        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingLg),

          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,

                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                ),

                child: const Icon(
                  Icons.camera_alt_outlined,
                  color: AppColors.primary,
                  size: 28,
                ),
              ),

              const SizedBox(height: AppConstants.spacingSmd),

              const Text(
                'Select Photo',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: AppConstants.fontMd,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: AppConstants.spacingXs),

              const Text(
                'JPG, PNG or WEBP • Max 5 MB',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppConstants.fontXs,
                ),
              ),
            ],
          ),
        ),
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

      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 21),

          SizedBox(width: AppConstants.spacingSm),

          Expanded(
            child: Text(
              'The inspection report and documentation '
              'will be available to the customer.',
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
                  onPressed: _isSaving || _isPickingImage
                      ? null
                      : _saveInspection,

                  child: _isSaving
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,

                          children: [
                            const SizedBox(
                              width: 19,
                              height: 19,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.white,
                              ),
                            ),

                            const SizedBox(width: AppConstants.spacingSm),

                            Flexible(child: Text(_savingLabel)),
                          ],
                        )
                      : Text(_photoOnly ? 'Save Photo' : 'Save Inspection'),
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}
