import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:shared/shared.dart';

import 'generated/app_localizations.dart';

export 'extensions/extensions.dart';

/// Cached percentage formatters keyed by BCP-47 locale tag.
final _percentFormats = <String, NumberFormat>{};

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// A localized short date string for [value].
  String formatShortDate(DateTime value) {
    return value.toFormattedDate(l10n.settings_shortDate, localeName: Localizations.localeOf(this).toLanguageTag());
  }

  /// A localized `from - to` string for the days [start] and [end].
  String formatDateRange(DateTime start, DateTime end) => '${formatShortDate(start)} - ${formatShortDate(end)}';

  /// A localized month-and-year string for [value].
  String formatMonthYear(DateTime value) {
    return value.toFormattedDate(l10n.settings_monthYear, localeName: Localizations.localeOf(this).toLanguageTag());
  }

  /// A localized hour-and-minute string for [value], shown in local time.
  String formatShortTime(DateTime value) {
    return value.toLocal().toFormattedDate(
      l10n.settings_shortTime,
      localeName: Localizations.localeOf(this).toLanguageTag(),
    );
  }

  String formatDayOfWeek(DateTime value) {
    return value.toLocal().toFormattedDate('EEEE', localeName: Localizations.localeOf(this).toLanguageTag());
  }

  /// A localized decimal string for [value] with grouping separators.
  String formatDecimal(num value) {
    return value.toFormattedDecimal(localeName: Localizations.localeOf(this).toLanguageTag());
  }

  /// A localized percentage string for [percent] on the 0–100 scale.
  String formatPercent(double percent) {
    final locale = Localizations.localeOf(this).toLanguageTag();
    final format = _percentFormats.putIfAbsent(
      locale,
      () => NumberFormat.percentPattern(locale)..maximumFractionDigits = 1,
    );
    return format.format(percent / 100);
  }
}
