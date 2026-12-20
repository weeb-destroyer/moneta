# Moneta UI Guidelines

This document defines how designs should be translated into consistent, maintainable Flutter interfaces that follow Material Design. These guidelines apply to all UI code under `app/lib/`.

## 1. Theme and colors

- Obtain interface colors from `Theme.of(context).colorScheme` and the shared `FinancialColors` theme extension.
- Use `colorScheme.primary` for the brand color. Do not hard-code the primary color in widgets.
- Use semantic color roles correctly:
  - `surface` and its variants for backgrounds and containers.
  - `onSurface` for primary content.
  - `onSurfaceVariant` for descriptions and secondary content.
  - `outline` or `outlineVariant` for borders and dividers.
  - `error` and `onError` for error states.
- Use surface and text roles consistently across `theme.dart` and screens:

  | Role | Usage |
  | --- | --- |
  | `surface` | Main page background (scaffold/canvas) |
  | `onSurface` | Primary text, headings, and default amounts on `surface` |
  | `onSurfaceVariant` | Secondary text, descriptions, labels, placeholders, and low-emphasis icons |
  | `surfaceContainerLowest` | Lowest surface (bright input fields, pure background) |
  | `surfaceContainerLow` | Cards, navigation bars, and lightly elevated sheets |
  | `surfaceContainer` | Secondary grouping surfaces, sub-section backgrounds, or subtle selected rows |
  | `surfaceContainerHigh` | Higher interactive surfaces (hover states, modals/dialogs, floating menus) |
  | `surfaceContainerHighest` | Highest-emphasis neutral surfaces (inactive chips, progress indicator tracks) |

- Use `ColorScheme` brand, accent, feedback, and border roles as follows:

  | Role | Usage |
  | --- | --- |
  | `primary` | Primary action buttons (CTA), selected state, focus borders, prominent links |
  | `onPrimary` | Text and icons placed on `primary` |
  | `primaryContainer` | Soft emphasis background for selected tabs/nav items, active chips, highlighted cards |
  | `onPrimaryContainer` | Text and icons placed on `primaryContainer` |
  | `inversePrimary` | Brand accent on inverted surfaces (`inverseSurface`, snackbar) |
  | `secondary` | Secondary accent (internal transfers, supporting elements) |
  | `onSecondary` | Text and icons placed on `secondary` |
  | `secondaryContainer` | Soft emphasis background for secondary statuses or labels |
  | `onSecondaryContainer` | Text and icons placed on `secondaryContainer` |
  | `tertiary` | Complementary accent reserved for loans, savings goals, and chart series |
  | `onTertiary` | Text and icons placed on `tertiary` |
  | `tertiaryContainer` | Soft emphasis background for loans, savings goals, or tertiary chart labels |
  | `onTertiaryContainer` | Text and icons placed on `tertiaryContainer` |
  | `error` | Input validation errors, destructive actions, over-budget states |
  | `onError` | Text and icons placed on `error` |
  | `errorContainer` | Background for error notices and critical warnings |
  | `onErrorContainer` | Text and icons placed on `errorContainer` |
  | `outline` | Secondary button borders, input borders, prominent frames |
  | `outlineVariant` | Dividers and subtle card borders |
  | `shadow` | Elevation shadows for floating components |
  | `scrim` | Backdrop dimming behind dialogs and bottom sheets |
  | `inverseSurface` | Inverted surface for snackbars and tooltips |
  | `onInverseSurface` | Text and icons placed on `inverseSurface` |

- Resolve shared brand/financial semantic colors through `context.financialColors` from `app/lib/layout/financial_colors.dart`:

  | Role | Usage |
  | --- | --- |
  | `brandSeed` | Core brand seed color (`MonetaColors.primary500`) for logos and app icon backgrounds |
  | `positive` / `positiveContainer` / `onPositiveContainer` | Income amounts, positive deltas, balance growth |
  | `negative` / `negativeContainer` / `onNegativeContainer` | Expense amounts, liabilities, negative deltas, over-budget states |
  | `warning` / `warningContainer` / `onWarningContainer` | Budget progress warnings or loans nearing due date |
  | `transfer` / `transferContainer` / `onTransferContainer` | Transfers between accounts or wallets |

