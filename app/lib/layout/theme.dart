// ignore_for_file: app_lints/avoid_using_hardcoded_colors

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'app_corner.dart';
import 'app_size.dart';
import 'financial_colors.dart';

const _flatElevation = 0.0;
const _dividerSpacing = 1.0;
const _progressIndicatorStrokeWidth = 2.0;
const _disabledForegroundAlpha = 0.38;
const _buttonShape = RoundedRectangleBorder(borderRadius: AppCorner.button);
const _segmentedButtonShape = RoundedRectangleBorder(borderRadius: AppCorner.compactControl);

/// Optical letter-spacing increase (0.005em) applied to dark-mode text styles for legibility.
const _darkModeOpticalLetterSpacingEm = 0.005;

/// Fallback font size in logical pixels when computing em-based optical letter spacing.
const _fallbackFontSize = 14.0;

/// Tabular numeral OpenType feature ensuring vertical alignment in numeric columns.
const _tabularFigures = [FontFeature.tabularFigures()];

/// Registered font family names bundled under `assets/fonts/`.
abstract final class AppFontFamily {
  /// Display and brand typography (`Plus Jakarta Sans`: 500, 600, 700).
  static const String display = 'PlusJakartaSans';

  /// Body and interface typography (`Public Sans`: 400, 500, 600, 700).
  static const String sans = 'PublicSans';

  /// Monospace typography for amounts, exchange rates, and dates (`IBM Plex Mono`: 400, 500, 600).
  static const String mono = 'IBMPlexMono';
}

/// Lucide glyphs for built-in navigation actions in both application themes.
final _actionIconTheme = ActionIconThemeData(
  backButtonIconBuilder: (_) => const Icon(LucideIcons.arrowLeftDir),
  closeButtonIconBuilder: (_) => const Icon(LucideIcons.x),
  drawerButtonIconBuilder: (_) => const Icon(LucideIcons.menu),
  endDrawerButtonIconBuilder: (_) => const Icon(LucideIcons.menu),
);

/// Brand color palette and explicit Material 3 color schemes for Moneta.
abstract final class MonetaColors {
  /// Brand primary tint 50.
  static const Color primary50 = Color(0xFFFCF5FC);

  /// Brand primary tint 100.
  static const Color primary100 = Color(0xFFF6E6F5);

  /// Brand primary tint 200.
  static const Color primary200 = Color(0xFFECC9EA);

  /// Brand primary tint 300.
  static const Color primary300 = Color(0xFFDFA8DC);

  /// Brand primary tint 400.
  static const Color primary400 = Color(0xFFCE87C9);

  /// Brand seed and logo color.
  static const Color primary500 = Color(0xFFBC68B6);

  /// Light theme primary CTA color (WCAG AA).
  static const Color primary600 = Color(0xFF9F4F9A);

  /// Brand primary shade 700.
  static const Color primary700 = Color(0xFF833C7F);

  /// Brand primary shade 800.
  static const Color primary800 = Color(0xFF6A2F66);

  /// Brand primary shade 900.
  static const Color primary900 = Color(0xFF532550);

  /// Brand primary shade 950.
  static const Color primary950 = Color(0xFF351433);

