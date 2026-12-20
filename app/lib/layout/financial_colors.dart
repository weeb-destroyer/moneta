// ignore_for_file: app_lints/avoid_using_hardcoded_colors

import 'package:flutter/material.dart';

import 'theme.dart';

/// Semantic brand and financial colors for cash flow, gains, losses, warnings, and transfers.
@immutable
class FinancialColors extends ThemeExtension<FinancialColors> {
  /// Creates paired foreground and container colors for financial semantics.
  const FinancialColors({
    required this.brandSeed,
    required this.positive,
    required this.positiveContainer,
    required this.onPositiveContainer,
    required this.negative,
    required this.negativeContainer,
    required this.onNegativeContainer,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.transfer,
    required this.transferContainer,
    required this.onTransferContainer,
  });

  /// Core brand seed color used for logos and application icon backgrounds.
  final Color brandSeed;

  /// Foreground color for positive cash flow, income, or gains.
  final Color positive;

  /// Background container color paired with [positive].
  final Color positiveContainer;

  /// Foreground color for text or icons placed on [positiveContainer].
  final Color onPositiveContainer;

  /// Foreground color for negative cash flow, expenses, or losses.
  final Color negative;

  /// Background container color paired with [negative].
  final Color negativeContainer;

  /// Foreground color for text or icons placed on [negativeContainer].
  final Color onNegativeContainer;

  /// Foreground color for caution or threshold warnings.
  final Color warning;

  /// Background container color paired with [warning].
  final Color warningContainer;

  /// Foreground color for text or icons placed on [warningContainer].
  final Color onWarningContainer;

  /// Foreground color for internal transfers between accounts.
  final Color transfer;

  /// Background container color paired with [transfer].
  final Color transferContainer;

  /// Foreground color for text or icons placed on [transferContainer].
  final Color onTransferContainer;

  /// Financial semantic colors used on light surfaces.
  static const light = FinancialColors(
    brandSeed: MonetaColors.primary500,
    positive: Color(0xFF047857),
    positiveContainer: Color(0xFFECFDF5),
    onPositiveContainer: Color(0xFF065F46),
    negative: Color(0xFFBE123C),
    negativeContainer: Color(0xFFFFF1F2),
    onNegativeContainer: Color(0xFF881337),
    warning: Color(0xFFD97706),
    warningContainer: Color(0xFFFFFBEB),
    onWarningContainer: Color(0xFF78350F),
    transfer: Color(0xFF0F766E),
    transferContainer: Color(0xFFF0FDFA),
    onTransferContainer: Color(0xFF115E59),
  );

  /// Financial semantic colors used on dark surfaces.
  static const dark = FinancialColors(
    brandSeed: MonetaColors.primary500,
    positive: Color(0xFF34D399),
    positiveContainer: Color(0xFF064E3B),
    onPositiveContainer: Color(0xFFA7F3D0),
    negative: Color(0xFFFB7185),
    negativeContainer: Color(0xFF881337),
    onNegativeContainer: Color(0xFFFFE4E6),
    warning: Color(0xFFFBBF24),
    warningContainer: Color(0xFF78350F),
    onWarningContainer: Color(0xFFFEF3C7),
    transfer: Color(0xFF2DD4BF),
    transferContainer: Color(0xFF115E59),
    onTransferContainer: Color(0xFFCCFBF1),
  );

  /// Returns these financial colors with the supplied roles replaced.
  @override
  FinancialColors copyWith({
    Color? brandSeed,
    Color? positive,
    Color? positiveContainer,
    Color? onPositiveContainer,
    Color? negative,
    Color? negativeContainer,
    Color? onNegativeContainer,
    Color? warning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? transfer,
    Color? transferContainer,
    Color? onTransferContainer,
  }) {
    return FinancialColors(
      brandSeed: brandSeed ?? this.brandSeed,
      positive: positive ?? this.positive,
      positiveContainer: positiveContainer ?? this.positiveContainer,
      onPositiveContainer: onPositiveContainer ?? this.onPositiveContainer,
      negative: negative ?? this.negative,
      negativeContainer: negativeContainer ?? this.negativeContainer,
      onNegativeContainer: onNegativeContainer ?? this.onNegativeContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      transfer: transfer ?? this.transfer,
      transferContainer: transferContainer ?? this.transferContainer,
      onTransferContainer: onTransferContainer ?? this.onTransferContainer,
    );
  }

  /// Interpolates every financial color role toward [other].
  ///
  /// Returns this extension when [other] is null or has a different type.
  @override
  FinancialColors lerp(ThemeExtension<FinancialColors>? other, double t) {
    if (other is! FinancialColors) return this;

    return FinancialColors(
      brandSeed: Color.lerp(brandSeed, other.brandSeed, t)!,
      positive: Color.lerp(positive, other.positive, t)!,
      positiveContainer: Color.lerp(positiveContainer, other.positiveContainer, t)!,
      onPositiveContainer: Color.lerp(onPositiveContainer, other.onPositiveContainer, t)!,
      negative: Color.lerp(negative, other.negative, t)!,
      negativeContainer: Color.lerp(negativeContainer, other.negativeContainer, t)!,
      onNegativeContainer: Color.lerp(onNegativeContainer, other.onNegativeContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t)!,
      onWarningContainer: Color.lerp(onWarningContainer, other.onWarningContainer, t)!,
      transfer: Color.lerp(transfer, other.transfer, t)!,
      transferContainer: Color.lerp(transferContainer, other.transferContainer, t)!,
      onTransferContainer: Color.lerp(onTransferContainer, other.onTransferContainer, t)!,
    );
  }
}

/// Resolves [FinancialColors] from the ambient [Theme].
extension FinancialColorsX on BuildContext {
  /// The financial colors registered on the current theme.
  ///
  /// Requires the theme to include a [FinancialColors] extension.
  FinancialColors get financialColors => Theme.of(this).extension<FinancialColors>()!;
}

/// Parses an optional `#RRGGBB` hex string stored on a user record, returning [fallback] when absent or invalid.
Color resolveOptionalHexColor(String? rawHex, {required Color fallback}) {
  final trimmed = rawHex?.trim();
  if (trimmed == null || trimmed.isEmpty) return fallback;
  final normalized = trimmed.startsWith('#') ? trimmed.substring(1) : trimmed;
  if (normalized.length != 6) return fallback;
  final parsed = int.tryParse('FF$normalized', radix: 16);
  return parsed == null ? fallback : Color(parsed);
}
