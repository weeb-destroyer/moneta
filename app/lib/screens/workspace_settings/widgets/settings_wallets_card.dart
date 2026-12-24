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
import 'wallet_delete_dialog.dart';
import 'wallet_form_dialog.dart';

/// Hairline thickness for row dividers.
const _hairlineWidth = 1.0;

/// Single-line cap for wallet titles and balance strings.
const _singleLine = 1;

/// Background opacity applied when a wallet uses a custom hex color.
const _customBadgeBgAlpha = 0.16;

/// Displays active wallets and accounts with interactive create, edit, and delete controls.
class SettingsWalletsCard extends StatelessWidget {
  /// Creates the accounts and wallets settings card.
  const SettingsWalletsCard({super.key});

  /// Opens the create-wallet dialog and dispatches creation when confirmed.
  Future<void> _onCreatePressed(BuildContext context) async {
    final bloc = context.read<WorkspaceSettingsBloc>();
    final result = await showWalletFormDialog(context, mode: WalletFormMode.create);
    if (result != null && !bloc.isClosed) {
      bloc.add(
        WorkspaceSettingsEvent.walletCreated(
          name: result.name,
          type: result.type,
          currencyCode: result.currencyCode,
          openingBalanceMinor: result.openingBalanceMinor,
          includeInTotal: result.includeInTotal,
          icon: result.icon,
          color: result.color,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;

    return BlocSelector<
      WorkspaceSettingsBloc,
      WorkspaceSettingsState,
      ({List<Wallet> wallets, bool isBusy, bool isCreating})
    >(
      selector: (state) => (
        wallets: state.wallets,
        isBusy: state.isLoading,
        isCreating: state.isLoading && state.activeOperation == WorkspaceSettingsOperation.createWallet,
      ),
      builder: (context, view) {
        return SettingsSectionCard(
          icon: LucideIcons.wallet,
          title: l10n.settings_wallets_title,
          subtitle: l10n.settings_wallets_subtitle,
          actionLabel: l10n.settings_wallets_createAction,
          actionKey: Key(AppKeys.workspaceSettings.createWalletButton),
          isActionLoading: view.isCreating,
          onActionPressed: view.isBusy ? null : () => _onCreatePressed(context),
          child: view.wallets.isEmpty
              ? Padding(
                  padding: AppInsets.listRow,
                  child: Text(
                    l10n.settings_wallets_empty,
                    style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var index = 0; index < view.wallets.length; index++) ...[
                      _WalletRow(wallet: view.wallets[index], isBusy: view.isBusy),
                      if (index < view.wallets.length - 1)
                        Divider(height: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
                    ],
                  ],
                ),
        );
      },
    );
  }
}

/// Single wallet row displaying its icon badge, name, type, currency, balances, and edit/delete actions.
class _WalletRow extends StatelessWidget {
  /// Creates a wallet row for [wallet].
  const _WalletRow({required this.wallet, required this.isBusy});

  /// Wallet record rendered by this row.
  final Wallet wallet;

  /// Whether an asynchronous workspace settings operation is currently in progress.
  final bool isBusy;

  /// Opens the edit-wallet dialog and dispatches update when confirmed.
  Future<void> _onEditPressed(BuildContext context) async {
    final bloc = context.read<WorkspaceSettingsBloc>();
    final result = await showWalletFormDialog(context, mode: WalletFormMode.edit, wallet: wallet);
    if (result != null && !bloc.isClosed) {
      bloc.add(
        WorkspaceSettingsEvent.walletUpdated(
          id: wallet.id,
          name: result.name,
          type: result.type,
          currencyCode: result.currencyCode,
          openingBalanceMinor: result.openingBalanceMinor,
          includeInTotal: result.includeInTotal,
          icon: result.icon,
          color: result.color,
        ),
      );
    }
  }

  /// Opens the delete-wallet confirmation dialog and dispatches deletion when confirmed.
  Future<void> _onDeletePressed(BuildContext context) async {
    final bloc = context.read<WorkspaceSettingsBloc>();
    final confirmed = await showDeleteWalletDialog(context, wallet);
    if (confirmed && !bloc.isClosed) {
      bloc.add(WorkspaceSettingsEvent.walletDeleted(wallet.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final (defaultContainer, defaultForeground) = _badgeColors(context, wallet.type);
    final hasCustomColor = wallet.color != null && wallet.color!.trim().isNotEmpty;
    final customColor = hasCustomColor ? resolveOptionalHexColor(wallet.color, fallback: defaultForeground) : null;
    final badgeContainer = customColor != null ? customColor.withValues(alpha: _customBadgeBgAlpha) : defaultContainer;
    final badgeForeground = customColor ?? defaultForeground;
    final currentFormatted = formatMinorCurrency(wallet.currentBalanceMinor, wallet.currencyCode);
    final openingFormatted = formatMinorCurrency(wallet.openingBalanceMinor, wallet.currencyCode);
    final inUse = wallet.transactionCount > 0;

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
            Text('·', style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
            Text(
              l10n.settings_transactionCount(wallet.transactionCount),
              style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
            if (!wallet.includeInTotal) ...[
              Text('·', style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
              Text(
                l10n.settings_wallets_excludedFromTotalBadge,
                style: context.textTheme.labelSmall?.medium.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ],
    );

    final actionButtons = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          key: Key(AppKeys.workspaceSettings.editWalletButton(wallet.id)),
          tooltip: l10n.settings_action_edit,
          onPressed: isBusy ? null : () => _onEditPressed(context),
          icon: const Icon(LucideIcons.pencil, size: AppSize.smallIconSize),
        ),
        IconButton(
          key: Key(AppKeys.workspaceSettings.deleteWalletButton(wallet.id)),
          tooltip: inUse ? l10n.settings_wallets_cannotDeleteInUseTooltip : l10n.settings_action_delete,
          onPressed: (isBusy || inUse) ? null : () => _onDeletePressed(context),
          icon: const Icon(LucideIcons.trash2, size: AppSize.smallIconSize),
        ),
      ],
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
                    actionButtons,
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
              actionButtons,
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
