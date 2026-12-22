part of 'debt.dart';

/// Domain contract for reading and managing tracked debts and their settlements.
abstract class DebtRepository extends BaseRepository<DebtFailure> {
  /// Returns all debts owned by the signed-in user along with nested settlements.
  TaskEither<DebtFailure, List<Debt>> getAll();

  /// Creates a new debt and optionally records its originating `lend`/`borrow` transaction atomically.
  TaskEither<DebtFailure, Debt> create({
    required String contactId,
    required DebtDirection direction,
    required String title,
    required String currencyCode,
    required int principalMinor,
    required DateTime issuedAt,
    DateTime? dueAt,
    String? note,
    bool recordTransaction = false,
    String? ledgerId,
    String? walletId,
    double exchangeRate = 1.0,
    int? baseAmountMinor,
  });

  /// Updates editable metadata ([title], [dueAt], [note]) for an existing debt.
  TaskEither<DebtFailure, Debt> update({required String id, required String title, DateTime? dueAt, String? note});

  /// Records a repayment or collection against [debtId] atomically and returns the updated debt.
  TaskEither<DebtFailure, Debt> recordSettlement({
    required String debtId,
    required int principalMinor,
    int interestMinor = 0,
    required DateTime settledAt,
    String? note,
    bool recordTransaction = false,
    String? ledgerId,
    String? walletId,
    String? interestCategoryId,
    double exchangeRate = 1.0,
    int? basePrincipalMinor,
    int? baseInterestMinor,
  });

  /// Deletes a single settlement and atomically reverses its balance and transaction impact.
  TaskEither<DebtFailure, Unit> deleteSettlement(String settlementId);

  /// Deletes a debt along with its settlements and linked transactions atomically.
  TaskEither<DebtFailure, Unit> delete(String id);
}
