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
import '../../home/bloc/home_bloc.dart';
import '../bloc/reports_bloc.dart';
import '../models/models.dart';

/// Hairline border and divider width.
const _hairlineWidth = 1.0;

/// Single-line cap for wallet names and amounts.
const _singleLine = 1;

/// Threshold separating negative, zero, and positive minor-unit amounts.
const _zeroMinor = 0;

/// Separator placed between inline wallet metadata tokens.
const _metadataSeparator = '·';

/// Flex weight for the wallet identity column in wide table layouts.
const _walletColumnFlex = 3;

/// Flex weight for monetary columns in wide table layouts.
const _amountColumnFlex = 2;

/// Fixed width for the trailing inclusion switch column in wide table layouts.
const _toggleColumnWidth = 96.0;

/// Card listing every active wallet with its opening balance, closing balance, net change, and total-assets toggle.
class ReportWalletBalancesCard extends StatelessWidget {
  /// Creates the wallet balances card.
  const ReportWalletBalancesCard({required this.isCompact, super.key});

  /// Whether the layout is compact and should use stacked wallet rows instead of aligned columns.
  final bool isCompact;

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
            Text(
              l10n.reports_walletsTitle,
              style: context.textTheme.titleMedium?.semiBold.copyWith(color: colors.onSurface),
            ),
            AppGaps.textPair,
            Text(
              l10n.reports_walletsSubtitle,
              style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
            AppGaps.contentBlock,
            Divider(height: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
            BlocSelector<ReportsBloc, ReportsState, List<WalletPeriodBalanceRow>>(
              selector: (state) => state.walletRows,
              builder: (context, rows) {
                if (rows.isEmpty) {
                  return Padding(
                    padding: AppInsets.listRow,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.reports_emptyWallets,
                          style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                        ),
                        AppGaps.items,
                        AppButton(
                          key: Key(AppKeys.reports.manageWalletsButton),
                          variant: AppButtonVariant.tonal,
                          size: AppButtonSize.small,
                          label: l10n.home_overview_manageWallets,
                          onPressed: () =>
                              context.read<HomeBloc>().add(const HomeEvent.sectionSelected(HomeSection.settings)),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!isCompact) ...[
                      const _WalletBalanceTableHeader(),
                      Divider(height: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
                    ],
                    for (var index = 0; index < rows.length; index++) ...[
                      _WalletBalanceRow(row: rows[index], isCompact: isCompact),
                      if (index < rows.length - 1)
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

/// Column header row displayed above wallet rows on medium and expanded viewports.
class _WalletBalanceTableHeader extends StatelessWidget {
  /// Creates the wallet balance table header.
  const _WalletBalanceTableHeader();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final headerStyle = context.textTheme.labelMedium?.semiBold.copyWith(color: context.colorScheme.onSurfaceVariant);

    return Padding(
      padding: AppInsets.compactDivider,
      child: Row(
        children: [
          Expanded(
            flex: _walletColumnFlex,
            child: Text(l10n.reports_walletColumn, style: headerStyle),
          ),
          AppGaps.inlineItems,
          Expanded(
            flex: _amountColumnFlex,
            child: Text(l10n.reports_openingBalance, textAlign: TextAlign.end, style: headerStyle),
          ),
          AppGaps.inlineItems,
          Expanded(
            flex: _amountColumnFlex,
            child: Text(l10n.reports_closingBalance, textAlign: TextAlign.end, style: headerStyle),
          ),
          AppGaps.inlineItems,
          Expanded(
            flex: _amountColumnFlex,
            child: Text(l10n.reports_netChange, textAlign: TextAlign.end, style: headerStyle),
          ),
          AppGaps.inlineItems,
          SizedBox(
            width: _toggleColumnWidth,
            child: Text(l10n.reports_includeInTotalColumn, textAlign: TextAlign.end, style: headerStyle),
          ),
        ],
      ),
    );
  }
}

/// Single wallet row displaying identity, opening balance, closing balance, net change, and inclusion switch.
class _WalletBalanceRow extends StatelessWidget {
  /// Creates a wallet balance row for [row].
  const _WalletBalanceRow({required this.row, required this.isCompact});

  /// Period balance snapshot for this wallet.
  final WalletPeriodBalanceRow row;

  /// Whether to render a compact stacked mobile layout.
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final financial = context.financialColors;
    final l10n = context.l10n;
    final wallet = row.wallet;
    final (badgeContainer, badgeForeground) = _badgeColors(context, wallet.type);

    final openingText = formatMinorCurrency(row.openingBalanceMinor, wallet.currencyCode);
    final closingText = formatMinorCurrency(row.closingBalanceMinor, wallet.currencyCode);
    final changePrefix = row.netChangeMinor > _zeroMinor ? '+' : '';
    final changeText = '$changePrefix${formatMinorCurrency(row.netChangeMinor, wallet.currencyCode)}';

    final openingColor = !row.isIncludedInTotal
        ? colors.onSurfaceVariant
        : row.openingBalanceMinor < _zeroMinor
        ? financial.negative
        : colors.onSurface;
    final closingColor = !row.isIncludedInTotal
        ? colors.onSurfaceVariant
        : row.closingBalanceMinor < _zeroMinor
        ? financial.negative
        : colors.onSurface;
    final changeColor = !row.isIncludedInTotal
        ? colors.onSurfaceVariant
        : row.netChangeMinor > _zeroMinor
        ? financial.positive
        : row.netChangeMinor < _zeroMinor
        ? financial.negative
        : colors.onSurfaceVariant;

    final identity = Row(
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
                style: context.textTheme.titleSmall?.semiBold.copyWith(
                  color: row.isIncludedInTotal ? colors.onSurface : colors.onSurfaceVariant,
                ),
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
                  if (!row.isIncludedInTotal) ...[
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
      ],
    );

    final includeSwitch = Tooltip(
      message: l10n.reports_walletToggleTooltip(wallet.name),
      child: Switch(
        key: Key(AppKeys.reports.walletIncludeSwitch(wallet.id)),
        value: row.isIncludedInTotal,
        onChanged: (_) => context.read<ReportsBloc>().add(ReportsEvent.walletInclusionToggled(wallet.id)),
      ),
    );

    if (isCompact) {
      return Padding(
        key: Key(AppKeys.reports.walletRow(wallet.id)),
        padding: AppInsets.listRow,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(child: identity),
                AppGaps.inlineItems,
                includeSwitch,
              ],
            ),
            AppGaps.formField,
            Wrap(
              spacing: AppGapSize.contentGroup,
              runSpacing: AppGapSize.inlineItems,
              children: [
                _CompactWalletMetric(label: l10n.reports_openingBalance, value: openingText, color: openingColor),
                _CompactWalletMetric(
                  label: l10n.reports_closingBalance,
                  value: closingText,
                  color: closingColor,
                  emphasize: true,
                ),
                _CompactWalletMetric(label: l10n.reports_netChange, value: changeText, color: changeColor),
              ],
            ),
          ],
        ),
      );
    }

    return Padding(
      key: Key(AppKeys.reports.walletRow(wallet.id)),
      padding: AppInsets.listRow,
      child: Row(
        children: [
          Expanded(flex: _walletColumnFlex, child: identity),
          AppGaps.inlineItems,
          Expanded(
            flex: _amountColumnFlex,
            child: Text(
              openingText,
              maxLines: _singleLine,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: context.textTheme.bodyMedium?.mono.copyWith(color: openingColor),
            ),
          ),
          AppGaps.inlineItems,
          Expanded(
            flex: _amountColumnFlex,
            child: Text(
              closingText,
              maxLines: _singleLine,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: context.textTheme.titleSmall?.semiBold.mono.copyWith(color: closingColor),
            ),
          ),
          AppGaps.inlineItems,
          Expanded(
            flex: _amountColumnFlex,
            child: Text(
              changeText,
              maxLines: _singleLine,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: context.textTheme.bodyMedium?.medium.mono.copyWith(color: changeColor),
            ),
          ),
          AppGaps.inlineItems,
          SizedBox(
            width: _toggleColumnWidth,
            child: Align(alignment: Alignment.centerRight, child: includeSwitch),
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

/// Compact labeled monetary metric used inside mobile wallet rows.
class _CompactWalletMetric extends StatelessWidget {
  /// Creates a compact wallet metric.
  const _CompactWalletMetric({required this.label, required this.value, required this.color, this.emphasize = false});

  /// Metric label.
  final String label;

  /// Formatted monetary value.
  final String value;

  /// Text color applied to [value].
  final Color color;

  /// Whether to emphasize [value] with semi-bold styling.
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final valueStyle = emphasize
        ? context.textTheme.titleSmall?.semiBold.mono.copyWith(color: color)
        : context.textTheme.bodyMedium?.mono.copyWith(color: color);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: context.textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant)),
        AppGaps.textPair,
        Text(value, style: valueStyle),
      ],
    );
  }
}
