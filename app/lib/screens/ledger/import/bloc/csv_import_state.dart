part of 'csv_import_bloc.dart';

/// Active wizard step in the CSV import dialog.
enum CsvImportStep {
  /// Step 1: Select a `.csv` file exported from Excel.
  selectFile,

  /// Step 2: Resolve unmatched ledgers, wallets, categories, subcategories, and contacts.
  resolveEntities,

  /// Step 3: Preview valid rows and skipped row errors before confirming import.
  preview,

  /// Step 4: Final summary after bulk import succeeds.
  completed,
}

/// Presentation state for the CSV transaction import wizard.
@freezed
abstract class CsvImportState with _$CsvImportState, AppStatusMixin {
  const CsvImportState._();

  /// Creates the CSV import presentation state.
  const factory CsvImportState({
    /// Status of the most recent asynchronous import operation.
    @Default(AppStatus.initial) AppStatus status,

    /// Presentation error emitted when an entity creation or bulk import RPC fails.
    AppError? error,

    /// Active wizard step displayed in the dialog.
    @Default(CsvImportStep.selectFile) CsvImportStep step,

    /// Existing VND ledgers available for matching or mapping.
    @Default(<Ledger>[]) List<Ledger> ledgers,

    /// Existing active VND wallets available for matching or mapping.
    @Default(<Wallet>[]) List<Wallet> wallets,

    /// Existing active categories across all user ledgers.
    @Default(<Category>[]) List<Category> categories,

    /// Existing active contacts available for tagging.
    @Default(<Contact>[]) List<Contact> contacts,

    /// Default VND ledger ID applied to rows with an empty `sổ cái` cell.
    String? defaultLedgerId,

    /// Default VND wallet ID applied to rows with an empty `ví` cell.
    String? defaultWalletId,

    /// Selected CSV file name, when loaded.
    String? fileName,

    /// Parsed CSV result (valid rows + syntax/validation errors).
    CsvImportParseResult? parseResult,

    /// Valid rows that can be imported after checking default ledger/wallet availability.
    @Default(<CsvImportRawRow>[]) List<CsvImportRawRow> importableRows,

    /// Combined list of all skipped rows (parse errors + missing default ledger/wallet errors).
    @Default(<CsvImportRowError>[]) List<CsvImportRowError> rowErrors,

    /// Unmatched ledger names requiring user confirmation (create new or map existing).
    @Default(<CsvMissingLedger>[]) List<CsvMissingLedger> missingLedgers,

    /// Unmatched wallet names requiring user confirmation (create new or map existing).
    @Default(<CsvMissingWallet>[]) List<CsvMissingWallet> missingWallets,

    /// Unmatched parent categories requiring user confirmation (create new or map existing).
    @Default(<CsvMissingCategory>[]) List<CsvMissingCategory> missingCategories,

    /// Unmatched subcategories requiring user confirmation (create new or map existing).
    @Default(<CsvMissingSubcategory>[]) List<CsvMissingSubcategory> missingSubcategories,

    /// Unmatched contact names requiring user confirmation (create new, map existing, or skip).
    @Default(<CsvMissingContact>[]) List<CsvMissingContact> missingContacts,

    /// User resolutions keyed by [CsvMissingLedger.key].
    @Default(<String, CsvEntityResolution>{}) Map<String, CsvEntityResolution> ledgerResolutions,

    /// User resolutions keyed by [CsvMissingWallet.key].
    @Default(<String, CsvEntityResolution>{}) Map<String, CsvEntityResolution> walletResolutions,

    /// User resolutions keyed by [CsvMissingCategory.key].
    @Default(<String, CsvEntityResolution>{}) Map<String, CsvEntityResolution> categoryResolutions,

    /// User resolutions keyed by [CsvMissingSubcategory.key].
    @Default(<String, CsvEntityResolution>{}) Map<String, CsvEntityResolution> subcategoryResolutions,

    /// User resolutions keyed by [CsvMissingContact.key].
    @Default(<String, CsvEntityResolution>{}) Map<String, CsvEntityResolution> contactResolutions,

    /// Total number of transactions successfully imported after completion.
    @Default(0) int importedCount,

    /// Total number of new entities (ledgers, wallets, categories, contacts) created during import.
    @Default(0) int createdEntitiesCount,
  }) = _CsvImportState;

