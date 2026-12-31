import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../../../models/models.dart';
import '../../../widgets/widgets.dart';
import '../../ledger/bloc/ledger_bloc.dart';
import '../bloc/home_bloc.dart';
import 'expense_category_donut_card.dart';
import 'monthly_cash_flow_bar_card.dart';

/// Hairline thickness for card borders and row dividers.
const _hairlineWidth = 1.0;

/// Single-line cap for wallet names and formatted amounts.
const _singleLine = 1;

/// Threshold separating negative balances from non-negative balances.
const _zeroMinor = 0;

/// Minimum number of currencies requiring a multi-currency total layout.
const _singleCurrencyCount = 1;

/// Separator placed between inline metadata items.
const _metadataSeparator = '·';

/// Home overview dashboard displaying the user's total available balance and per-wallet breakdown.
class HomeOverviewView extends StatefulWidget {
  /// Creates the home overview dashboard view.
  const HomeOverviewView({super.key});

  @override
  State<HomeOverviewView> createState() => _HomeOverviewViewState();
}

/// State triggering initial load or wallet refresh when [HomeOverviewView] enters the tree.
class _HomeOverviewViewState extends State<HomeOverviewView> {
  @override
  void initState() {
    super.initState();
    final bloc = context.read<LedgerBloc>();
    if (bloc.state.isInitial) {
      bloc.add(const LedgerEvent.started());
    } else if (!bloc.state.isLoading) {
      bloc.add(const LedgerEvent.refreshed());
      bloc.add(const LedgerEvent.recentTransactionsRequested());
    }
  }

  /// Whether [op] updates the ledger scope or transactions that feed the 6-month bar chart.
  bool _shouldRefreshRecentTransactions(LedgerOperation? op) => switch (op) {
    LedgerOperation.load ||
    LedgerOperation.refresh ||
    LedgerOperation.selectLedger ||
    LedgerOperation.changeDateBasis ||
    LedgerOperation.createTransaction ||
    LedgerOperation.updateTransaction ||
    LedgerOperation.deleteTransaction ||
    LedgerOperation.createSplitExpense ||
    LedgerOperation.updateSplitExpense ||
    LedgerOperation.deleteSplitExpense ||
    LedgerOperation.createLendingDebt => true,
    null ||
    LedgerOperation.changeMonth ||
    LedgerOperation.searchTransactions ||
    LedgerOperation.filterTransactions ||
    LedgerOperation.createContact ||
    LedgerOperation.loadSplitParticipants => false,
  };

