import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../base/base.dart';
import '../../constants/constants.dart';
import '../../di/injection.dart';
import '../../l10n/l10n.dart';
import '../../layout/layout.dart';
import '../../models/models.dart';
import '../../widgets/widgets.dart';
import 'bloc/loans_bloc.dart';
import 'models/models.dart';
import 'widgets/contact_debt_group_card.dart';
import 'widgets/debt_delete_dialog.dart';
import 'widgets/debt_form_dialog.dart';
import 'widgets/debt_list_card.dart';
import 'widgets/debt_settlement_dialog.dart';
import 'widgets/loans_summary_strip.dart';
import 'widgets/loans_toolbar.dart';

/// Hairline border width for list cards and row dividers.
const _hairlineWidth = 1.0;

/// Loans & Debts screen supporting receivable/payable tracking, partial repayments with optional interest,
/// and switching between individual debt list and contact-grouped views.
class LoansView extends StatelessWidget {
  /// Creates the loans screen view.
  const LoansView({super.key});

  /// Resolves a localized error message for [LoansBloc] failures, returning `null` for shared network errors.
  String? _errorMessage(BuildContext context, AppError error, LoansState state) {
    if (error.type == FailureType.network) return null;
    if (error.code == DebtExceedsRemainingFailure.failureCode) {
      return context.l10n.loans_error_exceedsRemaining;
    }
    if (error.code == DebtInvalidReferenceFailure.failureCode) {
      return context.l10n.loans_error_invalidReference;
    }
    if (error.code == DebtInvalidAmountFailure.failureCode) {
      return context.l10n.loans_error_invalidAmount;
    }
    if (error.code == ContactInUseFailure.failureCode) {
      return context.l10n.loans_error_contactInUse;
    }
    return switch (state.activeOperation) {
      null || LoansOperation.load => context.l10n.loans_loadError,
      LoansOperation.deleteDebt || LoansOperation.deleteSettlement => context.l10n.loans_deleteError,
      LoansOperation.createContact ||
      LoansOperation.createDebt ||
      LoansOperation.updateDebt ||
      LoansOperation.recordSettlement => context.l10n.loans_saveError,
    };
  }

  /// Opens the create-debt dialog and dispatches [LoansEvent.debtCreated].
  Future<void> _onCreateDebt(BuildContext context) async {
    final bloc = context.read<LoansBloc>();
    final result = await showDebtFormDialog(context, mode: DebtFormMode.create);
    if (result == null || bloc.isClosed) return;

    bloc.add(
      LoansEvent.debtCreated(
        contactId: result.contactId,
        direction: result.direction,
        title: result.title,
        currencyCode: result.currencyCode,
        principalMinor: result.principalMinor,
        issuedAt: result.issuedAt,
        dueAt: result.dueAt,
        note: result.note,
        recordTransaction: result.recordTransaction,
        ledgerId: result.ledgerId,
        walletId: result.walletId,
      ),
    );
  }

  /// Opens the edit-debt dialog and dispatches [LoansEvent.debtUpdated].
  Future<void> _onEditDebt(BuildContext context, Debt debt) async {
    final bloc = context.read<LoansBloc>();
    final result = await showDebtFormDialog(context, mode: DebtFormMode.edit, debt: debt);
    if (result == null || bloc.isClosed) return;

    bloc.add(LoansEvent.debtUpdated(id: debt.id, title: result.title, dueAt: result.dueAt, note: result.note));
  }

  /// Opens the settle-debt dialog and dispatches [LoansEvent.settlementRecorded].
  Future<void> _onSettleDebt(BuildContext context, Debt debt) async {
    final bloc = context.read<LoansBloc>();
    final result = await showDebtSettlementDialog(context, debt: debt);
    if (result == null || bloc.isClosed) return;

    bloc.add(
      LoansEvent.settlementRecorded(
        debtId: debt.id,
        principalMinor: result.principalMinor,
        interestMinor: result.interestMinor,
        settledAt: result.settledAt,
        note: result.note,
        recordTransaction: result.recordTransaction,
        ledgerId: result.ledgerId,
        walletId: result.walletId,
        interestCategoryId: result.interestCategoryId,
      ),
    );
  }

  /// Confirms deletion of [debt] and dispatches [LoansEvent.debtDeleted].
  Future<void> _onDeleteDebt(BuildContext context, Debt debt) async {
    final bloc = context.read<LoansBloc>();
    final confirmed = await showDeleteDebtDialog(context, title: debt.title);
    if (!confirmed || bloc.isClosed) return;

    bloc.add(LoansEvent.debtDeleted(debt.id));
  }

