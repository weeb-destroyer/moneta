import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';

import '../../ledger/models/models.dart';

/// Zero minor-unit amount used as the accumulator baseline.
const _zeroMinor = 0;

/// Opening and closing balance snapshot of a single [Wallet] for a reported calendar month.
class WalletPeriodBalanceRow {
  /// Creates a wallet period balance row.
  const WalletPeriodBalanceRow({
    required this.wallet,
    required this.openingBalanceMinor,
    required this.closingBalanceMinor,
    required this.isIncludedInTotal,
  });

  /// Wallet represented by this row.
  final Wallet wallet;

  /// Wallet balance at the start of the reported period in minor units.
  final int openingBalanceMinor;

  /// Wallet balance at the end of the reported period in minor units.
  final int closingBalanceMinor;

  /// Whether this wallet is currently included in the report's total assets calculation.
  final bool isIncludedInTotal;

  /// Net balance change during the reported period (`closingBalanceMinor - openingBalanceMinor`).
  int get netChangeMinor => closingBalanceMinor - openingBalanceMinor;

  @override
  bool operator ==(Object other) =>
      other is WalletPeriodBalanceRow &&
      other.wallet == wallet &&
      other.openingBalanceMinor == openingBalanceMinor &&
      other.closingBalanceMinor == closingBalanceMinor &&
      other.isIncludedInTotal == isIncludedInTotal;

  @override
  int get hashCode => Object.hash(wallet, openingBalanceMinor, closingBalanceMinor, isIncludedInTotal);
}

/// Aggregated opening and closing total assets for a single ISO 4217 currency code.
class CurrencyAssetSummary {
  /// Creates a currency asset summary.
  const CurrencyAssetSummary({
    required this.currencyCode,
    required this.openingTotalMinor,
    required this.closingTotalMinor,
  });

  /// Uppercase ISO 4217 currency code (for example `VND` or `USD`).
  final String currencyCode;

  /// Sum of opening balances across all included wallets in [currencyCode].
  final int openingTotalMinor;

  /// Sum of closing balances across all included wallets in [currencyCode].
  final int closingTotalMinor;

  /// Net asset change during the reported period (`closingTotalMinor - openingTotalMinor`).
  int get netChangeMinor => closingTotalMinor - openingTotalMinor;

  @override
  bool operator ==(Object other) =>
      other is CurrencyAssetSummary &&
      other.currencyCode == currencyCode &&
      other.openingTotalMinor == openingTotalMinor &&
      other.closingTotalMinor == closingTotalMinor;

  @override
  int get hashCode => Object.hash(currencyCode, openingTotalMinor, closingTotalMinor);
}

/// Computes per-wallet opening/closing balances and total assets for a calendar month.
abstract final class WalletBalanceReport {
  /// Derives each wallet's opening and closing balances for [month] from its synchronized `currentBalanceMinor`
  /// and all [transactionsFromStart] with accrual-basis `incurredAt >= month.startAt`.
  ///
  /// The signed delta rules mirror the database trigger `sync_wallet_balances_on_transaction`:
  /// - `expense`, `lend`, `repayOut`, and `transfer` deduct `amountMinor` from `walletId`.
  /// - `income`, `borrow`, and `repayIn` add `amountMinor` to `walletId`.
  /// - `transfer` adds `destinationAmountMinor` to `destinationWalletId`.
  static List<WalletPeriodBalanceRow> buildRows({
    required List<Wallet> wallets,
    required List<Transaction> transactionsFromStart,
    required LedgerMonth month,
    required Set<String> includedWalletIds,
  }) {
    final periodDeltaByWallet = <String, int>{};
    final afterPeriodDeltaByWallet = <String, int>{};

    for (final tx in transactionsFromStart) {
      final localIncurredAt = tx.incurredAt.toLocal();
      if (localIncurredAt.isBefore(month.startAt)) continue;

      final targetDeltas = localIncurredAt.isBefore(month.endAt) ? periodDeltaByWallet : afterPeriodDeltaByWallet;
      _applyTransactionDelta(targetDeltas, tx);
    }

    return wallets
        .map((wallet) {
          final afterDelta = afterPeriodDeltaByWallet[wallet.id] ?? _zeroMinor;
          final periodDelta = periodDeltaByWallet[wallet.id] ?? _zeroMinor;
          final closingBalanceMinor = wallet.currentBalanceMinor - afterDelta;
          final openingBalanceMinor = closingBalanceMinor - periodDelta;

          return WalletPeriodBalanceRow(
            wallet: wallet,
            openingBalanceMinor: openingBalanceMinor,
            closingBalanceMinor: closingBalanceMinor,
            isIncludedInTotal: includedWalletIds.contains(wallet.id),
          );
        })
        .toList(growable: false);
  }

  /// Summarizes opening and closing total assets grouped by ISO 4217 currency code for included [rows].
  static List<CurrencyAssetSummary> summarizeIncluded(List<WalletPeriodBalanceRow> rows) {
    final openingByCurrency = <String, int>{};
    final closingByCurrency = <String, int>{};

    for (final row in rows) {
      if (!row.isIncludedInTotal) continue;
      final code = row.wallet.currencyCode.toUpperCase();
      openingByCurrency[code] = (openingByCurrency[code] ?? _zeroMinor) + row.openingBalanceMinor;
      closingByCurrency[code] = (closingByCurrency[code] ?? _zeroMinor) + row.closingBalanceMinor;
    }

    return [
      for (final code in openingByCurrency.keys)
        CurrencyAssetSummary(
          currencyCode: code,
          openingTotalMinor: openingByCurrency[code]!,
          closingTotalMinor: closingByCurrency[code]!,
        ),
    ];
  }

  /// Accumulates the wallet balance impact of [tx] into [deltas] keyed by wallet identifier.
  static void _applyTransactionDelta(Map<String, int> deltas, Transaction tx) {
    switch (tx.type) {
      case TransactionType.expense:
      case TransactionType.lend:
      case TransactionType.repayOut:
        deltas[tx.walletId] = (deltas[tx.walletId] ?? _zeroMinor) - tx.amountMinor;
      case TransactionType.income:
      case TransactionType.borrow:
      case TransactionType.repayIn:
        deltas[tx.walletId] = (deltas[tx.walletId] ?? _zeroMinor) + tx.amountMinor;
      case TransactionType.transfer:
        deltas[tx.walletId] = (deltas[tx.walletId] ?? _zeroMinor) - tx.amountMinor;
        final destId = tx.destinationWalletId;
        final destAmount = tx.destinationAmountMinor;
        if (destId != null && destAmount != null) {
          deltas[destId] = (deltas[destId] ?? _zeroMinor) + destAmount;
        }
    }
  }
}
