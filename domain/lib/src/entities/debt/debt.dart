import 'package:domain_shared/domain_shared.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../base/base.dart';

part 'debt.freezed.dart';
part 'debt_failure.dart';
part 'debt_repository.dart';

/// A single principal repayment or collection recorded against a [Debt].
@freezed
abstract class DebtSettlement with _$DebtSettlement {
  /// Creates a debt settlement entity.
  const factory DebtSettlement({
    /// Unique settlement identifier (UUID).
    required String id,

    /// Owning debt identifier (UUID).
    required String debtId,

    /// Positive principal amount settled in minor units of the debt's currency.
    required int principalMinor,

    /// Non-negative optional interest amount paid or received in minor units.
    required int interestMinor,

    /// Timestamp when the settlement occurred.
    required DateTime settledAt,

    /// Creation timestamp.
    required DateTime createdAt,

    /// Linked principal cash-flow transaction (`repay_in` / `repay_out`), if wallet-tracked.
    String? transactionId,

    /// Linked interest transaction (`income` / `expense`), if recorded.
    String? interestTransactionId,

    /// Optional free-form note.
    String? note,
  }) = _DebtSettlement;
}

/// A tracked receivable (money lent) or payable (money borrowed) obligation owned by the user.
@freezed
abstract class Debt with _$Debt {
  /// Creates a debt entity.
  const factory Debt({
    /// Unique debt identifier (UUID).
    required String id,

    /// Firebase Auth UID of the owning user.
    required String ownerId,

    /// Linked counterparty contact identifier (UUID).
    required String contactId,

    /// Whether this debt is receivable (lent) or payable (borrowed).
    required DebtDirection direction,

    /// Human-readable short title describing the debt.
    required String title,

    /// Three-letter ISO 4217 currency code.
    required String currencyCode,

    /// Original positive principal amount in minor units.
    required int principalMinor,

    /// Remaining unpaid principal amount in minor units (`0 <= remainingMinor <= principalMinor`).
    required int remainingMinor,

    /// Timestamp when the debt originated.
    required DateTime issuedAt,

    /// Lifecycle status derived from [remainingMinor] and [principalMinor].
    required DebtStatus status,

    /// Creation timestamp.
    required DateTime createdAt,

    /// Last update timestamp.
    required DateTime updatedAt,

    /// Optional expected due date.
    DateTime? dueAt,

    /// Optional linked origination transaction (`lend` / `borrow`), `null` for legacy debts.
    String? originTransactionId,

    /// Ledger identifier of the linked origination transaction, when available.
    String? originLedgerId,

    /// Wallet identifier of the linked origination transaction, when available.
    String? originWalletId,

    /// Optional free-form note.
    String? note,

    /// Recorded settlements ordered newest first.
    @Default(<DebtSettlement>[]) List<DebtSettlement> settlements,
  }) = _Debt;
}
