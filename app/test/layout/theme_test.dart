import 'package:app/layout/layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('configures Plus Jakarta Sans for display/headings and Public Sans for UI/body', () {
    final lightTextTheme = light().textTheme;

    expect(lightTextTheme.displaySmall?.fontFamily, AppFontFamily.display);
    expect(lightTextTheme.headlineMedium?.fontFamily, AppFontFamily.display);
    expect(lightTextTheme.titleLarge?.fontFamily, AppFontFamily.display);

    expect(lightTextTheme.titleMedium?.fontFamily, AppFontFamily.sans);
    expect(lightTextTheme.bodyMedium?.fontFamily, AppFontFamily.sans);
    expect(lightTextTheme.labelLarge?.fontFamily, AppFontFamily.sans);
  });

  test('mono helper applies IBM Plex Mono with tabular figures', () {
    final baseStyle = light().textTheme.bodyMedium!;
    final monoStyle = baseStyle.mono;

    expect(monoStyle.fontFamily, AppFontFamily.mono);
    expect(monoStyle.fontFeatures, contains(const FontFeature.tabularFigures()));
  });

  test('dark theme applies +0.005em optical letter-spacing compensation', () {
    final lightBody = light().textTheme.bodyMedium!;
    final darkBody = dark().textTheme.bodyMedium!;
    final expectedDelta = (lightBody.fontSize ?? 14.0) * 0.005;

    expect(darkBody.letterSpacing, closeTo((lightBody.letterSpacing ?? 0.0) + expectedDelta, 1e-6));

    final lightHeadline = light().textTheme.headlineMedium!;
    final darkHeadline = dark().textTheme.headlineMedium!;
    final expectedHeadlineDelta = (lightHeadline.fontSize ?? 14.0) * 0.005;

    expect(darkHeadline.letterSpacing, closeTo((lightHeadline.letterSpacing ?? 0.0) + expectedHeadlineDelta, 1e-6));
  });

  test('uses explicit MonetaColors schemes and registers FinancialColors', () {
    final lightTheme = light();
    final darkTheme = dark();

    expect(lightTheme.colorScheme, MonetaColors.lightColorScheme);
    expect(darkTheme.colorScheme, MonetaColors.darkColorScheme);

    final lightFinancial = lightTheme.extension<FinancialColors>();
    final darkFinancial = darkTheme.extension<FinancialColors>();
    expect(lightFinancial, FinancialColors.light);
    expect(darkFinancial, FinancialColors.dark);
    expect(lightFinancial!.brandSeed, MonetaColors.primary500);
    expect(darkFinancial!.brandSeed, MonetaColors.primary500);

    final lerped = lightFinancial.lerp(darkFinancial, 0.5);
    expect(lerped.positive, Color.lerp(FinancialColors.light.positive, FinancialColors.dark.positive, 0.5));
    expect(
      lerped.onWarningContainer,
      Color.lerp(FinancialColors.light.onWarningContainer, FinancialColors.dark.onWarningContainer, 0.5),
    );
    expect(
      lerped.onTransferContainer,
      Color.lerp(FinancialColors.light.onTransferContainer, FinancialColors.dark.onTransferContainer, 0.5),
    );
    expect(lightFinancial.copyWith(positive: MonetaColors.primary600).positive, MonetaColors.primary600);
  });

  test('dialogTheme background matches card surfaceContainerLowest in light and dark themes', () {
    final lightTheme = light();
    final darkTheme = dark();

    expect(lightTheme.dialogTheme.backgroundColor, lightTheme.colorScheme.surfaceContainerLowest);
    expect(darkTheme.dialogTheme.backgroundColor, darkTheme.colorScheme.surfaceContainerLowest);
    expect(lightTheme.datePickerTheme.backgroundColor, lightTheme.colorScheme.surfaceContainerLowest);
    expect(darkTheme.datePickerTheme.backgroundColor, darkTheme.colorScheme.surfaceContainerLowest);
  });
}
