import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../bloc/workspace_settings_bloc.dart';
import 'settings_section_card.dart';

/// Hairline thickness for row dividers.
const _hairlineWidth = 1.0;

/// Single-line cap for ledger titles.
const _singleLine = 1;

/// Displays the signed-in user's ledgers with non-interactive create, edit, and delete controls.
class SettingsLedgersCard extends StatelessWidget {
  /// Creates the ledgers settings card.
  const SettingsLedgersCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;

    return SettingsSectionCard(
      icon: LucideIcons.bookOpen,
      title: l10n.settings_ledgers_title,
      subtitle: l10n.settings_ledgers_subtitle,
      actionLabel: l10n.settings_ledgers_createAction,
      actionKey: Key(AppKeys.workspaceSettings.createLedgerButton),
      child: BlocSelector<WorkspaceSettingsBloc, WorkspaceSettingsState, List<Ledger>>(
        selector: (state) => state.ledgers,
        builder: (context, ledgers) {
          if (ledgers.isEmpty) {
            return Padding(
              padding: AppInsets.listRow,
              child: Text(
                l10n.settings_ledgers_empty,
                style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var index = 0; index < ledgers.length; index++) ...[
                _LedgerRow(ledger: ledgers[index]),
                if (index < ledgers.length - 1)
                  Divider(height: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Single ledger row showing its name, base currency, transaction count, and disabled actions.
class _LedgerRow extends StatelessWidget {
  /// Creates a row for [ledger].
  const _LedgerRow({required this.ledger});

  /// Ledger record displayed by this row.
  final Ledger ledger;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;

    return Padding(
      padding: AppInsets.listRow,
      child: Row(
        children: [
          Icon(LucideIcons.bookOpen, size: AppSize.navIconSize, color: colors.primary),
          AppGaps.inlineControl,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  ledger.name,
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
                      ledger.baseCurrencyCode,
                      style: context.textTheme.labelMedium?.semiBold.copyWith(color: colors.primary),
                    ),
                    Text('·', style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                    Text(
                      l10n.settings_transactionCount(ledger.transactionCount),
                      style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.settings_action_edit,
            onPressed: null,
            icon: const Icon(LucideIcons.pencil, size: AppSize.smallIconSize),
          ),
          IconButton(
            tooltip: l10n.settings_action_delete,
            onPressed: null,
            icon: const Icon(LucideIcons.trash2, size: AppSize.smallIconSize),
          ),
        ],
      ),
    );
  }
}
