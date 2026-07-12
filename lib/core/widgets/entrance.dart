import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Standard screen/element entrance: quick fade with a small upward slide.
class Entrance extends StatelessWidget {
  const Entrance({super.key, required this.child, this.delayMs = 0});

  final Widget child;
  final int delayMs;

  @override
  Widget build(BuildContext context) {
    return child
        .animate(delay: delayMs.ms)
        .fadeIn(duration: 380.ms, curve: Curves.easeOut)
        .slideY(begin: 0.05, end: 0, duration: 380.ms, curve: Curves.easeOut);
  }
}
