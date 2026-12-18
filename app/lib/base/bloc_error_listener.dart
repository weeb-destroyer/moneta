import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../l10n/l10n.dart';
import 'app_error.dart';
import 'app_status.dart';

/// Builds an optional message for an error and the state that emitted it.
///
/// Returning `null` delegates to the shared localized message.
typedef UiErrorMessageBuilder<S extends AppStatusMixin> =
    String? Function(BuildContext context, AppError error, S state);

/// Handles an error together with the state that emitted it.
typedef UiErrorCallback<S extends AppStatusMixin> = void Function(AppError error, S state);

/// Decides whether [BlocErrorListener] presents a snack bar for [error] from [state].
typedef UiErrorSnackBarPredicate<S extends AppStatusMixin> = bool Function(AppError error, S state);

/// Observes reusable presentation errors and shows localized snack bars.
class BlocErrorListener<B extends StateStreamable<S>, S extends AppStatusMixin> extends StatelessWidget {
  /// Creates an error listener around [child].
  const BlocErrorListener({required this.child, this.messageBuilder, this.onError, this.shouldShowSnackBar, super.key});

  /// Content rendered below the listener.
  final Widget child;

  /// Optional message override; returning `null` uses the localized default.
  final UiErrorMessageBuilder<S>? messageBuilder;

  /// Optional callback invoked with a new presentation error and its source state.
  final UiErrorCallback<S>? onError;

  /// Optional predicate used to suppress the snack bar for errors rendered inline.
  ///
  /// The [onError] callback is still invoked when this returns `false`.
  final UiErrorSnackBarPredicate<S>? shouldShowSnackBar;

  @override
  Widget build(BuildContext context) {
    return BlocListener<B, S>(
      listenWhen: (previous, current) {
        return current.error != null && previous.error != current.error;
      },
      listener: (context, state) {
        final error = state.error;
        if (error == null) return;

        onError?.call(error, state);
        if (!(shouldShowSnackBar?.call(error, state) ?? true)) return;
        final message = messageBuilder?.call(context, error, state) ?? _defaultMessage(context, error);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));
      },
      child: child,
    );
  }

  String _defaultMessage(BuildContext context, AppError error) {
    return switch (error.type) {
      FailureType.network => context.l10n.common_error_network,
      FailureType.unknown => context.l10n.common_error_unknown,
      FailureType.custom => context.l10n.common_error_unknown,
    };
  }
}
