import 'package:collection/collection.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../base/base.dart';
import '../models/models.dart';

part 'csv_import_event.dart';
part 'csv_import_state.dart';
part 'csv_import_bloc.freezed.dart';

/// ISO 4217 currency code supported by the VND CSV importer.
const _vndCurrencyCode = 'VND';

/// Prefix marking a ledger lookup key whose target ledger will be newly created during import.
const _newLedgerPrefix = 'new:';

/// BLoC orchestrating CSV parsing, interactive entity resolution, and atomic bulk transaction import.
@injectable
class CsvImportBloc extends Bloc<CsvImportEvent, CsvImportState> {
  /// Repository for creating new VND ledgers when opted in by the user.
  final LedgerRepository _ledgerRepository;

  /// Repository for creating new VND wallets when opted in by the user.
  final WalletRepository _walletRepository;

  /// Repository for reading starter categories and creating new categories/subcategories.
  final CategoryRepository _categoryRepository;

  /// Repository for creating new contacts when opted in by the user.
  final ContactRepository _contactRepository;

  /// Repository for bulk-importing validated transactions.
  final TransactionRepository _transactionRepository;

  /// Creates a [CsvImportBloc] backed by workspace repositories.
  CsvImportBloc(
    this._ledgerRepository,
    this._walletRepository,
    this._categoryRepository,
    this._contactRepository,
    this._transactionRepository,
  ) : super(const CsvImportState()) {
    on<_CsvImportStarted>(_onStarted);
    on<_CsvImportFileLoaded>(_onFileLoaded);
    on<_CsvImportDefaultLedgerChanged>(_onDefaultLedgerChanged);
    on<_CsvImportDefaultWalletChanged>(_onDefaultWalletChanged);
    on<_CsvImportLedgerResolutionChanged>(_onLedgerResolutionChanged);
    on<_CsvImportWalletResolutionChanged>(_onWalletResolutionChanged);
    on<_CsvImportCategoryResolutionChanged>(_onCategoryResolutionChanged);
    on<_CsvImportSubcategoryResolutionChanged>(_onSubcategoryResolutionChanged);
    on<_CsvImportContactResolutionChanged>(_onContactResolutionChanged);
    on<_CsvImportStepChanged>(_onStepChanged);
    on<_CsvImportConfirmed>(_onImportConfirmed);
  }

  /// Normalizes an entity name for case-insensitive matching.
  String _normalizeName(String name) => name.trim().toLowerCase();

  /// Populates existing VND ledgers, VND wallets, active categories, and contacts.
  void _onStarted(_CsvImportStarted event, Emitter<CsvImportState> emit) {
    final vndLedgers = event.ledgers
        .where((ledger) => ledger.baseCurrencyCode.toUpperCase() == _vndCurrencyCode)
        .toList(growable: false);
    final vndWallets = event.wallets
        .where((wallet) => !wallet.isArchived && wallet.currencyCode.toUpperCase() == _vndCurrencyCode)
        .toList(growable: false);
    final activeCategories = event.categories.where((category) => !category.isArchived).toList(growable: false);

    final defaultLedgerId = vndLedgers.any((ledger) => ledger.id == event.defaultLedgerId)
        ? event.defaultLedgerId
        : vndLedgers.firstOrNull?.id;
    final defaultWalletId = vndWallets.firstOrNull?.id;

    emit(
      state.copyWith(
        ledgers: vndLedgers,
        wallets: vndWallets,
        categories: activeCategories,
        contacts: event.contacts,
        defaultLedgerId: defaultLedgerId,
        defaultWalletId: defaultWalletId,
      ),
    );
  }

  /// Parses the selected CSV file and computes unmatched entities and row-level errors.
  void _onFileLoaded(_CsvImportFileLoaded event, Emitter<CsvImportState> emit) {
    final parseResult = CsvTransactionParser.parse(event.content);
    final nextState = _recomputeResolutionState(
      state.copyWith(
        status: AppStatus.initial,
        error: null,
        fileName: event.fileName,
        parseResult: parseResult,
        ledgerResolutions: const <String, CsvEntityResolution>{},
        walletResolutions: const <String, CsvEntityResolution>{},
        categoryResolutions: const <String, CsvEntityResolution>{},
        subcategoryResolutions: const <String, CsvEntityResolution>{},
        contactResolutions: const <String, CsvEntityResolution>{},
      ),
    );

    final nextStep = nextState.hasMissingEntities ? CsvImportStep.resolveEntities : CsvImportStep.preview;
    emit(nextState.copyWith(step: nextStep));
  }