- Keep palette values centralized in `FinancialColors.light` and `FinancialColors.dark` (`app/lib/layout/financial_colors.dart`), and use `colorScheme.error` / `colorScheme.errorContainer` for general error states.
- Use the matching container role (`*Container` paired with `on*Container`) only when a semantic indicator needs a tinted background, and check contrast in both themes. Keep localized labels visible so color is not the only cue.
- Tests that inspect financial or semantic colors must read the active theme's `FinancialColors` extension and `ColorScheme`; avoid hard-coded hex values.
- Let Material components and the theme resolve disabled colors. Do not introduce a custom gray unless the product explicitly requires it.
- Do not assume that an interface only runs in light mode. Configure additional colors centrally for both light and dark themes.
- Add a color only when it represents a semantic role that `ColorScheme` cannot express. Do not name tokens after a screen or a raw color value.

## 2. Typography

- Use `Theme.of(context).textTheme`. Do not redeclare raw font families in individual screens.
- Fonts are bundled locally under `app/assets/fonts/` and configured centrally in `app/lib/layout/theme.dart` via `AppFontFamily`:
  - **Display & brand** (`AppFontFamily.display` — `Plus Jakarta Sans`: 500, 600, 700): applied to `display*`, `headline*`, and `titleLarge` (h1–h3 headings and the Moneta brand wordmark).
  - **Body & UI** (`AppFontFamily.sans` — `Public Sans`: 400, 500, 600, 700): default `ThemeData.fontFamily` applied to labels, menus, buttons, and body text (`titleMedium`, `titleSmall`, `body*`, `label*`).
  - **Amounts, exchange rates, and dates** (`AppFontFamily.mono` — `IBM Plex Mono`: 400, 500, 600): apply via `style.mono` (`TextStyleX.mono`), which pairs `IBMPlexMono` with `FontFeature.tabularFigures()` for vertical column alignment.
- Dark mode applies `+0.005em` optical letter-spacing compensation across `TextTheme` styles in `theme.dart` to preserve legibility on dark surfaces.
- Select styles by role instead of copying font sizes from Figma:
  - `headlineSmall` for the main heading of a focused flow.
  - `titleMedium` or `titleLarge` for section headings.
  - `bodyLarge` or `bodyMedium` for content and instructions.
  - `labelLarge` for buttons and `labelMedium` for field labels.
- Use `copyWith` only for necessary semantic adjustments, usually color.
- Do not introduce a fixed font size merely to match a screenshot when an existing `TextTheme` style is sufficiently close.
- All text must support scaling, wrapping, and languages with different content lengths.

## 3. Spacing, sizing, and corners

- Use semantic tokens from `AppBreakpoint`, `AppWindowSize`, `AppInsets`, `AppGaps`, `AppGapSize`, `AppSize`, `AppCorner`, and `AppContentWidth` in `app/lib/layout/`.
- UI code (`app/lib/screens/` and `app/lib/widgets/`) must use only semantic tokens — primitive 4px spacing values (`_Space`) remain private inside `app_spacing.dart`, just as primitive 4px corner radii (`_Radius`) remain private inside `app_corner.dart`. Do not construct ad hoc `EdgeInsets`, raw `SizedBox` spacers, or raw corner radius numbers directly in UI code:
  - Use `AppInsets` for container, page, bar, control, and divider padding (`AppInsets.mobilePage`, `AppInsets.desktopPage` (32px), `AppInsets.panel` (32px for sign-in panels), `AppInsets.featureCard` (24px for content, settings, and modal cards), `AppInsets.kpiCard` (20px for KPI cards), `AppInsets.card` (16px), `AppInsets.topBar`, `AppInsets.wideTopBar`, `AppInsets.compactControl`, `AppInsets.compactDivider`, `AppInsets.sectionDivider`, `AppInsets.sidebarHeader`, `AppInsets.sidebarNav`, `AppInsets.sidebarNavItem`, `AppInsets.sidebarFooter`, `AppInsets.segmentedControl`, `AppInsets.segmentedTab`, and `AppInsets.listRow`).
  - Use `AppGaps` for spacer widgets between UI elements (`AppGaps.textPair` (4px), `AppGaps.items` (8px), `AppGaps.formField` (12px), `AppGaps.contentBlock` (16px), `AppGaps.sections` (24px), `AppGaps.majorSections` (32px), `AppGaps.tightInlineItems` (4px), `AppGaps.inlineItems` (8px), `AppGaps.inlineControl` (12px), `AppGaps.inlineGroup` (16px), and `AppGaps.mediaContent` (16px)).
  - Use `AppGapSize` for layout APIs that accept `double` distances, such as `Wrap.spacing`, `Wrap.runSpacing`, `Row.spacing`, and `Column.spacing` (`AppGapSize.textPair` (4px), `AppGapSize.inlineItems` (8px), `AppGapSize.inlineControl` (12px), `AppGapSize.formField` (12px), `AppGapSize.contentGroup` (16px), `AppGapSize.kpiGrid` (16px), `AppGapSize.sectionGrid` (24px), and `AppGapSize.majorSections` (32px)).
  - Use `AppSize` for shared structural and component dimensions (`AppSize.sidebarWidth` (256px), `AppSize.topBarHeight` (64px), `AppSize.linearIndicatorHeight`, `AppSize.smallThumbnailSize`, `AppSize.smallIconSize`, `AppSize.navIconSize`, `AppSize.colorDotSize`, `AppSize.buttonHeight`, `AppSize.smallButtonHeight`) and `AppContentWidth` for max widths (`AppContentWidth.main` (1280px), `AppContentWidth.reading` (880px), `AppContentWidth.narrow` (420px)).
  - When a needed layout role is missing, define a new reusable role-named semantic token in `app/lib/layout/` built on the private 4px `_Space` or `_Radius` scale rather than hard-coding values in widgets or screens.
