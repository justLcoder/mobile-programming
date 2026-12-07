import 'dart:math' as math;

import 'package:flutter/material.dart';

/// T16: a grey full circle and a teal arc from the top. [sweep] is 0 to 1.
class RingPainter extends CustomPainter {
  RingPainter(
    this.sweep, {
    this.color = Colors.teal,
    this.trackColor = const Color(0xFFE0E0E0),
    this.strokeWidth = 14,
  });

  final double sweep;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, track);

    final arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    // Angles are in radians, 0 is at 3 o'clock: start at -pi/2 (the top).
    canvas.drawArc(rect, -math.pi / 2, sweep * 2 * math.pi, false, arc);
  }

  @override
  bool shouldRepaint(RingPainter oldDelegate) =>
      oldDelegate.sweep != sweep ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.strokeWidth != strokeWidth;
}
