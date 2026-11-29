import 'package:flutter/material.dart';

class MotorcycleBackground extends StatefulWidget {
  final Widget child;

  const MotorcycleBackground({super.key, required this.child});

  @override
  State<MotorcycleBackground> createState() => _MotorcycleBackgroundState();
}

class _MotorcycleBackgroundState extends State<MotorcycleBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        width: double.infinity,
        height: 320,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFF8F3), Color(0xFFFFDFC9)],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Animated background
            Positioned.fill(
              child: CustomPaint(
                painter: _MotorcycleBackgroundPainter(animation: _controller),
              ),
            ),

            // Motorcycle illustration
            widget.child,
          ],
        ),
      ),
    );
  }
}

class _MotorcycleBackgroundPainter extends CustomPainter {
  final Animation<double> animation;

  _MotorcycleBackgroundPainter({required this.animation})
    : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    final progress = animation.value;

    // Decorative circle
    final circlePaint = Paint()..color = const Color(0xFFFFC9A5);

    canvas.drawCircle(
      Offset(width * 0.5, height * 0.45),
      width * 0.32,
      circlePaint,
    );

    // Outer circle
    final outlinePaint = Paint()
      ..color = const Color(0xFFF2B58F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawCircle(
      Offset(width * 0.5, height * 0.45),
      width * 0.37,
      outlinePaint,
    );

    // Landscape
    final landscapePaint = Paint()..color = const Color(0xFFF8C8AA);

    final landscape = Path()
      ..moveTo(0, height * 0.78)
      ..quadraticBezierTo(
        width * 0.18,
        height * 0.52,
        width * 0.38,
        height * 0.73,
      )
      ..quadraticBezierTo(width * 0.65, height * 0.48, width, height * 0.75)
      ..lineTo(width, height)
      ..lineTo(0, height)
      ..close();

    canvas.drawPath(landscape, landscapePaint);

    // Animated speed lines
    final speedPaint = Paint()
      ..color = const Color(0x66F17D38)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 5; i++) {
      final x = width - ((progress * width + i * width / 5) % width);

      final y = height * (0.35 + (i % 3) * 0.12);

      canvas.drawLine(Offset(x, y), Offset(x - 30, y), speedPaint);
    }

    // Road
    final roadPaint = Paint()..color = const Color(0xFFEAB797);

    canvas.drawRect(
      Rect.fromLTWH(0, height * 0.85, width, height * 0.15),
      roadPaint,
    );

    // Moving road markings
    final roadLinePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    for (int i = -1; i < 8; i++) {
      final x = i * 70.0 - progress * 70;

      canvas.drawLine(
        Offset(x, height * 0.92),
        Offset(x + 35, height * 0.92),
        roadLinePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MotorcycleBackgroundPainter oldDelegate) {
    return oldDelegate.animation != animation;
  }
}
