import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_colors.dart';

class AnimatedLogo extends StatelessWidget {
  final AnimationController controller;

  const AnimatedLogo({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    // Logo Fade In
    final logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: controller,
        curve: const Interval(0.08, 0.32, curve: Curves.easeInOut),
      ),
    );

    // Logo Scale
    final logoScale = Tween<double>(begin: 0.90, end: 1.0).animate(
      CurvedAnimation(
        parent: controller,
        curve: const Interval(0.08, 0.32, curve: Curves.easeOutCubic),
      ),
    );

    // Logo Slide Left
    final logoSlide =
        Tween<Offset>(begin: const Offset(0.85, 0), end: Offset.zero).animate(
          CurvedAnimation(
            parent: controller,
            curve: const Interval(0.32, 0.48, curve: Curves.easeInOutCubic),
          ),
        );

    // Text Fade In
    final textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: controller,
        curve: const Interval(0.40, 0.65, curve: Curves.easeOut),
      ),
    );

    // Text Slide
    final textSlide =
        Tween<Offset>(begin: const Offset(-0.15, 0), end: Offset.zero).animate(
          CurvedAnimation(
            parent: controller,
            curve: const Interval(0.40, 0.65, curve: Curves.easeOutCubic),
          ),
        );

    // Exit Fade Out
    final exitOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: controller,
        curve: const Interval(0.85, 1.0, curve: Curves.easeInOut),
      ),
    );

    return FadeTransition(
      opacity: exitOpacity,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SlideTransition(
              position: logoSlide,
              child: FadeTransition(
                opacity: logoOpacity,
                child: ScaleTransition(
                  scale: logoScale,
                  child: Image.asset(
                    AppConstants.logoWhite,
                    width: 64,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 12),

            SlideTransition(
              position: textSlide,
              child: FadeTransition(
                opacity: textOpacity,
                child: Text(
                  AppConstants.appName,
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
