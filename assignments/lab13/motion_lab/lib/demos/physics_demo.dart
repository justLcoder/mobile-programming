import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

class PhysicsDemo extends StatefulWidget {
  const PhysicsDemo({super.key});

  static const ballKey = Key('ball');

  @override
  State<PhysicsDemo> createState() => _PhysicsDemoState();
}

class _PhysicsDemoState extends State<PhysicsDemo>
    with TickerProviderStateMixin {
  // Spring card: unbounded, so the spring may overshoot.
  late final AnimationController _controller =
      AnimationController.unbounded(vsync: this);
  Alignment _dragAlignment = Alignment.center;
  Animation<Alignment> _animation =
      const AlwaysStoppedAnimation(Alignment.center);

  // T10: the falling ball. Bounded 0..1: 0 is the top, 1 the floor.
  late final AnimationController _drop = AnimationController(vsync: this);
  bool _bouncing = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(
        () => setState(() => _dragAlignment = _animation.value));
    _drop.addStatusListener(_onDropStatus);
  }

  @override
  void dispose() {
    _controller.dispose();
    _drop.dispose();
    super.dispose();
  }

  void _runSpring(Offset pixelsPerSecond, Size size) {
    _animation = _controller
        .drive(AlignmentTween(begin: _dragAlignment, end: Alignment.center));
    final velocity = Offset(pixelsPerSecond.dx / size.width,
            pixelsPerSecond.dy / size.height)
        .distance;
    const spring = SpringDescription(mass: 1, stiffness: 180, damping: 12);
    _controller.animateWith(SpringSimulation(spring, 0, 1, -velocity));
  }

  void _dropBall() {
    _bouncing = false;
    _drop.value = 0;
    // acceleration 2, from 0 to the floor at 1, starting at rest.
    _drop.animateWith(GravitySimulation(2.0, 0, 1, 0));
  }

  void _onDropStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || _bouncing) return;
    // The ball hit the floor: a short, stiff spring kicks it back up and
    // lets it settle on the floor again (values above 1 are clamped).
    _bouncing = true;
    const spring = SpringDescription(mass: 1, stiffness: 300, damping: 8);
    _drop.animateWith(SpringSimulation(spring, 1, 1, -4));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Physics: spring')),
      body: Stack(
        children: [
          GestureDetector(
            onPanDown: (_) => _controller.stop(),
            onPanUpdate: (details) => setState(() {
              _dragAlignment += Alignment(
                details.delta.dx / (size.width / 2),
                details.delta.dy / (size.height / 2),
              );
            }),
            onPanEnd: (details) =>
                _runSpring(details.velocity.pixelsPerSecond, size),
            child: Align(
              alignment: _dragAlignment,
              child: const Card(
                child: Padding(
                    padding: EdgeInsets.all(24),
                    child: FlutterLogo(size: 96)),
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _drop,
            builder: (context, child) => Align(
              alignment: Alignment(0.85, -1 + 2 * _drop.value),
              child: child,
            ),
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: CircleAvatar(
                key: PhysicsDemo.ballKey,
                radius: 20,
                backgroundColor: Colors.deepOrange,
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _dropBall,
        icon: const Icon(Icons.arrow_downward),
        label: const Text('Drop'),
      ),
    );
  }
}
