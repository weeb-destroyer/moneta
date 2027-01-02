import 'dart:async';

import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../constants/constants.dart';
import '../../extensions/extensions.dart';
import '../../l10n/l10n.dart';
import '../../layout/layout.dart';
import '../../models/models.dart';
import '../../widgets/widgets.dart';
import 'bloc/ledger_bloc.dart';
import 'import/csv_import_dialog.dart';
import 'models/models.dart';
import 'widgets/month_picker_dialog.dart';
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

/// Separator between ledger name and category in a transaction subtitle.
const _subtitleSeparator = ' · ';

/// Fixed width for the dedicated wallet column on medium and expanded viewports.
const _walletColumnWidth = 176.0;

/// Fixed width for the right-aligned amount column on medium and expanded viewports.
const _amountColumnWidth = 148.0;

/// Debounce delay before dispatching a transaction content search query.
const _searchDebounceDuration = Duration(milliseconds: 300);

/// Flex factor allocated to the transaction search input relative to filter dropdowns on wide viewports.
const _searchFieldFlex = 2;

/// Opens the create-transaction modal dialog and dispatches creation on confirmation.
Future<void> openCreateTransactionDialog(BuildContext context) async {
  final bloc = context.read<LedgerBloc>();
  final result = await showTransactionFormDialog(context);
  if (result == null || bloc.isClosed) return;

  if (result.createLendingDebt) {
    bloc.add(
      LedgerEvent.lendingDebtCreated(
        ledgerId: result.ledgerId,
        walletId: result.walletId,
        transactedAt: result.transactedAt,
        amountMinor: result.amountMinor,
        currencyCode: result.currencyCode,
        exchangeRate: result.exchangeRate,
        baseAmountMinor: result.baseAmountMinor,
        title: result.lendingTitle ?? result.description ?? '',
        contactId: result.contactIds.isEmpty ? null : result.contactIds.first,
        note: result.note,
      ),
    );
    return;
  }

  if (result.splitShares.isNotEmpty) {
    bloc.add(
      LedgerEvent.splitExpenseCreated(
        ledgerId: result.ledgerId,
        transactedAt: result.transactedAt,
        incurredAt: result.incurredAt,
        walletId: result.walletId,
        categoryId: result.categoryId!,
        myAmountMinor: result.amountMinor,
        currencyCode: result.currencyCode,
        exchangeRate: result.exchangeRate,
        baseMyAmountMinor: result.baseAmountMinor,
        title: result.splitTitle!,
        splits: [
          for (final share in result.splitShares)
            SplitExpenseShareInput(
              contactId: share.contactId,
              amountMinor: share.amountMinor,
              baseAmountMinor: share.baseAmountMinor,
            ),
        ],
        description: result.description,
        note: result.note,
        contactIds: result.contactIds,
        reminderAt: result.reminderAt,
        reminderTitle: result.reminderTitle,
      ),
    );
    return;
  }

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
      contactIds: result.contactIds,
      reminderAt: result.reminderAt,
      reminderTitle: result.reminderTitle,
    ),
  );
}

/// Opens the edit-transaction modal dialog for [transaction] and dispatches update on confirmation.
Future<void> openEditTransactionDialog(BuildContext context, Transaction transaction) async {
  final bloc = context.read<LedgerBloc>();
  final result = await showTransactionFormDialog(context, initialTransaction: transaction);
  if (result == null || bloc.isClosed) return;

  if (result.requiresSplitRpc) {
    bloc.add(
      LedgerEvent.splitExpenseUpdated(
        id: transaction.id,
        transactedAt: result.transactedAt,
        incurredAt: result.incurredAt,
        walletId: result.walletId,
        categoryId: result.categoryId!,
        myAmountMinor: result.amountMinor,
        currencyCode: result.currencyCode,
        exchangeRate: result.exchangeRate,
        baseMyAmountMinor: result.baseAmountMinor,
        title: result.splitTitle,
        splits: [
          for (final share in result.splitShares)
            SplitExpenseShareInput(
              contactId: share.contactId,
              amountMinor: share.amountMinor,
              baseAmountMinor: share.baseAmountMinor,
            ),
        ],
        description: result.description,
        note: result.note,
        contactIds: result.contactIds,
        reminderAt: result.reminderAt,
        reminderTitle: result.reminderTitle,
      ),
    );
    return;
  }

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
      contactIds: result.contactIds,
      reminderAt: result.reminderAt,
      reminderTitle: result.reminderTitle,
    ),
  );
}

