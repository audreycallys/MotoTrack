import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';

import '../models/profile_model.dart';
import '../services/profile_service.dart';
import '../widgets/profile_avatar.dart';

class EditProfilePage extends StatefulWidget {
  final ProfileModel profile;
  final bool openPhotoPicker;

  const EditProfilePage({
    super.key,
    required this.profile,
    this.openPhotoPicker = false,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  final _picker = ImagePicker();

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;

  XFile? _selectedPhoto;
  Uint8List? _photoBytes;

  bool _isSaving = false;
  bool _isPicking = false;
  bool _hasSavedChanges = false;

  static const int _maxPhotoSize = 5 * 1024 * 1024;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.profile.name);

    _emailController = TextEditingController(text: widget.profile.email);

    _phoneController = TextEditingController(text: widget.profile.phone ?? '');

    if (widget.openPhotoPicker) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _pickPhoto();
        }
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();

    super.dispose();
  }

  // ========================================
  // PICK PHOTO
  // ========================================

  Future<void> _pickPhoto() async {
    if (_isSaving || _isPicking) return;

    setState(() {
      _isPicking = true;
    });

    try {
      final photo = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );

      if (photo == null || !mounted) return;

      final extension = photo.name.toLowerCase().split('.').last;

      if (!['jpg', 'jpeg', 'png', 'webp'].contains(extension)) {
        _showMessage('Please choose a JPG, PNG, or WEBP image.', isError: true);

        return;
      }

      final size = await photo.length();

      if (!mounted) return;

      if (size > _maxPhotoSize) {
        _showMessage('Profile photo must not exceed 5 MB.', isError: true);

        return;
      }

      final bytes = await photo.readAsBytes();

      if (!mounted) return;

      setState(() {
        _selectedPhoto = photo;
        _photoBytes = bytes;
      });
    } catch (_) {
      if (!mounted) return;

      _showMessage('Unable to select profile photo.', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isPicking = false;
        });
      }
    }
  }

  // ========================================
  // SAVE PROFILE
  // ========================================

  Future<void> _saveProfile() async {
    if (_isSaving || _isPicking) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isSaving = true;
    });

    try {
      final name = _nameController.text.trim();
      final phone = _phoneController.text.trim();

      final oldPhone = widget.profile.phone ?? '';

      final informationChanged =
          name != widget.profile.name || phone != oldPhone;

      if (informationChanged) {
        await ProfileService.updateProfile(name: name, phone: phone);

        _hasSavedChanges = true;
      }

      if (_selectedPhoto != null && _photoBytes != null) {
        await ProfileService.updateProfilePhoto(
          photoBytes: _photoBytes!,
          fileName: _selectedPhoto!.name,
          mimeType: _selectedPhoto!.mimeType,
        );

        _hasSavedChanges = true;
      }

      if (!mounted) return;

      Navigator.pop(context, _hasSavedChanges);
    } on ApiException catch (error) {
      if (!mounted) return;

      _showMessage(
        _hasSavedChanges
            ? 'Personal information saved, but another '
                  'update failed: ${error.message}'
            : error.message,
        isError: true,
      );
    } catch (_) {
      if (!mounted) return;

      _showMessage(
        _hasSavedChanges
            ? 'Some changes were saved. '
                  'Please retry the remaining update.'
            : 'Unable to update profile.',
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
  // VALIDATION
  // ========================================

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

  String? _validatePhone(String? value) {
    final phone = value?.trim() ?? '';

    if (phone.isEmpty) return null;

    if (!RegExp(r'^\+?[0-9]{10,15}$').hasMatch(phone)) {
      return 'Enter a valid phone number';
    }

    return null;
  }

  // ========================================
  // MAIN UI
  // ========================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSaving && !_isPicking,
      child: Scaffold(
        backgroundColor: AppColors.dashboardBackground,

        appBar: AppBar(title: const Text('Edit Profile')),

        body: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,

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
                    _buildPhotoSection(),

                    const SizedBox(height: AppConstants.spacingLg),

                    const Text(
                      'Update your information.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 21,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.5,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingSm),

                    const Text(
                      'Keep your personal details up to date.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppConstants.fontSm,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingXl),

                    _buildLabel('Full Name'),

                    TextFormField(
                      controller: _nameController,
                      enabled: !_isSaving,
                      validator: _validateName,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,

                      decoration: const InputDecoration(
                        hintText: 'Enter your full name',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingLg),

                    _buildLabel('Email Address'),

                    TextFormField(
                      controller: _emailController,
                      readOnly: true,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.email_outlined),
                        suffixIcon: Icon(Icons.lock_outline_rounded, size: 18),
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingSm),

                    const Text(
                      'Email address cannot be changed.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppConstants.fontXs,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingLg),

                    _buildLabel('Phone Number'),

                    TextFormField(
                      controller: _phoneController,
                      enabled: !_isSaving,
                      validator: _validatePhone,
                      keyboardType: TextInputType.phone,

                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
                        LengthLimitingTextInputFormatter(16),
                      ],

                      decoration: const InputDecoration(
                        hintText: 'e.g. 081234567890',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingXl),

                    ElevatedButton(
                      onPressed: _isSaving || _isPicking ? null : _saveProfile,

                      child: _isSaving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: AppColors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text('Save Changes'),
                    ),

                    const SizedBox(height: AppConstants.spacingLg),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.spacingSm),
      child: Text(
        value,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: AppConstants.fontSm,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ========================================
  // PHOTO PREVIEW
  // ========================================

  Widget _buildPhotoSection() {
    return Column(
      children: [
        const SizedBox(height: AppConstants.spacingMd),

        if (_photoBytes != null)
          Container(
            width: 100,
            height: 100,
            padding: const EdgeInsets.all(3),

            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary, width: 2),
            ),

            child: ClipOval(
              child: Image.memory(_photoBytes!, fit: BoxFit.cover),
            ),
          )
        else
          ProfileAvatar(imageUrl: widget.profile.profileImageUrl, size: 100),

        const SizedBox(height: AppConstants.spacingSm),

        TextButton.icon(
          onPressed: _isSaving || _isPicking ? null : _pickPhoto,

          icon: const Icon(Icons.camera_alt_outlined, size: 19),

          label: Text(_isPicking ? 'Selecting Photo...' : 'Change Photo'),

          style: TextButton.styleFrom(foregroundColor: AppColors.primary),
        ),

        if (_selectedPhoto != null)
          TextButton(
            onPressed: _isSaving
                ? null
                : () {
                    setState(() {
                      _selectedPhoto = null;
                      _photoBytes = null;
                    });
                  },
            child: const Text(
              'Undo photo selection',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppConstants.fontXs,
              ),
            ),
          ),

        const Text(
          'JPG, PNG or WEBP. Maximum 5 MB.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppConstants.fontXs,
          ),
        ),
      ],
    );
  }
}
