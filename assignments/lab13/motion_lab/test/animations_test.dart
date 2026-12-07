import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/main.dart';

void main() {
  testWidgets('home list shows the ten demo types', (tester) async {
    await tester.pumpWidget(const MotionLabApp());
    expect(find.byType(ListTile), findsWidgets);
    expect(find.text('1 · Tween'), findsOneWidget);
    expect(find.text('4 · Implicit'), findsOneWidget);
    expect(HomeScreen.demos, hasLength(10));
  });
}
