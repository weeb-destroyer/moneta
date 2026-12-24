part of 'transaction.dart';

/// A single counterparty share attached to a split-bill expense transaction.
@freezed
abstract class SplitExpenseParticipant with _$SplitExpenseParticipant {
  /// Creates a split expense participant entity.
  const factory SplitExpenseParticipant({
    /// Identifier of the linked receivable [Debt].
    required String debtId,

    /// Counterparty contact identifier (UUID).
    required String contactId,

    /// Current display name of the counterparty contact.
    required String contactName,

    /// Identifier of the linked `lend` [Transaction].
    required String transactionId,

    /// Positive principal share amount in minor units.
    required int amountMinor,

    /// Remaining unpaid principal in minor units.
    required int remainingMinor,

    /// Whether the linked receivable debt already has one or more recorded settlements.
    required bool hasSettlements,
  }) = _SplitExpenseParticipant;
}

/// Input share payload describing one participant's portion when creating or updating a split expense.
@freezed
abstract class SplitExpenseShareInput with _$SplitExpenseShareInput {
  /// Creates a split expense share input.
  const factory SplitExpenseShareInput({
    /// Counterparty contact identifier (UUID).
    required String contactId,

    /// Positive share amount in minor units of the source wallet's currency.
    required int amountMinor,

    /// Positive share amount converted to minor units of the ledger's base currency.
    required int baseAmountMinor,
  }) = _SplitExpenseShareInput;
}
