import 'package:flutter/material.dart';

/// Material 3 window-width breakpoints in logical pixels.
abstract final class AppBreakpoint {
  /// Minimum width for medium viewports, such as tablets in portrait (600px).
  static const double medium = 600.0;

  /// Minimum width for expanded viewports, such as landscape tablets and desktops (840px).
  static const double expanded = 840.0;
}

/// Material 3 window size classes used to switch between adaptive UI layouts.
enum AppWindowSize {
  /// Narrow viewports below [AppBreakpoint.medium], such as phones in portrait.
  compact,

  /// Intermediate viewports from [AppBreakpoint.medium] up to [AppBreakpoint.expanded].
  medium,

  /// Wide viewports from [AppBreakpoint.expanded] and above.
  expanded;

  /// Resolves the window size class for [width] in logical pixels.
  static AppWindowSize fromWidth(double width) {
    if (width >= AppBreakpoint.expanded) return AppWindowSize.expanded;
    if (width >= AppBreakpoint.medium) return AppWindowSize.medium;
    return AppWindowSize.compact;
  }

  /// Whether this class represents a compact viewport.
  bool get isCompact => this == AppWindowSize.compact;

  /// Whether this class represents a medium viewport.
  bool get isMedium => this == AppWindowSize.medium;

  /// Whether this class represents an expanded viewport.
  bool get isExpanded => this == AppWindowSize.expanded;
}

/// Convenience getter for reading the active window size class from [MediaQuery].
extension WindowSizeX on BuildContext {
  /// The current [AppWindowSize] resolved from [MediaQuery.sizeOf].
  AppWindowSize get windowSize => AppWindowSize.fromWidth(MediaQuery.sizeOf(this).width);
}
