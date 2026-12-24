import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../../../widgets/widgets.dart';
import '../bloc/ledger_bloc.dart';

/// Opens a confirmation dialog before permanently deleting [transaction] labeled [title].
///
/// For grouped expenses that may belong to a split bill, loads participant information through [LedgerBloc]
/// so linked receivable debts are disclosed and settled split bills are blocked from deletion.
/// Returns `(isSplit: bool)` when the user confirms deletion, or `null` if cancelled or dismissed.
Future<({bool isSplit})?> showDeleteTransactionDialog(
  BuildContext context, {
  required Transaction transaction,
  required String title,
}) {
  final mayBeSplit = transaction.type == TransactionType.expense && transaction.groupId != null;
  if (!mayBeSplit) {
    return showDialog<({bool isSplit})>(
      context: context,
      builder: (dialogContext) {
        final l10n = dialogContext.l10n;
        return AlertDialog(
          title: Text(l10n.ledger_deleteTitle),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppContentWidth.narrow),
            child: Text(l10n.ledger_deleteConfirmMessage(title)),
          ),
          actions: [
            AppButton(
              key: Key(AppKeys.ledger.deleteCancelButton),
              variant: AppButtonVariant.tertiary,
              label: l10n.common_cancel,
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            AppButton(
              key: Key(AppKeys.ledger.deleteConfirmButton),
              variant: AppButtonVariant.primary,
              tone: AppButtonTone.danger,
              label: l10n.common_delete,
              onPressed: () => Navigator.of(dialogContext).pop((isSplit: false)),
            ),
          ],
        );
      },
    );
  }

  final bloc = context.read<LedgerBloc>();
  return showDialog<({bool isSplit})>(
    context: context,
    builder: (_) => BlocProvider<LedgerBloc>.value(
      value: bloc,
      child: _SplitAwareDeleteTransactionDialog(transaction: transaction, title: title),
    ),
  );
}

/// Stateful delete confirmation dialog that checks whether a grouped expense belongs to a split bill.
class _SplitAwareDeleteTransactionDialog extends StatefulWidget {
  /// Creates the split-aware delete dialog.
  const _SplitAwareDeleteTransactionDialog({required this.transaction, required this.title});

  /// Candidate expense transaction that may anchor a split bill.
  final Transaction transaction;

  /// Human-readable transaction label displayed in the prompt.
  final String title;

  @override
  State<_SplitAwareDeleteTransactionDialog> createState() => _SplitAwareDeleteTransactionDialogState();
}

/// State requesting split-bill participant metadata once when the delete dialog opens.
class _SplitAwareDeleteTransactionDialogState extends State<_SplitAwareDeleteTransactionDialog> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<LedgerBloc>().add(LedgerEvent.splitParticipantsRequested(widget.transaction.id));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;

    return BlocSelector<
      LedgerBloc,
      LedgerState,
      ({bool isLoading, bool matchesTx, List<SplitExpenseParticipant> participants})
    >(
      selector: (state) => (
        isLoading: state.isLoadingSplitParticipants,
        matchesTx: state.activeSplitTransactionId == widget.transaction.id,
        participants: state.activeSplitTransactionId == widget.transaction.id
            ? state.activeSplitParticipants
            : const <SplitExpenseParticipant>[],
      ),
      builder: (context, view) {
        final waiting = view.isLoading || !view.matchesTx;
        final isSplit = view.participants.isNotEmpty;
        final isLocked = view.participants.any((p) => p.hasSettlements);

        final content = waiting
            ? const Padding(
                padding: AppInsets.card,
                child: Center(child: CircularProgressIndicator()),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isSplit
                        ? l10n.ledger_deleteSplitConfirmMessage(widget.title, view.participants.length)
                        : l10n.ledger_deleteConfirmMessage(widget.title),
                  ),
                  if (isLocked) ...[
                    AppGaps.items,
                    Text(
                      l10n.ledger_deleteSplitSettledError,
                      style: context.textTheme.bodySmall?.copyWith(color: colors.error),
                    ),
                  ],
                ],
              );

        return AlertDialog(
          title: Text(l10n.ledger_deleteTitle),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppContentWidth.narrow),
            child: content,
          ),
          actions: [
            AppButton(
              key: Key(AppKeys.ledger.deleteCancelButton),
              variant: AppButtonVariant.tertiary,
              label: l10n.common_cancel,
              onPressed: () => Navigator.of(context).pop(),
            ),
            AppButton(
              key: Key(AppKeys.ledger.deleteConfirmButton),
              variant: AppButtonVariant.primary,
              tone: AppButtonTone.danger,
              label: l10n.common_delete,
              onPressed: (waiting || isLocked) ? null : () => Navigator.of(context).pop((isSplit: isSplit)),
            ),
          ],
        );
      },
    );
  }
}