/// Opens the delete-transaction confirmation dialog and dispatches deletion when confirmed.
Future<void> openDeleteTransactionDialog(
  BuildContext context, {
  required Transaction transaction,
  required String title,
}) async {
  final bloc = context.read<LedgerBloc>();
  final decision = await showDeleteTransactionDialog(context, transaction: transaction, title: title);
  if (decision == null || bloc.isClosed) return;

  if (decision.isSplit) {
    bloc.add(LedgerEvent.splitExpenseDeleted(transaction.id));
    return;
  }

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

/// Top control bar hosting the ledger selector and calendar month picker.
class _LedgerHeaderControls extends StatelessWidget {
  /// Creates the ledger header controls.
  const _LedgerHeaderControls({required this.isCompact});

  /// Whether controls should wrap vertically for narrow viewports.
  final bool isCompact;

  /// Opens the month picker dialog and dispatches [LedgerEvent.monthChanged] when a new month is chosen.
  Future<void> _openMonthPicker(BuildContext context, LedgerMonth selectedMonth) async {
    final bloc = context.read<LedgerBloc>();
    final pickedMonth = await showLedgerMonthPickerDialog(context, initialMonth: selectedMonth);
    if (pickedMonth == null || pickedMonth == selectedMonth || bloc.isClosed) return;

    bloc.add(LedgerEvent.monthChanged(pickedMonth));
  }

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

        final monthControls = DecoratedBox(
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
              Tooltip(
                message: l10n.common_selectMonth,
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    key: Key(AppKeys.ledger.monthPickerButton),
                    borderRadius: AppCorner.compactControl,
                    onTap: view.isLoading ? null : () => _openMonthPicker(context, view.selectedMonth),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: AppSize.buttonHeight),
                      child: Padding(
                        padding: AppInsets.segmentedTab,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              LucideIcons.calendar,
                              size: AppSize.smallIconSize,
                              color: view.isLoading ? colors.outline : colors.onSurfaceVariant,
                            ),
                            AppGaps.inlineItems,
                            Text(
                              monthLabel,
                              style: context.textTheme.titleSmall?.semiBold.copyWith(
                                color: view.isLoading ? colors.outline : colors.onSurface,
                                fontFamily: AppFontFamily.mono,
                              ),
                            ),
                            AppGaps.tightInlineItems,
                            Icon(
                              LucideIcons.chevronDown,
                              size: AppSize.smallIconSize,
                              color: view.isLoading ? colors.outline : colors.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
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
        );

        final importButton = AppButton(
          key: Key(AppKeys.ledger.importCsvButton),
          label: l10n.ledger_import_button,
          variant: AppButtonVariant.secondary,
          size: AppButtonSize.small,
          icon: const Icon(LucideIcons.upload, size: AppSize.smallIconSize),
          onPressed: view.isLoading
              ? null
              : () async {
                  final bloc = context.read<LedgerBloc>();
                  final imported = await showCsvImportDialog(context);
                  if (imported && !bloc.isClosed) {
                    bloc.add(const LedgerEvent.refreshed());
                  }
                },
        );

        if (isCompact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (view.ledgers.isNotEmpty) ...[ledgerDropdown, AppGaps.formField],
              Wrap(
                spacing: AppGapSize.inlineControl,
                runSpacing: AppGapSize.inlineItems,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [monthControls, importButton],
              ),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (view.ledgers.isNotEmpty) ...[ledgerDropdown, AppGaps.inlineGroup],
            const Spacer(),
            importButton,
            AppGaps.inlineControl,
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
            BlocSelector<LedgerBloc, LedgerState, ({int count, TransactionDateBasis dateBasis, bool isLoading})>(
              selector: (state) =>
                  (count: state.transactions.length, dateBasis: state.dateBasis, isLoading: state.isLoading),
              builder: (context, header) {
                return Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppGapSize.contentGroup,
                  runSpacing: AppGapSize.formField,
                  children: [
                    Column(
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
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (header.isLoading) ...[const AppProgressIndicator(), AppGaps.inlineControl],
                        _DateBasisFilterBar(activeDateBasis: header.dateBasis, isBusy: header.isLoading),
                      ],
                    ),
                  ],
                );
              },
            ),
            AppGaps.formField,
            const _LedgerFilterBar(),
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
                Map<String, Contact> contactById,
                TransactionDateBasis dateBasis,
                bool showAllLedgers,
                bool hasActiveFilters,
                bool isLoading,
              })
            >(
              selector: (state) => (
                transactions: state.transactions,
                ledgerById: state.ledgerById,
                categoryById: state.categoryById,
                walletById: state.walletById,
                contactById: state.contactById,
                dateBasis: state.dateBasis,
                showAllLedgers: state.showAllLedgers,
                hasActiveFilters: state.hasActiveFilters,
                isLoading: state.isLoading,
              ),
              builder: (context, data) {
                if (data.transactions.isEmpty) {
                  if (data.hasActiveFilters) {
                    return Padding(
                      padding: AppInsets.desktopPage,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(LucideIcons.searchX, size: AppSize.smallThumbnailSize, color: colors.outline),
                          AppGaps.contentBlock,
                          Text(
                            l10n.ledger_search_emptyTitle,
                            textAlign: TextAlign.center,
                            style: context.textTheme.titleSmall?.semiBold.copyWith(color: colors.onSurface),
                          ),
                          AppGaps.textPair,
                          Text(
                            l10n.ledger_search_emptySubtitle,
                            textAlign: TextAlign.center,
                            style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                          ),
                          AppGaps.contentBlock,
                          AppButton(
                            key: Key(AppKeys.ledger.searchEmptyClearButton),
                            variant: AppButtonVariant.secondary,
                            size: AppButtonSize.small,
                            icon: const Icon(LucideIcons.x, size: AppSize.smallIconSize),
                            label: l10n.ledger_filter_clear,
                            onPressed: data.isLoading
                                ? null
                                : () => context.read<LedgerBloc>().add(const LedgerEvent.filtersCleared()),
                          ),
                        ],
                      ),
                    );
                  }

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

                final dayGroups = LedgerDayGroup.groupTransactions(data.transactions, dateBasis: data.dateBasis);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var groupIndex = 0; groupIndex < dayGroups.length; groupIndex++) ...[
                      if (groupIndex > 0) AppGaps.items,
                      _DayGroupHeader(
                        date: dayGroups[groupIndex].date,
                        transactionCount: dayGroups[groupIndex].transactions.length,
                        dateFormat: dateFormat,
                      ),
                      for (var txIndex = 0; txIndex < dayGroups[groupIndex].transactions.length; txIndex++) ...[
                        _TransactionListRow(
                          transaction: dayGroups[groupIndex].transactions[txIndex],
                          ledgerName: data.showAllLedgers
                              ? data.ledgerById[dayGroups[groupIndex].transactions[txIndex].ledgerId]?.name
                              : null,
                          categoryById: data.categoryById,
                          walletById: data.walletById,
                          contactById: data.contactById,
                          isBusy: data.isLoading,
                          isTopOfDay: txIndex == 0,
                        ),
                        if (txIndex < dayGroups[groupIndex].transactions.length - 1)
                          Divider(height: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
                      ],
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

/// Adaptive filter bar hosting the content search input, wallet dropdown, and category dropdown.
class _LedgerFilterBar extends StatelessWidget {
  /// Creates the ledger transaction filter bar.
  const _LedgerFilterBar();

  @override
  Widget build(BuildContext context) {
    final isCompact = context.windowSize.isCompact;

    if (isCompact) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _TransactionSearchField(),
          AppGaps.formField,
          _WalletFilterDropdown(),
          AppGaps.formField,
          _CategoryFilterDropdown(),
        ],
      );
    }

    return const Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(flex: _searchFieldFlex, child: _TransactionSearchField()),
        AppGaps.inlineControl,
        Expanded(child: _WalletFilterDropdown()),
        AppGaps.inlineControl,
        Expanded(child: _CategoryFilterDropdown()),
      ],
    );
  }
}

