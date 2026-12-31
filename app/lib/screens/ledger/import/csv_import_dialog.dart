import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../base/base.dart';
import '../../../constants/constants.dart';
import '../../../di/injection.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../../../models/models.dart';
import '../../../widgets/widgets.dart';
import '../bloc/ledger_bloc.dart';
import 'bloc/csv_import_bloc.dart';
import 'models/models.dart';

/// Maximum number of valid rows displayed in the preview table.
const _maxPreviewRows = 50;

/// Maximum height of the scrollable dialog body.
const _dialogMaxBodyHeight = 520.0;

/// Hairline border thickness for panels and dividers inside the CSV import dialog.
const _hairlineWidth = 1.0;

/// Single-line cap for compact labels and numeric values.
const _singleLine = 1;

/// ISO 4217 currency code used across the VND CSV importer.
const _vndCurrencyCode = 'VND';

/// Prefix sign for positive income amounts.
const _positivePrefix = '+';

/// Prefix sign for negative expense amounts.
const _negativePrefix = '-';

/// Opens the CSV transaction import wizard dialog and returns `true` when transactions were imported.
Future<bool> showCsvImportDialog(BuildContext context) async {
  final ledgerState = context.read<LedgerBloc>().state;
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => BlocProvider<CsvImportBloc>(
      create: (_) => getIt<CsvImportBloc>()
        ..add(
          CsvImportEvent.started(
            ledgers: ledgerState.ledgers,
            wallets: ledgerState.wallets,
            categories: ledgerState.categories,
            contacts: ledgerState.contacts,
            defaultLedgerId: ledgerState.selectedLedgerId,
          ),
        ),
      child: const _CsvImportDialog(),
    ),
  );
  return result ?? false;
}

/// Modal wizard dialog guiding the user through CSV selection, entity resolution, preview, and bulk import.
class _CsvImportDialog extends StatelessWidget {
  const _CsvImportDialog();

  /// Prompts the user to pick a `.csv` file and dispatches [CsvImportEvent.fileLoaded].
  Future<void> _pickCsvFile(BuildContext context) async {
    final bloc = context.read<CsvImportBloc>();
    final l10n = context.l10n;
    const typeGroup = XTypeGroup(label: 'CSV', extensions: <String>['csv']);
    try {
      final file = await openFile(acceptedTypeGroups: const <XTypeGroup>[typeGroup]);
      if (file == null || bloc.isClosed) return;

      final bytes = await file.readAsBytes();
      final content = utf8.decode(bytes, allowMalformed: true);
      if (bloc.isClosed) return;
      bloc.add(CsvImportEvent.fileLoaded(fileName: file.name, content: content));
    } on Exception {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.ledger_import_fileReadError)));
    }
  }

  /// Copies the sample 9-column CSV template to the clipboard and notifies the user.
  Future<void> _copySampleCsv(BuildContext context) async {
    final l10n = context.l10n;
    await Clipboard.setData(const ClipboardData(text: CsvTransactionParser.sampleCsvContent));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.ledger_import_sampleCopied)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;

    return BlocErrorListener<CsvImportBloc, CsvImportState>(
      child: Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppContentWidth.reading),
          child: Padding(
            padding: AppInsets.featureCard,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(LucideIcons.fileSpreadsheet, size: AppSize.navIconSize, color: colors.primary),
                    AppGaps.inlineControl,
                    Expanded(
                      child: Text(
                        l10n.ledger_import_dialogTitle,
                        style: context.textTheme.titleLarge?.semiBold,
                        maxLines: _singleLine,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    BlocSelector<CsvImportBloc, CsvImportState, bool>(
                      selector: (state) => state.isLoading,
                      builder: (context, isLoading) => IconButton(
                        tooltip: l10n.common_cancel,
                        onPressed: isLoading ? null : () => Navigator.of(context).pop(false),
                        icon: const Icon(LucideIcons.x, size: AppSize.smallIconSize),
                      ),
                    ),
                  ],
                ),
                AppGaps.formField,
                const _StepIndicator(),
                AppGaps.contentBlock,
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: _dialogMaxBodyHeight),
                    child: BlocBuilder<CsvImportBloc, CsvImportState>(
                      buildWhen: (previous, current) => previous.step != current.step,
                      builder: (context, state) => switch (state.step) {
                        CsvImportStep.selectFile => _SelectFileStep(
                          onPickFile: () => _pickCsvFile(context),
                          onCopySample: () => _copySampleCsv(context),
                        ),
                        CsvImportStep.resolveEntities => const _ResolveEntitiesStep(),
                        CsvImportStep.preview => _PreviewStep(onPickAnotherFile: () => _pickCsvFile(context)),
                        CsvImportStep.completed => const _CompletedStep(),
                      },
                    ),
                  ),
                ),
                AppGaps.contentBlock,
                const _DialogFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact horizontal indicator showing the active wizard step.
