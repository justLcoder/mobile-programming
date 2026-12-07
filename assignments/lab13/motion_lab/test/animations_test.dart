import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/physics_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';
import 'package:motion_lab/demos/tween_demo.dart';
import 'package:motion_lab/main.dart';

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
}
