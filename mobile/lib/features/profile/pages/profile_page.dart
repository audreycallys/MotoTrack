import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';

import '../../auth/pages/login_page.dart';
import '../../auth/services/auth_service.dart';

import '../models/profile_model.dart';
import '../services/profile_service.dart';

import '../widgets/profile_header.dart';
import '../widgets/profile_information.dart';
import '../widgets/profile_menu_tile.dart';

import 'edit_profile_page.dart';
import 'change_password_page.dart';

class ProfilePage extends StatefulWidget {
  final bool isActive;

  const ProfilePage({super.key, this.isActive = true});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  ProfileModel? _profile;

  bool _isLoading = true;
  bool _isLoadingRequest = false;
  bool _isLoggingOut = false;
  bool _isNavigating = false;

  String? _errorMessage;

  // ========================================
  // LIFECYCLE
  // ========================================

  @override
  void initState() {
    super.initState();

    if (widget.isActive) {
      _loadProfile();
    }
  }

  @override
  void didUpdateWidget(covariant ProfilePage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!oldWidget.isActive && widget.isActive) {
      _loadProfile(showLoading: _profile == null);
    }
  }

  // ========================================
  // LOAD PROFILE
  // ========================================

  Future<void> _loadProfile({bool showLoading = true}) async {
    if (_isLoadingRequest || _isLoggingOut) {
      return;
    }

    setState(() {
      _isLoadingRequest = true;

      if (showLoading) {
        _isLoading = true;
      }

      _errorMessage = null;
    });

    try {
      final profile = await ProfileService.getProfile();

      if (!mounted) return;

      setState(() {
        _profile = profile;
        _errorMessage = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        await _signOut();
        return;
      }

      _handleError(error.message);
    } catch (_) {
      if (!mounted) return;

      _handleError('Unable to load your profile.');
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
  // EDIT PROFILE
  // ========================================

  Future<void> _openEditProfile({bool openPhotoPicker = false}) async {
    final profile = _profile;

    if (profile == null || _isNavigating || _isLoggingOut) {
      return;
    }

    _isNavigating = true;

    try {
      final result = await Navigator.push<bool>(
        context,

        MaterialPageRoute(
          builder: (_) => EditProfilePage(
            profile: profile,
            openPhotoPicker: openPhotoPicker,
          ),
        ),
      );

      if (!mounted) return;

      // Refresh even when a partial update
      // was saved before the user went back.
      await _loadProfile(showLoading: false);

      if (!mounted) return;

      if (result == true) {
        _showMessage('Profile updated successfully.');
      }
    } finally {
      _isNavigating = false;
    }
  }

  // ========================================
  // CHANGE PASSWORD
  // ========================================

  Future<void> _openChangePassword() async {
    if (_isNavigating || _isLoggingOut) {
      return;
    }

    _isNavigating = true;

    try {
      final result = await Navigator.push<bool>(
        context,

        MaterialPageRoute(builder: (_) => const ChangePasswordPage()),
      );

      if (!mounted) return;

      if (result == true) {
        _showMessage('Password updated successfully.');
      }
    } finally {
      _isNavigating = false;
    }
  }

  // ========================================
  // LOGOUT CONFIRMATION
  // ========================================

  Future<void> _confirmLogout() async {
    if (_isLoggingOut) return;

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.white,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.modalRadius),
          ),

          icon: const Icon(
            Icons.logout_rounded,
            color: AppColors.error,
            size: 38,
          ),

          title: const Text('Log Out?', textAlign: TextAlign.center),

          content: const Text(
            'Are you sure you want to log out '
            'of your MotoTrack account?',
            textAlign: TextAlign.center,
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
                backgroundColor: AppColors.error,
                foregroundColor: AppColors.white,
                minimumSize: const Size(100, 40),
              ),

              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) {
      return;
    }

    await _signOut();
  }

  // ========================================
  // SIGN OUT
  // ========================================

  Future<void> _signOut() async {
    if (_isLoggingOut) return;

    setState(() {
      _isLoggingOut = true;
    });

    try {
      await AuthService.logout();

      if (!mounted) return;

      Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (_) => false,
      );
    } catch (_) {
      if (!mounted) return;

      _showMessage('Unable to log out. Please try again.', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isLoggingOut = false;
        });
      }
    }
  }

  // ========================================
  // ERROR HANDLING
  // ========================================

  void _handleError(String message) {
    if (_profile == null) {
      setState(() {
        _errorMessage = message;
      });

      return;
    }

    _showMessage(message, isError: true);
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
  // MAIN UI
  // ========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dashboardBackground,
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _profile == null) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
          strokeWidth: 3,
        ),
      );
    }

    final profile = _profile;

    if (profile == null) {
      return _buildError();
    }

    return RefreshIndicator(
      color: AppColors.primary,

      onRefresh: () => _loadProfile(showLoading: false),

      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),

        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxContentWidth,
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                // ================================
                // PROFILE HERO
                // ================================
                ProfileHeader(
                  profile: profile,

                  onChangePhoto: () {
                    _openEditProfile(openPhotoPicker: true);
                  },
                ),

                // ================================
                // PROFILE CONTENT
                // ================================
                Padding(
                  padding: const EdgeInsets.all(AppConstants.screenPadding),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,

                    children: [
                      ProfileInformation(
                        profile: profile,

                        onEdit: () {
                          _openEditProfile();
                        },
                      ),

                      const SizedBox(height: AppConstants.sectionSpacing),

                      const Text(
                        'Account Settings',

                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: AppConstants.fontLg,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.3,
                        ),
                      ),

                      const SizedBox(height: AppConstants.spacingSmd),

                      _buildAccountSettings(),

                      const SizedBox(height: AppConstants.sectionSpacing),

                      _buildLogoutButton(),

                      const SizedBox(height: AppConstants.sectionSpacing),

                      _buildBrandFooter(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ========================================
  // ACCOUNT SETTINGS
  // ========================================

  Widget _buildAccountSettings() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.cardPadding,
        vertical: AppConstants.spacingXs,
      ),

      decoration: BoxDecoration(
        color: AppColors.white,

        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
      ),

      child: Column(
        children: [
          ProfileMenuTile(
            icon: Icons.camera_alt_outlined,
            title: 'Change Profile Photo',
            subtitle: 'Update your profile picture',

            onTap: _isLoggingOut
                ? null
                : () {
                    _openEditProfile(openPhotoPicker: true);
                  },
          ),

          const Divider(height: 1, color: AppColors.subtleBorder),

          ProfileMenuTile(
            icon: Icons.lock_outline_rounded,
            title: 'Change Password',
            subtitle: 'Keep your account secure',

            onTap: _isLoggingOut ? null : _openChangePassword,
          ),
        ],
      ),
    );
  }

  // ========================================
  // LOGOUT BUTTON
  // ========================================

  Widget _buildLogoutButton() {
    return TextButton.icon(
      onPressed: _isLoggingOut ? null : _confirmLogout,

      icon: _isLoggingOut
          ? const SizedBox(
              width: 19,
              height: 19,

              child: CircularProgressIndicator(
                color: AppColors.error,
                strokeWidth: 2,
              ),
            )
          : const Icon(Icons.logout_rounded, size: 21),

      label: Text(
        _isLoggingOut ? 'Logging out...' : 'Log Out',

        style: const TextStyle(
          fontSize: AppConstants.fontMd,
          fontWeight: FontWeight.w600,
        ),
      ),

      style: TextButton.styleFrom(
        foregroundColor: AppColors.error,
        backgroundColor: AppColors.errorSoft,

        minimumSize: const Size(double.infinity, AppConstants.buttonHeight),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
        ),
      ),
    );
  }

  // ========================================
  // BRAND FOOTER
  // ========================================

  Widget _buildBrandFooter() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Image.asset(
              AppConstants.logoPrimary,
              width: 30,
              height: 30,
              fit: BoxFit.contain,
            ),

            const SizedBox(width: AppConstants.spacingSm),

            const Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Moto',

                    style: TextStyle(color: AppColors.dark),
                  ),

                  TextSpan(
                    text: 'Track',

                    style: TextStyle(color: AppColors.primary),
                  ),
                ],
              ),

              style: TextStyle(
                fontSize: AppConstants.fontXl,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),

        const SizedBox(height: AppConstants.spacingXs),

        const Text(
          'Your ride, our priority.',

          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppConstants.fontXs,
          ),
        ),

        const SizedBox(height: AppConstants.spacingMd),
      ],
    );
  }

  // ========================================
  // ERROR STATE
  // ========================================

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingXl),

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: AppColors.textSecondary,
              size: 48,
            ),

            const SizedBox(height: AppConstants.spacingMd),

            const Text(
              'Something went wrong',

              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: AppConstants.fontLg,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: AppConstants.spacingSm),

            Text(
              _errorMessage ?? 'Unable to load your profile.',

              textAlign: TextAlign.center,

              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppConstants.fontSm,
              ),
            ),

            const SizedBox(height: AppConstants.spacingLg),

            ElevatedButton(
              onPressed: _isLoadingRequest ? null : _loadProfile,

              child: const Text('Try Again'),
            ),

            TextButton(onPressed: _confirmLogout, child: const Text('Log Out')),
          ],
        ),
      ),
    );
  }
}
