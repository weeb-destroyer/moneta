/// Supported ISO 4217 base currency codes offered when creating or editing a ledger.
const List<String> supportedLedgerCurrencies = ['VND', 'USD', 'EUR', 'GBP', 'JPY', 'KRW', 'SGD', 'AUD'];

/// Operating mode for the ledger form dialog.
enum LedgerFormMode {
  /// Creates a brand-new ledger with starter wallets and categories.
  create,

  /// Edits an existing ledger's name and (when unlocked) base currency.
  edit,

  /// Duplicates an existing ledger's active wallets (zero balance) and category tree.
  duplicate,
}

/// Editable draft representing ledger form inputs and their validation rules.
class LedgerFormDraft {
  /// Creates a ledger form draft with [name] and [baseCurrencyCode].
  const LedgerFormDraft({required this.name, required this.baseCurrencyCode});

  /// Maximum allowed character count for a ledger name after trimming.
  static const int maxNameLength = 100;

  /// Raw ledger name entered by the user.
  final String name;

  /// Raw base currency code selected by the user.
  final String baseCurrencyCode;

  /// Trimmed ledger name ready for persistence.
  String get normalizedName => name.trim();

  /// Uppercased, trimmed ISO 4217 base currency code ready for persistence.
  String get normalizedCurrencyCode => baseCurrencyCode.trim().toUpperCase();

  /// Whether [normalizedName] is empty.
  bool get isNameEmpty => normalizedName.isEmpty;

  /// Whether [normalizedName] exceeds [maxNameLength].
  bool get isNameTooLong => normalizedName.length > maxNameLength;

  /// Whether the draft satisfies all client-side ledger validation rules.
  bool get isValid => !isNameEmpty && !isNameTooLong && RegExp(r'^[A-Z]{3}$').hasMatch(normalizedCurrencyCode);

  /// Returns [supportedLedgerCurrencies], appending [currentCode] if not already included.
  static List<String> availableCurrencies(String currentCode) {
    final normalized = currentCode.trim().toUpperCase();
    if (normalized.isEmpty || supportedLedgerCurrencies.contains(normalized)) {
      return supportedLedgerCurrencies;
    }
    return [...supportedLedgerCurrencies, normalized];
  }
}

/// Validated submission result returned when the user confirms the ledger form dialog.
class LedgerFormResult {
  /// Creates a validated ledger form result.
  const LedgerFormResult({required this.name, required this.baseCurrencyCode});

  /// Trimmed ledger name.
  final String name;

  /// Normalized ISO 4217 base currency code.
  final String baseCurrencyCode;
}
