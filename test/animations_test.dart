import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';

Widget app(Widget home) => MaterialApp(home: home);

void main() {
  group('implicit', () {
    testWidgets('the box grows while animating and ends at 220', (
      tester,
    ) async {
      await tester.pumpWidget(app(const ImplicitDemo()));
      expect(tester.getSize(find.byKey(const ValueKey('box'))).width, 100);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final during = tester.getSize(find.byKey(const ValueKey('box'))).width;
      expect(during, greaterThan(100));
      expect(during, lessThan(220));

      await tester.pumpAndSettle();
      expect(tester.getSize(find.byKey(const ValueKey('box'))).width, 220);
    });

    testWidgets('the opacity reaches 1.0 after the tap', (tester) async {
      await tester.pumpWidget(app(const ImplicitDemo()));
      final fade = find.descendant(
        of: find.byType(AnimatedOpacity),
        matching: find.byType(FadeTransition),
      );
      expect(tester.widget<FadeTransition>(fade).opacity.value, 0.2);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(tester.widget<FadeTransition>(fade).opacity.value, 1.0);
    });
  });

  group('explicit', () {
    testWidgets('forward reaches 50 % after one of two seconds', (
      tester,
    ) async {
      await tester.pumpWidget(app(const ExplicitDemo()));
      expect(find.text('0 %'), findsOneWidget);

      await tester.tap(find.text('Forward'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('50 %'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('100 %'), findsOneWidget);
    });

    testWidgets('the staggered box ends 200 wide', (tester) async {
      await tester.pumpWidget(app(const StaggeredDemo()));
      expect(
        tester.getSize(find.byKey(const ValueKey('stagger-box'))).width,
        50,
      );

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(
        tester.getSize(find.byKey(const ValueKey('stagger-box'))).width,
        200,
      );
    });
  });
}