  /// Explicit Material 3 color scheme for light mode.
  static const ColorScheme lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: primary600,
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: primary100,
    onPrimaryContainer: primary800,
    inversePrimary: primary300,
    secondary: Color(0xFF0F766E),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFF0FDFA),
    onSecondaryContainer: Color(0xFF115E59),
    tertiary: Color(0xFF4338CA),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFEEF2FF),
    onTertiaryContainer: Color(0xFF312E81),
    error: Color(0xFFBE123C),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFF1F2),
    onErrorContainer: Color(0xFF881337),
    surface: Color(0xFFF8FAFC),
    onSurface: Color(0xFF0F172A),
    onSurfaceVariant: Color(0xFF475569),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFFFFFF),
    surfaceContainer: Color(0xFFF1F5F9),
    surfaceContainerHigh: Color(0xFFE2E8F0),
    surfaceContainerHighest: Color(0xFFCBD5E1),
    outline: Color(0xFFCBD5E1),
    outlineVariant: Color(0xFFE2E8F0),
    shadow: Color(0xFF0F172A),
    scrim: Color(0xFF020617),
    inverseSurface: Color(0xFF0F172A),
    onInverseSurface: Color(0xFFF8FAFC),
  );

  /// Explicit Material 3 color scheme for dark mode.
  static const ColorScheme darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: primary300,
    onPrimary: primary900,
    primaryContainer: primary800,
    onPrimaryContainer: primary100,
    inversePrimary: primary600,
    secondary: Color(0xFF2DD4BF),
    onSecondary: Color(0xFF042F2E),
    secondaryContainer: Color(0xFF115E59),
    onSecondaryContainer: Color(0xFFCCFBF1),
    tertiary: Color(0xFFA5B4FC),
    onTertiary: Color(0xFF1E1B4B),
    tertiaryContainer: Color(0xFF312E81),
    onTertiaryContainer: Color(0xFFE0E7FF),
    error: Color(0xFFFB7185),
    onError: Color(0xFF4C0519),
    errorContainer: Color(0xFF881337),
    onErrorContainer: Color(0xFFFFE4E6),
    surface: Color(0xFF020617),
    onSurface: Color(0xFFF1F5F9),
    onSurfaceVariant: Color(0xFF94A3B8),
    surfaceContainerLowest: Color(0xFF020617),
    surfaceContainerLow: Color(0xFF0F172A),
    surfaceContainer: Color(0xFF0F172A),
    surfaceContainerHigh: Color(0xFF1E293B),
    surfaceContainerHighest: Color(0xFF334155),
    outline: Color(0xFF475569),
    outlineVariant: Color(0xFF1E293B),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFF1F5F9),
    onInverseSurface: Color(0xFF0F172A),
  );
}

final ThemeData _lightTheme = _buildTheme(MonetaColors.lightColorScheme);

final ThemeData _darkTheme = _buildTheme(MonetaColors.darkColorScheme);

/// Returns the light application [ThemeData] built from [MonetaColors.lightColorScheme].
ThemeData light() => _lightTheme;

/// Returns the dark application [ThemeData] built from [MonetaColors.darkColorScheme].
ThemeData dark() => _darkTheme;

ThemeData _buildTheme(ColorScheme colorScheme) {
  final isDark = colorScheme.brightness == Brightness.dark;
  final financialColors = isDark ? FinancialColors.dark : FinancialColors.light;
  final rawTheme = ThemeData(useMaterial3: true, colorScheme: colorScheme, fontFamily: AppFontFamily.sans);
  final baseTheme = ThemeData.localize(rawTheme, rawTheme.typography.geometryThemeFor(ScriptCategory.englishLike));
  final textTheme = _buildTextTheme(baseTheme.textTheme, colorScheme.brightness);
  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    fontFamily: AppFontFamily.sans,
    textTheme: textTheme,
    actionIconTheme: _actionIconTheme,
    scaffoldBackgroundColor: colorScheme.surface,
    disabledColor: colorScheme.surface.disabled,
    appBarTheme: AppBarTheme(
      centerTitle: true,
      backgroundColor: colorScheme.surfaceContainerLow,
      elevation: _flatElevation,
      scrolledUnderElevation: _flatElevation,
    ),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(shape: _buttonShape)),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(shape: _buttonShape)),
    elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(shape: _buttonShape)),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(shape: _buttonShape)),
    segmentedButtonTheme: SegmentedButtonThemeData(
      selectedIcon: const Icon(LucideIcons.check, size: AppSize.smallIconSize),
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll<OutlinedBorder>(_segmentedButtonShape),
        side: WidgetStateProperty.resolveWith<BorderSide>((states) {
          if (states.contains(WidgetState.selected) && !states.contains(WidgetState.disabled)) {
            return BorderSide(color: colorScheme.primary);
          }
          return BorderSide(color: colorScheme.outlineVariant);
        }),
        backgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.disabled)) {
            return states.contains(WidgetState.selected)
                ? colorScheme.surfaceContainerHighest
                : colorScheme.surfaceContainerLow;
          }
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primaryContainer;
          }
          return colorScheme.surfaceContainerLowest;
        }),
        foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.onSurface.withValues(alpha: _disabledForegroundAlpha);
          }
          if (states.contains(WidgetState.selected)) {
            return colorScheme.onPrimaryContainer;
          }
          return colorScheme.onSurfaceVariant;
        }),
        textStyle: WidgetStatePropertyAll<TextStyle?>(textTheme.labelLarge?.semiBold),
        minimumSize: const WidgetStatePropertyAll<Size>(Size(0, AppSize.buttonHeight)),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      showDragHandle: false,
      backgroundColor: colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(borderRadius: AppCorner.bottomSheet),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colorScheme.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(borderRadius: AppCorner.dialog),
      titleTextStyle: textTheme.titleLarge,
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: colorScheme.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(borderRadius: AppCorner.dialog),
    ),
    menuTheme: MenuThemeData(
      style: MenuStyle(backgroundColor: WidgetStatePropertyAll<Color>(colorScheme.surfaceContainerLow)),
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      menuStyle: MenuStyle(backgroundColor: WidgetStatePropertyAll<Color>(colorScheme.surfaceContainerLow)),
    ),
    popupMenuTheme: PopupMenuThemeData(color: colorScheme.surfaceContainerLow),
    dividerTheme: const DividerThemeData(space: _dividerSpacing),
    progressIndicatorTheme: const ProgressIndicatorThemeData(strokeWidth: _progressIndicatorStrokeWidth),
    cardTheme: CardThemeData(
      color: colorScheme.surfaceContainerLow,
      elevation: _flatElevation,
      margin: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(borderRadius: AppCorner.card),
    ),
    extensions: <ThemeExtension<dynamic>>[financialColors],
  );
}

