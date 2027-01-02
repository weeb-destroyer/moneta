import 'package:domain_shared/domain_shared.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../base/base.dart';

part 'transaction.freezed.dart';
part 'transaction_failure.dart';
part 'transaction_import.dart';
part 'transaction_repository.dart';
part 'transaction_split.dart';

/// A single expense, income, or transfer entry recorded inside a ledger.
@freezed
abstract class Transaction with _$Transaction {
  /// Creates a transaction entity.
  const factory Transaction({
    /// Unique transaction identifier (UUID).
    required String id,

    /// Owning ledger identifier (UUID).
    required String ledgerId,

    /// Financial direction of this entry (`expense`, `income`, or `transfer`).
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

    /// Snapshot exchange rate from [currencyCode] to the ledger's base currency.
    required double exchangeRate,

    /// Positive transaction amount converted to minor units of the ledger's base currency.
    required int baseAmountMinor,

    /// Firebase Auth UID of the user who created this transaction.
    required String createdBy,

    /// Timestamp when the record was inserted.
    required DateTime createdAt,

    /// Timestamp when the record was last updated.
    required DateTime updatedAt,

    /// Category identifier for `expense` and `income` transactions (`null` for `transfer`).
    String? categoryId,

    /// Destination wallet identifier for `transfer` transactions (`null` for `expense` and `income`).
    String? destinationWalletId,

    /// Positive received amount in minor units of [destinationCurrencyCode] for `transfer` transactions.
    int? destinationAmountMinor,

    /// Three-letter ISO 4217 currency code of the destination wallet for `transfer` transactions.
    String? destinationCurrencyCode,

    /// Optional short human-readable description of the transaction.
    String? description,

    /// Optional free-form user note.
    String? note,

    /// Optional grouping identifier linking related entries (such as principal and interest repayments).
    String? groupId,

    /// Optional identifiers of contacts tagged on this `expense` or `income` transaction.
    @Default(<String>[]) List<String> contactIds,

    /// Optional counterparty contact identifier when this transaction originates or settles a debt.
    String? debtContactId,

    /// Optional counterparty contact display name when this transaction originates or settles a debt.
    String? debtContactName,

    /// Optional scheduled reminder date attached to this `expense` transaction.
    DateTime? reminderAt,

    /// Optional title of the scheduled reminder attached to this `expense` transaction.
    String? reminderTitle,

    /// Optional status of the scheduled reminder attached to this `expense` transaction.
    ReminderStatus? reminderStatus,
  }) = _Transaction;
}
