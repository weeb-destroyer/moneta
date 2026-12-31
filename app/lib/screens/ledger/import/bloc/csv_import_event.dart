part of 'csv_import_bloc.dart';

/// Events handled by [CsvImportBloc].
@freezed
abstract class CsvImportEvent with _$CsvImportEvent {
  /// Initializes the import flow with existing workspace entities.
  const factory CsvImportEvent.started({
    required List<Ledger> ledgers,
    required List<Wallet> wallets,
    required List<Category> categories,
    required List<Contact> contacts,
    String? defaultLedgerId,
  }) = _CsvImportStarted;

  /// Loads and parses a selected CSV file's raw UTF-8 [content].
  const factory CsvImportEvent.fileLoaded({required String fileName, required String content}) = _CsvImportFileLoaded;

  /// Updates the default VND ledger used for rows whose `sổ cái` column is empty.
  const factory CsvImportEvent.defaultLedgerChanged(String? ledgerId) = _CsvImportDefaultLedgerChanged;

  /// Updates the default VND wallet used for rows whose `ví` column is empty.
  const factory CsvImportEvent.defaultWalletChanged(String? walletId) = _CsvImportDefaultWalletChanged;

  /// Updates the user's resolution choice for an unmatched ledger name identified by [key].
  const factory CsvImportEvent.ledgerResolutionChanged({required String key, required CsvEntityResolution resolution}) =
      _CsvImportLedgerResolutionChanged;

  /// Updates the user's resolution choice for an unmatched wallet name identified by [key].
  const factory CsvImportEvent.walletResolutionChanged({required String key, required CsvEntityResolution resolution}) =
      _CsvImportWalletResolutionChanged;

  /// Updates the user's resolution choice for an unmatched parent category identified by [key].
  const factory CsvImportEvent.categoryResolutionChanged({
    required String key,
    required CsvEntityResolution resolution,
  }) = _CsvImportCategoryResolutionChanged;

  /// Updates the user's resolution choice for an unmatched subcategory identified by [key].
  const factory CsvImportEvent.subcategoryResolutionChanged({
    required String key,
    required CsvEntityResolution resolution,
  }) = _CsvImportSubcategoryResolutionChanged;

  /// Updates the user's resolution choice for an unmatched contact name identified by [key].
  const factory CsvImportEvent.contactResolutionChanged({
    required String key,
    required CsvEntityResolution resolution,
  }) = _CsvImportContactResolutionChanged;

  /// Navigates between wizard steps (`selectFile`, `resolveEntities`, `preview`).
  const factory CsvImportEvent.stepChanged(CsvImportStep step) = _CsvImportStepChanged;

  /// Executes entity creation (when opted in) and bulk-imports all valid CSV rows.
  const factory CsvImportEvent.importConfirmed() = _CsvImportConfirmed;
}
