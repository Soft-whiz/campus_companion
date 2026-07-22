import 'dart:math';
import 'package:flutter/material.dart';

/// The signature "class period ring" — a segmented circular progress
/// indicator that reads like a clock face divided into class periods,
/// rather than a generic progress bar. Used for both per-course and
/// overall attendance.
class AttendanceRing extends StatelessWidget {
  final double percentage; // 0-100
  final double size;
  final Color color;
  final Color trackColor;
  final Widget? center;
  final double strokeWidth;

  const AttendanceRing({
    super.key,
    required this.percentage,
    this.size = 88,
    required this.color,
    required this.trackColor,
    this.center,
    this.strokeWidth = 9,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: percentage.clamp(0, 100)),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) {
          return CustomPaint(
            painter: _RingPainter(
              percentage: value,
              color: color,
              trackColor: trackColor,
              strokeWidth: strokeWidth,
            ),
            child: Center(child: center),
          );
        },
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double percentage;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  _RingPainter({
    required this.percentage,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (min(size.width, size.height) - strokeWidth) / 2;

    // Segmented track — 12 ticks, evoking a class-period clock face.
    const segments = 12;
    final gapAngle = 2 * pi / segments;
    final trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < segments; i++) {
      final start = -pi / 2 + i * gapAngle + 0.05;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        gapAngle - 0.1,
        false,
        trackPaint,
      );
    }

    // Progress arc
    final progressPaint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final sweep = (percentage / 100) * 2 * pi;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      sweep,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.percentage != percentage || oldDelegate.color != color;
}
