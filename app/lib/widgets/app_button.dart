import 'package:flutter/material.dart';

import '../layout/layout.dart';
import 'progress_indicator.dart';

/// The height of a labeled [AppButton], independent of emphasis and tone.
enum AppButtonSize {
  /// A compact button measuring 36 logical pixels high.
  small,

  /// The standard button measuring 48 logical pixels high.
  regular;

  /// The button height in logical pixels from the shared sizing tokens.
  double get height => switch (this) {
    AppButtonSize.small => AppSize.smallButtonHeight,
    AppButtonSize.regular => AppSize.buttonHeight,
  };
}

/// The relative emphasis of an [AppButton].
enum AppButtonVariant {
  /// A filled button for the main action.
  primary,

  /// A filled container-color button with softer emphasis.
  tonal,

  /// An outlined button for a supporting action.
  secondary,

  /// A text button for a low-emphasis action.
  tertiary,
}

/// The semantic color of an [AppButton], independent of its emphasis.
enum AppButtonTone {
  /// Uses the standard Material theme colors.
  normal,

  /// Uses error colors for destructive actions or rejection.
  danger,
}

/// An action button that reflects the current request state.
class AppButton extends StatelessWidget {
  /// The button label.
  final String label;

  /// Optional icon displayed before the label, replaced by a progress indicator while loading.
  final Widget? icon;

  /// The button label when the remote operation is running.
  final String? loadingLabel;

  /// Whether the remote operation is running.
  final bool isLoading;

  /// The callback invoked when the enabled button is pressed.
  ///
  /// The button is disabled when this is `null` or while [isLoading] is true.
  final VoidCallback? onPressed;

  /// The action emphasis, defaulting to [AppButtonVariant.primary].
  final AppButtonVariant variant;

  /// The semantic color, defaulting to the standard theme colors.
  final AppButtonTone tone;

  /// The button height, defaulting to [AppButtonSize.regular].
  final AppButtonSize size;

  /// Creates an action button.
  const AppButton({
    required this.label,
    this.loadingLabel,
    this.icon,
    this.isLoading = false,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.tone = AppButtonTone.normal,
    this.size = AppButtonSize.regular,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final callback = isLoading ? null : onPressed;
    final leadingIcon = isLoading ? const AppProgressIndicator() : icon;
    final text = Text(isLoading ? (loadingLabel ?? label) : label);
    final colors = Theme.of(context).colorScheme;
    final isTonal = variant == AppButtonVariant.tonal;
    final isFilled = variant == AppButtonVariant.primary || isTonal;
    final background = tone == AppButtonTone.danger
        ? isTonal
              ? colors.errorContainer
              : colors.error
        : colors.primaryContainer;
    final foreground = tone == AppButtonTone.danger
        ? isTonal
              ? colors.onErrorContainer
              : isFilled
              ? colors.onError
              : colors.error
        : colors.onPrimaryContainer;
    final ButtonStyle? style = tone == AppButtonTone.danger || isTonal
        ? ButtonStyle(
            foregroundColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.disabled) ? null : foreground,
            ),
            backgroundColor: isFilled
                ? WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.disabled) ? null : background)
                : null,
            side: variant == AppButtonVariant.secondary
                ? WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.disabled) ? null : BorderSide(color: colors.error),
                  )
                : null,
          )
        : variant == AppButtonVariant.secondary
        ? ButtonStyle(
            side: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.disabled) ? null : BorderSide(color: colors.primary),
            ),
          )
        : null;
    final shapedStyle = (style ?? const ButtonStyle()).copyWith(shape: const WidgetStatePropertyAll(StadiumBorder()));
    final sizedStyle = size == AppButtonSize.small
        ? shapedStyle.copyWith(
            minimumSize: WidgetStatePropertyAll(Size(0, size.height)),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          )
        : shapedStyle;
    return SizedBox(
      height: size.height,
      child: switch (variant) {
        AppButtonVariant.primary => FilledButton.icon(
          style: sizedStyle,
          onPressed: callback,
          icon: leadingIcon,
          label: text,
        ),
        AppButtonVariant.tonal => FilledButton.tonalIcon(
          style: sizedStyle,
          onPressed: callback,
          icon: leadingIcon,
          label: text,
        ),
        AppButtonVariant.secondary => OutlinedButton.icon(
          style: sizedStyle,
          onPressed: callback,
          icon: leadingIcon,
          label: text,
        ),
        AppButtonVariant.tertiary => TextButton.icon(
          style: sizedStyle,
          onPressed: callback,
          icon: leadingIcon,
          label: text,
        ),
      },
    );
  }
}
