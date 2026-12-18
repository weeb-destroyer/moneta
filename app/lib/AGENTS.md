# UI Guidelines

When modifying UI code under `app/lib/`, follow `docs/UI_GUIDELINES.md`.

## Order of precedence

When Figma, Material Design, and the current codebase disagree, use this order of precedence:

1. Usability, accessibility, and platform-standard behavior.
2. Material Design and built-in Flutter Material components.
3. Tokens and components defined in `app/lib/layout/` and `app/lib/widgets/`.
4. The visual intent of Figma: hierarchy, layout, content, and brand identity.
5. Raw pixel or color values from Figma.

Do not copy Figma values mechanically when they would compromise Material behavior, responsiveness, dark mode, or accessibility.

# Coding Conventions

## Layout tokens (semantic only)

- UI code under `app/lib/screens/` and `app/lib/widgets/` must use only semantic layout tokens from `app/lib/layout/`: `AppBreakpoint` and `AppWindowSize` (paired with `AppAdaptiveLayout`) for responsive breakpoints, `AppInsets` for padding, `AppGaps` for spacer widgets, `AppGapSize` for `double` spacing parameters (such as `Wrap.spacing`, `Wrap.runSpacing`, `Row.spacing`, and `Column.spacing`), `AppCorner` role tokens for corners, `AppSize` for element dimensions, and `AppContentWidth` for max widths. Set elevation and shadow values directly in the owning theme or widget.
- Primitive spacing values (`_Space` on a 4px grid in `app_spacing.dart`) and primitive corner radii (`_Radius` on a 4px grid in `app_corner.dart`) stay private inside `app/lib/layout/` as building blocks for semantic tokens. Do not expose public primitive scales, `.vSpace()`/`.hSpace()` helpers, or raw pixel spacing/corner constants outside `app/lib/layout/`.
- When a UI role is not yet covered, add a reusable role-named semantic token to `app/lib/layout/` (for example `AppInsets.desktopPage`, `AppInsets.featureCard`, `AppGaps.majorSections`, `AppGapSize.contentGroup`, or `AppCorner.panel`) instead of falling back to local spacing/corner constants. Name tokens by UI role, never by screen or feature name.
- Do not construct `SizedBox(height: ...)` or `SizedBox(width: ...)` directly in widget trees for spacing; use `SizedBox` directly only to size content or render an empty widget.
- Remove unused layout tokens from `app/lib/layout/` whenever refactors leave them unreferenced.

## Adaptive layouts

- Use `AppAdaptiveLayout` (with `compact` / `medium` / `expanded` builders) or `AppAdaptiveLayout.builder` with `AppWindowSize` instead of hard-coding breakpoint thresholds or ad hoc `LayoutBuilder` width checks in screens.
- Use `context.windowSize` when a widget only needs the window-level `AppWindowSize` from `MediaQuery.sizeOf(context)`.

## Financial and semantic colors

- Use `context.financialColors` from `layout/financial_colors.dart` for semantic financial roles: `positive` (income, gains), `negative` (expenses, losses), `warning` (budget or due-date warnings), `transfer` (internal transfers), and `brandSeed` (`MonetaColors.primary500` for logos/icons).
- Pair `*Container` backgrounds with their matching `on*Container` foreground roles (`positiveContainer`/`onPositiveContainer`, `negativeContainer`/`onNegativeContainer`, `warningContainer`/`onWarningContainer`, `transferContainer`/`onTransferContainer`). Use `colorScheme.error` and `colorScheme.errorContainer` for general error states.
- Define palette values centrally in `layout/financial_colors.dart` for both `FinancialColors.light` and `FinancialColors.dark`.
- Follow `docs/UI_GUIDELINES.md` for color semantics, accessibility, and theme-based test assertions.

## Icons

- Use `LucideIcons` from `package:lucide_icons_flutter/lucide_icons.dart` for UI icons across screens and shared widgets.
- Keep built-in navigation glyphs centralized through `ActionIconThemeData` in `layout/theme.dart` for both light and dark themes. Preserve Material button behavior and accessibility.
- Follow `docs/UI_GUIDELINES.md` for glyph selection, sizing, colors, and existing test finders.

## Shared buttons

- Use `AppButton` from `widgets/widgets.dart` for standard labeled actions, including submission, retry, confirmation, and cancellation.
- Select emphasis with `AppButtonVariant.primary` (filled, default), `tonal` (filled container color), `secondary` (outlined), or `tertiary` (text).
- Select semantic color independently with `AppButtonTone.normal` (default) or `danger` (destructive actions and rejection). Do not duplicate screen-level error-colored button styles.
- Tonal buttons use `primaryContainer`/`onPrimaryContainer`, or `errorContainer`/`onErrorContainer` with danger tone.
- Normal secondary buttons use `colorScheme.primary` for the enabled border. Danger buttons use `error` and, for filled labels, `onError`. Leave disabled colors to Material.
- Pass request state through `isLoading`; the widget disables presses during loading. Use a null `onPressed` for other unavailable actions and keep labels localized.
- Select button height with `AppButtonSize.regular` (default, 48 logical pixels) or `AppButtonSize.small` (36 logical pixels) through `AppButton.size`. Keep values in `AppSize.buttonHeight` and `AppSize.smallButtonHeight`; do not add per-screen height overrides. Verify large text and narrow layouts when changing button content or placement.
- Keep icon-only actions and floating actions separate using Material `IconButton` / `FloatingActionButton`, and always provide a tooltip or semantic label.
- In widget tests, use scoped keys or localized labels. Do not assume the Material type behind `AppButton`, or use an unscoped `find.byType(AppButton)` when a screen has multiple actions. See `docs/UI_GUIDELINES.md` for examples.