  /// Whether any unmatched entity requires user resolution before previewing.
  bool get hasMissingEntities =>
      missingLedgers.isNotEmpty ||
      missingWallets.isNotEmpty ||
      missingCategories.isNotEmpty ||
      missingSubcategories.isNotEmpty ||
      missingContacts.isNotEmpty;

  /// Whether every missing entity currently has a complete resolution choice.
  bool get allResolutionsComplete =>
      missingLedgers.every((item) => ledgerResolutions[item.key]?.isComplete ?? false) &&
      missingWallets.every((item) => walletResolutions[item.key]?.isComplete ?? false) &&
      missingCategories.every((item) => categoryResolutions[item.key]?.isComplete ?? false) &&
      missingSubcategories.every((item) => subcategoryResolutions[item.key]?.isComplete ?? false) &&
      missingContacts.every((item) => contactResolutions[item.key]?.isComplete ?? false);

  /// Whether the import button should be enabled on the preview step.
  bool get canConfirmImport => !isLoading && importableRows.isNotEmpty && allResolutionsComplete;

  /// Total income in VND minor units across [importableRows].
  int get totalIncomeMinor => importableRows
      .where((row) => row.type == TransactionType.income)
      .fold<int>(0, (sum, row) => sum + row.amountMinor);

  /// Total expense in VND minor units across [importableRows].
  int get totalExpenseMinor => importableRows
      .where((row) => row.type == TransactionType.expense)
      .fold<int>(0, (sum, row) => sum + row.amountMinor);