  @override
  Widget build(BuildContext context) {
    return AppAdaptiveLayout.builder(
      builder: (context, windowSize) {
        final padding = windowSize.isExpanded ? AppInsets.desktopPage : AppInsets.mobilePage;

        return BlocListener<LedgerBloc, LedgerState>(
          listenWhen: (previous, current) =>
              previous.isLoading && current.isSuccess && _shouldRefreshRecentTransactions(current.activeOperation),
          listener: (context, _) => context.read<LedgerBloc>().add(const LedgerEvent.recentTransactionsRequested()),
          child: BlocBuilder<LedgerBloc, LedgerState>(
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
                          context.l10n.home_overview_loadError,
                          textAlign: TextAlign.center,
                          style: context.textTheme.bodyMedium?.copyWith(color: context.colorScheme.onSurfaceVariant),
                        ),
                        AppGaps.contentBlock,
                        AppButton(
                          label: context.l10n.common_retry,
                          onPressed: () => context.read<LedgerBloc>().add(const LedgerEvent.retryRequested()),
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
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _TotalBalanceCard(),
                        AppGaps.sections,
                        ExpenseCategoryDonutCard(),
                        AppGaps.sections,
                        MonthlyCashFlowBarCard(),
                        AppGaps.sections,
                        _OverviewWalletsCard(),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

/// Prominent summary card displaying the combined balance of all wallets included in the total.
class _TotalBalanceCard extends StatelessWidget {
  /// Creates the total available balance card.
  const _TotalBalanceCard();

  /// Computes total current balance in minor units grouped by ISO 4217 currency code for included wallets.
  Map<String, int> _totalsByCurrency(List<Wallet> includedWallets) {
    final totals = <String, int>{};
    for (final wallet in includedWallets) {
      final code = wallet.currencyCode.toUpperCase();
      totals[code] = (totals[code] ?? _zeroMinor) + wallet.currentBalanceMinor;
    }
    return totals;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final financial = context.financialColors;
    final l10n = context.l10n;

    return BlocSelector<LedgerBloc, LedgerState, ({List<Wallet> wallets, bool isLoading})>(
      selector: (state) => (wallets: state.wallets, isLoading: state.isLoading),
      builder: (context, view) {
        final includedWallets = view.wallets.where((wallet) => wallet.includeInTotal).toList(growable: false);
        final excludedCount = view.wallets.length - includedWallets.length;
        final totals = _totalsByCurrency(includedWallets);

        return Card(
          key: Key(AppKeys.home.overviewTotalBalanceCard),
          color: colors.surfaceContainerLowest,
          shape: RoundedRectangleBorder(
            borderRadius: AppCorner.panel,
            side: BorderSide(color: colors.outlineVariant, width: _hairlineWidth),
          ),
          child: Padding(
            padding: AppInsets.featureCard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    SizedBox.square(
                      dimension: AppSize.smallThumbnailSize,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: colors.primaryContainer, borderRadius: AppCorner.badge),
                        child: Icon(LucideIcons.wallet, size: AppSize.navIconSize, color: colors.onPrimaryContainer),
                      ),
                    ),
                    AppGaps.inlineControl,
                    Expanded(
                      child: Text(
                        l10n.home_overview_totalBalanceTitle,
                        maxLines: _singleLine,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleMedium?.semiBold.copyWith(color: colors.onSurface),
                      ),
                    ),
                    if (view.isLoading) const AppProgressIndicator(),
                  ],
                ),
                AppGaps.contentBlock,
                if (totals.isEmpty)
                  Text(
                    l10n.home_overview_noIncludedWallets,
                    style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  )
                else if (totals.length == _singleCurrencyCount)
                  Text(
                    formatMinorCurrency(totals.values.first, totals.keys.first),
                    style: context.textTheme.headlineMedium?.bold.mono.copyWith(
                      color: totals.values.first < _zeroMinor ? financial.negative : colors.onSurface,
                    ),
                  )
                else
                  Wrap(
                    spacing: AppGapSize.sectionGrid,
                    runSpacing: AppGapSize.formField,
                    children: [
                      for (final entry in totals.entries)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              entry.key,
                              style: context.textTheme.labelSmall?.medium.copyWith(color: colors.onSurfaceVariant),
                            ),
                            AppGaps.textPair,
                            Text(
                              formatMinorCurrency(entry.value, entry.key),
                              style: context.textTheme.headlineSmall?.bold.mono.copyWith(
                                color: entry.value < _zeroMinor ? financial.negative : colors.onSurface,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                AppGaps.formField,
                Wrap(
                  spacing: AppGapSize.inlineItems,
                  runSpacing: AppGapSize.textPair,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      l10n.home_overview_includedWalletCount(includedWallets.length),
                      style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    if (excludedCount > _zeroMinor) ...[
                      Text(_metadataSeparator, style: context.textTheme.bodySmall?.copyWith(color: colors.outline)),
                      Text(
                        l10n.home_overview_excludedWalletCount(excludedCount),
                        style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Card listing all active wallets with their current balances and inclusion status.
class _OverviewWalletsCard extends StatelessWidget {
  /// Creates the overview wallets breakdown card.
  const _OverviewWalletsCard();

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;

    return Card(
      color: colors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: AppCorner.panel,
        side: BorderSide(color: colors.outlineVariant, width: _hairlineWidth),
      ),
      child: Padding(
        padding: AppInsets.featureCard,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppGapSize.inlineControl,
              runSpacing: AppGapSize.inlineItems,
              children: [
                Text(
                  l10n.home_overview_walletsTitle,
                  style: context.textTheme.titleMedium?.semiBold.copyWith(color: colors.onSurface),
                ),
                AppButton(
                  key: Key(AppKeys.home.overviewManageWalletsButton),
                  variant: AppButtonVariant.tertiary,
                  size: AppButtonSize.small,
                  label: l10n.home_overview_manageWallets,
                  onPressed: () => context.read<HomeBloc>().add(const HomeEvent.sectionSelected(HomeSection.settings)),
                ),
              ],
            ),
            AppGaps.contentBlock,
            Divider(height: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
            BlocSelector<LedgerBloc, LedgerState, List<Wallet>>(
              selector: (state) => state.wallets,
              builder: (context, wallets) {
                if (wallets.isEmpty) {
                  return Padding(
                    padding: AppInsets.listRow,
                    child: Text(
                      l10n.home_overview_emptyWallets,
                      style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var index = 0; index < wallets.length; index++) ...[
                      _OverviewWalletRow(wallet: wallets[index]),
                      if (index < wallets.length - 1)
                        Divider(height: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Single wallet balance row displayed inside [_OverviewWalletsCard].
class _OverviewWalletRow extends StatelessWidget {
  /// Creates an overview wallet row for [wallet].
  const _OverviewWalletRow({required this.wallet});

  /// Wallet rendered by this row.
  final Wallet wallet;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final financial = context.financialColors;
    final l10n = context.l10n;
    final (badgeContainer, badgeForeground) = _badgeColors(context, wallet.type);
    final balanceText = formatMinorCurrency(wallet.currentBalanceMinor, wallet.currencyCode);
    final balanceColor = !wallet.includeInTotal
        ? colors.onSurfaceVariant
        : wallet.currentBalanceMinor < _zeroMinor
        ? financial.negative
        : colors.onSurface;

    return Padding(
      key: Key(AppKeys.home.overviewWalletRow(wallet.id)),
      padding: AppInsets.listRow,
      child: Row(
        children: [
          SizedBox.square(
            dimension: AppSize.smallThumbnailSize,
            child: DecoratedBox(
              decoration: BoxDecoration(color: badgeContainer, borderRadius: AppCorner.badge),
              child: Icon(_iconForWallet(wallet), size: AppSize.navIconSize, color: badgeForeground),
            ),
          ),
          AppGaps.inlineControl,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  wallet.name,
                  maxLines: _singleLine,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleSmall?.semiBold.copyWith(color: colors.onSurface),
                ),
                AppGaps.textPair,
                Wrap(
                  spacing: AppGapSize.textPair,
                  runSpacing: AppGapSize.textPair,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      l10n.walletTypeLabel(wallet.type),
                      style: context.textTheme.labelMedium?.semiBold.copyWith(color: badgeForeground),
                    ),
                    Text(
                      _metadataSeparator,
                      style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    Text(
                      wallet.currencyCode,
                      style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    if (!wallet.includeInTotal) ...[
                      Text(
                        _metadataSeparator,
                        style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                      Text(
                        l10n.settings_wallets_excludedFromTotalBadge,
                        style: context.textTheme.labelSmall?.medium.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          AppGaps.inlineControl,
          Text(
            balanceText,
            maxLines: _singleLine,
            style: context.textTheme.titleSmall?.semiBold.mono.copyWith(color: balanceColor),
          ),
        ],
      ),
    );
  }

  /// Resolves semantic container and foreground colors for [type].
  (Color, Color) _badgeColors(BuildContext context, WalletType type) {
    final colors = context.colorScheme;
    final financial = context.financialColors;
    return switch (type) {
      WalletType.cash => (financial.warningContainer, financial.warning),
      WalletType.bank => (colors.tertiaryContainer, colors.tertiary),
      WalletType.eWallet => (colors.primaryContainer, colors.primary),
      WalletType.creditCard => (financial.negativeContainer, financial.negative),
      WalletType.savings => (financial.positiveContainer, financial.positive),
    };
  }

  /// Resolves a Lucide icon for [wallet] based on its optional icon token and type.
  IconData _iconForWallet(Wallet wallet) {
    return switch (wallet.icon) {
      'banknote' => LucideIcons.banknote,
      'landmark' => LucideIcons.landmark,
      'credit-card' => LucideIcons.creditCard,
      'piggy-bank' => LucideIcons.piggyBank,
      'smartphone' => LucideIcons.smartphone,
      'wallet' => LucideIcons.wallet,
      _ => switch (wallet.type) {
        WalletType.cash => LucideIcons.wallet,
        WalletType.bank => LucideIcons.landmark,
        WalletType.eWallet => LucideIcons.smartphone,
        WalletType.creditCard => LucideIcons.creditCard,
        WalletType.savings => LucideIcons.piggyBank,
      },
    };
  }
}
