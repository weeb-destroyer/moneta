/// Semantic dimensions for UI elements in the app.
abstract final class AppSize {
  /// The width of the persistent desktop navigation sidebar.
  static const double sidebarWidth = 256.0;

  /// The standard height of top application bars.
  static const double topBarHeight = 64.0;

  /// The thickness of linear indicators used to display quantitative values.
  static const double linearIndicatorHeight = 8.0;

  /// The edge length of a small thumbnail or feature icon badge.
  static const double smallThumbnailSize = 40.0;

  /// The size for small icons in the app.
  static const double smallIconSize = 16.0;

  /// The standard size for navigation and section header icons.
  static const double navIconSize = 20.0;

  /// The edge length of a compact color indicator dot.
  static const double colorDotSize = 12.0;

  /// The standard height for buttons in the app.
  static const double buttonHeight = 48.0;

  /// The height of compact labeled buttons in dense layouts.
  static const double smallButtonHeight = 36.0;

  /// The maximum height of a scrollable dropdown menu popup.
  static const double dropdownMenuMaxHeight = 240.0;
}

/// Semantic maximum content widths for responsive containers.
abstract final class AppContentWidth {
  /// Maximum width for the main page content container on wide viewports.
  static const double main = 1280;

  /// Maximum width for single-column settings and management pages on wide viewports.
  static const double reading = 880;

  /// Maximum width for focused single-column cards and dialogs.
  static const double narrow = 420;
}
