import 'package:domain_shared/domain_shared.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../base/base.dart';

part 'wallet.freezed.dart';
part 'wallet_failure.dart';
part 'wallet_repository.dart';

/// A money account or wallet owned by the signed-in user, usable across all ledgers.
@freezed
abstract class Wallet with _$Wallet {
  /// Creates a wallet entity.
  const factory Wallet({
    /// Unique wallet identifier (UUID).
    required String id,

    /// Firebase Auth UID of the wallet owner.
    required String ownerId,

    /// Human-readable wallet name.
    required String name,

    /// Classification of the wallet.
    required WalletType type,

    /// Three-letter ISO 4217 currency code of this wallet.
    required String currencyCode,

    /// Initial balance stored in minor currency units.
    required int openingBalanceMinor,

    /// Current synchronized balance stored in minor currency units.
    required int currentBalanceMinor,

    /// Display ordering within its ledger.
    required int sortOrder,

    /// Whether this wallet is archived and hidden from new entries.
    required bool isArchived,

    /// Whether this wallet's balance is counted toward the total available balance on the Home screen.
    @Default(true) bool includeInTotal,

    /// Timestamp when the wallet was created.
    required DateTime createdAt,

    /// Timestamp when the wallet was last updated.
    required DateTime updatedAt,

    /// Optional UI icon token.
    String? icon,

    /// Optional hex display color.
    String? color,

    /// Total number of transactions referencing this wallet as source or destination.
    @Default(0) int transactionCount,
  }) = _Wallet;
}
