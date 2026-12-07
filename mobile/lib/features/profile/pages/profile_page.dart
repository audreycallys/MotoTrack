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
  bool _isConfirmingLogout = false;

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

  Future<bool> _loadProfile({bool showLoading = true}) async {
    if (_isLoadingRequest || _isLoggingOut) {
      return false;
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

      if (!mounted || _isLoggingOut) {
        return false;
      }

      setState(() {
        _profile = profile;
        _errorMessage = null;
      });

      return true;
    } on ApiException catch (error) {
      if (!mounted) {
        return false;
      }

      if (error.statusCode == 401) {
        await _signOut();

        return false;
      }

      _handleError(error.message);

      return false;
    } catch (_) {
      if (!mounted) {
        return false;
      }

      _handleError('Unable to load your profile.');

      return false;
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
  // REFRESH PROFILE
  // ========================================

  Future<void> _refreshProfile() async {
    await _loadProfile(showLoading: false);
  }

  // ========================================
  // EDIT PROFILE
  // ========================================

  Future<void> _openEditProfile({bool openPhotoPicker = false}) async {
    final profile = _profile;

    if (profile == null ||
        _isNavigating ||
        _isLoggingOut ||
        _isConfirmingLogout) {
      return;
    }

    setState(() {
      _isNavigating = true;
    });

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

      if (!mounted || _isLoggingOut) {
        return;
      }

      // Refresh even if some changes
      // were saved before returning.
      final refreshed = await _loadProfile(showLoading: false);

      if (!mounted || _isLoggingOut) {
        return;
      }

      if (result == true && refreshed) {
        _showMessage('Profile updated successfully.');
      } else if (result == true) {
        _showMessage(
          'Changes saved. Please refresh '
          'to view your latest profile.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isNavigating = false;
        });
      }
    }
  }

  // ========================================
  // CHANGE PASSWORD
  // ========================================

  Future<void> _openChangePassword() async {
    if (_isNavigating || _isLoggingOut || _isConfirmingLogout) {
      return;
    }

    setState(() {
      _isNavigating = true;
    });

    try {
      final result = await Navigator.push<bool>(
        context,

        MaterialPageRoute(builder: (_) => const ChangePasswordPage()),
      );

      if (!mounted || _isLoggingOut) {
        return;
      }

      if (result == true) {
        _showMessage('Password updated successfully.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isNavigating = false;
        });
      }
    }
  }

  // ========================================
  // LOGOUT CONFIRMATION
  // ========================================

  Future<void> _confirmLogout() async {
    if (_isLoggingOut || _isConfirmingLogout || _isNavigating) {
      return;
    }

    setState(() {
      _isConfirmingLogout = true;
    });

    try {
      final confirmed = await showDialog<bool>(
        context: context,

        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: AppColors.white,

            surfaceTintColor: Colors.transparent,

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.modalRadius),
            ),

            icon: Container(
              width: 56,
              height: 56,

              decoration: const BoxDecoration(
                color: AppColors.errorSoft,
                shape: BoxShape.circle,
              ),

              child: const Icon(
                Icons.logout_rounded,
                color: AppColors.error,
                size: 30,
              ),
            ),

            title: const Text(
              'Log Out?',

              textAlign: TextAlign.center,

              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: AppConstants.fontXl,
              ),
            ),

            content: const Text(
              'Are you sure you want to log out '
              'of your MotoTrack account?',

              textAlign: TextAlign.center,

              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppConstants.fontSm,
                height: 1.6,
              ),
            ),

            actionsAlignment: MainAxisAlignment.center,

            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext, false);
                },

                child: const Text(
                  'Cancel',

                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              ElevatedButton(
                onPressed: () {
                  Navigator.pop(dialogContext, true);
                },

                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,

                  foregroundColor: AppColors.white,

                  minimumSize: const Size(
                    100,
                    AppConstants.compactButtonHeight,
                  ),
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
    } finally {
      if (mounted) {
        setState(() {
          _isConfirmingLogout = false;
        });
      }
    }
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

      setState(() {
        _isLoggingOut = false;
      });

      _showMessage('Unable to log out. Please try again.', isError: true);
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

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          // ========================================
          // AUTOMOTIVE HEADER
          // ========================================
          const ProfileHeader(),

          // ========================================
          // SCROLLABLE PROFILE CONTENT
          // ========================================
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  // ========================================
  // PAGE BODY
  // ========================================

  Widget _buildBody() {
    if (_isLoading && _profile == null) {
      return _buildLoading();
    }

    final profile = _profile;

    if (profile == null) {
      return _buildError();
    }

    final disableActions =
        _isLoggingOut || _isNavigating || _isConfirmingLogout;

    return RefreshIndicator(
      color: AppColors.primary,

      backgroundColor: AppColors.white,

      onRefresh: _refreshProfile,

      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),

        padding: const EdgeInsets.fromLTRB(
          AppConstants.screenPadding,
          AppConstants.pageContentTopSpacing,
          AppConstants.screenPadding,
          AppConstants.sectionSpacing,
        ),

        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxContentWidth,
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                // ====================================
                // PROFILE IDENTITY CARD
                // ====================================
                ProfileIdentityCard(
                  profile: profile,

                  onEdit: disableActions
                      ? null
                      : () {
                          _openEditProfile();
                        },

                  onChangePhoto: disableActions
                      ? null
                      : () {
                          _openEditProfile(openPhotoPicker: true);
                        },
                ),

                const SizedBox(height: AppConstants.sectionSpacing),

                // ====================================
                // PERSONAL INFORMATION
                // ====================================
                _buildSectionTitle('Personal Information'),

                const SizedBox(height: AppConstants.spacingSmd),

                ProfileInformation(profile: profile),

                const SizedBox(height: AppConstants.sectionSpacing),

                // ====================================
                // ACCOUNT SETTINGS
                // ====================================
                _buildSectionTitle('Account Settings'),

                const SizedBox(height: AppConstants.spacingSmd),

                _buildAccountSettings(disableActions: disableActions),

                const SizedBox(height: AppConstants.sectionSpacing),

                // ====================================
                // LOGOUT BUTTON
                // ====================================
                _buildLogoutButton(disableActions: disableActions),

                const SizedBox(height: AppConstants.spacingLg),

                // ====================================
                // FOOTER
                // ====================================
                _buildFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ========================================
  // SECTION TITLE
  // ========================================

  Widget _buildSectionTitle(String title) {
    return Text(
      title,

      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: AppConstants.fontLg,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
      ),
    );
  }

  // ========================================
  // ACCOUNT SETTINGS
  // ========================================

  Widget _buildAccountSettings({required bool disableActions}) {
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

            onTap: disableActions
                ? null
                : () {
                    _openEditProfile(openPhotoPicker: true);
                  },
          ),

          const Divider(height: 1, color: AppColors.subtleBorder),

          ProfileMenuTile(
            icon: Icons.lock_outline_rounded,

            title: 'Change Password',

            onTap: disableActions ? null : _openChangePassword,
          ),
        ],
      ),
    );
  }

  // ========================================
  // LOGOUT BUTTON
  // ========================================

  Widget _buildLogoutButton({required bool disableActions}) {
    return TextButton.icon(
      onPressed: disableActions ? null : _confirmLogout,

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
          fontSize: AppConstants.fontSm,
          fontWeight: FontWeight.w600,
        ),
      ),

      style: TextButton.styleFrom(
        foregroundColor: AppColors.error,

        backgroundColor: AppColors.errorSoft,

        disabledBackgroundColor: AppColors.errorSoft,

        minimumSize: const Size(double.infinity, AppConstants.buttonHeight),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
        ),
      ),
    );
  }

  // ========================================
  // SIMPLE FOOTER
  // ========================================

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingSm),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                AppConstants.logoPrimary,
                width: 26,
                height: 26,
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
                  fontSize: AppConstants.fontLg,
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
        ],
      ),
    );
  }

  // ========================================
  // LOADING STATE
  // ========================================

  Widget _buildLoading() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,

        children: [
          CircularProgressIndicator(color: AppColors.primary, strokeWidth: 3),

          SizedBox(height: AppConstants.spacingMd),

          Text(
            'Loading your profile...',

            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppConstants.fontSm,
            ),
          ),
        ],
      ),
    );
  }

  // ========================================
  // ERROR STATE
  // ========================================

  Widget _buildError() {
    return Center(
      child: SingleChildScrollView(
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

              textAlign: TextAlign.center,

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
                height: 1.6,
              ),
            ),

            const SizedBox(height: AppConstants.spacingLg),

            ElevatedButton(
              onPressed: _isLoadingRequest || _isLoggingOut
                  ? null
                  : () {
                      _loadProfile();
                    },

              child: const Text('Try Again'),
            ),

            TextButton(
              onPressed: _isLoggingOut ? null : _confirmLogout,

              child: const Text(
                'Log Out',

                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