- Do not construct `SizedBox(height: ...)` or `SizedBox(width: ...)` directly in widget trees for spacing; use `SizedBox` directly only to size content or render an empty widget.
- Use semantic `AppCorner` tokens by UI role: `AppCorner.button` for themed buttons, `AppCorner.indicator` for linear indicator bars, `AppCorner.compactControl` for compact outlined controls and icon buttons, `AppCorner.badge` for square icon/monogram badges, `AppCorner.colorDot` for compact color indicator squares, `AppCorner.navItem` for navigation item pills and segmented control tracks, `AppCorner.dialog` for dialogs, `AppCorner.panel` for prominent panels and feature cards, `AppCorner.bottomSheet` for bottom-sheet top corners, and `AppCorner.card` for themed cards. Set elevation and shadow values directly on the owning theme or widget.
- Prefer Material touch-target sizes, with an effective minimum of approximately 48×48 logical pixels. Do not shrink a touch target only to match Figma dimensions.
- Add a token only when the value has a reusable semantic role, and remove tokens from `app/lib/layout/` when they are no longer used. Name tokens by role, such as `smallThumbnailSize` or `featureCard`, rather than by feature, such as `loginCardPadding`.
- Constrain content with `AppContentWidth` on wide screens. Forms and cards must not stretch across the full width of a tablet or desktop window.

## 4. Responsive and adaptive layout

- Use `AppAdaptiveLayout` (or `AppAdaptiveLayout.builder`) with `AppWindowSize` and `AppBreakpoint` (`medium`: 600px, `expanded`: 840px) instead of hard-coding breakpoint thresholds or ad hoc `LayoutBuilder` checks in screens.
  - `AppAdaptiveLayout(compact: ..., medium: ..., expanded: ...)` resolves the active window size class with mobile-first fallback (`expanded` -> `medium` -> `compact`) and builds only the active branch.
  - `AppAdaptiveLayout.builder` provides `(context, windowSize)` when one shared structure adapts its properties or child layout from `AppWindowSize`.
  - `context.windowSize` reads the current `AppWindowSize` from `MediaQuery.sizeOf(context)`.
- Wrap primary interactive content in `SafeArea`.
- Place long forms, or forms that may be covered by the keyboard, in a `SingleChildScrollView`.
- Use the following pattern for focused forms:

```dart
SafeArea(
  child: Center(
    child: SingleChildScrollView(
      padding: AppInsets.mobilePage,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppContentWidth.narrow),
        child: form,
      ),
    ),
  ),
)
```

