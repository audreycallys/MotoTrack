import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../widgets/motorcycle_animation.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 24,
                      ),
                      child: Column(
                        children: [
                          // MotoTrack Branding
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                AppConstants.logoPrimary,
                                width: 56,
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.high,
                              ),

                              const SizedBox(width: 10),

                              Text.rich(
                                TextSpan(
                                  children: const [
                                    TextSpan(
                                      text: 'Moto',
                                      style: TextStyle(color: AppColors.dark),
                                    ),
                                    TextSpan(
                                      text: 'Track',
                                      style: TextStyle(
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                                style: GoogleFonts.poppins(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ],
                          ),

                          const Spacer(),

                          // Motorcycle Animation
                          const MotorcycleAnimation(),

                          const SizedBox(height: 24),

                          // Headline
                          Text.rich(
                            TextSpan(
                              children: const [
                                TextSpan(
                                  text: 'Your Ride,\n',
                                  style: TextStyle(color: AppColors.dark),
                                ),
                                TextSpan(
                                  text: 'Our Priority.',
                                  style: TextStyle(color: AppColors.primary),
                                ),
                              ],
                            ),
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 30,
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Description
                          Text(
                            'Manage, track, and maintain your '
                            'motorcycle with ease.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textSecondary,
                              height: 1.7,
                            ),
                          ),

                          const Spacer(),

                          const SizedBox(height: 32),

                          // Get Started Button
                          SizedBox(
                            width: double.infinity,
                            height: AppConstants.buttonHeight,
                            child: ElevatedButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Register page coming soon'),
                                  ),
                                );
                              },
                              child: const Row(
                                children: [
                                  SizedBox(width: 24),

                                  Expanded(
                                    child: Text(
                                      'Get Started',
                                      textAlign: TextAlign.center,
                                    ),
                                  ),

                                  Icon(Icons.arrow_forward_rounded, size: 22),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Sign In
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'Already have an account?',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),

                              TextButton(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Login page coming soon'),
                                    ),
                                  );
                                },
                                child: Text(
                                  'Sign In',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
