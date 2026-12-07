import 'dart:math' as math;

import 'package:flutter/material.dart';

class WavePainter extends CustomPainter {
  WavePainter(this.progress, this.color) : super(repaint: progress);
  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width; x++) {
      final y = size.height / 2 +
          math.sin((x / size.width + progress.value) * 2 * math.pi) * 20;
      path.lineTo(x, y);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(WavePainter oldDelegate) => oldDelegate.color != color;
}

/// T17: three dots that grow and shrink one after another.
class DotsPainter extends CustomPainter {
  DotsPainter(this.progress, this.color) : super(repaint: progress);
  final Animation<double> progress;
  final Color color;

  static const count = 3;
  static const minRadius = 4.0;
  static const maxRadius = 12.0;

  /// The radius of dot [i] at animation value [t]: each dot is a third of a
  /// cycle behind the previous one.
  static double radiusAt(double t, int i) {
    final wave = math.sin((t + i / count) * 2 * math.pi); // -1 .. 1
    return minRadius + (maxRadius - minRadius) * (wave + 1) / 2;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final gap = size.width / count;
    for (var i = 0; i < count; i++) {
      canvas.drawCircle(
        Offset(gap * (i + 0.5), size.height / 2),
        radiusAt(progress.value, i),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(DotsPainter oldDelegate) => oldDelegate.color != color;
}
