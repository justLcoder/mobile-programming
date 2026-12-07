import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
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
}
