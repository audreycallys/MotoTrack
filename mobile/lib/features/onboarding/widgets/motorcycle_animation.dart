import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class MotorcycleAnimation extends StatelessWidget {
  const MotorcycleAnimation({super.key});

  @override
  Widget build(BuildContext context) {
    return Lottie.asset(
      'assets/animations/motorcycle_animation.json',
      width: double.infinity,
      height: 280,
      fit: BoxFit.contain,
      repeat: true,
      animate: true,
      frameRate: FrameRate.max,
    );
  }
}