/// Dropdown filtering monthly transactions by source or destination wallet.
class _WalletFilterDropdown extends StatelessWidget {
  /// Creates the wallet filter dropdown.
  const _WalletFilterDropdown();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocSelector<LedgerBloc, LedgerState, ({List<Wallet> wallets, String? selectedWalletId, bool isLoading})>(
      selector: (state) =>
          (wallets: state.wallets, selectedWalletId: state.selectedWalletId, isLoading: state.isLoading),
      builder: (context, view) {
        final effectiveSelection =
            view.selectedWalletId != null && view.wallets.any((w) => w.id == view.selectedWalletId)
            ? view.selectedWalletId
            : null;

        return KeyedSubtree(
          key: Key(AppKeys.ledger.walletFilter),
          child: DropdownMenu<String?>(
            key: ValueKey((effectiveSelection, view.wallets.length)),
            expandedInsets: EdgeInsets.zero,
            initialSelection: effectiveSelection,
            menuHeight: AppSize.dropdownMenuMaxHeight,
            requestFocusOnTap: false,
            enableFilter: false,
            enableSearch: false,
            enabled: !view.isLoading,
            label: Text(l10n.ledger_form_walletLabel),
            inputDecorationTheme: const InputDecorationTheme(isDense: true, border: OutlineInputBorder()),
            dropdownMenuEntries: [
              DropdownMenuEntry<String?>(value: null, label: l10n.ledger_filter_allWallets),
              for (final wallet in view.wallets) DropdownMenuEntry<String?>(value: wallet.id, label: wallet.name),
            ],
            onSelected: (value) {
              if (value == view.selectedWalletId) return;
              context.read<LedgerBloc>().add(LedgerEvent.walletFilterChanged(value));
            },
          ),
        );
      },
    );
  }
}