/// Applies the display/sans font hierarchy and dark-mode optical letter-spacing compensation.
TextTheme _buildTextTheme(TextTheme base, Brightness brightness) {
  final isDark = brightness == Brightness.dark;

  TextStyle? styleFor(TextStyle? style, String fontFamily) {
    if (style == null) {
      return null;
    }
    final opticalTracking = isDark ? (style.fontSize ?? _fallbackFontSize) * _darkModeOpticalLetterSpacingEm : 0.0;
    return style.copyWith(
      fontFamily: fontFamily,
      letterSpacing: isDark ? (style.letterSpacing ?? 0.0) + opticalTracking : style.letterSpacing,
    );
  }

  return base.copyWith(
    displayLarge: styleFor(base.displayLarge, AppFontFamily.display),
    displayMedium: styleFor(base.displayMedium, AppFontFamily.display),
    displaySmall: styleFor(base.displaySmall, AppFontFamily.display),
    headlineLarge: styleFor(base.headlineLarge, AppFontFamily.display),
    headlineMedium: styleFor(base.headlineMedium, AppFontFamily.display),
    headlineSmall: styleFor(base.headlineSmall, AppFontFamily.display),
    titleLarge: styleFor(base.titleLarge, AppFontFamily.display),
    titleMedium: styleFor(base.titleMedium, AppFontFamily.sans),
    titleSmall: styleFor(base.titleSmall, AppFontFamily.sans),
    bodyLarge: styleFor(base.bodyLarge, AppFontFamily.sans),
    bodyMedium: styleFor(base.bodyMedium, AppFontFamily.sans),
    bodySmall: styleFor(base.bodySmall, AppFontFamily.sans),
    labelLarge: styleFor(base.labelLarge, AppFontFamily.sans),
    labelMedium: styleFor(base.labelMedium, AppFontFamily.sans),
    labelSmall: styleFor(base.labelSmall, AppFontFamily.sans),
  );
}

/// Convenience opacity helpers on [Color].
extension ThemeDataX on Color {
  /// Returns this color at standard Material disabled opacity.
  Color get disabled => withAlpha(97);
}

/// Convenience typography role and weight helpers on [TextStyle].
extension TextStyleX on TextStyle {
  /// Returns this style with [FontWeight.bold] (700).
  TextStyle get bold => copyWith(fontWeight: FontWeight.bold);

  /// Returns this style with [FontWeight.w600] (600).
  TextStyle get semiBold => copyWith(fontWeight: FontWeight.w600);

  /// Returns this style with [FontWeight.w500] (500).
  TextStyle get medium => copyWith(fontWeight: FontWeight.w500);

  /// Returns this style in [AppFontFamily.mono] with tabular figures for amounts, rates, and dates.
  TextStyle get mono => copyWith(fontFamily: AppFontFamily.mono, fontFeatures: _tabularFigures);
}

/// Shorthand access to the active [TextTheme].
extension TextThemeX on BuildContext {
  /// Returns `Theme.of(this).textTheme`.
  TextTheme get textTheme => Theme.of(this).textTheme;
}

/// Shorthand access to the active [ColorScheme].
extension ColorSchemeX on BuildContext {
  /// Returns `Theme.of(this).colorScheme`.
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
}
