import 'package:domain_shared/domain_shared.dart';

/// Reason why a specific CSV data row was skipped during parsing or validation.
enum CsvImportErrorReason {
  /// The date cell is missing or does not match a supported date format.
  invalidDate,

  /// The amount cell is missing, non-numeric, or contains fractional VND decimals.
  invalidAmount,

  /// The amount cell evaluates to zero (`0`), which is not allowed in Moneta.
  zeroAmount,

  /// The description exceeds Moneta's 200-character limit.
  descriptionTooLong,

  /// A subcategory was provided without a parent category.
  subcategoryWithoutParent,

  /// No ledger could be resolved for the row (empty cell and no default VND ledger available).
  missingLedger,

  /// No wallet could be resolved for the row (empty cell and no default VND wallet available).
  missingWallet,
}

/// A single skipped CSV row with its 1-based file row number and failure reason.
class CsvImportRowError {
  /// Creates a CSV row validation error.
  const CsvImportRowError({required this.rowNumber, required this.reason, this.rawValue});

  /// 1-based row number in the source CSV file (header is row 1).
  final int rowNumber;

  /// Machine-readable reason why this row was skipped.
  final CsvImportErrorReason reason;

  /// Optional raw cell text that triggered the error.
  final String? rawValue;
}

/// A syntactically valid CSV row parsed from the 9-column Excel export format.
class CsvImportRawRow {
  /// Creates a parsed CSV transaction row.
  const CsvImportRawRow({
    required this.rowNumber,
    required this.date,
    required this.type,
    required this.amountMinor,
    this.description,
    this.categoryName,
    this.subcategoryName,
    this.ledgerName,
    this.contactNames = const <String>[],
    this.walletName,
    this.note,
  });

  /// 1-based row number in the source CSV file.
  final int rowNumber;

  /// Parsed local date assigned to both `transactedAt` and `incurredAt`.
  final DateTime date;

  /// Derived transaction direction (`expense` when negative, `income` when positive).
  final TransactionType type;

  /// Positive VND amount in minor units (`1 VND = 1`).
  final int amountMinor;

  /// Optional short transaction description (trimmed, max 200 chars).
  final String? description;

  /// Optional parent category name from the CSV.
  final String? categoryName;

  /// Optional subcategory name from the CSV.
  final String? subcategoryName;

  /// Optional ledger name from the CSV (`null` falls back to the selected default ledger).
  final String? ledgerName;

  /// Distinct trimmed contact names parsed from the `người gắn kèm` column.
  final List<String> contactNames;

  /// Optional wallet name from the CSV (`null` falls back to the selected default wallet).
  final String? walletName;

  /// Optional free-form note from the CSV.
  final String? note;

  /// Category type corresponding to [type].
  CategoryType get categoryType => type == TransactionType.income ? CategoryType.income : CategoryType.expense;
}

/// Result returned by parsing a CSV file into valid rows and row-level errors.
class CsvImportParseResult {
  /// Creates a CSV parse result.
  const CsvImportParseResult({
    required this.validRows,
    required this.errors,
    required this.totalDataRows,
    required this.detectedDelimiter,
  });

  /// Syntactically valid rows ready for entity resolution and import.
  final List<CsvImportRawRow> validRows;

  /// Invalid rows skipped during parsing, ordered by [CsvImportRowError.rowNumber].
  final List<CsvImportRowError> errors;

  /// Total non-blank data rows inspected in the file.
  final int totalDataRows;

  /// Field delimiter automatically detected from the file (`,` or `;`).
  final String detectedDelimiter;

  /// Sum of income amounts in VND minor units across [validRows].
  int get totalIncomeMinor =>
      validRows.where((row) => row.type == TransactionType.income).fold<int>(0, (sum, row) => sum + row.amountMinor);

  /// Sum of expense amounts in VND minor units across [validRows].
  int get totalExpenseMinor =>
      validRows.where((row) => row.type == TransactionType.expense).fold<int>(0, (sum, row) => sum + row.amountMinor);
}

/// A resolved contact tag displayed on a post-mapping preview row.
class CsvResolvedPreviewContact {
  /// Creates a resolved contact tag preview item.
  const CsvResolvedPreviewContact({required this.name, required this.isNew});

  /// Final display name (mapped existing contact or new contact name).
  final String name;

  /// Whether this contact will be newly created during import.
  final bool isNew;
}

/// Post-mapping preview of one CSV transaction showing the exact values that will be saved to Moneta.
class CsvResolvedPreviewRow {
  /// Creates a post-mapping preview row.
  const CsvResolvedPreviewRow({
    required this.rowNumber,
    required this.date,
    required this.type,
    required this.amountMinor,
    required this.ledgerName,
    required this.isNewLedger,
    required this.walletName,
    required this.isNewWallet,
    required this.categoryName,
    required this.isNewCategory,
    this.subcategoryName,
    this.isNewSubcategory = false,
    this.description,
    this.note,
    this.contacts = const <CsvResolvedPreviewContact>[],
  });

  /// 1-based row number in the source CSV file.
  final int rowNumber;

  /// Parsed transaction date.
  final DateTime date;

  /// Transaction direction (`expense` or `income`).
  final TransactionType type;

  /// Positive VND amount in minor units.
  final int amountMinor;

  /// Final target ledger name (matched, mapped, default, or new).
  final String ledgerName;

  /// Whether [ledgerName] will be newly created during import.
  final bool isNewLedger;

  /// Final target wallet name (matched, mapped, default, or new).
  final String walletName;

  /// Whether [walletName] will be newly created during import.
  final bool isNewWallet;

  /// Final target parent category name (matched, mapped, fallback, or new).
  final String categoryName;

  /// Whether [categoryName] will be newly created during import.
  final bool isNewCategory;

  /// Optional final subcategory name (`null` when omitted or user chose parent category).
  final String? subcategoryName;

  /// Whether [subcategoryName] will be newly created during import.
  final bool isNewSubcategory;

  /// Optional transaction description.
  final String? description;

  /// Optional free-form note.
  final String? note;

  /// Final tagged contacts (excluding contacts marked as skipped).
  final List<CsvResolvedPreviewContact> contacts;
}
