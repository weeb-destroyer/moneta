import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../bloc/workspace_settings_bloc.dart';
import '../models/models.dart';
import 'ledger_delete_dialog.dart';
import 'ledger_form_dialog.dart';
import 'settings_section_card.dart';

/// Hairline thickness for row dividers.
const _hairlineWidth = 1.0;

/// Single-line cap for ledger titles.
const _singleLine = 1;

/// Displays the signed-in user's ledgers with interactive create, edit, duplicate, and delete controls.
class SettingsLedgersCard extends StatelessWidget {
  /// Creates the ledgers settings card.
  const SettingsLedgersCard({super.key});

  /// Opens the create-ledger dialog and dispatches creation when confirmed.
  Future<void> _onCreatePressed(BuildContext context) async {
    final bloc = context.read<WorkspaceSettingsBloc>();
    final result = await showLedgerFormDialog(context, mode: LedgerFormMode.create);
    if (result != null && !bloc.isClosed) {
      bloc.add(WorkspaceSettingsEvent.ledgerCreated(name: result.name, baseCurrencyCode: result.baseCurrencyCode));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;

    return BlocSelector<
      WorkspaceSettingsBloc,
      WorkspaceSettingsState,
      ({List<Ledger> ledgers, bool isBusy, bool isCreating, bool canDelete})
    >(
      selector: (state) => (
        ledgers: state.ledgers,
        isBusy: state.isLoading,
        isCreating: state.isLoading && state.activeOperation == WorkspaceSettingsOperation.createLedger,
        canDelete: state.canDeleteLedger,
      ),
      builder: (context, view) {
        return SettingsSectionCard(
          icon: LucideIcons.bookOpen,
          title: l10n.settings_ledgers_title,
          subtitle: l10n.settings_ledgers_subtitle,
          actionLabel: l10n.settings_ledgers_createAction,
          actionKey: Key(AppKeys.workspaceSettings.createLedgerButton),
          isActionLoading: view.isCreating,
          onActionPressed: view.isBusy ? null : () => _onCreatePressed(context),
          child: view.ledgers.isEmpty
              ? Padding(
                  padding: AppInsets.listRow,
                  child: Text(
                    l10n.settings_ledgers_empty,
                    style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var index = 0; index < view.ledgers.length; index++) ...[
                      _LedgerRow(ledger: view.ledgers[index], isBusy: view.isBusy, canDelete: view.canDelete),
                      if (index < view.ledgers.length - 1)
                        Divider(height: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
                    ],
                  ],
                ),
        );
      },
    );
  }
}

/// Single ledger row showing its name, base currency, transaction count, and row actions.
class _LedgerRow extends StatelessWidget {
  /// Creates a row for [ledger].
  const _LedgerRow({required this.ledger, required this.isBusy, required this.canDelete});

  /// Ledger record displayed by this row.
  final Ledger ledger;

  /// Whether an asynchronous workspace settings operation is currently in progress.
  final bool isBusy;

  /// Whether deleting a ledger is currently permitted.
  final bool canDelete;

  /// Opens the edit-ledger dialog and dispatches update when confirmed.
  Future<void> _onEditPressed(BuildContext context) async {
    final bloc = context.read<WorkspaceSettingsBloc>();
    final result = await showLedgerFormDialog(context, mode: LedgerFormMode.edit, ledger: ledger);
    if (result != null && !bloc.isClosed) {
      bloc.add(
        WorkspaceSettingsEvent.ledgerUpdated(
          id: ledger.id,
          name: result.name,
          baseCurrencyCode: result.baseCurrencyCode,
        ),
      );
    }
  }

  /// Opens the duplicate-ledger dialog and dispatches duplication when confirmed.
  Future<void> _onDuplicatePressed(BuildContext context) async {
    final bloc = context.read<WorkspaceSettingsBloc>();
    final result = await showLedgerFormDialog(context, mode: LedgerFormMode.duplicate, ledger: ledger);
    if (result != null && !bloc.isClosed) {
      bloc.add(
        WorkspaceSettingsEvent.ledgerDuplicated(
          sourceLedgerId: ledger.id,
          name: result.name,
          baseCurrencyCode: result.baseCurrencyCode,
        ),
      );
    }
  }

  /// Opens the delete-ledger confirmation dialog and dispatches deletion when confirmed.
  Future<void> _onDeletePressed(BuildContext context) async {
    final bloc = context.read<WorkspaceSettingsBloc>();
    final confirmed = await showDeleteLedgerDialog(context, ledger);
    if (confirmed && !bloc.isClosed) {
      bloc.add(WorkspaceSettingsEvent.ledgerDeleted(ledger.id));
    }
  }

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
                    Text('·', style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                    Text(
                      l10n.settings_categoryCount(ledger.categoryCount),
                      style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            key: Key(AppKeys.workspaceSettings.editLedgerButton(ledger.id)),
            tooltip: l10n.settings_action_edit,
            onPressed: isBusy ? null : () => _onEditPressed(context),
            icon: const Icon(LucideIcons.pencil, size: AppSize.smallIconSize),
          ),
          IconButton(
            key: Key(AppKeys.workspaceSettings.duplicateLedgerButton(ledger.id)),
            tooltip: l10n.settings_action_duplicate,
            onPressed: isBusy ? null : () => _onDuplicatePressed(context),
            icon: const Icon(LucideIcons.copy, size: AppSize.smallIconSize),
          ),
          IconButton(
            key: Key(AppKeys.workspaceSettings.deleteLedgerButton(ledger.id)),
            tooltip: canDelete ? l10n.settings_action_delete : l10n.settings_ledgers_cannotDeleteLastTooltip,
            onPressed: (isBusy || !canDelete) ? null : () => _onDeletePressed(context),
            icon: const Icon(LucideIcons.trash2, size: AppSize.smallIconSize),
          ),
        ],
      ),
    );
  }
}
