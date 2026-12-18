part of 'settings.dart';

/// Base failure returned by settings operations.
abstract class SettingsFailure extends BaseFailure {
  /// Creates a settings failure with a stable [code].
  const SettingsFailure(super.code, {super.type, super.debugMessage});
}

/// An unexpected settings operation failure.
final class SettingsUnknownFailure extends SettingsFailure {
  /// Creates an unexpected settings failure.
  const SettingsUnknownFailure({super.type, super.debugMessage}) : super('SETTINGS_UNKNOWN_FAILURE');
}
