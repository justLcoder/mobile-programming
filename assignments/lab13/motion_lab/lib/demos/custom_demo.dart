import 'package:flutter/material.dart';

import '../widgets/ring_painter.dart';
import '../widgets/wave_painter.dart';

class CustomDemo extends StatefulWidget {
  const CustomDemo({super.key});

  @override
  State<CustomDemo> createState() => _CustomDemoState();
}

class _CustomDemoState extends State<CustomDemo>
    with SingleTickerProviderStateMixin {
  // One repeating controller drives both the wave and the dots.
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))
        ..repeat();

  double _ring = 0.75;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Custom animation')),
        body: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: WavePainter(_controller, Colors.teal.shade100),
                child: const SizedBox.expand(),
              ),
            ),
            Align(
              alignment: const Alignment(0, -0.6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // T16: the ring animates to the new sweep.
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: _ring),
                    duration: const Duration(milliseconds: 1200),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => SizedBox.square(
                      dimension: 160,
                      child: CustomPaint(
                        painter: RingPainter(value),
                        child: Center(
                          child: Text(
                            '${(value * 100).round()} %',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () =>
                        setState(() => _ring = _ring == 0.75 ? 0.3 : 0.75),
                    child: const Text('Change progress'),
                  ),
                  const SizedBox(height: 16),
                  // T17: loading dots.
                  SizedBox(
                    width: 90,
                    height: 30,
                    child: CustomPaint(
                      painter: DotsPainter(_controller, Colors.teal),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}
