import 'package:app/layout/layout.dart';
import 'package:app/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppWindowSize', () {
    test('resolves Material 3 window size classes at boundary widths', () {
      expect(AppWindowSize.fromWidth(0), AppWindowSize.compact);
      expect(AppWindowSize.fromWidth(AppBreakpoint.medium - 0.1), AppWindowSize.compact);
      expect(AppWindowSize.fromWidth(AppBreakpoint.medium), AppWindowSize.medium);
      expect(AppWindowSize.fromWidth(AppBreakpoint.expanded - 0.1), AppWindowSize.medium);
      expect(AppWindowSize.fromWidth(AppBreakpoint.expanded), AppWindowSize.expanded);
      expect(AppWindowSize.fromWidth(1440), AppWindowSize.expanded);
    });

    test('exposes matching boolean predicates', () {
      expect(AppWindowSize.compact.isCompact, isTrue);
      expect(AppWindowSize.compact.isMedium, isFalse);
      expect(AppWindowSize.compact.isExpanded, isFalse);

      expect(AppWindowSize.medium.isCompact, isFalse);
      expect(AppWindowSize.medium.isMedium, isTrue);
      expect(AppWindowSize.medium.isExpanded, isFalse);

      expect(AppWindowSize.expanded.isCompact, isFalse);
      expect(AppWindowSize.expanded.isMedium, isFalse);
      expect(AppWindowSize.expanded.isExpanded, isTrue);
    });
  });

  group('AppAdaptiveLayout', () {
    testWidgets('switches between compact, medium, and expanded builders on resize', (tester) async {
      await _setViewport(tester, const Size(360, 800));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppAdaptiveLayout(
              compact: (_) => const Text('compact'),
              medium: (_) => const Text('medium'),
              expanded: (_) => const Text('expanded'),
            ),
          ),
        ),
      );
      expect(find.text('compact'), findsOneWidget);
      expect(find.text('medium'), findsNothing);
      expect(find.text('expanded'), findsNothing);

      tester.view.physicalSize = const Size(AppBreakpoint.medium, 800);
      await tester.pump();
      expect(find.text('medium'), findsOneWidget);
      expect(find.text('compact'), findsNothing);

      tester.view.physicalSize = const Size(AppBreakpoint.expanded, 800);
      await tester.pump();
      expect(find.text('expanded'), findsOneWidget);
      expect(find.text('medium'), findsNothing);

      tester.view.physicalSize = const Size(AppBreakpoint.medium - 1, 800);
      await tester.pump();
      expect(find.text('compact'), findsOneWidget);
      expect(find.text('expanded'), findsNothing);
    });

    testWidgets('falls back mobile-first when optional builders are omitted', (tester) async {
      await _setViewport(tester, const Size(700, 800));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppAdaptiveLayout(compact: (_) => const Text('compact'), expanded: (_) => const Text('expanded')),
          ),
        ),
      );
      expect(find.text('compact'), findsOneWidget);

      tester.view.physicalSize = const Size(1000, 800);
      await tester.pump();
      expect(find.text('expanded'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppAdaptiveLayout(compact: (_) => const Text('compact'), medium: (_) => const Text('medium')),
          ),
        ),
      );
      expect(find.text('medium'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AppAdaptiveLayout(compact: (_) => const Text('compact'))),
        ),
      );
      expect(find.text('compact'), findsOneWidget);
    });

    testWidgets('AppAdaptiveLayout.builder receives active windowSize on resize', (tester) async {
      await _setViewport(tester, const Size(400, 800));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AppAdaptiveLayout.builder(builder: (_, windowSize) => Text(windowSize.name))),
        ),
      );
      expect(find.text('compact'), findsOneWidget);

      tester.view.physicalSize = const Size(720, 800);
      await tester.pump();
      expect(find.text('medium'), findsOneWidget);

      tester.view.physicalSize = const Size(1200, 800);
      await tester.pump();
      expect(find.text('expanded'), findsOneWidget);
    });

    testWidgets('resolves using MediaQuery width when parent width is unbounded', (tester) async {
      await _setViewport(tester, const Size(1024, 800));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: AppAdaptiveLayout.builder(
                builder: (context, windowSize) => Text('${windowSize.name}:${context.windowSize.name}'),
              ),
            ),
          ),
        ),
      );
      expect(find.text('expanded:expanded'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

/// Sets the test viewport size at 1x device pixel ratio and restores it on teardown.
Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