  /// Updates the default ledger and recomputes dependent row errors and missing categories.
  void _onDefaultLedgerChanged(_CsvImportDefaultLedgerChanged event, Emitter<CsvImportState> emit) {
    emit(_recomputeResolutionState(state.copyWith(defaultLedgerId: event.ledgerId)));
  }

  /// Updates the default wallet and recomputes dependent row errors.
  void _onDefaultWalletChanged(_CsvImportDefaultWalletChanged event, Emitter<CsvImportState> emit) {
    emit(_recomputeResolutionState(state.copyWith(defaultWalletId: event.walletId)));
  }

  /// Updates a missing ledger resolution and recomputes dependent missing categories/subcategories.
  void _onLedgerResolutionChanged(_CsvImportLedgerResolutionChanged event, Emitter<CsvImportState> emit) {
    final updated = Map<String, CsvEntityResolution>.from(state.ledgerResolutions)..[event.key] = event.resolution;
    emit(_recomputeResolutionState(state.copyWith(ledgerResolutions: updated)));
  }

  /// Updates a missing wallet resolution.
  void _onWalletResolutionChanged(_CsvImportWalletResolutionChanged event, Emitter<CsvImportState> emit) {
    final updated = Map<String, CsvEntityResolution>.from(state.walletResolutions)..[event.key] = event.resolution;
    emit(state.copyWith(walletResolutions: updated));
  }

  /// Updates a missing parent category resolution and recomputes dependent subcategories.
  void _onCategoryResolutionChanged(_CsvImportCategoryResolutionChanged event, Emitter<CsvImportState> emit) {
    final updated = Map<String, CsvEntityResolution>.from(state.categoryResolutions)..[event.key] = event.resolution;
    emit(_recomputeResolutionState(state.copyWith(categoryResolutions: updated)));
  }

  /// Updates a missing subcategory resolution.
  void _onSubcategoryResolutionChanged(_CsvImportSubcategoryResolutionChanged event, Emitter<CsvImportState> emit) {
    final updated = Map<String, CsvEntityResolution>.from(state.subcategoryResolutions)..[event.key] = event.resolution;
    emit(state.copyWith(subcategoryResolutions: updated));
  }

  /// Updates a missing contact resolution.
  void _onContactResolutionChanged(_CsvImportContactResolutionChanged event, Emitter<CsvImportState> emit) {
    final updated = Map<String, CsvEntityResolution>.from(state.contactResolutions)..[event.key] = event.resolution;
    emit(state.copyWith(contactResolutions: updated));
  }

  /// Moves between wizard steps.
  void _onStepChanged(_CsvImportStepChanged event, Emitter<CsvImportState> emit) {
    emit(state.copyWith(step: event.step, error: null));
  }

