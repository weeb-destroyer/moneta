import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../../../widgets/widgets.dart';
import '../bloc/workspace_settings_bloc.dart';
import '../models/models.dart';
import 'settings_section_card.dart';

/// Hairline thickness for row dividers.
const _hairlineWidth = 1.0;

/// Single-line cap for wallet titles and balance strings.
const _singleLine = 1;

/// Displays active wallets and accounts with their balances and non-interactive edit/add controls.
class SettingsWalletsCard extends StatelessWidget {
  /// Creates the accounts and wallets settings card.
  const SettingsWalletsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;

    return SettingsSectionCard(
      icon: LucideIcons.wallet,
      title: l10n.settings_wallets_title,
      subtitle: l10n.settings_wallets_subtitle,
      actionLabel: l10n.settings_wallets_createAction,
      actionKey: Key(AppKeys.workspaceSettings.createWalletButton),
      child: BlocSelector<WorkspaceSettingsBloc, WorkspaceSettingsState, List<Wallet>>(
        selector: (state) => state.wallets,
        builder: (context, wallets) {
          if (wallets.isEmpty) {
            return Padding(
              padding: AppInsets.listRow,
              child: Text(
                l10n.settings_wallets_empty,
                style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var index = 0; index < wallets.length; index++) ...[
                _WalletRow(wallet: wallets[index]),
                if (index < wallets.length - 1)
                  Divider(height: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Single wallet row displaying its icon badge, name, type, currency, balances, and disabled edit icon.
class _WalletRow extends StatelessWidget {
  /// Creates a wallet row for [wallet].
  const _WalletRow({required this.wallet});

  /// Wallet record rendered by this row.
  final Wallet wallet;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final (badgeContainer, badgeForeground) = _badgeColors(context, wallet.type);
    final currentFormatted = formatMinorCurrency(wallet.currentBalanceMinor, wallet.currencyCode);
    final openingFormatted = formatMinorCurrency(wallet.openingBalanceMinor, wallet.currencyCode);

    final leadingBadge = SizedBox.square(
      dimension: AppSize.smallThumbnailSize,
      child: DecoratedBox(
        decoration: BoxDecoration(color: badgeContainer, borderRadius: AppCorner.badge),
        child: Icon(_iconForWallet(wallet), size: AppSize.navIconSize, color: badgeForeground),
      ),
    );

    final walletInfo = Column(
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
            Text('·', style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
            Text(wallet.currencyCode, style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
          ],
        ),
      ],
    );

    final editButton = IconButton(
      tooltip: l10n.settings_action_edit,
      onPressed: null,
      icon: const Icon(LucideIcons.pencil, size: AppSize.smallIconSize),
    );

    return Padding(
      padding: AppInsets.listRow,
      child: AppAdaptiveLayout.builder(
        builder: (context, windowSize) {
          if (windowSize.isCompact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    leadingBadge,
                    AppGaps.inlineControl,
                    Expanded(child: walletInfo),
                    editButton,
                  ],
                ),
                AppGaps.items,
                Text(
                  currentFormatted,
                  maxLines: _singleLine,
                  style: context.textTheme.titleSmall?.semiBold.mono.copyWith(color: colors.onSurface),
                ),
                AppGaps.textPair,
                Text(
                  l10n.settings_wallets_openingBalance(openingFormatted),
                  style: context.textTheme.labelSmall?.mono.copyWith(color: colors.onSurfaceVariant),
                ),
              ],
            );
          }

          return Row(
            children: [
              leadingBadge,
              AppGaps.inlineControl,
              Expanded(child: walletInfo),
              AppGaps.inlineControl,
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    currentFormatted,
                    maxLines: _singleLine,
                    style: context.textTheme.titleSmall?.semiBold.mono.copyWith(color: colors.onSurface),
                  ),
                  AppGaps.textPair,
                  Text(
                    l10n.settings_wallets_openingBalance(openingFormatted),
                    maxLines: _singleLine,
                    style: context.textTheme.labelSmall?.mono.copyWith(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
              AppGaps.inlineItems,
              editButton,
            ],
          );
        },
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
