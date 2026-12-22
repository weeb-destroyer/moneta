import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../constants/constants.dart';
import '../../l10n/l10n.dart';
import '../../layout/layout.dart';
import '../../models/models.dart';
import '../../widgets/widgets.dart';
import 'bloc/ledger_bloc.dart';
import 'models/models.dart';
import 'widgets/transaction_delete_dialog.dart';
import 'widgets/transaction_form_dialog.dart';

/// Hairline thickness for borders and row dividers inside the ledger view.
const _hairlineWidth = 1.0;

/// Single-line cap for compact metadata and amounts.
const _singleLine = 1;

/// Maximum lines allowed for optional transaction notes inside list rows.
const _notePreviewMaxLines = 2;

/// Separator placed between a parent category name and its subcategory name.
const _subcategorySeparator = ' · ';

/// Prefix sign for positive income amounts.
const _positivePrefix = '+';

/// Prefix sign for negative expense amounts.
const _negativePrefix = '-';

/// Separator between wallet name and note in a transaction subtitle.
const _subtitleSeparator = ' · ';

/// Opens the create-transaction modal dialog and dispatches [LedgerEvent.transactionCreated] on confirmation.
Future<void> openCreateTransactionDialog(BuildContext context) async {
  final bloc = context.read<LedgerBloc>();
  final result = await showTransactionFormDialog(context);
  if (result == null || bloc.isClosed) return;

  bloc.add(
    LedgerEvent.transactionCreated(
      ledgerId: result.ledgerId,
      type: result.type,
      transactedAt: result.transactedAt,
      incurredAt: result.incurredAt,
      walletId: result.walletId,
      amountMinor: result.amountMinor,
      currencyCode: result.currencyCode,
      exchangeRate: result.exchangeRate,
      baseAmountMinor: result.baseAmountMinor,
      categoryId: result.categoryId,
      destinationWalletId: result.destinationWalletId,
      destinationAmountMinor: result.destinationAmountMinor,
      destinationCurrencyCode: result.destinationCurrencyCode,
      description: result.description,
      note: result.note,
    ),
  );
}

/// Opens the edit-transaction modal dialog for [transaction] and dispatches [LedgerEvent.transactionUpdated].
Future<void> openEditTransactionDialog(BuildContext context, Transaction transaction) async {
  final bloc = context.read<LedgerBloc>();
  final result = await showTransactionFormDialog(context, initialTransaction: transaction);
  if (result == null || bloc.isClosed) return;

  bloc.add(
    LedgerEvent.transactionUpdated(
      id: transaction.id,
      type: result.type,
      transactedAt: result.transactedAt,
      incurredAt: result.incurredAt,
      walletId: result.walletId,
      amountMinor: result.amountMinor,
      currencyCode: result.currencyCode,
      exchangeRate: result.exchangeRate,
      baseAmountMinor: result.baseAmountMinor,
      categoryId: result.categoryId,
      destinationWalletId: result.destinationWalletId,
      destinationAmountMinor: result.destinationAmountMinor,
      destinationCurrencyCode: result.destinationCurrencyCode,
      description: result.description,
      note: result.note,
    ),
  );
}

/// Opens the delete-transaction confirmation dialog and dispatches [LedgerEvent.transactionDeleted] when confirmed.
Future<void> openDeleteTransactionDialog(
  BuildContext context, {
  required Transaction transaction,
  required String title,
}) async {
  final bloc = context.read<LedgerBloc>();
  final confirmed = await showDeleteTransactionDialog(context, title: title);
  if (!confirmed || bloc.isClosed) return;

  bloc.add(LedgerEvent.transactionDeleted(transaction.id));
}

/// Ledger screen displaying transactions for the selected ledger and calendar month (defaulting to the current month).
class LedgerView extends StatefulWidget {
  /// Creates the ledger screen view.
  const LedgerView({super.key});

  @override
  State<LedgerView> createState() => _LedgerViewState();
}

