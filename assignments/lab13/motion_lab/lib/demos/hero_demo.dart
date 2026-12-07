import 'package:flutter/material.dart';

/// Same radius on both routes, so the corners stay round during the flight.
const _radius = BorderRadius.all(Radius.circular(24));

class HeroDemo extends StatelessWidget {
  const HeroDemo({super.key});

  static const colors = [Colors.red, Colors.green, Colors.blue, Colors.amber];
  static const labels = ['Red', 'Green', 'Blue', 'Amber'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shared element (Hero)')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          for (final (i, color) in colors.indexed)
            GestureDetector(
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => HeroDetail(
                    index: i, tag: 'box-$i', color: color, label: labels[i]),
              )),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'box-$i',
                    child: ClipRRect(
                      borderRadius: _radius,
                      child: Container(color: color),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: _HeroLabel(index: i, label: labels[i]),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class HeroDetail extends StatelessWidget {
  const HeroDetail({
    super.key,
    required this.index,
    required this.tag,
    required this.color,
    required this.label,
  });

  final int index;
  final String tag;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tag)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Hero(
              tag: tag,
              child: ClipRRect(
                borderRadius: _radius,
                child: Container(height: 300, color: color),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _HeroLabel(index: index, label: label, large: true),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
                'Same tag on two routes: Flutter flies the widget between them.'),
          ),
        ],
      ),
    );
  }
}

/// The label flies too. The transparent Material gives the text a
/// DefaultTextStyle during the flight (the flight happens in the Overlay,
/// outside both Scaffolds), so it does not turn into red, underlined text.
class _HeroLabel extends StatelessWidget {
  const _HeroLabel({required this.index, required this.label, this.large = false});

  final int index;
  final String label;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Hero(
      tag: 'title-$index',
      child: Material(
        type: MaterialType.transparency,
        child: Text(
          label,
          style: large
              ? theme.headlineMedium
              : theme.titleLarge?.copyWith(color: Colors.white),
        ),
      ),
    );
  }
}