- Do not use `Positioned` or absolute coordinates for ordinary screen layouts.
- Do not give containers with dynamic text a fixed height.
- Test at compact mobile, medium tablet, and expanded desktop viewport sizes (including boundary widths such as 840px), and with the software keyboard open where applicable.

## 5. Components and forms

- Prefer shared components from `app/lib/widgets/` (`AppAdaptiveLayout`, `AppButton`, `AppProgressIndicator`, `GlobalLoadingOverlay`) and Material 3 components before creating new widgets.
- Use `AppButton` for standard labeled actions, including form submission, retry, confirmation, and cancellation.
- Shared components must have backward-compatible defaults. Do not add a parameter for a single screen when the requirement can be expressed through a general API.
- Use `Form` and `TextFormField` to display field validation feedback. Presentation models own parsing and validation derived from their fields; domain owns business validation. The BLoC orchestrates state and use-case results. See [state ownership](ARCHITECTURE.md#presentation-models-and-state-ownership).
- A submit button must:
  - Remain disabled until every required input contains a non-whitespace value.
  - Be disabled while a request is running.
  - Display progress without changing size or causing layout shift.
  - Prevent duplicate events from repeated taps.
- Normalize values such as `trim()` at the event-dispatch boundary when the input contract requires it.
- Provide appropriate `autofillHints`, `keyboardType`, and `textInputAction` values.
- Submitting from the software keyboard must behave consistently with pressing the submit button.

### Button emphasis and semantic color

Keep emphasis (`variant`) independent of semantic color (`tone`):

| Variant | Material appearance | Typical role |
| --- | --- | --- |
| `primary` (default) | Filled | Main action, such as Submit or Confirm |
| `tonal` | Filled container color | Supporting action with softer emphasis |
| `secondary` | Outlined | Supporting action, such as Google sign-in or Save draft |
| `tertiary` | Text | Low-emphasis action, such as Cancel |

`AppButtonTone.normal` is the default. Enabled normal secondary buttons use a `colorScheme.primary` border. Use `AppButtonTone.danger` for destructive actions and rejection: secondary and tertiary labels use `colorScheme.error`, secondary borders use `error`, and primary buttons use an `error` background with an `onError` label. Use `AppButtonVariant.tonal` for a softer filled action: normal tone uses `primaryContainer` with `onPrimaryContainer`; danger tone uses `errorContainer` with `onErrorContainer`. Material resolves disabled colors for all variants and tones. Do not encode colors in variant names or duplicate these styles in screens.

```dart
AppButton(
  variant: AppButtonVariant.secondary,
  tone: AppButtonTone.danger,
  label: context.l10n.common_delete,
  onPressed: canDelete ? onDelete : null,
)
```

`isLoading` defaults to false. While true, `AppButton` disables presses and shows `AppProgressIndicator`; `loadingLabel` optionally replaces the regular label. Callers supply localized labels and derive availability and loading from BLoC state.

Use `AppButtonSize.regular` (default, `AppSize.buttonHeight`, 48 logical pixels) for standard actions and `AppButtonSize.small` (`AppSize.smallButtonHeight`, 36 logical pixels) for compact actions in dense layouts. Select size through `AppButton.size`; avoid per-screen height overrides. Keep sizing centralized and check long labels, large text, and narrow layouts for clipping. Icon-only actions and floating actions remain separate Material components (`IconButton`, `FloatingActionButton`). Keep icon touch targets at least 48 by 48 logical pixels independently of labeled-button sizing.

## 6. App bars and navigation

- Use standard `Scaffold` and `AppBar` widgets (or a dedicated adaptive top bar when a screen requires custom web/desktop chrome) to preserve Material sizing, touch targets, semantics, and platform back behavior.
- App-bar titles must come from localization and use theme-provided typography.
- Do not recreate OS chrome such as the status bar, home indicator, or native back button shown in a Figma mockup.
- Perform navigation through AutoRoute. Widgets must not invoke repositories or use cases directly.

## 7. Icons and images

- Use `LucideIcons` from `package:lucide_icons_flutter/lucide_icons.dart` for interface icons; preserve distinct brand assets.
- Pass Lucide glyphs to Flutter `Icon` widgets and Material icon buttons. Choose glyphs by meaning, and use theme colors and shared `AppSize` tokens for sizing.
- Built-in back, close, and drawer buttons use the shared `ActionIconThemeData` in `app/lib/layout/theme.dart` for both light and dark themes. Keep Material navigation behavior, tooltips, and touch targets.
- When replacing a glyph, update existing `find.byIcon` references to the matching `LucideIcons` value.
- Export unique illustrations or icons from Figma and store them under `app/assets/` (or implement simple vector brand marks with `CustomPainter` when appropriate, such as `GoogleLogo`).
- A monochrome asset may use `ColorFiltered` with `colorScheme.primary` when tinting does not distort its intended appearance.
- Always specify both `width` and `height`. Provide suitable semantics, or exclude a purely decorative image from semantics.
- Never use temporary Figma asset URLs in production code.

## 8. States and feedback

Every screen that performs an asynchronous operation must define these states:

- Initial: default data and submission availability.
- Editing/valid: feedback as the user edits input.
- Loading: prevent duplicate requests and show progress.
- Failure: preserve entered data and display an understandable message.
- Success: navigate or update the UI exactly once.

Technical exceptions must be translated into domain failures before reaching the UI. The UI decides how a failure is presented; it must not catch repository exceptions.

## 9. Localization and content

- Every user-facing string must be stored in ARB files.
- Update both `app_en.arb` and `app_vi.arb`, then run `flutter gen-l10n` with the repository's required Flutter SDK.
- Never edit generated localization files manually.
- Avoid constructing sentences from multiple keys. Use localization placeholders for dynamic values.
- Use natural, consistent Vietnamese. Do not preserve capitalization from Figma when it conflicts with language rules or the application's established style.

## 10. Accessibility

- Interactive targets must be sufficiently large and have visible focus states.
- Do not use color as the only indication of error, success, or disabled state.
- Maintain contrast by using semantic `ColorScheme` pairs.
- Fields must have clear labels. Icon-only buttons must provide a tooltip or semantic label.
- Test important flows with large text scaling and a screen reader.
- Display errors next to the relevant component when the user can fix them there; use a SnackBar only for transient, page-level, or system errors that are not associated with a specific component.

## 11. Testing and completion

Every new UI behavior should have focused widget tests that verify behavior without coupling to implementation details:

- Primary localized content is visible.
- Enabled, disabled, and loading states are correct.
- Validation works and dispatched data is normalized.
- Failure feedback is shown without unintentionally clearing input.
- Success navigates or dispatches follow-up events with the correct arguments.
- No overflow occurs at supported viewport sizes (compact, medium, and expanded).

Find actions by stable keys or localized labels scoped to the owning dialog, sheet, or action area. Keys passed to `AppButton` belong to the wrapper; read them as `AppButton` when inspecting its public properties, rather than casting them to `FilledButton` or `OutlinedButton`. Avoid unscoped type finders when multiple actions are present. For example, a dialog confirmation test can use:

```dart
final confirm = find.descendant(
  of: find.byType(AlertDialog),
  matching: find.text(l10n.common_confirm),
);
expect(confirm, findsOneWidget);
await tester.ensureVisible(confirm);
await tester.tap(confirm);
```

Use more specific scope if multiple dialogs or action rows share a label. Button tests should verify behavioral checks: loading disables taps, retry clears errors without losing input, and navigation happens only when expected. Shared-button tests should verify semantic colors in light and dark themes, including enabled and disabled borders. Icon-button tests should check a square accessible touch target rather than equating its size with `AppSize.buttonHeight`.

Run the following commands before completing a change:

```sh
cd app
flutter test
flutter analyze
```

For visual changes, also compare screenshots at the target viewport. Use golden tests only for stable components or screens where visual regression coverage provides clear value.

## 12. Figma-to-Flutter checklist

- Identify the intent of each frame and every illustrated state.
- Map colors to `ColorScheme`, typography to `TextTheme`, and spacing, sizing, corners, or breakpoints to `/layout` tokens.
- Reuse existing widgets before creating a new component.
- Preserve Material behavior when Figma values are merely pixel-level presentation details.
- Download and commit real assets; never depend on temporary Figma URLs.
- Ensure the interface is responsive, adaptive, keyboard-safe, dark-mode-aware, and localized.
- Add tests for primary behavior, then run formatting, tests, and static analysis.
