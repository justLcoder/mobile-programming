import 'dart:math' as math;

import 'package:flutter/material.dart';

class TweenDemo extends StatefulWidget {
  const TweenDemo({super.key});

  /// T6: the curves offered by the picker.
  static const curves = <String, Curve>{
    'linear': Curves.linear,
    'easeIn': Curves.easeIn,
    'easeOutCubic': Curves.easeOutCubic,
    'elasticOut': Curves.elasticOut,
    'bounceOut': Curves.bounceOut,
  };

  @override
  State<TweenDemo> createState() => _TweenDemoState();
}

class _TweenDemoState extends State<TweenDemo> {
  double _target = 0;
  Curve _curve = Curves.linear;

  void _run(Curve curve) => setState(() {
        _curve = curve;
        _target = _target == 0 ? 1 : 0;
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tween animation')),
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: _target),
          duration: const Duration(seconds: 1),
          curve: _curve,
          builder: (context, value, child) => Transform.translate(
            offset: Offset(value * 160 - 80, 0),
            child: Transform.rotate(angle: value * 2 * math.pi, child: child),
          ),
          // T6: a colour tween behind the logo, grey -> teal.
          child: TweenAnimationBuilder<Color?>(
            tween: ColorTween(
              begin: Colors.grey,
              end: _target == 0 ? Colors.grey : Colors.teal,
            ),
            duration: const Duration(seconds: 1),
            builder: (context, color, child) => DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(16),
              ),
              child: child,
            ),
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: FlutterLogo(size: 80),
            ),
          ),
        ),
      ),
      floatingActionButton: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButton<Curve>(
            value: _curve,
            items: [
              for (final e in TweenDemo.curves.entries)
                DropdownMenuItem(value: e.value, child: Text(e.key)),
            ],
            onChanged: (c) => _run(c!),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: () => _run(_curve),
            child: const Text('Play'),
          ),
        ],
      ),
    );
  }
}