  /// Creates opted-in entities in dependency order and bulk-imports all valid rows.
  Future<void> _onImportConfirmed(_CsvImportConfirmed event, Emitter<CsvImportState> emit) async {
    if (!state.canConfirmImport) return;

    emit(state.copyWith(status: AppStatus.loading, error: null));

    var ledgers = List<Ledger>.from(state.ledgers);
    var wallets = List<Wallet>.from(state.wallets);
    var categories = List<Category>.from(state.categories);
    var contacts = List<Contact>.from(state.contacts);
    var createdEntitiesCount = 0;

    // 1. Resolve or create Ledgers.
    final createdLedgerIdsByKey = <String, String>{};
    for (final missing in state.missingLedgers) {
      final resolution = state.ledgerResolutions[missing.key];
      if (resolution == null || resolution.mode != CsvEntityResolutionMode.createNew) continue;

      final existingMatch = ledgers.firstWhereOrNull((l) => _normalizeName(l.name) == missing.key);
      if (existingMatch != null) {
        createdLedgerIdsByKey[missing.key] = existingMatch.id;
        continue;
      }

      final createdResult = await _ledgerRepository
          .create(name: missing.displayName, baseCurrencyCode: _vndCurrencyCode)
          .run();
      final createdLedger = createdResult.fold<Ledger?>((failure) {
        emit(
          state.copyWith(
            status: AppStatus.failure,
            error: failure.toAppError(),
            ledgers: ledgers,
            wallets: wallets,
            categories: categories,
            contacts: contacts,
          ),
        );
        return null;
      }, (ledger) => ledger);
      if (createdLedger == null) return;

      ledgers = [...ledgers, createdLedger];
      createdLedgerIdsByKey[missing.key] = createdLedger.id;
      createdEntitiesCount++;

      // Fetch starter categories seeded for the new ledger so system "Khác" & matching starter categories are known.
      final seededCategoriesResult = await _categoryRepository.getByLedgerId(createdLedger.id).run();
      final seededCategories = seededCategoriesResult.fold<List<Category>?>((failure) {
        emit(
          state.copyWith(
            status: AppStatus.failure,
            error: failure.toAppError(),
            ledgers: ledgers,
            wallets: wallets,
            categories: categories,
            contacts: contacts,
          ),
        );
        return null;
      }, (items) => items);
      if (seededCategories == null) return;
      categories = [...categories, ...seededCategories];
    }

    // 2. Resolve or create Wallets.
    final createdWalletIdsByKey = <String, String>{};
    for (final missing in state.missingWallets) {
      final resolution = state.walletResolutions[missing.key];
      if (resolution == null || resolution.mode != CsvEntityResolutionMode.createNew) continue;

      final existingMatch = wallets.firstWhereOrNull((w) => _normalizeName(w.name) == missing.key);
      if (existingMatch != null) {
        createdWalletIdsByKey[missing.key] = existingMatch.id;
        continue;
      }

      final createdResult = await _walletRepository
          .create(
            name: missing.displayName,
            type: WalletType.cash,
            currencyCode: _vndCurrencyCode,
            openingBalanceMinor: 0,
          )
          .run();
      final createdWallet = createdResult.fold<Wallet?>((failure) {
        emit(
          state.copyWith(
            status: AppStatus.failure,
            error: failure.toAppError(),
            ledgers: ledgers,
            wallets: wallets,
            categories: categories,
            contacts: contacts,
          ),
        );
        return null;
      }, (wallet) => wallet);
      if (createdWallet == null) return;

      wallets = [...wallets, createdWallet];
      createdWalletIdsByKey[missing.key] = createdWallet.id;
      createdEntitiesCount++;
    }

    /// Resolves a ledgerKey (`existingId` or `new:<norm>`) to its final persisted UUID.
    String resolveFinalLedgerId(String ledgerKey) {
      if (ledgerKey.startsWith(_newLedgerPrefix)) {
        final normName = ledgerKey.substring(_newLedgerPrefix.length);
        final createdId = createdLedgerIdsByKey[normName];
        if (createdId != null) return createdId;
        final mapped = state.ledgerResolutions[normName]?.existingId;
        if (mapped != null) return mapped;
      }
      return ledgerKey;
    }

    // 3. Resolve or create Parent Categories.
    final createdParentCategoryIdsByKey = <String, String>{};
    for (final missing in state.missingCategories) {
      final resolution = state.categoryResolutions[missing.key];
      if (resolution == null || resolution.mode != CsvEntityResolutionMode.createNew) continue;

      final targetLedgerId = resolveFinalLedgerId(missing.ledgerKey);
      final normalizedName = _normalizeName(missing.displayName);
      final existingMatch = categories.firstWhereOrNull(
        (c) =>
            c.ledgerId == targetLedgerId &&
            c.type == missing.type &&
            c.parentId == null &&
            _normalizeName(c.name) == normalizedName,
      );
      if (existingMatch != null) {
        createdParentCategoryIdsByKey[missing.key] = existingMatch.id;
        continue;
      }

      final createdResult = await _categoryRepository
          .create(ledgerId: targetLedgerId, name: missing.displayName, type: missing.type)
          .run();
      final createdCategory = createdResult.fold<Category?>((failure) {
        emit(
          state.copyWith(
            status: AppStatus.failure,
            error: failure.toAppError(),
            ledgers: ledgers,
            wallets: wallets,
            categories: categories,
            contacts: contacts,
          ),
        );
        return null;
      }, (category) => category);
      if (createdCategory == null) return;

      categories = [...categories, createdCategory];
      createdParentCategoryIdsByKey[missing.key] = createdCategory.id;
      createdEntitiesCount++;
    }

    /// Resolves a parentKey (existing category ID or `CsvMissingCategory.key`) to its final persisted UUID.
    String resolveFinalParentCategoryId(String parentKey) {
      final createdId = createdParentCategoryIdsByKey[parentKey];
      if (createdId != null) return createdId;
      final mapped = state.categoryResolutions[parentKey]?.existingId;
      if (mapped != null) return mapped;
      return parentKey;
    }

    // 4. Resolve or create Subcategories.
    final createdSubcategoryIdsByKey = <String, String>{};
    for (final missing in state.missingSubcategories) {
      final resolution = state.subcategoryResolutions[missing.key];
      if (resolution == null || resolution.mode != CsvEntityResolutionMode.createNew) continue;

      final targetLedgerId = resolveFinalLedgerId(missing.ledgerKey);
      final targetParentId = resolveFinalParentCategoryId(missing.parentKey);
      final normalizedName = _normalizeName(missing.displayName);
      final existingMatch = categories.firstWhereOrNull(
        (c) =>
            c.ledgerId == targetLedgerId &&
            c.type == missing.type &&
            c.parentId == targetParentId &&
            _normalizeName(c.name) == normalizedName,
      );
      if (existingMatch != null) {
        createdSubcategoryIdsByKey[missing.key] = existingMatch.id;
        continue;
      }

      final createdResult = await _categoryRepository
          .create(ledgerId: targetLedgerId, name: missing.displayName, type: missing.type, parentId: targetParentId)
          .run();
      final createdSubcategory = createdResult.fold<Category?>((failure) {
        emit(
          state.copyWith(
            status: AppStatus.failure,
            error: failure.toAppError(),
            ledgers: ledgers,
            wallets: wallets,
            categories: categories,
            contacts: contacts,
          ),
        );
        return null;
      }, (category) => category);
      if (createdSubcategory == null) return;

      categories = [...categories, createdSubcategory];
      createdSubcategoryIdsByKey[missing.key] = createdSubcategory.id;
      createdEntitiesCount++;
    }

    // 5. Resolve or create Contacts.
    final createdContactIdsByKey = <String, String>{};
    for (final missing in state.missingContacts) {
      final resolution = state.contactResolutions[missing.key];
      if (resolution == null || resolution.mode != CsvEntityResolutionMode.createNew) continue;

      final existingMatch = contacts.firstWhereOrNull((c) => _normalizeName(c.name) == missing.key);
      if (existingMatch != null) {
        createdContactIdsByKey[missing.key] = existingMatch.id;
        continue;
      }

      final createdResult = await _contactRepository.create(name: missing.displayName).run();
      final createdContact = createdResult.fold<Contact?>((failure) {
        emit(
          state.copyWith(
            status: AppStatus.failure,
            error: failure.toAppError(),
            ledgers: ledgers,
            wallets: wallets,
            categories: categories,
            contacts: contacts,
          ),
        );
        return null;
      }, (contact) => contact);
      if (createdContact == null) return;

      contacts = [...contacts, createdContact];
      createdContactIdsByKey[missing.key] = createdContact.id;
      createdEntitiesCount++;
    }

    // 6. Build TransactionImportItems from importableRows.
    final ledgerByNormName = <String, Ledger>{for (final l in ledgers) _normalizeName(l.name): l};
    final walletByNormName = <String, Wallet>{for (final w in wallets) _normalizeName(w.name): w};
    final contactByNormName = <String, Contact>{for (final c in contacts) _normalizeName(c.name): c};

    final items = <TransactionImportItem>[];
    for (final row in state.importableRows) {
      // Ledger ID
      late final String ledgerId;
      late final String ledgerKey;
      if (row.ledgerName == null) {
        ledgerId = state.defaultLedgerId!;
        ledgerKey = ledgerId;
      } else {
        final normLedger = _normalizeName(row.ledgerName!);
        final existingLedger = state.ledgers.firstWhereOrNull((l) => _normalizeName(l.name) == normLedger);
        if (existingLedger != null) {
          ledgerId = existingLedger.id;
          ledgerKey = existingLedger.id;
        } else {
          final res = state.ledgerResolutions[normLedger]!;
          if (res.mode == CsvEntityResolutionMode.mapExisting) {
            ledgerId = res.existingId!;
            ledgerKey = ledgerId;
          } else {
            ledgerKey = '$_newLedgerPrefix$normLedger';
            ledgerId = createdLedgerIdsByKey[normLedger] ?? ledgerByNormName[normLedger]!.id;
          }
        }
      }

      // Wallet ID
      late final String walletId;
      if (row.walletName == null) {
        walletId = state.defaultWalletId!;
      } else {
        final normWallet = _normalizeName(row.walletName!);
        final existingWallet = state.wallets.firstWhereOrNull((w) => _normalizeName(w.name) == normWallet);
        if (existingWallet != null) {
          walletId = existingWallet.id;
        } else {
          final res = state.walletResolutions[normWallet]!;
          walletId = res.mode == CsvEntityResolutionMode.mapExisting
              ? res.existingId!
              : (createdWalletIdsByKey[normWallet] ?? walletByNormName[normWallet]!.id);
        }
      }

      // Category ID (parent -> optional subcategory -> fallback system "Khác")
      late final String categoryId;
      if (row.categoryName == null) {
        final fallback = _findFallbackCategory(categories: categories, ledgerId: ledgerId, type: row.categoryType);
        categoryId = fallback.id;
      } else {
        final normCat = _normalizeName(row.categoryName!);
        final existingParent = state.categories.firstWhereOrNull(
          (c) =>
              c.ledgerId == ledgerId &&
              c.type == row.categoryType &&
              c.parentId == null &&
              _normalizeName(c.name) == normCat,
        );
        late final String parentId;
        late final String parentKey;
        if (existingParent != null) {
          parentId = existingParent.id;
          parentKey = existingParent.id;
        } else {
          parentKey = '$ledgerKey|${row.categoryType.name}|$normCat';
          final res = state.categoryResolutions[parentKey];
          if (res != null && res.mode == CsvEntityResolutionMode.mapExisting) {
            parentId = res.existingId!;
          } else {
            parentId =
                createdParentCategoryIdsByKey[parentKey] ??
                categories
                    .firstWhere(
                      (c) =>
                          c.ledgerId == ledgerId &&
                          c.type == row.categoryType &&
                          c.parentId == null &&
                          _normalizeName(c.name) == normCat,
                    )
                    .id;
          }
        }

        if (row.subcategoryName == null) {
          categoryId = parentId;
        } else {
          final normSub = _normalizeName(row.subcategoryName!);
          final existingSub = state.categories.firstWhereOrNull(
            (c) =>
                c.ledgerId == ledgerId &&
                c.type == row.categoryType &&
                c.parentId == parentId &&
                _normalizeName(c.name) == normSub,
          );
          if (existingSub != null) {
            categoryId = existingSub.id;
          } else {
            final subKey = '$parentKey|$normSub';
            final res = state.subcategoryResolutions[subKey];
            if (res == null || res.mode == CsvEntityResolutionMode.skip) {
              categoryId = parentId;
            } else if (res.mode == CsvEntityResolutionMode.mapExisting) {
              categoryId = res.existingId!;
            } else {
              categoryId =
                  createdSubcategoryIdsByKey[subKey] ??
                  categories
                      .firstWhere(
                        (c) =>
                            c.ledgerId == ledgerId &&
                            c.type == row.categoryType &&
                            c.parentId == parentId &&
                            _normalizeName(c.name) == normSub,
                      )
                      .id;
            }
          }
        }
      }

      // Contact IDs
      final contactIds = <String>[];
      for (final contactName in row.contactNames) {
        final normContact = _normalizeName(contactName);
        final existingContact = state.contacts.firstWhereOrNull((c) => _normalizeName(c.name) == normContact);
        if (existingContact != null) {
          contactIds.add(existingContact.id);
        } else {
          final res = state.contactResolutions[normContact];
          if (res == null || res.mode == CsvEntityResolutionMode.skip) continue;
          final resolvedId = res.mode == CsvEntityResolutionMode.mapExisting
              ? res.existingId
              : (createdContactIdsByKey[normContact] ?? contactByNormName[normContact]?.id);
          if (resolvedId != null) {
            contactIds.add(resolvedId);
          }
        }
      }

      items.add(
        TransactionImportItem(
          ledgerId: ledgerId,
          type: row.type,
          transactedAt: row.date,
          incurredAt: row.date,
          walletId: walletId,
          amountMinor: row.amountMinor,
          currencyCode: _vndCurrencyCode,
          baseAmountMinor: row.amountMinor,
          categoryId: categoryId,
          description: row.description,
          note: row.note,
          contactIds: contactIds,
        ),
      );
    }

    // 7. Call bulk import RPC.
    final importResult = await _transactionRepository.importTransactions(items).run();
    importResult.fold(
      (failure) => emit(
        state.copyWith(
          status: AppStatus.failure,
          error: failure.toAppError(),
          ledgers: ledgers,
          wallets: wallets,
          categories: categories,
          contacts: contacts,
        ),
      ),
      (importedCount) => emit(
        state.copyWith(
          status: AppStatus.success,
          step: CsvImportStep.completed,
          ledgers: ledgers,
          wallets: wallets,
          categories: categories,
          contacts: contacts,
          importedCount: importedCount,
          createdEntitiesCount: createdEntitiesCount,
        ),
      ),
    );
  }

