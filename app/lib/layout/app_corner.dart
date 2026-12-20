import 'package:flutter/material.dart';

/// Primitive corner radius scale on a 4px grid used internally to define semantic corner tokens.
abstract final class _Radius {
  /// 4 logical pixels.
  static const double r4 = 4.0;

  /// 8 logical pixels.
  static const double r8 = 8.0;

  /// 12 logical pixels.
  static const double r12 = 12.0;

  /// 16 logical pixels.
  static const double r16 = 16.0;

  /// 24 logical pixels.
  static const double r24 = 24.0;
}

/// Shared semantic corner radii for UI surfaces, dialogs, sheets, badges, and controls.
abstract final class AppCorner {
  /// Corner radius for themed buttons (4px).
  static const BorderRadius button = BorderRadius.all(Radius.circular(_Radius.r4));

  /// Corner radius for linear indicator tracks and segmented bars (4px).
  static const BorderRadius indicator = BorderRadius.all(Radius.circular(_Radius.r4));

  /// Corner radius for compact outlined controls, selectors, and icon buttons (8px).
  static const BorderRadius compactControl = BorderRadius.all(Radius.circular(_Radius.r8));

  /// Corner radius for square icon badges and brand monograms (8px).
  static const BorderRadius badge = BorderRadius.all(Radius.circular(_Radius.r8));

  /// Corner radius for compact color indicator squares (4px).
  static const BorderRadius colorDot = BorderRadius.all(Radius.circular(_Radius.r4));

  /// Corner radius for navigation item pills and segmented control tracks (12px).
  static const BorderRadius navItem = BorderRadius.all(Radius.circular(_Radius.r12));

  /// Corner radius for dialogs (8px).
  static const BorderRadius dialog = BorderRadius.all(Radius.circular(_Radius.r8));

  /// Corner radius for prominent panels and feature cards (16px).
  static const BorderRadius panel = BorderRadius.all(Radius.circular(_Radius.r16));

  /// Top corner radius for modal bottom sheets (16px).
  static const BorderRadius bottomSheet = BorderRadius.vertical(top: Radius.circular(_Radius.r16));

  /// Corner radius for themed [Card] surfaces (24px).
  static const BorderRadius card = BorderRadius.all(Radius.circular(_Radius.r24));
}