## BLoC structure

Every BLoC, including the application-wide `AppBloc` in `app/bloc/` and `SettingsBloc` in `app/settings/bloc/`, must use Freezed event and state declarations. Put orchestration in `bloc/<name>_bloc.dart` and declare exactly these three parts:

```dart
part '<name>_event.dart';
part '<name>_state.dart';
part '<name>_bloc.freezed.dart';
```

The event and state files must use `part of '<name>_bloc.dart';`. Define events as Freezed factory constructors and states as Freezed immutable values; do not replace them with enum events or handwritten state classes. Keep state-derived getters in the state file and private lifecycle data in the BLoC. Regenerate Freezed and DI output after structural changes; never edit generated files manually.

Keep application-wide session lifecycle handling in `AppBloc`. `AppState.authStatus` drives authentication routing.

Resolve BLoCs with the registered `getIt` factory inside `BlocProvider.create`. Do not construct BLoCs or use cases directly in widgets or route wrappers. Pass runtime route values with `param1`/`param2` matching the constructor's `@factoryParam` order; let DI supply use cases and repositories. Keep draft-scoped dependencies registered as factories and regenerate DI configuration after registration changes. Tests may construct instances with controlled dependencies. See `docs/ARCHITECTURE.md` for the factory example and lifecycle guidance.

Only add a value to BLoC state when the UI needs to render it or react to its changes. Keep internal workflow data private in the BLoC, and expose a narrow read-only getter only when a one-shot UI effect needs the value.

## Presentation models and state files

- Put feature drafts, form/view models, selection results, and table-row models in `models/` beside the owning `bloc/` directory. For nested flows, use the closest owning flow, such as `screens/<feature>/create/models/` or `screens/<feature>/create/<step>/models/`.
- Define each model in its own Dart library. Use its own Freezed `part` when needed; do not declare models as `part of` a BLoC or screen library.
- Import models directly from their files or a local `models/models.dart` barrel. Do not re-export them through BLoC or screen libraries to preserve old imports.
- Keep `*_state.dart` focused on the state declaration, state-specific status/operation enums, and read-only getters or queries derived directly from state. State may contain model instances and aggregate their derived values, such as `items.every((item) => item.isValid)`.
- Keep raw-input parsing, presentation validation, and formatting derived from a model's fields on that model. Keep state-update helpers, event handling, and asynchronous orchestration in the BLoC; business validation and coordination belong in domain.
- Regenerate Freezed and affected routes after moving models, then update all consumers and tests to import the new model libraries. See `docs/ARCHITECTURE.md`.

## Reactive widgets and shared flows

When multiple screens belong to one presentation flow and share a BLoC, create a wrapper route that provides one BLoC instance and render the steps with nested navigation. Child screens must consume the wrapper-provided BLoC instead of creating their own instances, and internal workflow data must stay in the shared BLoC rather than being passed through route arguments.

Do not use one `BlocBuilder` to rebuild an entire screen. Give each component that reacts to BLoC state its own `BlocBuilder` or `BlocSelector`, scoped as narrowly as possible to the state or field it renders. Every `BlocBuilder` must define `buildWhen` to prevent unrelated state changes from rebuilding the component; prefer `BlocSelector` when the component depends on a single derived value.

## Form text synchronization

When synchronizing a form field's `TextEditingController` from BLoC state, loaded data, or a picker result, use `controller.setTextIfChanged(value)` from `app/lib/extensions/extensions.dart`. Reuse this shared extension instead of duplicating controller-update helpers in feature code or assigning `controller.text` unconditionally during synchronization.

Unchanged text must preserve the selection and composing range. The extension moves the caret to the end and clears the composing range when text changes; use an explicit `TextEditingValue` update only when the field requires different selection or composing behavior.

Keep controllers owned by the widget, initialize them once, and dispose them when the widget is disposed. Never create controllers inside `build` or store them in BLoC state.

## Screen and BLoC names

- Routed widgets annotated with `@RoutePage()` must end in `Screen`. Keep each route widget in its matching `snake_case.dart` file.
- Retain the feature prefix in class and file names, followed by the owning flow or action: `LoginScreen` in `login/login_screen.dart`, or `<Feature>CreateScreen` in `<feature>/create/<feature>_create_screen.dart` with `<Feature>CreateBloc` in `<feature>/create/bloc/<feature>_create_bloc.dart`. Apply the same stem to event, state, generated parts, and related tests.
- Use `Create`, `Detail`, and `List` consistently with the owning folder. Preserve meaningful names for nested steps and flows.
