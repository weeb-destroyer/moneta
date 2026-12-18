import 'package:app/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() {
  testWidgets('normal secondary uses a primary border and preserves the disabled border', (tester) async {
    final colors = ColorScheme.fromSeed(seedColor: Colors.blue);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(colorScheme: colors),
        home: Scaffold(
          body: AppButton(variant: AppButtonVariant.secondary, label: 'Continue', onPressed: () {}),
        ),
      ),
    );
    expect(
      tester.widget<Material>(find.descendant(of: find.byType(OutlinedButton), matching: find.byType(Material))).shape,
      isA<OutlinedBorder>().having((shape) => shape.side.color, 'border color', colors.primary),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(colorScheme: colors),
        home: const Scaffold(
          body: AppButton(variant: AppButtonVariant.secondary, label: 'Continue', onPressed: null),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Material>(find.descendant(of: find.byType(OutlinedButton), matching: find.byType(Material))).shape,
      isA<OutlinedBorder>().having(
        (shape) => shape.side.color.toARGB32(),
        'disabled border color',
        colors.onSurface.withValues(alpha: 0.12).toARGB32(),
      ),
    );
  });

  for (final variant in AppButtonVariant.values) {
    for (final brightness in Brightness.values) {
      testWidgets('$variant danger uses semantic colors in $brightness and disables taps', (tester) async {
        final colors = ColorScheme.fromSeed(seedColor: Colors.blue, brightness: brightness);
        var taps = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(colorScheme: colors),
            home: Scaffold(
              body: AppButton(variant: variant, tone: AppButtonTone.danger, label: 'Delete', onPressed: () => taps++),
            ),
          ),
        );
        final labelContext = tester.element(find.text('Delete'));
        expect(
          DefaultTextStyle.of(labelContext).style.color,
          variant == AppButtonVariant.tonal
              ? colors.onErrorContainer
              : variant == AppButtonVariant.primary
              ? colors.onError
              : colors.error,
        );
        await tester.tap(find.text('Delete'));
        expect(taps, 1);

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(colorScheme: colors),
            home: Scaffold(
              body: AppButton(variant: variant, tone: AppButtonTone.danger, label: 'Delete', onPressed: null),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          DefaultTextStyle.of(tester.element(find.text('Delete'))).style.color?.toARGB32(),
          colors.onSurface.withValues(alpha: 0.38).toARGB32(),
        );
        await tester.tap(find.text('Delete'));
        expect(taps, 1);
      });
    }

    testWidgets('$variant disables taps while loading and enables them afterward', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppButton(
              variant: variant,
              label: 'Continue',
              loadingLabel: 'Working',
              icon: const Icon(LucideIcons.arrowRight),
              isLoading: true,
              onPressed: () => taps++,
            ),
          ),
        ),
      );
      expect(find.text('Working'), findsOneWidget);
      expect(find.byIcon(LucideIcons.arrowRight), findsNothing);
      expect(find.byType(AppProgressIndicator), findsOneWidget);
      await tester.tap(find.text('Working'));
      expect(taps, 0);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppButton(
              variant: variant,
              label: 'Continue',
              icon: const Icon(LucideIcons.arrowRight),
              onPressed: () => taps++,
            ),
          ),
        ),
      );
      expect(find.byType(AppProgressIndicator), findsNothing);
      expect(find.byIcon(LucideIcons.arrowRight), findsOneWidget);
      expect(
        tester.getRect(find.byIcon(LucideIcons.arrowRight)).right,
        lessThan(tester.getRect(find.text('Continue')).left),
      );
      await tester.tap(find.text('Continue'));
      expect(taps, 1);
    });
  }
}
