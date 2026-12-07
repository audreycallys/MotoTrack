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

class AdminProgressPhotoPage extends StatefulWidget {
  final AdminServiceOrderModel serviceOrder;

  const AdminProgressPhotoPage({super.key, required this.serviceOrder});

  @override
  State<AdminProgressPhotoPage> createState() => _AdminProgressPhotoPageState();
}

class _AdminProgressPhotoPageState extends State<AdminProgressPhotoPage> {
  final _imagePicker = ImagePicker();

  Uint8List? _photoBytes;
  String? _fileName;
  String? _mimeType;

  bool _isPicking = false;
  bool _isUploading = false;

  static const int _maxPhotoSize = 5 * 1024 * 1024;

  bool get _isBusy => _isPicking || _isUploading;

  // ========================================
  // SELECT PHOTO
  // ========================================

  Future<void> _selectPhoto() async {
    if (_isBusy) return;

    setState(() {
      _isPicking = true;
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
                    'Select Progress Photo',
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

      if (size <= 0 || size > _maxPhotoSize) {
        _showMessage('Please select a valid image up to 5 MB.', isError: true);
        return;
      }

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      if (bytes.isEmpty || bytes.length > _maxPhotoSize) {
        _showMessage('Invalid image size.', isError: true);
        return;
      }

      setState(() {
        _photoBytes = bytes;
        _fileName = image.name;
        _mimeType = mimeType;
      });
    } catch (error) {
      if (!mounted) return;

      debugPrint('Progress photo picker error: $error');

      _showMessage('Unable to select photo. Please try again.', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isPicking = false;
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

  void _removePhoto() {
    if (_isBusy) return;

    setState(() {
      _photoBytes = null;
      _fileName = null;
      _mimeType = null;
    });
  }

  // ========================================
  // UPLOAD PROGRESS
  // ========================================

  Future<void> _uploadPhoto() async {
    if (_isBusy ||
        _photoBytes == null ||
        _fileName == null ||
        _mimeType == null) {
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      final latestOrder = await AdminServiceOrderService.getServiceOrderById(
        widget.serviceOrder.id,
      );

      if (!mounted) return;

      final status = latestOrder.order.status;

      if (status != 'in_progress' && status != 'final_inspection') {
        _showMessage(
          'Progress photos cannot be uploaded '
          'at this stage.',
          isError: true,
        );

        Navigator.pop(context, false);
        return;
      }

      await AdminServiceOrderService.uploadProgressPhoto(
        id: widget.serviceOrder.id,
        photoBytes: _photoBytes!,
        fileName: _fileName!,
        mimeType: _mimeType!,
      );

      if (!mounted) return;

      _showMessage('Progress photo uploaded successfully.');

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

      debugPrint('Upload progress photo error: $error');

      _showMessage(
        'Unable to confirm upload. Please check '
        'the service progress before trying again.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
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
      canPop: !_isBusy,

      child: Scaffold(
        backgroundColor: AppColors.dashboardBackground,

        appBar: AppBar(
          title: const Text('Service Progress'),
          automaticallyImplyLeading: !_isBusy,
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

                    _buildDocumentationCard(),

                    const SizedBox(height: AppConstants.spacingMd),

                    _buildInformationBanner(),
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
  // DOCUMENTATION CARD
  // ========================================

  Widget _buildDocumentationCard() {
    return _buildCard(
      children: [
        const Text(
          'Progress Documentation',

          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: AppConstants.fontLg,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: AppConstants.spacingXs),

        const Text(
          'Document the ongoing motorcycle service.',

          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppConstants.fontSm,
            height: 1.5,
          ),
        ),

        const SizedBox(height: AppConstants.spacingMd),

        const Divider(height: 1, color: AppColors.subtleBorder),

        const SizedBox(height: AppConstants.spacingLg),

        if (_photoBytes == null)
          _buildPhotoPlaceholder()
        else
          _buildPhotoPreview(),
      ],
    );
  }

  // ========================================
  // PHOTO PLACEHOLDER
  // ========================================

  Widget _buildPhotoPlaceholder() {
    return Material(
      color: AppColors.softSurface,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.inputRadius),
        side: const BorderSide(color: AppColors.border),
      ),

      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: _isBusy ? null : _selectPhoto,

        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingLg),

          child: Column(
            mainAxisSize: MainAxisSize.min,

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
                'Select Progress Photo',
                textAlign: TextAlign.center,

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
  // PHOTO PREVIEW
  // ========================================

  Widget _buildPhotoPreview() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppConstants.inputRadius),

          child: Image.memory(
            _photoBytes!,
            width: double.infinity,
            height: 240,
            fit: BoxFit.cover,

            errorBuilder: (_, __, ___) {
              return const SizedBox(
                height: 150,
                child: Center(child: Text('Unable to preview photo')),
              );
            },
          ),
        ),

        const SizedBox(height: AppConstants.spacingSmd),

        Text(
          _fileName ?? 'Selected photo',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,

          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppConstants.fontXs,
          ),
        ),

        const SizedBox(height: AppConstants.spacingMd),

        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _isBusy ? null : _selectPhoto,

                icon: const Icon(Icons.photo_library_outlined, size: 19),

                label: const Text('Change Photo'),
              ),
            ),

            const SizedBox(width: AppConstants.spacingSm),

            IconButton(
              onPressed: _isBusy ? null : _removePhoto,

              tooltip: 'Remove photo',

              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.error,
              ),
            ),
          ],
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
              'The customer can view this photo '
              'in their service progress timeline.',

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
                  onPressed: _isBusy || _photoBytes == null
                      ? null
                      : _uploadPhoto,

                  child: _isUploading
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

                            Text('Uploading photo...'),
                          ],
                        )
                      : const Text('Upload Progress Photo'),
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
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}
