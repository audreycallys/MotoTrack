import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';

import '../../auth/services/auth_service.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();

  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _hideCurrent = true;
  bool _hideNew = true;
  bool _hideConfirm = true;

  bool _isSaving = false;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();

    super.dispose();
  }

  // ========================================
  // CHANGE PASSWORD
  // ========================================

  Future<void> _changePassword() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isSaving = true;
    });

    try {
      await AuthService.changePassword(
        currentPassword: _currentController.text,
        newPassword: _newController.text,
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } on ApiException catch (error) {
      if (!mounted) return;

      _showError(error.message);
    } catch (_) {
      if (!mounted) return;

      _showError('Unable to change password. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  // ========================================
  // VALIDATION
  // ========================================

  String? _validateCurrent(String? value) {
    if (value == null || value.isEmpty) {
      return 'Current password is required';
    }

    return null;
  }

  String? _validateNew(String? value) {
    if (value == null || value.length < 8) {
      return 'Password must be at least 8 characters';
    }

    if (value.length > 72) {
      return 'Password must not exceed 72 characters';
    }

    if (value == _currentController.text) {
      return 'Use a different password';
    }

    return null;
  }

  String? _validateConfirmation(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your new password';
    }

    if (value != _newController.text) {
      return 'Passwords do not match';
    }

    return null;
  }

  // ========================================
  // MAIN UI
  // ========================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSaving,

      child: Scaffold(
        backgroundColor: AppColors.dashboardBackground,

        appBar: AppBar(title: const Text('Change Password')),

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
                    const SizedBox(height: AppConstants.spacingSm),

                    Center(
                      child: Container(
                        width: 80,
                        height: 80,

                        decoration: const BoxDecoration(
                          color: AppColors.primarySoft,
                          shape: BoxShape.circle,
                        ),

                        child: const Icon(
                          Icons.shield_outlined,
                          color: AppColors.primary,
                          size: 38,
                        ),
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingLg),

                    const Text(
                      'Secure your account.',
                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.5,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingSm),

                    const Text(
                      'Create a strong password to '
                      'protect your account.',
                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppConstants.fontSm,
                        height: 1.6,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingXl),

                    _buildPasswordField(
                      label: 'Current Password',
                      hint: 'Enter current password',
                      controller: _currentController,
                      obscureText: _hideCurrent,
                      validator: _validateCurrent,

                      onToggle: () {
                        setState(() {
                          _hideCurrent = !_hideCurrent;
                        });
                      },
                    ),

                    const SizedBox(height: AppConstants.spacingLg),

                    _buildPasswordField(
                      label: 'New Password',
                      hint: 'Enter new password',
                      controller: _newController,
                      obscureText: _hideNew,
                      validator: _validateNew,

                      onToggle: () {
                        setState(() {
                          _hideNew = !_hideNew;
                        });
                      },
                    ),

                    const SizedBox(height: AppConstants.spacingLg),

                    _buildPasswordField(
                      label: 'Confirm New Password',
                      hint: 'Confirm new password',
                      controller: _confirmController,
                      obscureText: _hideConfirm,
                      validator: _validateConfirmation,

                      onToggle: () {
                        setState(() {
                          _hideConfirm = !_hideConfirm;
                        });
                      },
                    ),

                    const SizedBox(height: AppConstants.spacingLg),

                    _buildRequirements(),

                    const SizedBox(height: AppConstants.spacingXl),

                    ElevatedButton(
                      onPressed: _isSaving ? null : _changePassword,

                      child: _isSaving
                          ? const SizedBox(
                              width: 22,
                              height: 22,

                              child: CircularProgressIndicator(
                                color: AppColors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text('Update Password'),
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

  // ========================================
  // PASSWORD FIELD
  // ========================================

  Widget _buildPasswordField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required bool obscureText,
    required String? Function(String?) validator,
    required VoidCallback onToggle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        Text(
          label,

          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: AppConstants.fontSm,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: AppConstants.spacingSm),

        TextFormField(
          controller: controller,
          enabled: !_isSaving,
          obscureText: obscureText,
          validator: validator,
          autocorrect: false,
          enableSuggestions: false,

          onChanged: (_) {
            setState(() {});
          },

          decoration: InputDecoration(
            hintText: hint,

            prefixIcon: const Icon(Icons.lock_outline_rounded),

            suffixIcon: IconButton(
              tooltip: obscureText ? 'Show password' : 'Hide password',

              onPressed: onToggle,

              icon: Icon(
                obscureText
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 21,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ========================================
  // PASSWORD REQUIREMENTS
  // ========================================

  Widget _buildRequirements() {
    final password = _newController.text;

    final validLength = password.length >= 8 && password.length <= 72;

    final differentPassword =
        password.isNotEmpty && password != _currentController.text;

    final matching = password.isNotEmpty && password == _confirmController.text;

    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),

      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          const Text(
            'Password requirements',

            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppConstants.fontSm,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: AppConstants.spacingSmd),

          _buildRequirement('8–72 characters', validLength),

          const SizedBox(height: AppConstants.spacingSm),

          _buildRequirement(
            'Different from your current password',
            differentPassword,
          ),

          const SizedBox(height: AppConstants.spacingSm),

          _buildRequirement('New passwords match', matching),
        ],
      ),
    );
  }

  Widget _buildRequirement(String label, bool valid) {
    return Row(
      children: [
        Icon(
          valid
              ? Icons.check_circle_outline_rounded
              : Icons.radio_button_unchecked_rounded,

          color: valid ? AppColors.success : AppColors.textSecondary,

          size: 17,
        ),

        const SizedBox(width: AppConstants.spacingSm),

        Expanded(
          child: Text(
            label,

            style: TextStyle(
              color: valid ? AppColors.success : AppColors.textSecondary,

              fontSize: AppConstants.fontXs,
            ),
          ),
        ),
      ],
    );
  }
}