  /// Computes post-mapping preview rows (up to [limit]) showing the exact names that will be saved to Moneta.
  List<CsvResolvedPreviewRow> resolvePreviewRows({required int limit, required String fallbackCategoryLabel}) {
    String norm(String value) => value.trim().toLowerCase();

    final ledgerById = <String, Ledger>{for (final l in ledgers) l.id: l};
    final ledgerByNorm = <String, Ledger>{for (final l in ledgers) norm(l.name): l};
    final walletById = <String, Wallet>{for (final w in wallets) w.id: w};
    final walletByNorm = <String, Wallet>{for (final w in wallets) norm(w.name): w};
    final categoryById = <String, Category>{for (final c in categories) c.id: c};
    final contactById = <String, Contact>{for (final c in contacts) c.id: c};
    final contactByNorm = <String, Contact>{for (final c in contacts) norm(c.name): c};

    final result = <CsvResolvedPreviewRow>[];
    for (final row in importableRows.take(limit)) {
      // 1. Ledger
      late final String ledgerName;
      late final String ledgerKey;
      late final String? existingLedgerId;
      late final bool isNewLedger;

      if (row.ledgerName == null) {
        existingLedgerId = defaultLedgerId;
        ledgerKey = existingLedgerId ?? '';
        ledgerName = ledgerById[existingLedgerId]?.name ?? '';
        isNewLedger = false;
      } else {
        final normLedger = norm(row.ledgerName!);
        final matched = ledgerByNorm[normLedger];
        if (matched != null) {
          existingLedgerId = matched.id;
          ledgerKey = matched.id;
          ledgerName = matched.name;
          isNewLedger = false;
        } else {
          final res = ledgerResolutions[normLedger];
          if (res != null && res.mode == CsvEntityResolutionMode.mapExisting && res.existingId != null) {
            existingLedgerId = res.existingId;
            ledgerKey = existingLedgerId!;
            ledgerName = ledgerById[existingLedgerId]?.name ?? row.ledgerName!;
            isNewLedger = false;
          } else {
            existingLedgerId = null;
            ledgerKey = '$_newLedgerPrefix$normLedger';
            ledgerName = row.ledgerName!;
            isNewLedger = true;
          }
        }
      }

      // 2. Wallet
      late final String walletName;
      late final bool isNewWallet;
      if (row.walletName == null) {
        walletName = walletById[defaultWalletId]?.name ?? '';
        isNewWallet = false;
      } else {
        final normWallet = norm(row.walletName!);
        final matched = walletByNorm[normWallet];
        if (matched != null) {
          walletName = matched.name;
          isNewWallet = false;
        } else {
          final res = walletResolutions[normWallet];
          if (res != null && res.mode == CsvEntityResolutionMode.mapExisting && res.existingId != null) {
            walletName = walletById[res.existingId]?.name ?? row.walletName!;
            isNewWallet = false;
          } else {
            walletName = row.walletName!;
            isNewWallet = true;
          }
        }
      }

      // 3. Parent category & optional subcategory
      late final String categoryName;
      late final bool isNewCategory;
      String? subcategoryName;
      var isNewSubcategory = false;

      if (row.categoryName == null) {
        final fallback = existingLedgerId == null
            ? null
            : categories.firstWhereOrNull(
                (c) => c.ledgerId == existingLedgerId && c.type == row.categoryType && !c.isArchived && c.isSystem,
              );
        categoryName = fallback?.name ?? fallbackCategoryLabel;
        isNewCategory = false;
      } else {
        final normCat = norm(row.categoryName!);
        final matchedParent = existingLedgerId == null
            ? null
            : categories.firstWhereOrNull(
                (c) =>
                    c.ledgerId == existingLedgerId &&
                    c.type == row.categoryType &&
                    c.parentId == null &&
                    norm(c.name) == normCat,
              );

        late final String parentKey;
        late final String? existingParentId;
        if (matchedParent != null) {
          parentKey = matchedParent.id;
          existingParentId = matchedParent.id;
          categoryName = matchedParent.name;
          isNewCategory = false;
        } else {
          parentKey = '$ledgerKey|${row.categoryType.name}|$normCat';
          final res = categoryResolutions[parentKey];
          if (res != null && res.mode == CsvEntityResolutionMode.mapExisting && res.existingId != null) {
            existingParentId = res.existingId;
            categoryName = categoryById[existingParentId]?.name ?? row.categoryName!;
            isNewCategory = false;
          } else {
            existingParentId = null;
            categoryName = row.categoryName!;
            isNewCategory = true;
          }
        }

        if (row.subcategoryName != null) {
          final normSub = norm(row.subcategoryName!);
          final matchedSub = (existingLedgerId == null || existingParentId == null)
              ? null
              : categories.firstWhereOrNull(
                  (c) =>
                      c.ledgerId == existingLedgerId &&
                      c.type == row.categoryType &&
                      c.parentId == existingParentId &&
                      norm(c.name) == normSub,
                );
          if (matchedSub != null) {
            subcategoryName = matchedSub.name;
            isNewSubcategory = false;
          } else {
            final subKey = '$parentKey|$normSub';
            final res = subcategoryResolutions[subKey];
            if (res == null || res.mode == CsvEntityResolutionMode.skip) {
              subcategoryName = null;
              isNewSubcategory = false;
            } else if (res.mode == CsvEntityResolutionMode.mapExisting && res.existingId != null) {
              subcategoryName = categoryById[res.existingId]?.name ?? row.subcategoryName!;
              isNewSubcategory = false;
            } else {
              subcategoryName = row.subcategoryName!;
              isNewSubcategory = true;
            }
          }
        }
      }

      // 4. Contacts (omit skipped contacts)
      final resolvedContacts = <CsvResolvedPreviewContact>[];
      for (final rawContact in row.contactNames) {
        final normContact = norm(rawContact);
        final matched = contactByNorm[normContact];
        if (matched != null) {
          resolvedContacts.add(CsvResolvedPreviewContact(name: matched.name, isNew: false));
          continue;
        }
        final res = contactResolutions[normContact];
        if (res == null || res.mode == CsvEntityResolutionMode.skip) continue;
        if (res.mode == CsvEntityResolutionMode.mapExisting && res.existingId != null) {
          final mappedName = contactById[res.existingId]?.name;
          if (mappedName != null) {
            resolvedContacts.add(CsvResolvedPreviewContact(name: mappedName, isNew: false));
          }
        } else {
          resolvedContacts.add(CsvResolvedPreviewContact(name: rawContact, isNew: true));
        }
      }

      result.add(
        CsvResolvedPreviewRow(
          rowNumber: row.rowNumber,
          date: row.date,
          type: row.type,
          amountMinor: row.amountMinor,
          ledgerName: ledgerName,
          isNewLedger: isNewLedger,
          walletName: walletName,
          isNewWallet: isNewWallet,
          categoryName: categoryName,
          isNewCategory: isNewCategory,
          subcategoryName: subcategoryName,
          isNewSubcategory: isNewSubcategory,
          description: row.description,
          note: row.note,
          contacts: resolvedContacts,
        ),
      );
    }
    return result;
  }
}