  /// Finds the fallback category (system `"Khác"` first, otherwise first root category of [type]) in [ledgerId].
  Category _findFallbackCategory({
    required List<Category> categories,
    required String ledgerId,
    required CategoryType type,
  }) {
    final matching = categories.where((c) => c.ledgerId == ledgerId && c.type == type && !c.isArchived);
    return matching.firstWhereOrNull((c) => c.isSystem) ??
        matching.firstWhereOrNull((c) => c.parentId == null) ??
        matching.first;
  }

  /// Recomputes importable rows, row errors, and missing entities from [current]'s `parseResult` and resolutions.
  CsvImportState _recomputeResolutionState(CsvImportState current) {
    final parseResult = current.parseResult;
    if (parseResult == null) return current;

    final ledgerByNorm = <String, Ledger>{for (final l in current.ledgers) _normalizeName(l.name): l};
    final ledgerById = <String, Ledger>{for (final l in current.ledgers) l.id: l};
    final walletByNorm = <String, Wallet>{for (final w in current.wallets) _normalizeName(w.name): w};
    final contactByNorm = <String, Contact>{for (final c in current.contacts) _normalizeName(c.name): c};

    final importableRows = <CsvImportRawRow>[];
    final extraErrors = <CsvImportRowError>[];

    final missingLedgerCounts = <String, int>{};
    final missingLedgerDisplay = <String, String>{};

    final missingWalletCounts = <String, int>{};
    final missingWalletDisplay = <String, String>{};

    final missingContactCounts = <String, int>{};
    final missingContactDisplay = <String, String>{};

    // Pass 1: filter rows missing default ledger/wallet and discover missing ledgers, wallets, contacts.
    for (final row in parseResult.validRows) {
      if (row.ledgerName == null && current.defaultLedgerId == null) {
        extraErrors.add(CsvImportRowError(rowNumber: row.rowNumber, reason: CsvImportErrorReason.missingLedger));
        continue;
      }
      if (row.walletName == null && current.defaultWalletId == null) {
        extraErrors.add(CsvImportRowError(rowNumber: row.rowNumber, reason: CsvImportErrorReason.missingWallet));
        continue;
      }

      importableRows.add(row);

      if (row.ledgerName != null) {
        final norm = _normalizeName(row.ledgerName!);
        if (!ledgerByNorm.containsKey(norm)) {
          missingLedgerCounts[norm] = (missingLedgerCounts[norm] ?? 0) + 1;
          missingLedgerDisplay.putIfAbsent(norm, () => row.ledgerName!);
        }
      }

      if (row.walletName != null) {
        final norm = _normalizeName(row.walletName!);
        if (!walletByNorm.containsKey(norm)) {
          missingWalletCounts[norm] = (missingWalletCounts[norm] ?? 0) + 1;
          missingWalletDisplay.putIfAbsent(norm, () => row.walletName!);
        }
      }

      for (final contactName in row.contactNames) {
        final norm = _normalizeName(contactName);
        if (!contactByNorm.containsKey(norm)) {
          missingContactCounts[norm] = (missingContactCounts[norm] ?? 0) + 1;
          missingContactDisplay.putIfAbsent(norm, () => contactName);
        }
      }
    }

    final missingLedgers = [
      for (final entry in missingLedgerCounts.entries)
        CsvMissingLedger(key: entry.key, displayName: missingLedgerDisplay[entry.key]!, rowCount: entry.value),
    ];
    final missingWallets = [
      for (final entry in missingWalletCounts.entries)
        CsvMissingWallet(key: entry.key, displayName: missingWalletDisplay[entry.key]!, rowCount: entry.value),
    ];
    final missingContacts = [
      for (final entry in missingContactCounts.entries)
        CsvMissingContact(key: entry.key, displayName: missingContactDisplay[entry.key]!, rowCount: entry.value),
    ];

    final nextLedgerResolutions = <String, CsvEntityResolution>{
      for (final item in missingLedgers)
        item.key:
            current.ledgerResolutions[item.key] ?? const CsvEntityResolution(mode: CsvEntityResolutionMode.createNew),
    };
    final nextWalletResolutions = <String, CsvEntityResolution>{
      for (final item in missingWallets)
        item.key:
            current.walletResolutions[item.key] ?? const CsvEntityResolution(mode: CsvEntityResolutionMode.createNew),
    };
    final nextContactResolutions = <String, CsvEntityResolution>{
      for (final item in missingContacts)
        item.key:
            current.contactResolutions[item.key] ?? const CsvEntityResolution(mode: CsvEntityResolutionMode.createNew),
    };

    // Pass 2: discover missing parent categories & subcategories using resolved ledger targets.
    final missingCategoryInfo = <String, CsvMissingCategory>{};
    final missingSubcategoryInfo = <String, CsvMissingSubcategory>{};

    for (final row in importableRows) {
      if (row.categoryName == null) continue;

      late final String ledgerKey;
      late final String ledgerDisplayName;
      late final String? existingLedgerId;

      if (row.ledgerName == null) {
        existingLedgerId = current.defaultLedgerId;
        ledgerKey = existingLedgerId!;
        ledgerDisplayName = ledgerById[existingLedgerId]?.name ?? '';
      } else {
        final normLedger = _normalizeName(row.ledgerName!);
        final matchedLedger = ledgerByNorm[normLedger];
        if (matchedLedger != null) {
          existingLedgerId = matchedLedger.id;
          ledgerKey = matchedLedger.id;
          ledgerDisplayName = matchedLedger.name;
        } else {
          final res = nextLedgerResolutions[normLedger]!;
          if (res.mode == CsvEntityResolutionMode.mapExisting && res.existingId != null) {
            existingLedgerId = res.existingId;
            ledgerKey = existingLedgerId!;
            ledgerDisplayName = ledgerById[existingLedgerId]?.name ?? row.ledgerName!;
          } else {
            existingLedgerId = null;
            ledgerKey = '$_newLedgerPrefix$normLedger';
            ledgerDisplayName = missingLedgerDisplay[normLedger] ?? row.ledgerName!;
          }
        }
      }

      final normCat = _normalizeName(row.categoryName!);
      final matchedParent = existingLedgerId == null
          ? null
          : current.categories.firstWhereOrNull(
              (c) =>
                  c.ledgerId == existingLedgerId &&
                  c.type == row.categoryType &&
                  c.parentId == null &&
                  _normalizeName(c.name) == normCat,
            );

      late final String parentKey;
      late final String parentDisplayName;
      late final String? existingParentId;

      if (matchedParent != null) {
        parentKey = matchedParent.id;
        parentDisplayName = matchedParent.name;
        existingParentId = matchedParent.id;
      } else {
        parentKey = '$ledgerKey|${row.categoryType.name}|$normCat';
        final existingEntry = missingCategoryInfo[parentKey];
        if (existingEntry != null) {
          missingCategoryInfo[parentKey] = CsvMissingCategory(
            key: existingEntry.key,
            ledgerKey: existingEntry.ledgerKey,
            ledgerDisplayName: existingEntry.ledgerDisplayName,
            existingLedgerId: existingEntry.existingLedgerId,
            type: existingEntry.type,
            displayName: existingEntry.displayName,
            rowCount: existingEntry.rowCount + 1,
          );
        } else {
          missingCategoryInfo[parentKey] = CsvMissingCategory(
            key: parentKey,
            ledgerKey: ledgerKey,
            ledgerDisplayName: ledgerDisplayName,
            existingLedgerId: existingLedgerId,
            type: row.categoryType,
            displayName: row.categoryName!,
            rowCount: 1,
          );
        }

        final catRes = current.categoryResolutions[parentKey];
        if (catRes != null && catRes.mode == CsvEntityResolutionMode.mapExisting && catRes.existingId != null) {
          existingParentId = catRes.existingId;
          parentDisplayName =
              current.categories.firstWhereOrNull((c) => c.id == existingParentId)?.name ?? row.categoryName!;
        } else {
          existingParentId = null;
          parentDisplayName = row.categoryName!;
        }
      }

      if (row.subcategoryName != null) {
        final normSub = _normalizeName(row.subcategoryName!);
        final matchedSub = (existingLedgerId == null || existingParentId == null)
            ? null
            : current.categories.firstWhereOrNull(
                (c) =>
                    c.ledgerId == existingLedgerId &&
                    c.type == row.categoryType &&
                    c.parentId == existingParentId &&
                    _normalizeName(c.name) == normSub,
              );
        if (matchedSub == null) {
          final subKey = '$parentKey|$normSub';
          final existingSub = missingSubcategoryInfo[subKey];
          if (existingSub != null) {
            missingSubcategoryInfo[subKey] = CsvMissingSubcategory(
              key: existingSub.key,
              ledgerKey: existingSub.ledgerKey,
              ledgerDisplayName: existingSub.ledgerDisplayName,
              existingLedgerId: existingSub.existingLedgerId,
              parentKey: existingSub.parentKey,
              parentDisplayName: existingSub.parentDisplayName,
              existingParentId: existingSub.existingParentId,
              type: existingSub.type,
              displayName: existingSub.displayName,
              rowCount: existingSub.rowCount + 1,
            );
          } else {
            missingSubcategoryInfo[subKey] = CsvMissingSubcategory(
              key: subKey,
              ledgerKey: ledgerKey,
              ledgerDisplayName: ledgerDisplayName,
              existingLedgerId: existingLedgerId,
              parentKey: parentKey,
              parentDisplayName: parentDisplayName,
              existingParentId: existingParentId,
              type: row.categoryType,
              displayName: row.subcategoryName!,
              rowCount: 1,
            );
          }
        }
      }
    }

    final missingCategories = missingCategoryInfo.values.toList(growable: false);
    final missingSubcategories = missingSubcategoryInfo.values.toList(growable: false);

    final nextCategoryResolutions = <String, CsvEntityResolution>{
      for (final item in missingCategories)
        item.key:
            current.categoryResolutions[item.key] ?? const CsvEntityResolution(mode: CsvEntityResolutionMode.createNew),
    };
    final nextSubcategoryResolutions = <String, CsvEntityResolution>{
      for (final item in missingSubcategories)
        item.key:
            current.subcategoryResolutions[item.key] ??
            const CsvEntityResolution(mode: CsvEntityResolutionMode.createNew),
    };

    final allErrors = [...parseResult.errors, ...extraErrors]..sort((a, b) => a.rowNumber.compareTo(b.rowNumber));

    return current.copyWith(
      importableRows: importableRows,
      rowErrors: allErrors,
      missingLedgers: missingLedgers,
      missingWallets: missingWallets,
      missingCategories: missingCategories,
      missingSubcategories: missingSubcategories,
      missingContacts: missingContacts,
      ledgerResolutions: nextLedgerResolutions,
      walletResolutions: nextWalletResolutions,
      categoryResolutions: nextCategoryResolutions,
      subcategoryResolutions: nextSubcategoryResolutions,
      contactResolutions: nextContactResolutions,
    );
  }
}
