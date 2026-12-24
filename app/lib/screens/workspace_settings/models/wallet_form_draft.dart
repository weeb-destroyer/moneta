import 'package:domain_shared/domain_shared.dart';

import 'currency_formatter.dart';
import 'ledger_form_draft.dart';

/// Operating mode for the wallet form dialog.
enum WalletFormMode {
  /// Creates a new user-owned wallet or account.
  create,

  /// Edits an existing wallet's name, type, opening balance, and (when unlocked) currency.
  edit,
}

/// Editable draft representing wallet form inputs and their validation rules.
class WalletFormDraft {
  /// Creates a wallet form draft with [name], [type], [currencyCode], [openingBalanceInput], and [includeInTotal].
  const WalletFormDraft({
    required this.name,
    required this.type,
    required this.currencyCode,
    required this.openingBalanceInput,
    this.includeInTotal = true,
    this.color,
  });

  /// Maximum allowed character count for a wallet name after trimming.
  static const int maxNameLength = 100;

  /// Pattern matching an optional `#` followed by exactly 6 hexadecimal digits.
  static final RegExp _hexColorPattern = RegExp(r'^#?[0-9A-Fa-f]{6}$');

  /// Raw wallet name entered by the user.
  final String name;

  /// Selected wallet classification.
  final WalletType type;

  /// Raw ISO 4217 currency code selected by the user.
  final String currencyCode;

  /// Raw opening balance string entered by the user.
  final String openingBalanceInput;

  /// Whether this wallet's balance should be counted toward the Home total balance.
  final bool includeInTotal;

  /// Optional hex display color chosen by the user.
  final String? color;

  /// Trimmed and uppercased `#RRGGBB` hex color, or `null` when cleared.
  String? get normalizedColor {
    final trimmed = color?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    final digits = trimmed.startsWith('#') ? trimmed.substring(1) : trimmed;
    return '#${digits.toUpperCase()}';
  }

  /// Whether [color] is non-empty and does not match a valid 6-digit hex color code.
  bool get isColorInvalid {
    final trimmed = color?.trim();
    if (trimmed == null || trimmed.isEmpty) return false;
    return !_hexColorPattern.hasMatch(trimmed);
  }

  /// Trimmed wallet name ready for persistence.
  String get normalizedName => name.trim();

  /// Uppercased, trimmed ISO 4217 currency code ready for persistence.
  String get normalizedCurrencyCode => currencyCode.trim().toUpperCase();

  /// Parsed opening balance in minor units, or `null` when malformed.
  ///
  /// Blank input defaults to `0`.
  int? get openingBalanceMinor {
    if (openingBalanceInput.trim().isEmpty) return 0;
    return parseSignedAmountToMinor(openingBalanceInput, normalizedCurrencyCode);
  }

  /// Whether [normalizedName] is empty.
  bool get isNameEmpty => normalizedName.isEmpty;

  /// Whether [normalizedName] exceeds [maxNameLength].
  bool get isNameTooLong => normalizedName.length > maxNameLength;

  /// Whether [openingBalanceInput] cannot be parsed as a valid monetary amount.
  bool get isOpeningBalanceInvalid => openingBalanceMinor == null;

  /// Whether the draft satisfies all client-side wallet validation rules.
  bool get isValid =>
      !isNameEmpty &&
      !isNameTooLong &&
      RegExp(r'^[A-Z]{3}$').hasMatch(normalizedCurrencyCode) &&
      !isOpeningBalanceInvalid &&
      !isColorInvalid;

  /// Returns [supportedLedgerCurrencies], appending [currentCode] if not already included.
  static List<String> availableCurrencies(String currentCode) => LedgerFormDraft.availableCurrencies(currentCode);

  /// Returns the default icon token associated with [type].
  static String defaultIconForType(WalletType type) {
    return switch (type) {
      WalletType.cash => 'banknote',
      WalletType.bank => 'landmark',
      WalletType.eWallet => 'smartphone',
      WalletType.creditCard => 'credit-card',
      WalletType.savings => 'piggy-bank',
    };
  }
}

/// Validated submission result returned when the user confirms the wallet form dialog.
class WalletFormResult {
  /// Creates a validated wallet form result.
  const WalletFormResult({
    required this.name,
    required this.type,
    required this.currencyCode,
    required this.openingBalanceMinor,
    this.includeInTotal = true,
    this.icon,
    this.color,
  });

  /// Trimmed wallet name.
  final String name;

  /// Selected wallet classification.
  final WalletType type;

  /// Normalized ISO 4217 currency code.
  final String currencyCode;

  /// Opening balance in minor currency units.
  final int openingBalanceMinor;

  /// Whether this wallet is included in the Home total balance.
  final bool includeInTotal;

  /// Optional UI icon token.
  final String? icon;

  /// Optional normalized hex display color.
  final String? color;
}
