import 'package:flutter/material.dart';

import '../layout/layout.dart';

/// Builds an adaptive widget tree for the resolved [AppWindowSize].
typedef AdaptiveWidgetBuilder = Widget Function(BuildContext context, AppWindowSize windowSize);

/// Switches between adaptive layouts when available width crosses [AppBreakpoint] thresholds.
///
/// Use the default constructor to provide distinct builders per size class with mobile-first
/// fallback (`expanded` -> `medium` -> `compact`), or [AppAdaptiveLayout.builder] when a shared
/// layout adapts properties based on [AppWindowSize].
class AppAdaptiveLayout extends StatelessWidget {
  /// Creates an adaptive layout with per-breakpoint builders and mobile-first fallback.
  ///
  /// When [medium] is omitted, medium viewports fall back to [compact].
  /// When [expanded] is omitted, expanded viewports fall back to [medium] or [compact].
  const AppAdaptiveLayout({required WidgetBuilder compact, WidgetBuilder? medium, WidgetBuilder? expanded, super.key})
    : _compact = compact,
      _medium = medium,
      _expanded = expanded,
      _builder = null;

  /// Creates an adaptive layout that delegates rendering to [builder] with the active [AppWindowSize].
  const AppAdaptiveLayout.builder({required AdaptiveWidgetBuilder builder, super.key})
    : _compact = null,
      _medium = null,
      _expanded = null,
      _builder = builder;

  /// Builder used for compact widths below [AppBreakpoint.medium].
  final WidgetBuilder? _compact;

  /// Optional builder used for medium widths from [AppBreakpoint.medium] up to [AppBreakpoint.expanded].
  final WidgetBuilder? _medium;

  /// Optional builder used for expanded widths from [AppBreakpoint.expanded] and above.
  final WidgetBuilder? _expanded;

  /// Shared builder invoked with the active [AppWindowSize] when constructed with [AppAdaptiveLayout.builder].
  final AdaptiveWidgetBuilder? _builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.hasBoundedWidth ? constraints.maxWidth : MediaQuery.sizeOf(context).width;
        final windowSize = AppWindowSize.fromWidth(width);
        final builder = _builder;
        if (builder != null) {
          return builder(context, windowSize);
        }
        return switch (windowSize) {
          AppWindowSize.compact => _compact!(context),
          AppWindowSize.medium => (_medium ?? _compact!)(context),
          AppWindowSize.expanded => (_expanded ?? _medium ?? _compact!)(context),
        };
      },
    );
  }
}
