import 'package:domain_shared/domain_shared.dart';

/// How an unmatched entity name from the CSV should be resolved during import.
enum CsvEntityResolutionMode {
  /// Create a new entity in Moneta using the name from the CSV.
  createNew,

  /// Map the CSV name to an existing Moneta entity selected by the user.
  mapExisting,

  /// Skip/omit this optional entity (used for contacts or falling back to parent category).
  skip,
}

/// User-selected resolution for a single unmatched entity name in the CSV.
class CsvEntityResolution {
  /// Creates an entity resolution choice.
  const CsvEntityResolution({required this.mode, this.existingId});

  /// Resolution strategy (`createNew`, `mapExisting`, or `skip`).
  final CsvEntityResolutionMode mode;

  /// Existing Moneta entity ID when [mode] is [CsvEntityResolutionMode.mapExisting].
  final String? existingId;

  /// Whether this resolution is ready to execute.
  bool get isComplete => mode != CsvEntityResolutionMode.mapExisting || (existingId != null && existingId!.isNotEmpty);

  /// Returns a copy with updated fields.
  CsvEntityResolution copyWith({CsvEntityResolutionMode? mode, String? existingId, bool clearExistingId = false}) {
    return CsvEntityResolution(
      mode: mode ?? this.mode,
      existingId: clearExistingId ? null : (existingId ?? this.existingId),
    );
  }
}

/// An unmatched ledger name discovered in the CSV file.
class CsvMissingLedger {
  /// Creates a missing ledger descriptor.
  const CsvMissingLedger({required this.key, required this.displayName, required this.rowCount});

  /// Normalized lookup key (`trim().toLowerCase()`).
  final String key;

  /// Original trimmed display name from the CSV.
  final String displayName;

  /// Number of valid CSV rows referencing this ledger name.
  final int rowCount;
}

/// An unmatched wallet name discovered in the CSV file.
class CsvMissingWallet {
  /// Creates a missing wallet descriptor.
  const CsvMissingWallet({required this.key, required this.displayName, required this.rowCount});

  /// Normalized lookup key (`trim().toLowerCase()`).
  final String key;

  /// Original trimmed display name from the CSV.
  final String displayName;

  /// Number of valid CSV rows referencing this wallet name.
  final int rowCount;
}

/// An unmatched parent category discovered in the CSV file, scoped to a resolved ledger and category type.
class CsvMissingCategory {
  /// Creates a missing parent category descriptor.
  const CsvMissingCategory({
    required this.key,
    required this.ledgerKey,
    required this.ledgerDisplayName,
    required this.existingLedgerId,
    required this.type,
    required this.displayName,
    required this.rowCount,
  });

  /// Composite lookup key: `$ledgerKey|${type.name}|$normalizedName`.
  final String key;

  /// Identifier of the target ledger (existing ledger ID or `new:<normalizedLedgerName>`).
  final String ledgerKey;

  /// Human-readable target ledger name shown in the resolution UI.
  final String ledgerDisplayName;

  /// Existing Moneta ledger ID when the target ledger already exists (`null` if ledger will be created).
  final String? existingLedgerId;

  /// Category direction (`expense` or `income`).
  final CategoryType type;

  /// Original trimmed parent category name from the CSV.
  final String displayName;

  /// Number of valid CSV rows referencing this parent category.
  final int rowCount;
}

/// An unmatched subcategory discovered in the CSV file, scoped to its resolved ledger, type, and parent category.
class CsvMissingSubcategory {
  /// Creates a missing subcategory descriptor.
  const CsvMissingSubcategory({
    required this.key,
    required this.ledgerKey,
    required this.ledgerDisplayName,
    required this.existingLedgerId,
    required this.parentKey,
    required this.parentDisplayName,
    required this.existingParentId,
    required this.type,
    required this.displayName,
    required this.rowCount,
  });

  /// Composite lookup key: `$parentKey|$normalizedSubcategoryName`.
  final String key;

  /// Identifier of the target ledger (existing ledger ID or `new:<normalizedLedgerName>`).
  final String ledgerKey;

  /// Human-readable target ledger name shown in the resolution UI.
  final String ledgerDisplayName;

  /// Existing Moneta ledger ID when the target ledger already exists (`null` if ledger will be created).
  final String? existingLedgerId;

  /// Identifier of the parent category (existing category ID or `CsvMissingCategory.key`).
  final String parentKey;

  /// Human-readable parent category name shown in the resolution UI.
  final String parentDisplayName;

  /// Existing Moneta parent category ID when the parent already exists (`null` if parent will be created).
  final String? existingParentId;

  /// Category direction (`expense` or `income`).
  final CategoryType type;

  /// Original trimmed subcategory name from the CSV.
  final String displayName;

  /// Number of valid CSV rows referencing this subcategory.
  final int rowCount;
}

/// An unmatched contact name discovered in the `người gắn kèm` column of the CSV file.
class CsvMissingContact {
  /// Creates a missing contact descriptor.
  const CsvMissingContact({required this.key, required this.displayName, required this.rowCount});

  /// Normalized lookup key (`trim().toLowerCase()`).
  final String key;

  /// Original trimmed contact name from the CSV.
  final String displayName;

  /// Number of valid CSV rows tagging this contact.
  final int rowCount;
}