class _StepIndicator extends StatelessWidget {
  const _StepIndicator();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;

    return BlocSelector<CsvImportBloc, CsvImportState, CsvImportStep>(
      selector: (state) => state.step,
      builder: (context, step) {
        if (step == CsvImportStep.completed) return const SizedBox.shrink();

        final items = <(CsvImportStep, String)>[
          (CsvImportStep.selectFile, l10n.ledger_import_stepSelectFile),
          (CsvImportStep.resolveEntities, l10n.ledger_import_stepResolve),
          (CsvImportStep.preview, l10n.ledger_import_stepPreview),
        ];

        return Wrap(
          spacing: AppGapSize.inlineItems,
          runSpacing: AppGapSize.inlineItems,
          children: [
            for (final (itemStep, label) in items)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: step == itemStep ? colors.primaryContainer : colors.surfaceContainerLow,
                  borderRadius: AppCorner.compactControl,
                  border: Border.all(
                    color: step == itemStep ? colors.primary : colors.outlineVariant,
                    width: _hairlineWidth,
                  ),
                ),
                child: Padding(
                  padding: AppInsets.segmentedTab,
                  child: Text(
                    label,
                    style: context.textTheme.labelMedium?.copyWith(
                      color: step == itemStep ? colors.onPrimaryContainer : colors.onSurfaceVariant,
                      fontWeight: step == itemStep ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Step 1: Select a `.csv` file and configure default ledger/wallet fallbacks.
class _SelectFileStep extends StatelessWidget {
  const _SelectFileStep({required this.onPickFile, required this.onCopySample});

  final VoidCallback onPickFile;
  final VoidCallback onCopySample;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: AppCorner.card,
              border: Border.all(color: colors.outlineVariant, width: _hairlineWidth),
            ),
            child: Padding(
              padding: AppInsets.card,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.ledger_import_formatTitle, style: context.textTheme.titleSmall?.semiBold),
                  AppGaps.items,
                  SelectableText(
                    l10n.ledger_import_formatColumns,
                    style: context.textTheme.bodyMedium?.copyWith(
                      fontFamily: AppFontFamily.mono,
                      color: colors.primary,
                    ),
                  ),
                  AppGaps.items,
                  Text(
                    l10n.ledger_import_formatHint,
                    style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  AppGaps.formField,
                  Wrap(
                    spacing: AppGapSize.inlineControl,
                    runSpacing: AppGapSize.inlineItems,
                    children: [
                      AppButton(
                        key: Key(AppKeys.ledger.importPickFileButton),
                        label: l10n.ledger_import_pickFileButton,
                        icon: const Icon(LucideIcons.upload, size: AppSize.smallIconSize),
                        onPressed: onPickFile,
                      ),
                      AppButton(
                        label: l10n.ledger_import_copySampleButton,
                        variant: AppButtonVariant.secondary,
                        icon: const Icon(LucideIcons.copy, size: AppSize.smallIconSize),
                        onPressed: onCopySample,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          AppGaps.contentBlock,
          BlocBuilder<CsvImportBloc, CsvImportState>(
            buildWhen: (previous, current) =>
                previous.ledgers != current.ledgers ||
                previous.wallets != current.wallets ||
                previous.defaultLedgerId != current.defaultLedgerId ||
                previous.defaultWalletId != current.defaultWalletId,
            builder: (context, state) {
              return Wrap(
                spacing: AppGapSize.contentGroup,
                runSpacing: AppGapSize.formField,
                children: [
                  if (state.ledgers.isNotEmpty)
                    DropdownMenu<String?>(
                      initialSelection: state.defaultLedgerId,
                      menuHeight: AppSize.dropdownMenuMaxHeight,
                      requestFocusOnTap: false,
                      enableFilter: false,
                      enableSearch: false,
                      label: Text(l10n.ledger_import_defaultLedgerLabel),
                      inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
                      dropdownMenuEntries: [
                        for (final ledger in state.ledgers)
                          DropdownMenuEntry<String?>(value: ledger.id, label: ledger.name),
                      ],
                      onSelected: (value) =>
                          context.read<CsvImportBloc>().add(CsvImportEvent.defaultLedgerChanged(value)),
                    ),
                  if (state.wallets.isNotEmpty)
                    DropdownMenu<String?>(
                      initialSelection: state.defaultWalletId,
                      menuHeight: AppSize.dropdownMenuMaxHeight,
                      requestFocusOnTap: false,
                      enableFilter: false,
                      enableSearch: false,
                      label: Text(l10n.ledger_import_defaultWalletLabel),
                      inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
                      dropdownMenuEntries: [
                        for (final wallet in state.wallets)
                          DropdownMenuEntry<String?>(value: wallet.id, label: wallet.name),
                      ],
                      onSelected: (value) =>
                          context.read<CsvImportBloc>().add(CsvImportEvent.defaultWalletChanged(value)),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Step 2: Lets the user choose between creating new entities or mapping to existing ones.
class _ResolveEntitiesStep extends StatelessWidget {
  const _ResolveEntitiesStep();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;

    return BlocBuilder<CsvImportBloc, CsvImportState>(
      buildWhen: (previous, current) =>
          previous.missingLedgers != current.missingLedgers ||
          previous.missingWallets != current.missingWallets ||
          previous.missingCategories != current.missingCategories ||
          previous.missingSubcategories != current.missingSubcategories ||
          previous.missingContacts != current.missingContacts ||
          previous.ledgerResolutions != current.ledgerResolutions ||
          previous.walletResolutions != current.walletResolutions ||
          previous.categoryResolutions != current.categoryResolutions ||
          previous.subcategoryResolutions != current.subcategoryResolutions ||
          previous.contactResolutions != current.contactResolutions,
      builder: (context, state) {
        final bloc = context.read<CsvImportBloc>();

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.ledger_import_resolveSubtitle,
                style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
              ),
              AppGaps.contentBlock,
              if (state.missingLedgers.isNotEmpty) ...[
                _ResolutionSectionHeader(title: l10n.ledger_import_sectionLedgers(state.missingLedgers.length)),
                AppGaps.items,
                for (final item in state.missingLedgers) ...[
                  _EntityResolutionRow(
                    title: item.displayName,
                    rowCount: item.rowCount,
                    resolution:
                        state.ledgerResolutions[item.key] ??
                        const CsvEntityResolution(mode: CsvEntityResolutionMode.createNew),
                    existingOptions: [for (final l in state.ledgers) (l.id, l.name)],
                    onChanged: (resolution) =>
                        bloc.add(CsvImportEvent.ledgerResolutionChanged(key: item.key, resolution: resolution)),
                  ),
                  AppGaps.items,
                ],
                AppGaps.formField,
              ],
              if (state.missingWallets.isNotEmpty) ...[
                _ResolutionSectionHeader(title: l10n.ledger_import_sectionWallets(state.missingWallets.length)),
                AppGaps.items,
                for (final item in state.missingWallets) ...[
                  _EntityResolutionRow(
                    title: item.displayName,
                    rowCount: item.rowCount,
                    resolution:
                        state.walletResolutions[item.key] ??
                        const CsvEntityResolution(mode: CsvEntityResolutionMode.createNew),
                    existingOptions: [for (final w in state.wallets) (w.id, w.name)],
                    onChanged: (resolution) =>
                        bloc.add(CsvImportEvent.walletResolutionChanged(key: item.key, resolution: resolution)),
                  ),
                  AppGaps.items,
                ],
                AppGaps.formField,
              ],
              if (state.missingCategories.isNotEmpty) ...[
                _ResolutionSectionHeader(title: l10n.ledger_import_sectionCategories(state.missingCategories.length)),
                AppGaps.items,
                for (final item in state.missingCategories) ...[
                  _EntityResolutionRow(
                    title: item.displayName,
                    subtitle:
                        '${item.ledgerDisplayName} · ${item.type == CategoryType.income ? l10n.transaction_type_income : l10n.transaction_type_expense}',
                    rowCount: item.rowCount,
                    resolution:
                        state.categoryResolutions[item.key] ??
                        const CsvEntityResolution(mode: CsvEntityResolutionMode.createNew),
                    existingOptions: item.existingLedgerId == null
                        ? const <(String, String)>[]
                        : [
                            for (final c in state.categories.where(
                              (c) => c.ledgerId == item.existingLedgerId && c.type == item.type && c.parentId == null,
                            ))
                              (c.id, c.name),
                          ],
                    onChanged: (resolution) =>
                        bloc.add(CsvImportEvent.categoryResolutionChanged(key: item.key, resolution: resolution)),
                  ),
                  AppGaps.items,
                ],
                AppGaps.formField,
              ],
              if (state.missingSubcategories.isNotEmpty) ...[
                _ResolutionSectionHeader(
                  title: l10n.ledger_import_sectionSubcategories(state.missingSubcategories.length),
                ),
                AppGaps.items,
                for (final item in state.missingSubcategories) ...[
                  _EntityResolutionRow(
                    title: item.displayName,
                    subtitle: '${item.ledgerDisplayName} · ${item.parentDisplayName}',
                    rowCount: item.rowCount,
                    resolution:
                        state.subcategoryResolutions[item.key] ??
                        const CsvEntityResolution(mode: CsvEntityResolutionMode.createNew),
                    existingOptions: (item.existingLedgerId == null || item.existingParentId == null)
                        ? const <(String, String)>[]
                        : [
                            for (final c in state.categories.where(
                              (c) =>
                                  c.ledgerId == item.existingLedgerId &&
                                  c.type == item.type &&
                                  c.parentId == item.existingParentId,
                            ))
                              (c.id, c.name),
                          ],
                    skipLabel: l10n.ledger_import_actionUseParentCategory,
                    onChanged: (resolution) =>
                        bloc.add(CsvImportEvent.subcategoryResolutionChanged(key: item.key, resolution: resolution)),
                  ),
                  AppGaps.items,
                ],
                AppGaps.formField,
              ],
              if (state.missingContacts.isNotEmpty) ...[
                _ResolutionSectionHeader(title: l10n.ledger_import_sectionContacts(state.missingContacts.length)),
                AppGaps.items,
                for (final item in state.missingContacts) ...[
                  _EntityResolutionRow(
                    title: item.displayName,
                    rowCount: item.rowCount,
                    resolution:
                        state.contactResolutions[item.key] ??
                        const CsvEntityResolution(mode: CsvEntityResolutionMode.createNew),
                    existingOptions: [for (final c in state.contacts) (c.id, c.name)],
                    skipLabel: l10n.ledger_import_actionSkipContact,
                    onChanged: (resolution) =>
                        bloc.add(CsvImportEvent.contactResolutionChanged(key: item.key, resolution: resolution)),
                  ),
                  AppGaps.items,
                ],
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Section heading inside the entity resolution step.
class _ResolutionSectionHeader extends StatelessWidget {
  const _ResolutionSectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(title, style: context.textTheme.titleSmall?.semiBold);
  }
}

/// Interactive row allowing the user to create a new entity, map to an existing one, or optionally skip.
class _EntityResolutionRow extends StatelessWidget {
  const _EntityResolutionRow({
    required this.title,
    required this.rowCount,
    required this.resolution,
    required this.existingOptions,
    required this.onChanged,
    this.subtitle,
    this.skipLabel,
  });

  final String title;
  final String? subtitle;
  final int rowCount;
  final CsvEntityResolution resolution;
  final List<(String, String)> existingOptions;
  final String? skipLabel;
  final ValueChanged<CsvEntityResolution> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final canMapExisting = existingOptions.isNotEmpty;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: AppCorner.compactControl,
        border: Border.all(color: colors.outlineVariant, width: _hairlineWidth),
      ),
      child: Padding(
        padding: AppInsets.card,
        child: Wrap(
          spacing: AppGapSize.inlineControl,
          runSpacing: AppGapSize.inlineItems,
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$title (${l10n.ledger_import_rowsCount(rowCount)})',
                  style: context.textTheme.bodyMedium?.semiBold,
                ),
                if (subtitle != null)
                  Text(subtitle!, style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
              ],
            ),
            Wrap(
              spacing: AppGapSize.inlineItems,
              runSpacing: AppGapSize.inlineItems,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                DropdownMenu<CsvEntityResolutionMode>(
                  key: ValueKey((title, resolution.mode)),
                  initialSelection: resolution.mode,
                  requestFocusOnTap: false,
                  enableFilter: false,
                  enableSearch: false,
                  inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder(), isDense: true),
                  dropdownMenuEntries: [
                    DropdownMenuEntry<CsvEntityResolutionMode>(
                      value: CsvEntityResolutionMode.createNew,
                      label: l10n.ledger_import_actionCreateNew,
                    ),
                    if (canMapExisting)
                      DropdownMenuEntry<CsvEntityResolutionMode>(
                        value: CsvEntityResolutionMode.mapExisting,
                        label: l10n.ledger_import_actionMapExisting,
                      ),
                    if (skipLabel != null)
                      DropdownMenuEntry<CsvEntityResolutionMode>(
                        value: CsvEntityResolutionMode.skip,
                        label: skipLabel!,
                      ),
                  ],
                  onSelected: (mode) {
                    if (mode == null) return;
                    if (mode == CsvEntityResolutionMode.mapExisting) {
                      final defaultId = existingOptions.any((o) => o.$1 == resolution.existingId)
                          ? resolution.existingId
                          : existingOptions.firstOrNull?.$1;
                      onChanged(CsvEntityResolution(mode: mode, existingId: defaultId));
                    } else {
                      onChanged(CsvEntityResolution(mode: mode));
                    }
                  },
                ),
                if (resolution.mode == CsvEntityResolutionMode.mapExisting && canMapExisting)
                  DropdownMenu<String>(
                    key: ValueKey((title, resolution.existingId, existingOptions.length)),
                    initialSelection: existingOptions.any((o) => o.$1 == resolution.existingId)
                        ? resolution.existingId
                        : existingOptions.first.$1,
                    menuHeight: AppSize.dropdownMenuMaxHeight,
                    requestFocusOnTap: false,
                    enableFilter: false,
                    enableSearch: false,
                    hintText: l10n.ledger_import_selectExistingPlaceholder,
                    inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder(), isDense: true),
                    dropdownMenuEntries: [
                      for (final (id, name) in existingOptions) DropdownMenuEntry<String>(value: id, label: name),
                    ],
                    onSelected: (id) {
                      if (id == null) return;
                      onChanged(CsvEntityResolution(mode: CsvEntityResolutionMode.mapExisting, existingId: id));
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Step 3: Preview valid rows, summary KPIs, and skipped row errors with exact row numbers and reasons.
class _PreviewStep extends StatelessWidget {
  const _PreviewStep({required this.onPickAnotherFile});

  final VoidCallback onPickAnotherFile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final financialColors = context.financialColors;
    final dateFormat = DateFormat(l10n.settings_shortDate);

    return BlocBuilder<CsvImportBloc, CsvImportState>(
      buildWhen: (previous, current) =>
          previous.fileName != current.fileName ||
          previous.importableRows != current.importableRows ||
          previous.rowErrors != current.rowErrors ||
          previous.defaultLedgerId != current.defaultLedgerId ||
          previous.defaultWalletId != current.defaultWalletId ||
          previous.ledgerResolutions != current.ledgerResolutions ||
          previous.walletResolutions != current.walletResolutions ||
          previous.categoryResolutions != current.categoryResolutions ||
          previous.subcategoryResolutions != current.subcategoryResolutions ||
          previous.contactResolutions != current.contactResolutions,
      builder: (context, state) {
        final previewRows = state.resolvePreviewRows(
          limit: _maxPreviewRows,
          fallbackCategoryLabel: l10n.ledger_import_fallbackCategory,
        );

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (state.fileName != null) ...[
                Row(
                  children: [
                    Icon(LucideIcons.fileText, size: AppSize.smallIconSize, color: colors.onSurfaceVariant),
                    AppGaps.inlineItems,
                    Expanded(
                      child: Text(
                        state.fileName!,
                        style: context.textTheme.bodyMedium?.semiBold,
                        maxLines: _singleLine,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    AppButton(
                      label: l10n.ledger_import_pickAnotherFile,
                      variant: AppButtonVariant.tertiary,
                      size: AppButtonSize.small,
                      onPressed: onPickAnotherFile,
                    ),
                  ],
                ),
                AppGaps.formField,
              ],
              Wrap(
                spacing: AppGapSize.inlineControl,
                runSpacing: AppGapSize.inlineItems,
                children: [
                  _SummaryPill(
                    label: l10n.ledger_import_validRowsLabel,
                    value: '${state.importableRows.length}',
                    color: colors.primary,
                    backgroundColor: colors.primaryContainer,
                  ),
                  _SummaryPill(
                    label: l10n.ledger_summary_income,
                    value: '$_positivePrefix${formatMinorCurrency(state.totalIncomeMinor, _vndCurrencyCode)}',
                    color: financialColors.onPositiveContainer,
                    backgroundColor: financialColors.positiveContainer,
                  ),
                  _SummaryPill(
                    label: l10n.ledger_summary_expense,
                    value: '$_negativePrefix${formatMinorCurrency(state.totalExpenseMinor, _vndCurrencyCode)}',
                    color: financialColors.onNegativeContainer,
                    backgroundColor: financialColors.negativeContainer,
                  ),
                  if (state.rowErrors.isNotEmpty)
                    _SummaryPill(
                      label: l10n.ledger_import_skippedRowsLabel,
                      value: '${state.rowErrors.length}',
                      color: colors.onErrorContainer,
                      backgroundColor: colors.errorContainer,
                    ),
                ],
              ),
              if (state.rowErrors.isNotEmpty) ...[AppGaps.contentBlock, _SkippedRowsPanel(errors: state.rowErrors)],
              AppGaps.contentBlock,
              if (state.importableRows.isEmpty)
                Text(
                  l10n.ledger_import_noValidRows,
                  style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                )
              else ...[
                Text(
                  l10n.ledger_import_previewTableTitle(previewRows.length, state.importableRows.length),
                  style: context.textTheme.titleSmall?.semiBold,
                ),
                AppGaps.items,
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: AppCorner.compactControl,
                    border: Border.all(color: colors.outlineVariant, width: _hairlineWidth),
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < previewRows.length; i++) ...[
                        if (i > 0) Divider(height: _hairlineWidth, color: colors.outlineVariant),
                        _PreviewTransactionRow(row: previewRows[i], dateFormat: dateFormat),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Compact KPI badge used in the CSV import preview header.
class _SummaryPill extends StatelessWidget {
  const _SummaryPill({required this.label, required this.value, required this.color, required this.backgroundColor});

  final String label;
  final String value;
  final Color color;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: backgroundColor, borderRadius: AppCorner.compactControl),
      child: Padding(
        padding: AppInsets.compactControl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: context.textTheme.labelSmall?.copyWith(color: color)),
            Text(
              value,
              style: context.textTheme.titleSmall?.semiBold.copyWith(color: color, fontFamily: AppFontFamily.mono),
            ),
          ],
        ),
      ),
    );
  }
}

/// Banner listing every skipped CSV row with its 1-based file row number and localized error reason.
class _SkippedRowsPanel extends StatelessWidget {
  const _SkippedRowsPanel({required this.errors});

  final List<CsvImportRowError> errors;

  /// Maps [reason] to a localized human-readable explanation.
  String _localizeReason(AppLocalizations l10n, CsvImportErrorReason reason) => switch (reason) {
    CsvImportErrorReason.invalidDate => l10n.ledger_import_error_invalidDate,
    CsvImportErrorReason.invalidAmount => l10n.ledger_import_error_invalidAmount,
    CsvImportErrorReason.zeroAmount => l10n.ledger_import_error_zeroAmount,
    CsvImportErrorReason.descriptionTooLong => l10n.ledger_import_error_descriptionTooLong,
    CsvImportErrorReason.subcategoryWithoutParent => l10n.ledger_import_error_subcategoryWithoutParent,
    CsvImportErrorReason.missingLedger => l10n.ledger_import_error_missingLedger,
    CsvImportErrorReason.missingWallet => l10n.ledger_import_error_missingWallet,
  };

  /// Formats a single skipped row error message including its optional raw CSV value.
  String _formatErrorLine(AppLocalizations l10n, CsvImportRowError error) {
    final baseMessage = l10n.ledger_import_rowErrorLine(error.rowNumber, _localizeReason(l10n, error.reason));
    final rawValue = error.rawValue;
    return rawValue == null ? baseMessage : '$baseMessage ("$rawValue")';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: AppCorner.compactControl,
        border: Border.all(color: colors.error, width: _hairlineWidth),
      ),
      child: Padding(
        padding: AppInsets.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(LucideIcons.triangleAlert, size: AppSize.smallIconSize, color: colors.onErrorContainer),
                AppGaps.inlineItems,
                Expanded(
                  child: Text(
                    l10n.ledger_import_skippedSectionTitle(errors.length),
                    style: context.textTheme.titleSmall?.semiBold.copyWith(color: colors.onErrorContainer),
                  ),
                ),
              ],
            ),
            AppGaps.items,
            for (final error in errors)
              Padding(
                padding: AppInsets.compactDivider,
                child: Text(
                  _formatErrorLine(l10n, error),
                  style: context.textTheme.bodySmall?.copyWith(color: colors.onErrorContainer),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Compact single-row preview of one post-mapping CSV transaction.
class _PreviewTransactionRow extends StatelessWidget {
  const _PreviewTransactionRow({required this.row, required this.dateFormat});

  final CsvResolvedPreviewRow row;
  final DateFormat dateFormat;

  /// Formats [label] with a localized `(new)` suffix when [isNew] is `true`.
  String _formatLabel(String label, {required bool isNew, required String newTag}) =>
      isNew ? '$label ($newTag)' : label;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final financialColors = context.financialColors;
    final isIncome = row.type == TransactionType.income;
    final amountColor = isIncome ? financialColors.positive : financialColors.negative;
    final prefix = isIncome ? _positivePrefix : _negativePrefix;
    final newTag = l10n.ledger_import_newTag;

    final categoryParts = <String>[
      _formatLabel(row.categoryName, isNew: row.isNewCategory, newTag: newTag),
      if (row.subcategoryName != null) _formatLabel(row.subcategoryName!, isNew: row.isNewSubcategory, newTag: newTag),
    ];
    final contactLabels = [
      for (final contact in row.contacts) _formatLabel(contact.name, isNew: contact.isNew, newTag: newTag),
    ];
    final metadataParts = <String>[
      dateFormat.format(row.date),
      if (row.ledgerName.isNotEmpty) _formatLabel(row.ledgerName, isNew: row.isNewLedger, newTag: newTag),
      if (row.walletName.isNotEmpty) _formatLabel(row.walletName, isNew: row.isNewWallet, newTag: newTag),
      categoryParts.join(' · '),
      if (contactLabels.isNotEmpty) contactLabels.join(', '),
    ];

    return Padding(
      padding: AppInsets.card,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  row.description ?? categoryParts.join(' · '),
                  style: context.textTheme.bodyMedium?.semiBold,
                  maxLines: _singleLine,
                  overflow: TextOverflow.ellipsis,
                ),
                AppGaps.textPair,
                Text(
                  metadataParts.join(' · '),
                  style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  maxLines: _singleLine,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          AppGaps.inlineControl,
          Text(
            '$prefix${formatMinorCurrency(row.amountMinor, _vndCurrencyCode)}',
            style: context.textTheme.bodyMedium?.semiBold.copyWith(color: amountColor, fontFamily: AppFontFamily.mono),
          ),
        ],
      ),
    );
  }
}

/// Step 4: Completion summary displaying imported count, created entities, and skipped row reasons.
class _CompletedStep extends StatelessWidget {
  const _CompletedStep();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final financialColors = context.financialColors;

    return BlocBuilder<CsvImportBloc, CsvImportState>(
      buildWhen: (previous, current) =>
          previous.importedCount != current.importedCount ||
          previous.createdEntitiesCount != current.createdEntitiesCount ||
          previous.rowErrors != current.rowErrors,
      builder: (context, state) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(LucideIcons.circleCheck, size: AppSize.navIconSize, color: financialColors.positive),
                  AppGaps.inlineControl,
                  Expanded(child: Text(l10n.ledger_import_doneTitle, style: context.textTheme.titleMedium?.semiBold)),
                ],
              ),
              AppGaps.formField,
              Text(
                l10n.ledger_import_doneSummary(state.importedCount, state.rowErrors.length),
                style: context.textTheme.bodyMedium,
              ),
              if (state.createdEntitiesCount > 0) ...[
                AppGaps.items,
                Text(
                  l10n.ledger_import_doneCreatedEntities(state.createdEntitiesCount),
                  style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
                ),
              ],
              if (state.rowErrors.isNotEmpty) ...[AppGaps.contentBlock, _SkippedRowsPanel(errors: state.rowErrors)],
            ],
          ),
        );
      },
    );
  }
}

/// Footer action bar adapting to the active wizard step and loading state.
class _DialogFooter extends StatelessWidget {
  const _DialogFooter();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocBuilder<CsvImportBloc, CsvImportState>(
      buildWhen: (previous, current) =>
          previous.step != current.step ||
          previous.status != current.status ||
          previous.hasMissingEntities != current.hasMissingEntities ||
          previous.allResolutionsComplete != current.allResolutionsComplete ||
          previous.importableRows.length != current.importableRows.length,
      builder: (context, state) {
        final bloc = context.read<CsvImportBloc>();

        return Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: switch (state.step) {
            CsvImportStep.selectFile => [
              AppButton(
                label: l10n.common_cancel,
                variant: AppButtonVariant.tertiary,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ],
            CsvImportStep.resolveEntities => [
              AppButton(
                label: l10n.ledger_import_backButton,
                variant: AppButtonVariant.tertiary,
                onPressed: () => bloc.add(const CsvImportEvent.stepChanged(CsvImportStep.selectFile)),
              ),
              AppGaps.inlineItems,
              AppButton(
                key: Key(AppKeys.ledger.importContinueButton),
                label: l10n.ledger_import_continueButton,
                onPressed: state.allResolutionsComplete
                    ? () => bloc.add(const CsvImportEvent.stepChanged(CsvImportStep.preview))
                    : null,
              ),
            ],
            CsvImportStep.preview => [
              AppButton(
                label: l10n.ledger_import_backButton,
                variant: AppButtonVariant.tertiary,
                onPressed: state.isLoading
                    ? null
                    : () => bloc.add(
                        CsvImportEvent.stepChanged(
                          state.hasMissingEntities ? CsvImportStep.resolveEntities : CsvImportStep.selectFile,
                        ),
                      ),
              ),
              AppGaps.inlineItems,
              AppButton(
                key: Key(AppKeys.ledger.importConfirmButton),
                label: l10n.ledger_import_confirmButton(state.importableRows.length),
                icon: const Icon(LucideIcons.check, size: AppSize.smallIconSize),
                isLoading: state.isLoading,
                onPressed: state.canConfirmImport ? () => bloc.add(const CsvImportEvent.importConfirmed()) : null,
              ),
            ],
            CsvImportStep.completed => [
              AppButton(
                key: Key(AppKeys.ledger.importDoneButton),
                label: l10n.ledger_import_doneButton,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ],
          },
        );
      },
    );
  }
}
