import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';
import 'package:motion_lab/demos/animated_list_demo.dart';
import 'package:motion_lab/demos/custom_demo.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/hero_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/physics_demo.dart';
import 'package:motion_lab/demos/precanned_demo.dart';
import 'package:motion_lab/demos/shopping_list_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';
import 'package:motion_lab/demos/tween_demo.dart';
import 'package:motion_lab/main.dart';
import 'package:motion_lab/widgets/heart_like_button.dart';
import 'package:motion_lab/widgets/ring_painter.dart';
import 'package:motion_lab/widgets/wave_painter.dart';

Widget _app(Widget home) => MaterialApp(home: home);

void main() {
  testWidgets('home list shows the ten demo types', (tester) async {
    await tester.pumpWidget(const MotionLabApp());
    expect(find.byType(ListTile), findsWidgets);
    expect(find.text('1 · Tween'), findsOneWidget);
    expect(find.text('4 · Implicit'), findsOneWidget);
    expect(HomeScreen.demos, hasLength(10));
  });

  group('Part 2 · implicit and tween', () {
    testWidgets('AnimatedContainer grows from 100 to 220 over time',
        (tester) async {
      await tester.pumpWidget(_app(const ImplicitDemo()));
      final box = find.byType(AnimatedContainer);
      expect(tester.getSize(box).width, 100);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump(); // starts the animation
      await tester.pump(const Duration(milliseconds: 300));
      final mid = tester.getSize(box).width;
      expect(mid, greaterThan(100));
      expect(mid, lessThan(220));

      await tester.pumpAndSettle();
      expect(tester.getSize(box).width, 220);
    });

    testWidgets('AnimatedOpacity fades the text in to 1.0', (tester) async {
      await tester.pumpWidget(_app(const ImplicitDemo()));
      final fade = find.descendant(
        of: find.byType(AnimatedOpacity),
        matching: find.byType(FadeTransition),
      );
      expect(tester.widget<FadeTransition>(fade).opacity.value, 0.2);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(tester.widget<FadeTransition>(fade).opacity.value, 1.0);
    });

    testWidgets('AnimatedSwitcher shows the new count', (tester) async {
      await tester.pumpWidget(_app(const ImplicitDemo()));
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump(const Duration(milliseconds: 150));
      // Both the old and the new number are on screen during the switch.
      expect(find.text('0'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('0'), findsNothing);
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('curve picker offers five curves and plays', (tester) async {
      await tester.pumpWidget(_app(const TweenDemo()));
      await tester.tap(find.byType(DropdownButton<Curve>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('bounceOut').last);
      await tester.pumpAndSettle();
      final dropdown =
          tester.widget<DropdownButton<Curve>>(find.byType(DropdownButton<Curve>));
      expect(dropdown.value, Curves.bounceOut);
      expect(dropdown.items, hasLength(5));
    });
  });

  group('Part 3 · explicit, staggered and physics', () {
    testWidgets('Forward for one second shows 50 %', (tester) async {
      await tester.pumpWidget(_app(const ExplicitDemo()));
      await tester.tap(find.text('Forward'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('50 %'), findsOneWidget);
      expect(find.text('Status: forward'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('100 %'), findsOneWidget);
      expect(find.text('Status: completed'), findsOneWidget);
    });

    testWidgets('slider scrubs the controller', (tester) async {
      await tester.pumpWidget(_app(const ExplicitDemo()));
      // Tapping the middle of the slider sets the value to about 0.5.
      await tester.tap(find.byType(Slider));
      await tester.pump();
      expect(find.text('50 %'), findsOneWidget);
    });

    testWidgets('staggered box ends 200 wide', (tester) async {
      await tester.pumpWidget(_app(const StaggeredDemo()));
      expect(tester.getSize(find.byKey(StaggeredDemo.boxKey)).width, 50);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byKey(StaggeredDemo.boxKey)).width, 200);
    });

    testWidgets('staggered list tiles slide in one after another',
        (tester) async {
      await tester.pumpWidget(_app(const StaggeredListDemo()));
      await tester.pump(const Duration(milliseconds: 300));
      final first = tester.getTopLeft(find.text('Tile 1')).dx;
      final last = tester.getTopLeft(find.text('Tile 5')).dx;
      expect(first, greaterThan(last)); // tile 1 is further in than tile 5
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Tile 5')).dx,
          tester.getTopLeft(find.text('Tile 1')).dx);
    });

    testWidgets('Drop makes the ball fall to the floor and settle',
        (tester) async {
      await tester.pumpWidget(_app(const PhysicsDemo()));
      final top = tester.getCenter(find.byKey(PhysicsDemo.ballKey)).dy;
      await tester.tap(find.text('Drop'));
      await tester.pumpAndSettle();
      final bottom = tester.getCenter(find.byKey(PhysicsDemo.ballKey)).dy;
      expect(bottom, greaterThan(top + 300));
    });
  });

  group('Part 4 · Hero, Material motion and lists', () {
    testWidgets('AnimatedList adds Item 4, then removes it', (tester) async {
      await tester.pumpWidget(_app(const AnimatedListDemo()));
      await tester.tap(find.byType(FloatingActionButton));
      // The first pump starts the item's ticker at t = 0 (a zero-height row,
      // which find.text skips as offstage); the second moves it to 150 ms.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Item 4'), findsOneWidget);

      await tester.pumpAndSettle();
      final delete = find.descendant(
        of: find.ancestor(of: find.text('Item 4'), matching: find.byType(ListTile)),
        matching: find.byIcon(Icons.delete),
      );
      await tester.tap(delete);
      await tester.pumpAndSettle();
      expect(find.text('Item 4'), findsNothing);
    });

    testWidgets('Hero flies box-0 to the detail page', (tester) async {
      await tester.pumpWidget(_app(const HeroDemo()));
      await tester.tap(find.text('Red'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      // Mid-flight the box is in the Overlay, between the two sizes.
      expect(find.byType(Hero), findsWidgets);
      await tester.pumpAndSettle();
      expect(find.text('box-0'), findsOneWidget);
      expect(
          find.descendant(of: find.byType(AppBar), matching: find.text('box-0')),
          findsOneWidget);
    });

    testWidgets('shopping list adds, removes and clears with animations',
        (tester) async {
      await tester.pumpWidget(_app(const ShoppingListDemo()));
      expect(find.text('4 items'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Coffee');
      await tester.tap(find.text('Add'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Coffee'), findsOneWidget);
      expect(find.text('just added'), findsOneWidget);
      expect(find.text('5 items'), findsOneWidget);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Remove Milk'));
      await tester.pump(const Duration(milliseconds: 100));
      // Still on screen with its own name while it leaves.
      expect(find.text('Milk'), findsOneWidget);
      expect(find.text('removing…'), findsOneWidget);
      expect(find.text('4 items'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Milk'), findsNothing);

      await tester.tap(find.text('Clear all'));
      await tester.pump(const Duration(milliseconds: 40));
      // One by one: after 40 ms only the first row has started to leave.
      expect(find.text('removing…'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byType(ListTile), findsNothing);
      expect(find.textContaining('Your list is empty'), findsOneWidget);
    });

    testWidgets('onboarding steps through three pages', (tester) async {
      await tester.pumpWidget(_app(const OnboardingScreen()));
      expect(find.text('Welcome'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Explore'), findsOneWidget);
      expect(find.text('Welcome'), findsNothing);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Done'), findsOneWidget);
    });

    testWidgets('showModal opens a fade-scale dialog', (tester) async {
      await tester.pumpWidget(_app(const PrecannedDemo()));
      await tester.tap(find.byTooltip('Dialog'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    });
  });

  group('Part 5 · custom, Lottie and Rive', () {
    test('RingPainter repaints only when the sweep changes', () {
      expect(RingPainter(0.5).shouldRepaint(RingPainter(0.5)), isFalse);
      expect(RingPainter(0.5).shouldRepaint(RingPainter(0.75)), isTrue);
    });

    test('dots are a third of a cycle apart', () {
      // At t = 0.25 the sine of dot 0 is at its peak.
      expect(DotsPainter.radiusAt(0.25, 0), closeTo(DotsPainter.maxRadius, 1e-9));
      // Dot 1 reaches the same radius a third of a cycle earlier.
      expect(DotsPainter.radiusAt(0.25 - 1 / 3, 1),
          closeTo(DotsPainter.maxRadius, 1e-9));
      expect(DotsPainter.radiusAt(0.25, 1), lessThan(DotsPainter.maxRadius));
    });

    testWidgets('CustomDemo runs for a second with a WavePainter',
        (tester) async {
      await tester.pumpWidget(_app(const CustomDemo()));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      final wave = find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is WavePainter);
      expect(wave, findsOneWidget);
      // The ring animated to 75 %.
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('75 %'), findsOneWidget);
    });

    test('heart.json lasts (op - ip) / fr = 2 seconds', () async {
      final bytes = File('assets/lottie/heart.json').readAsBytesSync();
      final composition = await LottieComposition.fromBytes(bytes);
      expect(composition.duration, const Duration(seconds: 2));
    });

    // DesignerDemo itself is not widget-tested: RiveAnimation loads the
    // native rive_common library, which `flutter test` cannot open.
    testWidgets('Lottie heart plays forward, then in reverse', (tester) async {
      await tester.runAsync(() async {
        await tester.pumpWidget(
            _app(const Scaffold(body: Center(child: HeartLikeButton()))));
        // Let the asset load and the composition parse off the fake clock.
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pump();
      expect(find.text('Tap the heart'), findsOneWidget);

      final lottie = find.byType(Lottie);
      AnimationController controller() =>
          tester.widget<Lottie>(lottie).controller! as AnimationController;
      expect(controller().duration, const Duration(seconds: 2));

      await tester.tap(lottie);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(controller().status, AnimationStatus.forward);
      await tester.pumpAndSettle();
      expect(controller().value, 1.0);
      expect(find.text('Liked'), findsOneWidget);

      await tester.tap(lottie);
      await tester.pumpAndSettle();
      expect(controller().value, 0.0);
      expect(find.text('Tap the heart'), findsOneWidget);
    });
  });
}