/// Dropdown filtering monthly transactions by category (selecting a parent category includes its subcategories).
class _CategoryFilterDropdown extends StatelessWidget {
  /// Creates the category filter dropdown.
  const _CategoryFilterDropdown();

  /// Builds ordered dropdown entries grouping child categories beneath their parent category.
  List<DropdownMenuEntry<String?>> _buildEntries({
    required String allLabel,
    required List<Category> categories,
    required Map<String, Ledger> ledgerById,
    required bool includeLedgerSuffix,
  }) {
    final parents = categories.where((c) => c.parentId == null).toList(growable: false);
    final childrenByParent = <String, List<Category>>{};
    final parentIds = <String>{for (final parent in parents) parent.id};
    final orphans = <Category>[];

    for (final category in categories) {
      final parentId = category.parentId;
      if (parentId == null) continue;
      if (parentIds.contains(parentId)) {
        childrenByParent.putIfAbsent(parentId, () => <Category>[]).add(category);
      } else {
        orphans.add(category);
      }
    }

    String formatLabel(Category category, {Category? parent}) {
      final base = parent != null ? '${parent.name}$_subcategorySeparator${category.name}' : category.name;
      if (!includeLedgerSuffix) return base;
      final ledgerName = ledgerById[category.ledgerId]?.name;
      if (ledgerName == null || ledgerName.isEmpty) return base;
      return '$base ($ledgerName)';
    }

    final entries = <DropdownMenuEntry<String?>>[DropdownMenuEntry<String?>(value: null, label: allLabel)];

    for (final parent in parents) {
      entries.add(DropdownMenuEntry<String?>(value: parent.id, label: formatLabel(parent)));
      final children = childrenByParent[parent.id];
      if (children != null) {
        for (final child in children) {
          entries.add(
            DropdownMenuEntry<String?>(
              value: child.id,
              label: formatLabel(child, parent: parent),
            ),
          );
        }
      }
    }
    for (final orphan in orphans) {
      entries.add(DropdownMenuEntry<String?>(value: orphan.id, label: formatLabel(orphan)));
    }
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocSelector<
      LedgerBloc,
      LedgerState,
      ({
        List<Category> categories,
        Map<String, Ledger> ledgerById,
        bool showAllLedgers,
        int ledgerCount,
        String? selectedCategoryId,
        bool isLoading,
      })
    >(
      selector: (state) => (
        categories: state.categories,
        ledgerById: state.ledgerById,
        showAllLedgers: state.showAllLedgers,
        ledgerCount: state.ledgers.length,
        selectedCategoryId: state.selectedCategoryId,
        isLoading: state.isLoading,
      ),
      builder: (context, view) {
        final effectiveSelection =
            view.selectedCategoryId != null && view.categories.any((c) => c.id == view.selectedCategoryId)
            ? view.selectedCategoryId
            : null;
        final entries = _buildEntries(
          allLabel: l10n.ledger_filter_allCategories,
          categories: view.categories,
          ledgerById: view.ledgerById,
          includeLedgerSuffix: view.showAllLedgers && view.ledgerCount > 1,
        );

        return KeyedSubtree(
          key: Key(AppKeys.ledger.categoryFilter),
          child: DropdownMenu<String?>(
            key: ValueKey((effectiveSelection, view.categories.length, view.showAllLedgers)),
            expandedInsets: EdgeInsets.zero,
            initialSelection: effectiveSelection,
            menuHeight: AppSize.dropdownMenuMaxHeight,
            requestFocusOnTap: false,
            enableFilter: false,
            enableSearch: false,
            enabled: !view.isLoading,
            label: Text(l10n.ledger_form_categoryLabel),
            inputDecorationTheme: const InputDecorationTheme(isDense: true, border: OutlineInputBorder()),
            dropdownMenuEntries: entries,
            onSelected: (value) {
              if (value == view.selectedCategoryId) return;
              context.read<LedgerBloc>().add(LedgerEvent.categoryFilterChanged(value));
            },
          ),
        );
      },
    );
  }
}

