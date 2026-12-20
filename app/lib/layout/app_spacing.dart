import 'package:flutter/material.dart';

/// Primitive spacing scale on a 4px grid used internally to define semantic layout tokens.
abstract final class _Space {
  /// 4 logical pixels.
  static const double s4 = 4.0;

  /// 8 logical pixels.
  static const double s8 = 8.0;

  /// 12 logical pixels.
  static const double s12 = 12.0;

  /// 16 logical pixels.
  static const double s16 = 16.0;

  /// 20 logical pixels.
  static const double s20 = 20.0;

  /// 24 logical pixels.
  static const double s24 = 24.0;

  /// 32 logical pixels.
  static const double s32 = 32.0;
}

/// Shared semantic content padding for pages, containers, bars, dividers, and UI controls.
abstract final class AppInsets {
  /// Standard mobile page padding: 16px start/top/end, 32px bottom clearance.
  static const EdgeInsetsGeometry mobilePage = EdgeInsetsDirectional.fromSTEB(
    _Space.s16,
    _Space.s16,
    _Space.s16,
    _Space.s32,
  );

  /// Wide-viewport page padding: 32px horizontal and 32px vertical.
  static const EdgeInsets desktopPage = EdgeInsets.all(_Space.s32);

  /// Generous padding for prominent sign-in panels and centered desktop panes: 32px on every side.
  static const EdgeInsets panel = EdgeInsets.all(_Space.s32);

  /// Inner padding for content, settings, modal, and feature cards: 24px on every side.
  static const EdgeInsets featureCard = EdgeInsets.all(_Space.s24);

  /// Inner padding for KPI summary cards: 20px on every side.
  static const EdgeInsets kpiCard = EdgeInsets.all(_Space.s20);

  /// Inner padding for compact header bars: 16px horizontal, 8px vertical.
  static const EdgeInsets topBar = EdgeInsets.symmetric(horizontal: _Space.s16, vertical: _Space.s8);

  /// Inner padding for wide-viewport header bars: 24px horizontal, 8px vertical.
  static const EdgeInsets wideTopBar = EdgeInsets.symmetric(horizontal: _Space.s24, vertical: _Space.s8);

  /// Inner padding for compact outlined buttons and selectors: 16px horizontal, 8px vertical.
  static const EdgeInsets compactControl = EdgeInsets.symmetric(horizontal: _Space.s16, vertical: _Space.s8);

  /// Inner padding for dense sub-cards and embedded containers: 16px on every side.
  static const EdgeInsets card = EdgeInsets.all(_Space.s16);

  /// Vertical padding around dividers inside dense lists or breakdown rows: 8px vertical.
  static const EdgeInsets compactDivider = EdgeInsets.symmetric(vertical: _Space.s8);

  /// Vertical padding around dividers separating feature highlights or sections: 16px vertical.
  static const EdgeInsets sectionDivider = EdgeInsets.symmetric(vertical: _Space.s16);

  /// Inner padding for the sidebar brand header: 20px horizontal, 16px vertical.
  static const EdgeInsets sidebarHeader = EdgeInsets.symmetric(horizontal: _Space.s20, vertical: _Space.s16);

  /// Inner padding for the sidebar navigation list: 12px horizontal, 16px vertical.
  static const EdgeInsets sidebarNav = EdgeInsets.symmetric(horizontal: _Space.s12, vertical: _Space.s16);

  /// Inner padding for an individual sidebar navigation item: 12px on every side.
  static const EdgeInsets sidebarNavItem = EdgeInsets.all(_Space.s12);

  /// Inner padding for the sidebar footer region: 16px on every side.
  static const EdgeInsets sidebarFooter = EdgeInsets.all(_Space.s16);

  /// Inner padding for segmented filter control containers: 4px on every side.
  static const EdgeInsets segmentedControl = EdgeInsets.all(_Space.s4);

  /// Inner padding for individual segmented filter tabs: 12px horizontal, 8px vertical.
  static const EdgeInsets segmentedTab = EdgeInsets.symmetric(horizontal: _Space.s12, vertical: _Space.s8);

  /// Vertical padding for rows inside structured settings or management lists: 16px vertical.
  static const EdgeInsets listRow = EdgeInsets.symmetric(vertical: _Space.s16);
}

/// Shared semantic spacer widgets between related pieces of content.
abstract final class AppGaps {
  /// Vertical gap between a tightly coupled text pair, such as a heading and description or input feedback: 4px.
  static const SizedBox textPair = SizedBox(height: _Space.s4);

  /// Vertical gap between related items within a component or stacked actions: 8px.
  static const SizedBox items = SizedBox(height: _Space.s8);

  /// Vertical gap between form fields or stacked items within a content block: 12px.
  static const SizedBox formField = SizedBox(height: _Space.s12);

  /// Vertical gap between a headline and supporting body block or comfortable form fields: 16px.
  static const SizedBox contentBlock = SizedBox(height: _Space.s16);

  /// Vertical gap between distinct content sections: 24px.
  static const SizedBox sections = SizedBox(height: _Space.s24);

  /// Vertical gap between major layout regions such as hero, preview, and page sections: 32px.
  static const SizedBox majorSections = SizedBox(height: _Space.s32);

  /// Horizontal gap between tightly coupled inline segments, such as segmented bar tracks: 4px.
  static const SizedBox tightInlineItems = SizedBox(width: _Space.s4);

  /// Horizontal gap between adjacent inline items, such as an icon and text or paired buttons: 8px.
  static const SizedBox inlineItems = SizedBox(width: _Space.s8);

  /// Comfortable horizontal gap between an icon and label or adjacent controls: 12px.
  static const SizedBox inlineControl = SizedBox(width: _Space.s12);

  /// Horizontal gap between distinct inline values or paired metrics: 16px.
  static const SizedBox inlineGroup = SizedBox(width: _Space.s16);

  /// Horizontal gap between a leading media or icon block and its content column: 16px.
  static const SizedBox mediaContent = SizedBox(width: _Space.s16);
}

/// Semantic spacing distances for layout APIs that accept raw [double] values,
/// such as [Wrap.spacing], [Wrap.runSpacing], [Row.spacing], and [Column.spacing].
abstract final class AppGapSize {
  /// Tight separation between wrapped lines of closely related text: 4px.
  static const double textPair = _Space.s4;

  /// Standard separation between adjacent inline icons, labels, or buttons: 8px.
  static const double inlineItems = _Space.s8;

  /// Comfortable separation between adjacent inline controls or stacked form fields: 12px.
  static const double inlineControl = _Space.s12;

  /// Separation between form fields or items within a content block: 12px.
  static const double formField = _Space.s12;

  /// Separation between distinct inline groups, summary blocks, or KPI cards in a grid: 16px.
  static const double contentGroup = _Space.s16;

  /// Grid gap between KPI cards: 16px.
  static const double kpiGrid = _Space.s16;

  /// Grid gap between two-column charts, lists, or content panels: 24px.
  static const double sectionGrid = _Space.s24;

  /// Vertical separation between major page sections: 32px.
  static const double majorSections = _Space.s32;
}
