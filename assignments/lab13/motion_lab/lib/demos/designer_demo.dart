import 'package:flutter/material.dart';
import 'package:rive/rive.dart';

import '../widgets/heart_like_button.dart';

class DesignerDemo extends StatefulWidget {
  const DesignerDemo({super.key});

  @override
  State<DesignerDemo> createState() => _DesignerDemoState();
}

class _DesignerDemoState extends State<DesignerDemo> {
  // T19: the Rive state machine and the input we drive from Flutter.
  StateMachineController? _rive;
  SMITrigger? _bump;

  @override
  void dispose() {
    _rive?.dispose();
    super.dispose();
  }

  void _onRiveInit(Artboard artboard) {
    final controller = StateMachineController.fromArtboard(artboard, 'bumpy');
    if (controller == null) return;
    artboard.addController(controller);
    _rive = controller;
    // 'bump' is a trigger: an SMIInput<bool> that resets itself after firing.
    _bump = controller.findInput<bool>('bump') as SMITrigger?;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lottie and Rive')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Lottie: a JSON animation, used as a like button'),
          const Center(child: HeartLikeButton()),
          const SizedBox(height: 24),
          const Text('Rive: a .riv file with its own state machine'),
          SizedBox(
            height: 240,
            child: RiveAnimation.asset(
              'assets/rive/vehicles.riv',
              fit: BoxFit.contain,
              onInit: _onRiveInit,
            ),
          ),
          Center(
            child: FilledButton.icon(
              onPressed: () => _bump?.fire(),
              icon: const Icon(Icons.bolt),
              label: const Text('Bump the van'),
            ),
          ),
        ],
      ),
    );
  }
}