  /// Confirms deletion of [settlement] and dispatches [LoansEvent.settlementDeleted].
  Future<void> _onDeleteSettlement(BuildContext context, Debt debt, DebtSettlement settlement) async {
    final bloc = context.read<LoansBloc>();
    final confirmed = await showDeleteSettlementDialog(
      context,
      formattedAmount: formatMinorCurrency(settlement.principalMinor, debt.currencyCode),
    );
    if (!confirmed || bloc.isClosed) return;

    bloc.add(LoansEvent.settlementDeleted(debtId: debt.id, settlementId: settlement.id));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<LoansBloc>()..add(const LoansEvent.started()),
      child: BlocErrorListener<LoansBloc, LoansState>(
        messageBuilder: _errorMessage,
        child: AppAdaptiveLayout.builder(
          builder: (context, windowSize) {
            final padding = windowSize.isExpanded ? AppInsets.desktopPage : AppInsets.mobilePage;

            return BlocBuilder<LoansBloc, LoansState>(
              builder: (context, state) {
                if ((state.isInitial || state.isLoading) && state.debts.isEmpty && state.contacts.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state.isFailure && state.debts.isEmpty && state.contacts.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: padding,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            context.l10n.loans_loadError,
                            textAlign: TextAlign.center,
                            style: context.textTheme.bodyMedium?.copyWith(color: context.colorScheme.onSurfaceVariant),
                          ),
                          AppGaps.contentBlock,
                          AppButton(
                            label: context.l10n.common_retry,
                            onPressed: () => context.read<LoansBloc>().add(const LoansEvent.retryRequested()),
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
                          LoansSummaryStrip(isCompact: windowSize.isCompact),
                          AppGaps.sections,
                          LoansToolbar(isCompact: windowSize.isCompact, onCreateDebt: () => _onCreateDebt(context)),
                          AppGaps.sections,
                          _LoansContent(
                            state: state,
                            onCreateDebt: () => _onCreateDebt(context),
                            onSettle: (debt) => _onSettleDebt(context, debt),
                            onEdit: (debt) => _onEditDebt(context, debt),
                            onDelete: (debt) => _onDeleteDebt(context, debt),
                            onDeleteSettlement: (debt, settlement) => _onDeleteSettlement(context, debt, settlement),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// Switches between empty state, flat debt list, and contact-grouped cards.
class _LoansContent extends StatelessWidget {
  /// Creates the loans content area.
  const _LoansContent({
    required this.state,
    required this.onCreateDebt,
    required this.onSettle,
    required this.onEdit,
    required this.onDelete,
    required this.onDeleteSettlement,
  });

  /// Current loans screen state.
  final LoansState state;

  /// Callback opening the create-debt dialog.
  final VoidCallback onCreateDebt;

  /// Callback opening the settlement dialog for a debt.
  final ValueChanged<Debt> onSettle;

  /// Callback opening the edit dialog for a debt.
  final ValueChanged<Debt> onEdit;

  /// Callback confirming deletion of a debt.
  final ValueChanged<Debt> onDelete;

  /// Callback confirming deletion of a settlement.
  final void Function(Debt debt, DebtSettlement settlement) onDeleteSettlement;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final filteredDebts = state.filteredDebts;
    final contactLookup = state.contactById;

    if (filteredDebts.isEmpty) {
      final hasAnyDebts = state.debts.isNotEmpty;
      return Card(
        color: colors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: AppCorner.panel,
          side: BorderSide(color: colors.outlineVariant, width: _hairlineWidth),
        ),
        child: Padding(
          padding: AppInsets.desktopPage,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.handCoins, size: AppSize.smallThumbnailSize, color: colors.outline),
              AppGaps.contentBlock,
              Text(
                hasAnyDebts ? l10n.loans_empty_filteredTitle : l10n.loans_empty_title,
                textAlign: TextAlign.center,
                style: context.textTheme.titleSmall?.semiBold.copyWith(color: colors.onSurface),
              ),
              if (!hasAnyDebts) ...[
                AppGaps.textPair,
                Text(
                  l10n.loans_empty_subtitle,
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                ),
                AppGaps.contentBlock,
                AppButton(
                  key: Key(AppKeys.loans.emptyCreateDebtButton),
                  size: AppButtonSize.small,
                  icon: const Icon(LucideIcons.plus, size: AppSize.smallIconSize),
                  label: l10n.loans_createAction,
                  onPressed: state.isLoading ? null : onCreateDebt,
                ),
              ],
            ],
          ),
        ),
      );
    }

    if (state.viewMode == LoansViewMode.byContact) {
      final summaries = state.contactSummaries;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < summaries.length; index++) ...[
            ContactDebtGroupCard(
              summary: summaries[index],
              isBusy: state.isLoading,
              onSettle: onSettle,
              onEdit: onEdit,
              onDelete: onDelete,
              onDeleteSettlement: onDeleteSettlement,
            ),
            if (index < summaries.length - 1) AppGaps.contentBlock,
          ],
        ],
      );
    }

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
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.loans_title,
                    style: context.textTheme.titleMedium?.semiBold.copyWith(color: colors.onSurface),
                  ),
                ),
                if (state.isLoading) const AppProgressIndicator(),
              ],
            ),
            AppGaps.contentBlock,
            Divider(height: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
            for (var index = 0; index < filteredDebts.length; index++) ...[
              DebtItemTile(
                debt: filteredDebts[index],
                contactName: contactLookup[filteredDebts[index].contactId]?.name ?? l10n.loans_contact_unknown,
                isBusy: state.isLoading,
                onSettle: () => onSettle(filteredDebts[index]),
                onEdit: () => onEdit(filteredDebts[index]),
                onDelete: () => onDelete(filteredDebts[index]),
                onDeleteSettlement: (settlement) => onDeleteSettlement(filteredDebts[index], settlement),
              ),
              if (index < filteredDebts.length - 1)
                Divider(height: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
            ],
          ],
        ),
      ),
    );
  }
}
