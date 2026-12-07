import 'package:flutter/material.dart';

class StaggeredDemo extends StatefulWidget {
  const StaggeredDemo({super.key});

  static const boxKey = Key('staggered-box');

  @override
  State<StaggeredDemo> createState() => _StaggeredDemoState();
}

class _StaggeredDemoState extends State<StaggeredDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 2));

  // The sample used 0.25-0.6 for the width and 0.5-0.8 for the radius, so the
  // width and the radius overlapped (0.5-0.6), and so did the radius and the
  // colour (0.75-0.8). These four slices now follow each other strictly.
  late final Animation<double> _opacity = Tween<double>(begin: 0, end: 1).animate(
    CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.25)),
  );
  late final Animation<double> _width = Tween<double>(begin: 50, end: 200).animate(
    CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.25, 0.5, curve: Curves.easeOut)),
  );
  late final Animation<BorderRadius?> _radius = BorderRadiusTween(
    begin: BorderRadius.circular(4),
    end: BorderRadius.circular(75),
  ).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.5, 0.75)));
  late final Animation<Color?> _color =
      ColorTween(begin: Colors.indigo, end: Colors.orange).animate(
          CurvedAnimation(parent: _controller, curve: const Interval(0.75, 1.0)));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Staggered animation'),
        actions: [
          IconButton(
            tooltip: 'Staggered list',
            icon: const Icon(Icons.view_list),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const StaggeredListDemo())),
          ),
        ],
      ),
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) => Opacity(
            opacity: _opacity.value,
            child: Container(
              key: StaggeredDemo.boxKey,
              width: _width.value,
              height: 150,
              decoration: BoxDecoration(
                  color: _color.value, borderRadius: _radius.value),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _controller.isCompleted
            ? _controller.reverse()
            : _controller.forward(),
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}

/// T9: five tiles slide in from the left, one after another, on one controller.
class StaggeredListDemo extends StatefulWidget {
  const StaggeredListDemo({super.key});

  @override
  State<StaggeredListDemo> createState() => _StaggeredListDemoState();
}

class _StaggeredListDemoState extends State<StaggeredListDemo>
    with SingleTickerProviderStateMixin {
  static const _count = 5;

  late final AnimationController _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1200));

  late final List<Animation<Offset>> _slides = [
    for (var i = 0; i < _count; i++)
      Tween<Offset>(begin: const Offset(-1, 0), end: Offset.zero).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(i * 0.1, i * 0.1 + 0.5, curve: Curves.easeOut),
        ),
      ),
  ];

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Staggered list')),
      body: ListView(
        children: [
          for (var i = 0; i < _count; i++)
            SlideTransition(
              position: _slides[i],
              child: Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text('${i + 1}')),
                  title: Text('Tile ${i + 1}'),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _controller.forward(from: 0),
        child: const Icon(Icons.replay),
      ),
    );
  }
}