/// State triggering initial load or refresh when [LedgerView] enters the tree.
class _LedgerViewState extends State<LedgerView> {
  @override
  void initState() {
    super.initState();
    final bloc = context.read<LedgerBloc>();
    if (bloc.state.isInitial) {
      bloc.add(const LedgerEvent.started());
    } else if (!bloc.state.isLoading) {
      bloc.add(const LedgerEvent.refreshed());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppAdaptiveLayout.builder(
      builder: (context, windowSize) {
        final padding = windowSize.isExpanded ? AppInsets.desktopPage : AppInsets.mobilePage;

        return BlocBuilder<LedgerBloc, LedgerState>(
          buildWhen: (previous, current) =>
              previous.status != current.status || previous.ledgers.isEmpty != current.ledgers.isEmpty,
          builder: (context, state) {
            if ((state.isInitial || state.isLoading) && state.ledgers.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.isFailure && state.ledgers.isEmpty) {
              return Center(
                child: Padding(
                  padding: padding,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.l10n.ledger_loadError,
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _LedgerHeaderControls(isCompact: windowSize.isCompact),
                      AppGaps.sections,
                      _LedgerMonthlySummaryRow(isCompact: windowSize.isCompact),
                      AppGaps.sections,
                      const _LedgerTransactionsCard(),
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

/// Top control bar hosting the ledger selector and calendar month switcher.
class _LedgerHeaderControls extends StatelessWidget {
  /// Creates the ledger header controls.
  const _LedgerHeaderControls({required this.isCompact});

  /// Whether controls should wrap vertically for narrow viewports.
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final monthFormat = DateFormat(l10n.settings_monthYear);

    return BlocSelector<
      LedgerBloc,
      LedgerState,
      ({List<Ledger> ledgers, Ledger? selectedLedger, bool showAllLedgers, LedgerMonth selectedMonth, bool isLoading})
    >(
      selector: (state) => (
        ledgers: state.ledgers,
        selectedLedger: state.selectedLedger,
        showAllLedgers: state.showAllLedgers,
        selectedMonth: state.selectedMonth,
        isLoading: state.isLoading,
      ),
      builder: (context, view) {
        final monthLabel = monthFormat.format(view.selectedMonth.startAt);
        final isCurrentMonth = view.selectedMonth.isCurrentMonth();
        final activeSelection = view.showAllLedgers ? null : view.selectedLedger?.id;

        final ledgerDropdown = view.ledgers.isEmpty
            ? const SizedBox.shrink()
            : KeyedSubtree(
                key: Key(AppKeys.ledger.ledgerSelector),
                child: DropdownMenu<String?>(
                  key: ValueKey((activeSelection, view.ledgers.length)),
                  initialSelection: activeSelection,
                  menuHeight: AppSize.dropdownMenuMaxHeight,
                  requestFocusOnTap: false,
                  enableFilter: false,
                  enableSearch: false,
                  enabled: !view.isLoading,
                  label: Text(l10n.ledger_form_ledgerLabel),
                  inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
                  dropdownMenuEntries: [
                    DropdownMenuEntry<String?>(value: null, label: l10n.ledger_allLedgers),
                    for (final ledger in view.ledgers) DropdownMenuEntry<String?>(value: ledger.id, label: ledger.name),
                  ],
                  onSelected: (value) {
                    if (value == null && view.showAllLedgers) return;
                    if (value != null && !view.showAllLedgers && value == view.selectedLedger?.id) return;
                    context.read<LedgerBloc>().add(LedgerEvent.ledgerSelected(value));
                  },
                ),
              );

        final monthControls = Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppGapSize.inlineItems,
          runSpacing: AppGapSize.inlineItems,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surfaceContainerLowest,
                borderRadius: AppCorner.compactControl,
                border: Border.all(color: colors.outlineVariant, width: _hairlineWidth),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    key: Key(AppKeys.ledger.previousMonthButton),
                    tooltip: l10n.ledger_previousMonth,
                    onPressed: view.isLoading
                        ? null
                        : () => context.read<LedgerBloc>().add(LedgerEvent.monthChanged(view.selectedMonth.previous)),
                    icon: Icon(LucideIcons.chevronLeft, size: AppSize.smallIconSize, color: colors.onSurface),
                  ),
                  Padding(
                    padding: AppInsets.segmentedTab,
                    child: Text(
                      monthLabel,
                      style: context.textTheme.titleSmall?.semiBold.copyWith(
                        color: colors.onSurface,
                        fontFamily: AppFontFamily.mono,
                      ),
                    ),
                  ),
                  IconButton(
                    key: Key(AppKeys.ledger.nextMonthButton),
                    tooltip: l10n.ledger_nextMonth,
                    onPressed: view.isLoading
                        ? null
                        : () => context.read<LedgerBloc>().add(LedgerEvent.monthChanged(view.selectedMonth.next)),
                    icon: Icon(LucideIcons.chevronRight, size: AppSize.smallIconSize, color: colors.onSurface),
                  ),
                ],
              ),
            ),
            if (!isCurrentMonth)
              AppButton(
                key: Key(AppKeys.ledger.currentMonthButton),
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.small,
                label: l10n.ledger_currentMonth,
                onPressed: view.isLoading
                    ? null
                    : () => context.read<LedgerBloc>().add(LedgerEvent.monthChanged(LedgerMonth.current())),
              ),
          ],
        );

        if (isCompact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (view.ledgers.isNotEmpty) ...[ledgerDropdown, AppGaps.formField],
              monthControls,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (view.ledgers.isNotEmpty) ...[ledgerDropdown, AppGaps.inlineGroup],
            const Spacer(),
            monthControls,
          ],
        );
      },
    );
  }
}

/// Monthly income, expense, and net KPI summary strip in the active ledger's base currency.
class _LedgerMonthlySummaryRow extends StatelessWidget {
  /// Creates the monthly summary strip.
  const _LedgerMonthlySummaryRow({required this.isCompact});

  /// Whether cards stack vertically on compact viewports.
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final financial = context.financialColors;
    final colors = context.colorScheme;

    return BlocSelector<
      LedgerBloc,
      LedgerState,
      ({String? currencyCode, int incomeMinor, int expenseMinor, int netMinor})
    >(
      selector: (state) => (
        currencyCode: state.summaryCurrencyCode,
        incomeMinor: state.totalIncomeBaseMinor,
        expenseMinor: state.totalExpenseBaseMinor,
        netMinor: state.netBaseMinor,
      ),
      builder: (context, summary) {
        final currencyCode = summary.currencyCode;
        if (currencyCode == null) {
          return const SizedBox.shrink();
        }
        final netColor = summary.netMinor > 0
            ? financial.positive
            : summary.netMinor < 0
            ? financial.negative
            : colors.onSurface;

        final incomeCard = _SummaryMetricCard(
          label: l10n.ledger_summary_income,
          value: '$_positivePrefix${formatMinorCurrency(summary.incomeMinor, currencyCode)}',
          valueColor: financial.positive,
          icon: LucideIcons.arrowDownLeft,
          iconBackground: financial.positiveContainer,
          iconColor: financial.onPositiveContainer,
        );
        final expenseCard = _SummaryMetricCard(
          label: l10n.ledger_summary_expense,
          value: '$_negativePrefix${formatMinorCurrency(summary.expenseMinor, currencyCode)}',
          valueColor: financial.negative,
          icon: LucideIcons.arrowUpRight,
          iconBackground: financial.negativeContainer,
          iconColor: financial.onNegativeContainer,
        );
        final netCard = _SummaryMetricCard(
          label: l10n.ledger_summary_net,
          value: formatMinorCurrency(summary.netMinor, currencyCode),
          valueColor: netColor,
          icon: LucideIcons.scale,
          iconBackground: colors.surfaceContainerHigh,
          iconColor: colors.onSurfaceVariant,
        );

        if (isCompact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [incomeCard, AppGaps.formField, expenseCard, AppGaps.formField, netCard],
          );
        }

        return Row(
          children: [
            Expanded(child: incomeCard),
            AppGaps.inlineGroup,
            Expanded(child: expenseCard),
            AppGaps.inlineGroup,
            Expanded(child: netCard),
          ],
        );
      },
    );
  }
}

