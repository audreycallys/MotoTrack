import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class AuthBackground extends StatelessWidget {
  final Widget child;

  const AuthBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.white),

        // Automotive decoration
        const Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _AuthBackgroundPainter()),
          ),
        ),

        // Page content
        child,
      ],
    );
  }
}

class _AuthBackgroundPainter extends CustomPainter {
  const _AuthBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width + 20, -30);

    final radius = size.width * 0.85;

    // Soft orange gradient
    final gradientPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFFC9A5), Color(0xFFFFEBDD), Color(0x00FFFFFF)],
        stops: [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, gradientPaint);

    // Decorative circle outlines
    final outlinePaint = Paint()
      ..color = const Color(0x35F17D38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawCircle(center, radius * 0.72, outlinePaint);

    canvas.drawCircle(center, radius * 0.85, outlinePaint);

    // Automotive diagonal accents
    final accentPaint = Paint()
      ..color = const Color(0x09F56413)
      ..strokeWidth = 24
      ..strokeCap = StrokeCap.butt;

    canvas.drawLine(
      Offset(size.width + 15, 80),
      Offset(size.width - 95, 250),
      accentPaint,
    );

    canvas.drawLine(
      Offset(size.width + 55, 100),
      Offset(size.width - 55, 270),
      accentPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _AuthBackgroundPainter oldDelegate) {
    return false;
  }
}