/// Debounced search input filtering monthly transactions by description and note content.
class _TransactionSearchField extends StatefulWidget {
  /// Creates the transaction search field.
  const _TransactionSearchField();

  @override
  State<_TransactionSearchField> createState() => _TransactionSearchFieldState();
}

/// Manages text input, debounce timer, and synchronization with [LedgerState.searchQuery].
class _TransactionSearchFieldState extends State<_TransactionSearchField> {
  /// Controller owning the search input text.
  late final TextEditingController _controller;

  /// Active debounce timer delaying search dispatches while the user types.
  Timer? _debounceTimer;

  /// Tracks whether the input currently contains non-empty text for toggling the clear button.
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    final initialQuery = context.read<LedgerBloc>().state.searchQuery;
    _controller = TextEditingController(text: initialQuery);
    _hasText = initialQuery.isNotEmpty;
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /// Schedules a debounced [LedgerEvent.searchQueryChanged] dispatch when the user edits the input.
  void _onChanged(String value) {
    final nextHasText = value.isNotEmpty;
    if (nextHasText != _hasText) {
      setState(() => _hasText = nextHasText);
    }
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_searchDebounceDuration, () {
      if (!mounted) return;
      context.read<LedgerBloc>().add(LedgerEvent.searchQueryChanged(value));
    });
  }

  /// Immediately dispatches [LedgerEvent.searchQueryChanged] when the user submits via keyboard.
  void _onSubmitted(String value) {
    _debounceTimer?.cancel();
    context.read<LedgerBloc>().add(LedgerEvent.searchQueryChanged(value));
  }

  /// Clears the search input and immediately dispatches an empty search query.
  void _onCleared() {
    _debounceTimer?.cancel();
    _controller.clear();
    if (_hasText) {
      setState(() => _hasText = false);
    }
    context.read<LedgerBloc>().add(const LedgerEvent.searchQueryChanged(''));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;

    return BlocListener<LedgerBloc, LedgerState>(
      listenWhen: (previous, current) => previous.searchQuery != current.searchQuery,
      listener: (context, state) {
        if (state.searchQuery.isEmpty && _controller.text.isNotEmpty) {
          _debounceTimer?.cancel();
          _controller.setTextIfChanged('');
          if (_hasText) {
            setState(() => _hasText = false);
          }
        }
      },
      child: TextField(
        key: Key(AppKeys.ledger.searchField),
        controller: _controller,
        textInputAction: TextInputAction.search,
        onChanged: _onChanged,
        onSubmitted: _onSubmitted,
        decoration: InputDecoration(
          isDense: true,
          hintText: l10n.ledger_search_hint,
          prefixIcon: Icon(LucideIcons.search, size: AppSize.smallIconSize, color: colors.onSurfaceVariant),
          suffixIcon: _hasText
              ? IconButton(
                  key: Key(AppKeys.ledger.searchClearButton),
                  tooltip: l10n.ledger_search_clear,
                  onPressed: _onCleared,
                  icon: Icon(LucideIcons.x, size: AppSize.smallIconSize, color: colors.onSurfaceVariant),
                )
              : null,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}

/// Segmented pill filter switching between transaction date and incurred date inside the transactions card.
class _DateBasisFilterBar extends StatelessWidget {
  /// Creates the date-basis segmented pill filter bar.
  const _DateBasisFilterBar({required this.activeDateBasis, required this.isBusy});

  /// Currently selected date basis.
  final TransactionDateBasis activeDateBasis;

  /// Whether an asynchronous ledger operation is currently in progress.
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppSegmentedTabBar<TransactionDateBasis>(
      key: Key(AppKeys.ledger.dateBasisToggle),
      selectedValue: activeDateBasis,
      enabled: !isBusy,
      items: [
        AppSegmentedTabItem(value: TransactionDateBasis.incurredAt, label: l10n.ledger_dateBasis_incurred),
        AppSegmentedTabItem(value: TransactionDateBasis.transactedAt, label: l10n.ledger_dateBasis_transacted),
      ],
      onSelected: (basis) => context.read<LedgerBloc>().add(LedgerEvent.dateBasisChanged(basis)),
    );
  }
}

/// Section header for a group of transactions occurring on the same calendar day.
class _DayGroupHeader extends StatelessWidget {
  /// Creates a day group header.
  const _DayGroupHeader({required this.date, required this.transactionCount, required this.dateFormat});

  /// Local calendar date for this group.
  final DateTime date;

  /// Number of transactions in this day group.
  final int transactionCount;

  /// Localized short date formatter.
  final DateFormat dateFormat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;

    return Padding(
      key: Key(AppKeys.ledger.dayGroupHeader(date)),
      padding: AppInsets.compactDivider,
      child: DecoratedBox(
        decoration: BoxDecoration(color: colors.surfaceContainerLow, borderRadius: AppCorner.compactControl),
        child: Padding(
          padding: AppInsets.segmentedTab,
          child: Row(
            children: [
              Icon(LucideIcons.calendar, size: AppSize.smallIconSize, color: colors.onSurfaceVariant),
              AppGaps.inlineItems,
              Expanded(
                child: Text(
                  dateFormat.format(date),
                  maxLines: _singleLine,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.labelLarge?.semiBold.copyWith(
                    color: colors.onSurface,
                    fontFamily: AppFontFamily.mono,
                  ),
                ),
              ),
              AppGaps.inlineItems,
              Text(
                l10n.settings_transactionCount(transactionCount),
                style: context.textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Actions available inside a transaction row's overflow menu.
enum _TransactionRowAction {
  /// Move the transaction to the top of its local calendar day.
  moveToTopOfDay,

  /// Open the edit transaction modal dialog.
  edit,

  /// Open the delete transaction confirmation dialog.
  delete,
}

/// Single transaction row showing direction badge, category or description, dedicated wallet column, amount, and actions.
class _TransactionListRow extends StatelessWidget {
  /// Creates a transaction row.
  const _TransactionListRow({
    required this.transaction,
    required this.categoryById,
    required this.walletById,
    required this.contactById,
    required this.isBusy,
    required this.isTopOfDay,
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

  /// User-owned contacts indexed by ID for rendering tagged people chips.
  final Map<String, Contact> contactById;

  /// Whether an asynchronous ledger operation is currently in progress.
  final bool isBusy;

  /// Whether [transaction] is already the topmost entry in its day group.
  final bool isTopOfDay;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final financial = context.financialColors;

    final sourceWallet = walletById[transaction.walletId];
    final sourceWalletName = sourceWallet?.name ?? l10n.ledger_unknownWallet;
    final destWallet = transaction.destinationWalletId != null ? walletById[transaction.destinationWalletId!] : null;
    final destWalletName = destWallet?.name ?? l10n.ledger_unknownWallet;
    final walletLabel = transaction.type == TransactionType.transfer
        ? l10n.ledger_transfer_route(sourceWalletName, destWalletName)
        : sourceWalletName;
    final walletColor = sourceWallet?.color != null && sourceWallet!.color!.trim().isNotEmpty
        ? resolveOptionalHexColor(sourceWallet.color, fallback: colors.onSurfaceVariant)
        : null;

    final categoryOrTypeLabel = _resolveCategoryOrTypeLabel(context);
    final description = transaction.description?.trim();
    final hasDescription = description != null && description.isNotEmpty;
    final title = hasDescription ? description : categoryOrTypeLabel;
    final subtitleParts = <String>[
      if (ledgerName != null && ledgerName!.isNotEmpty) ledgerName!,
      if (hasDescription) categoryOrTypeLabel,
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
    final directDebtContactName = transaction.debtContactName?.trim();
    final fallbackDebtContactName = transaction.debtContactId != null
        ? contactById[transaction.debtContactId!]?.name.trim()
        : null;
    final debtContactName = (directDebtContactName != null && directDebtContactName.isNotEmpty)
        ? directDebtContactName
        : (fallbackDebtContactName != null && fallbackDebtContactName.isNotEmpty ? fallbackDebtContactName : null);
    final taggedContacts = <Contact>[
      for (final contactId in transaction.contactIds)
        if (contactId != transaction.debtContactId) ?contactById[contactId],
    ];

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
        if (subtitle.isNotEmpty) ...[
          AppGaps.textPair,
          Text(
            subtitle,
            maxLines: _singleLine,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
        if (note != null && note.isNotEmpty) ...[
          AppGaps.textPair,
          Text(
            note,
            maxLines: _notePreviewMaxLines,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
        if (transaction.reminderAt != null) ...[
          AppGaps.textPair,
          DecoratedBox(
            key: Key(AppKeys.ledger.transactionReminderChip(transaction.id)),
            decoration: BoxDecoration(
              color: transaction.reminderStatus == ReminderStatus.completed
                  ? colors.surfaceContainerHighest
                  : financial.warningContainer,
              borderRadius: AppCorner.badge,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppGapSize.inlineItems, vertical: AppGapSize.textPair),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    transaction.reminderStatus == ReminderStatus.completed
                        ? LucideIcons.circleCheck
                        : LucideIcons.bellRing,
                    size: AppSize.colorDotSize,
                    color: transaction.reminderStatus == ReminderStatus.completed
                        ? colors.onSurfaceVariant
                        : financial.onWarningContainer,
                  ),
                  AppGaps.tightInlineItems,
                  Text(
                    l10n.ledger_reminderChip(
                      DateFormat(l10n.settings_shortDate).format(transaction.reminderAt!.toLocal()),
                    ),
                    style: context.textTheme.labelSmall?.copyWith(
                      color: transaction.reminderStatus == ReminderStatus.completed
                          ? colors.onSurfaceVariant
                          : financial.onWarningContainer,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (debtContactName != null || taggedContacts.isNotEmpty) ...[
          AppGaps.textPair,
          Wrap(
            spacing: AppGapSize.textPair,
            runSpacing: AppGapSize.textPair,
            children: [
              if (debtContactName != null)
                DecoratedBox(
                  key: Key(AppKeys.ledger.transactionDebtContactChip(transaction.id)),
                  decoration: BoxDecoration(color: colors.tertiaryContainer, borderRadius: AppCorner.badge),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppGapSize.inlineItems,
                      vertical: AppGapSize.textPair,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(LucideIcons.user, size: AppSize.colorDotSize, color: colors.onTertiaryContainer),
                        AppGaps.tightInlineItems,
                        Text(
                          debtContactName,
                          style: context.textTheme.labelSmall?.copyWith(color: colors.onTertiaryContainer),
                        ),
                      ],
                    ),
                  ),
                ),
              for (final contact in taggedContacts)
                DecoratedBox(
                  key: Key(AppKeys.ledger.transactionTagChip(transaction.id, contact.id)),
                  decoration: BoxDecoration(color: colors.secondaryContainer, borderRadius: AppCorner.badge),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppGapSize.inlineItems,
                      vertical: AppGapSize.textPair,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(LucideIcons.user, size: AppSize.colorDotSize, color: colors.onSecondaryContainer),
                        AppGaps.tightInlineItems,
                        Text(
                          contact.name,
                          style: context.textTheme.labelSmall?.copyWith(color: colors.onSecondaryContainer),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );

    final walletColumn = _WalletColumn(
      key: Key(AppKeys.ledger.transactionWalletColumn(transaction.id)),
      label: walletLabel,
      color: walletColor,
    );

    final amountText = Text(
      formattedAmount,
      maxLines: _singleLine,
      style: context.textTheme.titleSmall?.semiBold.copyWith(color: amountColor, fontFamily: AppFontFamily.mono),
    );

    final actionButtons = PopupMenuButton<_TransactionRowAction>(
      key: Key(AppKeys.ledger.transactionActionsButton(transaction.id)),
      tooltip: isDebtTx ? l10n.ledger_debtTransactionLockedTooltip : l10n.ledger_action_more,
      enabled: !isBusy && !isDebtTx,
      icon: const Icon(LucideIcons.ellipsisVertical, size: AppSize.smallIconSize),
      onSelected: (action) {
        switch (action) {
          case _TransactionRowAction.moveToTopOfDay:
            context.read<LedgerBloc>().add(LedgerEvent.transactionMovedToTopOfDay(transaction));
          case _TransactionRowAction.edit:
            unawaited(openEditTransactionDialog(context, transaction));
          case _TransactionRowAction.delete:
            unawaited(openDeleteTransactionDialog(context, transaction: transaction, title: title));
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem<_TransactionRowAction>(
          key: Key(AppKeys.ledger.moveTransactionToTopButton(transaction.id)),
          value: _TransactionRowAction.moveToTopOfDay,
          enabled: !isTopOfDay,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(LucideIcons.arrowUpToLine, size: AppSize.smallIconSize),
              AppGaps.inlineItems,
              Text(l10n.ledger_action_moveToTopOfDay),
            ],
          ),
        ),
        PopupMenuItem<_TransactionRowAction>(
          key: Key(AppKeys.ledger.editTransactionButton(transaction.id)),
          value: _TransactionRowAction.edit,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(LucideIcons.pencil, size: AppSize.smallIconSize),
              AppGaps.inlineItems,
              Text(l10n.settings_action_edit),
            ],
          ),
        ),
        PopupMenuItem<_TransactionRowAction>(
          key: Key(AppKeys.ledger.deleteTransactionButton(transaction.id)),
          value: _TransactionRowAction.delete,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.trash2, size: AppSize.smallIconSize, color: colors.error),
              AppGaps.inlineItems,
              Text(l10n.settings_action_delete, style: TextStyle(color: colors.error)),
            ],
          ),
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
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: walletColumn),
                    AppGaps.inlineControl,
                    amountText,
                  ],
                ),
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
              SizedBox(width: _walletColumnWidth, child: walletColumn),
              AppGaps.inlineControl,
              SizedBox(
                width: _amountColumnWidth,
                child: FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerEnd, child: amountText),
              ),
              AppGaps.inlineItems,
              actionButtons,
            ],
          );
        },
      ),
    );
  }

  /// Resolves the category hierarchy or transaction type label for [transaction].
  String _resolveCategoryOrTypeLabel(BuildContext context) {
    final l10n = context.l10n;
    if (transaction.type == TransactionType.transfer || transaction.type.isDebtCashFlow) {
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

/// Dedicated column cell displaying the transaction's wallet or transfer route.
class _WalletColumn extends StatelessWidget {
  /// Creates a wallet column cell.
  const _WalletColumn({required this.label, this.color, super.key});

  /// Wallet name or transfer route text.
  final String label;

  /// Optional custom display color configured on the source wallet.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final accentColor = color ?? colors.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(LucideIcons.wallet, size: AppSize.smallIconSize, color: accentColor),
        AppGaps.inlineItems,
        Flexible(
          child: Text(
            label,
            maxLines: _singleLine,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodySmall?.copyWith(
              color: accentColor,
              fontWeight: color != null ? FontWeight.w500 : null,
            ),
          ),
        ),
      ],
    );
  }
}
