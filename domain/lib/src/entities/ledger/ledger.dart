import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../base/base.dart';

part 'ledger.freezed.dart';
part 'ledger_failure.dart';
part 'ledger_repository.dart';

/// A personal accounting ledger owned by the signed-in user.
@freezed
abstract class Ledger with _$Ledger {
  /// Creates a ledger entity.
  const factory Ledger({
    /// Unique ledger identifier (UUID).
    required String id,

    /// Owner's Firebase Auth UID.
    required String ownerId,

    /// Human-readable ledger name.
    required String name,

    /// Three-letter ISO 4217 base currency code used for reporting.
    required String baseCurrencyCode,

    /// Timestamp when the ledger was created.
    required DateTime createdAt,

    /// Timestamp when the ledger was last updated.
    required DateTime updatedAt,

    /// Total number of transactions recorded in this ledger.
    @Default(0) int transactionCount,

    /// Total number of active categories belonging to this ledger.
    @Default(0) int categoryCount,
  }) = _Ledger;
}