/// Compact KPI card displaying a single monthly cash-flow metric.
class _SummaryMetricCard extends StatelessWidget {
  /// Creates a summary metric card.
  const _SummaryMetricCard({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
  });

  /// Localized metric label.
  final String label;

  /// Formatted monetary value.
  final String value;

  /// Semantic color for [value].
  final Color valueColor;

  /// Leading badge icon.
  final IconData icon;

  /// Container background color for the icon badge.
  final Color iconBackground;

  /// Icon foreground color paired with [iconBackground].
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return Card(
      color: colors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: AppCorner.panel,
        side: BorderSide(color: colors.outlineVariant, width: _hairlineWidth),
      ),
      child: Padding(
        padding: AppInsets.kpiCard,
        child: Row(
          children: [
            SizedBox.square(
              dimension: AppSize.smallThumbnailSize,
              child: DecoratedBox(
                decoration: BoxDecoration(color: iconBackground, borderRadius: AppCorner.badge),
                child: Icon(icon, size: AppSize.navIconSize, color: iconColor),
              ),
            ),
            AppGaps.inlineControl,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    maxLines: _singleLine,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  AppGaps.textPair,
                  Text(
                    value,
                    maxLines: _singleLine,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleMedium?.semiBold.copyWith(
                      color: valueColor,
                      fontFamily: AppFontFamily.mono,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Main card listing transactions for the currently selected ledger and month.
class _LedgerTransactionsCard extends StatelessWidget {
  /// Creates the monthly transactions card.
  const _LedgerTransactionsCard();

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final dateFormat = DateFormat(l10n.settings_shortDate);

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
            BlocSelector<LedgerBloc, LedgerState, ({int count, bool isLoading})>(
              selector: (state) => (count: state.transactions.length, isLoading: state.isLoading),
              builder: (context, header) {
                return Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.ledger_title,
                            style: context.textTheme.titleMedium?.semiBold.copyWith(color: colors.onSurface),
                          ),
                          AppGaps.textPair,
                          Text(
                            l10n.settings_transactionCount(header.count),
                            style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    if (header.isLoading) const AppProgressIndicator(),
                  ],
                );
              },
            ),
            AppGaps.contentBlock,
            Divider(height: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
            BlocSelector<
              LedgerBloc,
              LedgerState,
              ({
                List<Transaction> transactions,
                Map<String, Ledger> ledgerById,
                Map<String, Category> categoryById,
                Map<String, Wallet> walletById,
                bool showAllLedgers,
                bool isLoading,
              })
            >(
              selector: (state) => (
                transactions: state.transactions,
                ledgerById: state.ledgerById,
                categoryById: state.categoryById,
                walletById: state.walletById,
                showAllLedgers: state.showAllLedgers,
                isLoading: state.isLoading,
              ),
              builder: (context, data) {
                if (data.transactions.isEmpty) {
                  return Padding(
                    padding: AppInsets.desktopPage,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(LucideIcons.bookOpen, size: AppSize.smallThumbnailSize, color: colors.outline),
                        AppGaps.contentBlock,
                        Text(
                          l10n.ledger_empty_title,
                          textAlign: TextAlign.center,
                          style: context.textTheme.titleSmall?.semiBold.copyWith(color: colors.onSurface),
                        ),
                        AppGaps.textPair,
                        Text(
                          l10n.ledger_empty_subtitle,
                          textAlign: TextAlign.center,
                          style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                        ),
                        AppGaps.contentBlock,
                        AppButton(
                          key: Key(AppKeys.ledger.emptyCreateButton),
                          size: AppButtonSize.small,
                          icon: const Icon(LucideIcons.plus, size: AppSize.smallIconSize),
                          label: l10n.home_createTransaction,
                          onPressed: data.isLoading ? null : () => openCreateTransactionDialog(context),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var index = 0; index < data.transactions.length; index++) ...[
                      _TransactionListRow(
                        transaction: data.transactions[index],
                        ledgerName: data.showAllLedgers
                            ? data.ledgerById[data.transactions[index].ledgerId]?.name
                            : null,
                        categoryById: data.categoryById,
                        walletById: data.walletById,
                        dateFormat: dateFormat,
                        isBusy: data.isLoading,
                      ),
                      if (index < data.transactions.length - 1)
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

/// Single transaction row showing direction badge, category or transfer route, wallet, date, note, amount, and actions.
class _TransactionListRow extends StatelessWidget {
  /// Creates a transaction row.
  const _TransactionListRow({
    required this.transaction,
    required this.categoryById,
    required this.walletById,
    required this.dateFormat,
    required this.isBusy,
    this.ledgerName,
  });

  /// Transaction rendered by this row.
  final Transaction transaction;

  /// Optional owning ledger name shown when viewing transactions across all ledgers.
  final String? ledgerName;

  /// Active ledger categories indexed by ID.
  final Map<String, Category> categoryById;

  /// Active ledger wallets indexed by ID.
  final Map<String, Wallet> walletById;

  /// Localized short date formatter.
  final DateFormat dateFormat;

  /// Whether an asynchronous ledger operation is currently in progress.
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final financial = context.financialColors;

    final sourceWalletName = walletById[transaction.walletId]?.name ?? l10n.ledger_unknownWallet;
    final destWalletName = transaction.destinationWalletId != null
        ? (walletById[transaction.destinationWalletId!]?.name ?? l10n.ledger_unknownWallet)
        : null;

    final categoryOrTransferLabel = _resolveCategoryOrTransferLabel(
      context,
      sourceWalletName: sourceWalletName,
      destinationWalletName: destWalletName,
    );
    final description = transaction.description?.trim();
    final hasDescription = description != null && description.isNotEmpty;
    final title = hasDescription ? description : categoryOrTransferLabel;
    final formattedDate = dateFormat.format(transaction.transactedAt.toLocal());
    final subtitleParts = <String>[
      if (ledgerName != null && ledgerName!.isNotEmpty) ledgerName!,
      if (hasDescription) categoryOrTransferLabel,
      if (transaction.type != TransactionType.transfer) sourceWalletName,
      formattedDate,
    ];
    final subtitle = subtitleParts.join(_subtitleSeparator);

    final isDebtTx = transaction.type.isDebtCashFlow;
    final (icon, badgeBg, badgeFg, amountColor, amountPrefix) = switch (transaction.type) {
      TransactionType.income => (
        LucideIcons.arrowDownLeft,
        financial.positiveContainer,
        financial.onPositiveContainer,
        financial.positive,
        _positivePrefix,
      ),
      TransactionType.expense => (
        LucideIcons.arrowUpRight,
        financial.negativeContainer,
        financial.onNegativeContainer,
        financial.negative,
        _negativePrefix,
      ),
      TransactionType.transfer => (
        LucideIcons.arrowLeftRight,
        financial.transferContainer,
        financial.onTransferContainer,
        financial.transfer,
        '',
      ),
      TransactionType.lend => (
        LucideIcons.handCoins,
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
        colors.tertiary,
        _negativePrefix,
      ),
      TransactionType.borrow => (
        LucideIcons.landmark,
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
        colors.tertiary,
        _positivePrefix,
      ),
      TransactionType.repayIn => (
        LucideIcons.arrowDownLeft,
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
        colors.tertiary,
        _positivePrefix,
      ),
      TransactionType.repayOut => (
        LucideIcons.arrowUpRight,
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
        colors.tertiary,
        _negativePrefix,
      ),
    };

    final formattedAmount = '$amountPrefix${formatMinorCurrency(transaction.amountMinor, transaction.currencyCode)}';
    final note = transaction.note?.trim();

    final leadingBadge = SizedBox.square(
      dimension: AppSize.smallThumbnailSize,
      child: DecoratedBox(
        decoration: BoxDecoration(color: badgeBg, borderRadius: AppCorner.badge),
        child: Icon(icon, size: AppSize.navIconSize, color: badgeFg),
      ),
    );

    final transactionInfo = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: _singleLine,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.bodyMedium?.semiBold.copyWith(color: colors.onSurface),
        ),
        AppGaps.textPair,
        Text(
          subtitle,
          maxLines: _singleLine,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
        if (note != null && note.isNotEmpty) ...[
          AppGaps.textPair,
          Text(
            note,
            maxLines: _notePreviewMaxLines,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ],
    );

    final amountText = Text(
      formattedAmount,
      maxLines: _singleLine,
      style: context.textTheme.titleSmall?.semiBold.copyWith(color: amountColor, fontFamily: AppFontFamily.mono),
    );

    final actionButtons = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          key: Key(AppKeys.ledger.editTransactionButton(transaction.id)),
          tooltip: isDebtTx ? l10n.ledger_debtTransactionLockedTooltip : l10n.settings_action_edit,
          onPressed: (isBusy || isDebtTx) ? null : () => openEditTransactionDialog(context, transaction),
          icon: const Icon(LucideIcons.pencil, size: AppSize.smallIconSize),
        ),
        IconButton(
          key: Key(AppKeys.ledger.deleteTransactionButton(transaction.id)),
          tooltip: isDebtTx ? l10n.ledger_debtTransactionLockedTooltip : l10n.settings_action_delete,
          onPressed: (isBusy || isDebtTx)
              ? null
              : () => openDeleteTransactionDialog(context, transaction: transaction, title: title),
          icon: const Icon(LucideIcons.trash2, size: AppSize.smallIconSize),
        ),
      ],
    );

    return Padding(
      key: Key(AppKeys.ledger.transactionRow(transaction.id)),
      padding: AppInsets.listRow,
      child: AppAdaptiveLayout.builder(
        builder: (context, windowSize) {
          if (windowSize.isCompact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    leadingBadge,
                    AppGaps.inlineControl,
                    Expanded(child: transactionInfo),
                    actionButtons,
                  ],
                ),
                AppGaps.items,
                amountText,
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              leadingBadge,
              AppGaps.inlineControl,
              Expanded(child: transactionInfo),
              AppGaps.inlineControl,
              amountText,
              AppGaps.inlineItems,
              actionButtons,
            ],
          );
        },
      ),
    );
  }

  /// Resolves the category hierarchy or transfer route label for [transaction].
  String _resolveCategoryOrTransferLabel(
    BuildContext context, {
    required String sourceWalletName,
    required String? destinationWalletName,
  }) {
    final l10n = context.l10n;
    if (transaction.type == TransactionType.transfer) {
      return l10n.ledger_transfer_route(sourceWalletName, destinationWalletName ?? l10n.ledger_unknownWallet);
    }
    if (transaction.type.isDebtCashFlow) {
      return l10n.transactionTypeLabel(transaction.type);
    }

    final categoryId = transaction.categoryId;
    if (categoryId == null) return l10n.ledger_uncategorized;
    final category = categoryById[categoryId];
    if (category == null) return l10n.ledger_uncategorized;
    final parent = category.parentId != null ? categoryById[category.parentId!] : null;
    if (parent != null) {
      return '${parent.name}$_subcategorySeparator${category.name}';
    }
    return category.name;
  }
}
