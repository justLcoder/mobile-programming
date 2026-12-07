import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

class PrecannedDemo extends StatefulWidget {
  const PrecannedDemo({super.key});

  @override
  State<PrecannedDemo> createState() => _PrecannedDemoState();
}

class _PrecannedDemoState extends State<PrecannedDemo> {
  int _tab = 0;

  void _openDialog() {
    // T13: a dialog that fades and scales in (Material "fade" pattern).
    showModal<void>(
      context: context,
      configuration: const FadeScaleTransitionConfiguration(),
      builder: (context) => AlertDialog(
        title: const Text('Fade and scale'),
        content: const Text('This dialog came in with FadeScaleTransition.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pre-canned (Material motion)'),
        actions: [
          IconButton(
            tooltip: 'Onboarding',
            icon: const Icon(Icons.school),
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const OnboardingScreen())),
          ),
          IconButton(
            tooltip: 'Dialog',
            icon: const Icon(Icons.open_in_new),
            onPressed: _openDialog,
          ),
        ],
      ),
      body: PageTransitionSwitcher(
        transitionBuilder: (child, primary, secondary) => FadeThroughTransition(
          animation: primary,
          secondaryAnimation: secondary,
          child: child,
        ),
        child: _tab == 0
            ? const Inbox(key: ValueKey('inbox'))
            : const Starred(key: ValueKey('starred')),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.inbox), label: 'Inbox'),
          NavigationDestination(icon: Icon(Icons.star), label: 'Starred'),
        ],
      ),
    );
  }
}

class Inbox extends StatelessWidget {
  const Inbox({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        children: [
          for (var i = 1; i <= 5; i++)
            OpenContainer(
              // OpenContainer paints closedColor in a ColoredBox around the
              // tile; the transparent Material keeps the ListTile's ink
              // visible (newer Flutter asserts on it otherwise).
              closedBuilder: (context, open) => Material(
                type: MaterialType.transparency,
                child: ListTile(title: Text('Message $i'), onTap: open),
              ),
              openBuilder: (context, close) => Scaffold(
                appBar: AppBar(title: Text('Message $i')),
                body: const Center(child: Text('The tile grew into this page.')),
              ),
            ),
        ],
      );
}

class Starred extends StatelessWidget {
  const Starred({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('No starred messages'));
}

/// T13: three steps that slide sideways with SharedAxisTransition.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  static const steps = [
    ('Welcome', Icons.waving_hand, 'Motion Lab shows ten kinds of animation.'),
    ('Explore', Icons.explore, 'Open a demo from the home list and play.'),
    ('Ready', Icons.check_circle, 'Use timeDilation to watch it in slow motion.'),
  ];

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;
  bool _back = false; // slide the other way when going back

  void _go(int delta) => setState(() {
        _back = delta < 0;
        _step += delta;
      });

  @override
  Widget build(BuildContext context) {
    final (title, icon, text) = OnboardingScreen.steps[_step];
    final last = _step == OnboardingScreen.steps.length - 1;
    return Scaffold(
      appBar: AppBar(title: Text('Step ${_step + 1} of 3')),
      body: PageTransitionSwitcher(
        reverse: _back,
        transitionBuilder: (child, primary, secondary) => SharedAxisTransition(
          animation: primary,
          secondaryAnimation: secondary,
          transitionType: SharedAxisTransitionType.horizontal,
          child: child,
        ),
        child: Center(
          key: ValueKey(_step),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 96, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 16),
              Text(title, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(text),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              TextButton(
                onPressed: _step == 0 ? null : () => _go(-1),
                child: const Text('Back'),
              ),
              const Spacer(),
              FilledButton(
                onPressed: last ? () => Navigator.of(context).pop() : () => _go(1),
                child: Text(last ? 'Done' : 'Next'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
