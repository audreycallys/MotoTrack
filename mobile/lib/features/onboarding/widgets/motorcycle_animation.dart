import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class MotorcycleAnimation extends StatelessWidget {
  const MotorcycleAnimation({super.key});

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: 1.55,
      child: Lottie.asset(
        'assets/animations/motorcycle_animation.json',
        width: double.infinity,
        height: 290,
        fit: BoxFit.contain,
        repeat: true,
        animate: true,
        frameRate: FrameRate.composition,

        onLoaded: (composition) {
          debugPrint(
            'Motorcycle animation loaded: '
            '${composition.duration}',
          );
        },

        errorBuilder: (context, error, stackTrace) {
          debugPrint('Motorcycle animation error: $error');

          return Image.asset(
            'assets/images/motorcycle.png',
            width: double.infinity,
            height: 290,
            fit: BoxFit.contain,
          );
        },
      ),
    );
  }
}
