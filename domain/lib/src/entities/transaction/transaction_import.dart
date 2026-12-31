part of 'transaction.dart';

/// Input payload describing a single expense or income transaction to be bulk-imported.
@freezed
abstract class TransactionImportItem with _$TransactionImportItem {
  /// Creates a bulk-import transaction item.
  const factory TransactionImportItem({
    /// Owning ledger identifier (UUID).
    required String ledgerId,

    /// Financial direction of this entry (`expense` or `income`).
    required TransactionType type,

    /// Cash-basis timestamp when money moved into or out of the wallet.
    required DateTime transactedAt,

    /// Accrual-basis timestamp when the underlying activity occurred.
    required DateTime incurredAt,

    /// Source wallet identifier (UUID).
    required String walletId,

    /// Positive transaction amount in minor units of [currencyCode].
    required int amountMinor,

    /// Three-letter ISO 4217 currency code matching the source wallet.
    required String currencyCode,

    /// Positive transaction amount in minor units of the ledger's base currency.
    required int baseAmountMinor,

    /// Category identifier (UUID) belonging to [ledgerId] and matching [type].
    required String categoryId,

    /// Optional short human-readable description of the transaction.
    String? description,

    /// Optional free-form user note.
    String? note,

    /// Optional identifiers of contacts tagged on this transaction.
    @Default(<String>[]) List<String> contactIds,
  }) = _TransactionImportItem;
}
