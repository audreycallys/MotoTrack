import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_service.dart';
import '../../../core/routes/auth_navigation.dart';

import '../../auth/pages/login_page.dart';
import '../../auth/services/auth_service.dart';

import '../widgets/animated_logo.dart';
import 'welcome_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  bool _hasStarted = false;
  bool _isChecking = true;
  bool _hasNavigated = false;

  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_hasStarted) {
      _hasStarted = true;
      _startSplash();
    }
  }

  // =========================
  // START SPLASH
  // =========================

  Future<void> _startSplash() async {
    try {
      // Preload logo
      await precacheImage(const AssetImage(AppConstants.logoWhite), context);

      if (!mounted) return;

      // Run animation and session checking together
      final results = await Future.wait<Widget?>([
        _controller.forward().orCancel.then<Widget?>((_) => null),
        _resolveDestination(),
      ]);

      if (!mounted) return;

      final destination = results[1];

      if (destination != null) {
        _navigateToPage(destination);
      }
    } on TickerCanceled {
      // Animation was cancelled because page was disposed.
    } catch (error) {
      _showError(error);
    }
  }

  // =========================
  // SESSION CHECKING
  // =========================

  Future<Widget> _resolveDestination() async {
    // Get token from SharedPreferences
    final token = await AuthService.getToken();

    // No saved session
    if (token == null || token.trim().isEmpty) {
      return const WelcomePage();
    }

    try {
      // Validate token using backend
      final user = await AuthService.getCurrentUser();

      final role = user['role'];

      // Customer or Admin
      if (role == 'customer' || role == 'admin') {
        return AuthNavigation.pageForRole(role as String);
      }

      // Unsupported role
      throw const FormatException('Unsupported user role');
    } on ApiException catch (error) {
      // Invalid or expired token
      if (error.statusCode == 401) {
        await AuthService.logout();

        return const LoginPage();
      }

      // Keep token when server has another error
      rethrow;
    }
  }

  // =========================
  // RETRY SESSION
  // =========================

  Future<void> _retrySession() async {
    if (_isChecking || _hasNavigated) return;

    setState(() {
      _isChecking = true;
      _errorMessage = null;
    });

    try {
      final destination = await _resolveDestination();

      if (!mounted) return;

      _navigateToPage(destination);
    } catch (error) {
      _showError(error);
    }
  }

  // =========================
  // ERROR HANDLING
  // =========================

  void _showError(Object error) {
    if (!mounted || _hasNavigated) return;

    String message;

    if (error is TimeoutException) {
      message =
          'Connection timed out. '
          'Please try again.';
    } else if (error is http.ClientException) {
      message =
          'Unable to connect to the server. '
          'Please check your internet connection.';
    } else if (error is ApiException) {
      if (error.statusCode >= 500) {
        message =
            'The server is temporarily unavailable. '
            'Please try again.';
      } else {
        message = error.message;
      }
    } else if (error is FormatException) {
      message =
          'Unable to verify your account. '
          'Please try again.';
    } else {
      message =
          'Something went wrong. '
          'Please try again.';
    }

    setState(() {
      _isChecking = false;
      _errorMessage = message;
    });
  }

  // =========================
  // NAVIGATION
  // =========================

  void _navigateToPage(Widget page) {
    if (!mounted || _hasNavigated) return;

    _hasNavigated = true;

    Navigator.pushAndRemoveUntil(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (context, animation, secondaryAnimation) {
          return page;
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
      (route) => false,
    );
  }

  // =========================
  // DISPOSE
  // =========================

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // =========================
  // BUILD
  // =========================

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: AppColors.splashGradient),
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: _errorMessage != null
                    ? _buildErrorContent()
                    : AnimatedBuilder(
                        animation: _controller,
                        builder: (context, child) {
                          if (_controller.isCompleted && _isChecking) {
                            return _buildLoadingContent();
                          }

                          return child!;
                        },
                        child: AnimatedLogo(controller: _controller),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =========================
  // LOADING CONTENT
  // =========================

  Widget _buildLoadingContent() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          AppConstants.logoWhite,
          width: 96,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
        ),

        const SizedBox(height: 20),

        Text(
          'MotoTrack',
          style: GoogleFonts.poppins(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: AppColors.white,
          ),
        ),

        const SizedBox(height: 32),

        const SizedBox(
          width: 26,
          height: 26,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: AppColors.white,
          ),
        ),

        const SizedBox(height: 16),

        Text(
          'Checking your session...',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(fontSize: 13, color: AppColors.white),
        ),
      ],
    );
  }

  // =========================
  // ERROR CONTENT
  // =========================

  Widget _buildErrorContent() {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            AppConstants.logoWhite,
            width: 88,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),

          const SizedBox(height: 32),

          const Icon(Icons.cloud_off_rounded, size: 48, color: AppColors.white),

          const SizedBox(height: 16),

          Text(
            'Unable to connect',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            _errorMessage ?? 'Please try again.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14,
              height: 1.7,
              color: AppColors.white,
            ),
          ),

          const SizedBox(height: 32),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _isChecking ? null : _retrySession,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.white,
                foregroundColor: AppColors.primary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.refresh_rounded, size: 20),

                  const SizedBox(width: 8),

                  Text(
                    'Try Again',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
