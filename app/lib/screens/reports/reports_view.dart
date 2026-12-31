import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../base/base.dart';
import '../../di/injection.dart';
import '../../l10n/l10n.dart';
import '../../layout/layout.dart';
import '../../widgets/widgets.dart';
import '../ledger/bloc/ledger_bloc.dart';
import 'bloc/reports_bloc.dart';
import 'widgets/report_header.dart';
import 'widgets/report_total_assets_card.dart';
import 'widgets/report_wallet_balances_card.dart';

/// Financial reports screen displaying per-wallet opening and closing balances and total assets for a selected month.
class ReportsView extends StatelessWidget {
  /// Creates the financial reports screen view.
  const ReportsView({super.key});

  /// Resolves a localized error message for [ReportsBloc] failures, returning `null` for shared network errors.
  String? _errorMessage(BuildContext context, AppError error, ReportsState state) {
    if (error.type == FailureType.network) return null;
    return context.l10n.reports_loadError;
  }

  /// Whether [op] mutates transactions or balances that should trigger a live report refresh.
  bool _shouldRefreshOnLedgerOperation(LedgerOperation? op) => switch (op) {
    LedgerOperation.createTransaction ||
    LedgerOperation.updateTransaction ||
    LedgerOperation.deleteTransaction ||
    LedgerOperation.createSplitExpense ||
    LedgerOperation.updateSplitExpense ||
    LedgerOperation.deleteSplitExpense ||
    LedgerOperation.createLendingDebt => true,
    null ||
    LedgerOperation.load ||
    LedgerOperation.refresh ||
    LedgerOperation.selectLedger ||
    LedgerOperation.changeMonth ||
    LedgerOperation.changeDateBasis ||
    LedgerOperation.searchTransactions ||
    LedgerOperation.filterTransactions ||
    LedgerOperation.createContact ||
    LedgerOperation.loadSplitParticipants => false,
  };

  @override
  Widget build(BuildContext context) {
    final hasLedgerBloc = context.read<LedgerBloc?>() != null;

    Widget content = const _ReportsBody();
    if (hasLedgerBloc) {
      content = BlocListener<LedgerBloc, LedgerState>(
        listenWhen: (previous, current) =>
            previous.isLoading && current.isSuccess && _shouldRefreshOnLedgerOperation(current.activeOperation),
        listener: (context, _) => context.read<ReportsBloc>().add(const ReportsEvent.refreshed()),
        child: content,
      );
    }

    return BlocProvider<ReportsBloc>(
      create: (_) => getIt<ReportsBloc>()..add(const ReportsEvent.started()),
      child: BlocErrorListener<ReportsBloc, ReportsState>(messageBuilder: _errorMessage, child: content),
    );
  }
}

/// Adaptive body of [ReportsView] scoped to narrow BLoC rebuilds.
class _ReportsBody extends StatelessWidget {
  /// Creates the reports screen body.
  const _ReportsBody();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;

    return AppAdaptiveLayout.builder(
      builder: (context, windowSize) {
        final padding = windowSize.isExpanded ? AppInsets.desktopPage : AppInsets.mobilePage;

        return BlocBuilder<ReportsBloc, ReportsState>(
          buildWhen: (previous, current) =>
              previous.status != current.status || previous.wallets.isEmpty != current.wallets.isEmpty,
          builder: (context, state) {
            if ((state.isInitial || state.isLoading) && state.wallets.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.isFailure && state.wallets.isEmpty) {
              return Center(
                child: Padding(
                  padding: padding,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.reports_loadError,
                        textAlign: TextAlign.center,
                        style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                      ),
                      AppGaps.contentBlock,
                      AppButton(
                        label: l10n.common_retry,
                        onPressed: () => context.read<ReportsBloc>().add(const ReportsEvent.retryRequested()),
                      ),
                    ],
                  ),
                ),
              );
            }

            return SingleChildScrollView(
              padding: padding,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: AppContentWidth.reading),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ReportHeader(isCompact: windowSize.isCompact),
                      AppGaps.sections,
                      const ReportTotalAssetsCard(),
                      AppGaps.sections,
                      ReportWalletBalancesCard(isCompact: windowSize.isCompact),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
