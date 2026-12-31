import 'package:csv/csv.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:shared/shared.dart';

import 'csv_import_row.dart';

/// Maximum allowed length for a transaction description in Moneta.
const _maxDescriptionLength = 200;

/// Expected column indices for the 9-column Excel CSV export format.
class _ColumnMap {
  const _ColumnMap({
    required this.date,
    required this.amount,
    this.description,
    this.category,
    this.subcategory,
    this.ledger,
    this.contacts,
    this.wallet,
    this.note,
  });

  /// Default positional mapping matching:
  /// `ngày, số tiền (âm/dương), nội dung, danh mục, danh mục con, sổ cái, người gắn kèm, ví, ghi chú`.
  static const positional = _ColumnMap(
    date: 0,
    amount: 1,
    description: 2,
    category: 3,
    subcategory: 4,
    ledger: 5,
    contacts: 6,
    wallet: 7,
    note: 8,
  );

  final int date;
  final int amount;
  final int? description;
  final int? category;
  final int? subcategory;
  final int? ledger;
  final int? contacts;
  final int? wallet;
  final int? note;
}

/// Parses a UTF-8 CSV file exported from Excel into validated VND transaction rows and row-level errors.
abstract final class CsvTransactionParser {
  /// Standard Vietnamese CSV header row for downloading/copying a template.
  static const sampleCsvHeader = 'ngày,số tiền,nội dung,danh mục,danh mục con,sổ cái,người gắn kèm,ví,ghi chú';

  /// Sample CSV example rows matching [sampleCsvHeader].
  static const sampleCsvContent =
      '$sampleCsvHeader\n'
      '31/12/2026,-150000,Ăn trưa cùng team,Ăn uống,Cơm trưa,Sổ cá nhân,"An, Bình",Tiền mặt,Quán cơm gần công ty\n'
      '31/12/2026,15000000,Lương tháng 12,Lương,,Sổ cá nhân,,Tài khoản ngân hàng,';

  /// Parses [rawContent] into valid rows and row-level errors without throwing on malformed rows.
  static CsvImportParseResult parse(String rawContent) {
    final cleaned = _stripBom(rawContent).replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    if (cleaned.trim().isEmpty) {
      return const CsvImportParseResult(
        validRows: <CsvImportRawRow>[],
        errors: <CsvImportRowError>[],
        totalDataRows: 0,
        detectedDelimiter: ',',
      );
    }

    final lines = cleaned.split('\n');
    final firstNonEmptyLineIndex = lines.indexWhere((line) => line.trim().isNotEmpty);
    if (firstNonEmptyLineIndex == -1) {
      return const CsvImportParseResult(
        validRows: <CsvImportRawRow>[],
        errors: <CsvImportRowError>[],
        totalDataRows: 0,
        detectedDelimiter: ',',
      );
    }

    final firstLine = lines[firstNonEmptyLineIndex];
    final headerDelimiter = _detectLineDelimiter(firstLine);
    final dataDelimiter = _detectBodyDelimiter(lines, startIndex: firstNonEmptyLineIndex + 1) ?? headerDelimiter;

    final List<List<dynamic>> rawRows;
    if (headerDelimiter != dataDelimiter && firstNonEmptyLineIndex + 1 < lines.length) {
      final headerParsed = CsvToListConverter(
        fieldDelimiter: headerDelimiter,
        eol: '\n',
        shouldParseNumbers: false,
      ).convert(firstLine);
      final bodyContent = lines.sublist(firstNonEmptyLineIndex + 1).join('\n');
      final bodyParsed = CsvToListConverter(
        fieldDelimiter: dataDelimiter,
        eol: '\n',
        shouldParseNumbers: false,
      ).convert(bodyContent);
      rawRows = <List<dynamic>>[
        for (var i = 0; i < firstNonEmptyLineIndex; i++) const <dynamic>[],
        ...headerParsed,
        ...bodyParsed,
      ];
    } else {
      rawRows = CsvToListConverter(
        fieldDelimiter: dataDelimiter,
        eol: '\n',
        shouldParseNumbers: false,
      ).convert(cleaned);
    }

    if (rawRows.isEmpty) {
      return CsvImportParseResult(
        validRows: const <CsvImportRawRow>[],
        errors: const <CsvImportRowError>[],
        totalDataRows: 0,
        detectedDelimiter: dataDelimiter,
      );
    }

    final firstNonEmptyIndex = rawRows.indexWhere((row) => !_isBlankRow(row));
    if (firstNonEmptyIndex == -1) {
      return CsvImportParseResult(
        validRows: const <CsvImportRawRow>[],
        errors: const <CsvImportRowError>[],
        totalDataRows: 0,
        detectedDelimiter: dataDelimiter,
      );
    }

    final headerDetection = _detectHeader(rawRows[firstNonEmptyIndex]);
    final columnMap = headerDetection ?? _ColumnMap.positional;
    final hasUnrecognizedHeader =
        headerDetection == null &&
        firstNonEmptyIndex + 1 < rawRows.length &&
        _parseDate(_cellAt(rawRows[firstNonEmptyIndex], columnMap.date)) == null &&
        _parseSignedVndAmount(_cellAt(rawRows[firstNonEmptyIndex], columnMap.amount)).error != null &&
        _parseDate(_cellAt(rawRows[firstNonEmptyIndex + 1], columnMap.date)) != null;
    final startRowIndex = (headerDetection != null || hasUnrecognizedHeader)
        ? firstNonEmptyIndex + 1
        : firstNonEmptyIndex;

    final validRows = <CsvImportRawRow>[];
    final errors = <CsvImportRowError>[];
    final sameDaySequence = <String, int>{};
    var totalDataRows = 0;

    for (var i = startRowIndex; i < rawRows.length; i++) {
      final cells = rawRows[i];
      if (_isBlankRow(cells)) continue;

      totalDataRows++;
      final rowNumber = i + 1;

      final dateRaw = _cellAt(cells, columnMap.date);
      final parsedDateResult = _parseDate(dateRaw);
      if (parsedDateResult == null) {
        errors.add(
          CsvImportRowError(
            rowNumber: rowNumber,
            reason: CsvImportErrorReason.invalidDate,
            rawValue: dateRaw.isEmpty ? null : dateRaw,
          ),
        );
        continue;
      }

      // Preserve exact top-to-bottom file order for date-only rows sharing the same calendar day
      // (earlier rows get earlier timestamps starting at 12:00:00, advancing by 1 second per row).
      final DateTime parsedDate;
      if (parsedDateResult.hasExplicitTime) {
        parsedDate = parsedDateResult.date;
      } else {
        final d = parsedDateResult.date;
        final dayKey = '${d.year}-${d.month}-${d.day}';
        final offsetSeconds = sameDaySequence[dayKey] ?? 0;
        sameDaySequence[dayKey] = offsetSeconds + 1;
        final endOfDay = DateTime(d.year, d.month, d.day, 23, 59, 59);
        final candidate = d.add(Duration(seconds: offsetSeconds));
        parsedDate = candidate.isAfter(endOfDay) ? endOfDay : candidate;
      }

      final amountRaw = _cellAt(cells, columnMap.amount);
      final amountResult = _parseSignedVndAmount(amountRaw);
      if (amountResult.error != null) {
        errors.add(
          CsvImportRowError(
            rowNumber: rowNumber,
            reason: amountResult.error!,
            rawValue: amountRaw.isEmpty ? null : amountRaw,
          ),
        );
        continue;
      }

      final signedAmount = amountResult.value!;
      final type = signedAmount < 0 ? TransactionType.expense : TransactionType.income;
      final amountMinor = signedAmount.abs();

      final description = _nullIfEmpty(_cellAt(cells, columnMap.description));
      if (description != null && description.length > _maxDescriptionLength) {
        errors.add(
          CsvImportRowError(
            rowNumber: rowNumber,
            reason: CsvImportErrorReason.descriptionTooLong,
            rawValue: description,
          ),
        );
        continue;
      }

      final categoryName = _nullIfEmpty(_cellAt(cells, columnMap.category));
      final subcategoryName = _nullIfEmpty(_cellAt(cells, columnMap.subcategory));
      if (subcategoryName != null && categoryName == null) {
        errors.add(
          CsvImportRowError(
            rowNumber: rowNumber,
            reason: CsvImportErrorReason.subcategoryWithoutParent,
            rawValue: subcategoryName,
          ),
        );
        continue;
      }

      final ledgerName = _nullIfEmpty(_cellAt(cells, columnMap.ledger));
      final contactNames = _parseContacts(_cellAt(cells, columnMap.contacts));
      final walletName = _nullIfEmpty(_cellAt(cells, columnMap.wallet));
      final note = _nullIfEmpty(_cellAt(cells, columnMap.note));

      validRows.add(
        CsvImportRawRow(
          rowNumber: rowNumber,
          date: parsedDate,
          type: type,
          amountMinor: amountMinor,
          description: description,
          categoryName: categoryName,
          subcategoryName: subcategoryName,
          ledgerName: ledgerName,
          contactNames: contactNames,
          walletName: walletName,
          note: note,
        ),
      );
    }

    return CsvImportParseResult(
      validRows: validRows,
      errors: errors,
      totalDataRows: totalDataRows,
      detectedDelimiter: dataDelimiter,
    );
  }

  /// Strips a leading UTF-8 BOM (`\uFEFF`) commonly emitted by Microsoft Excel.
  static String _stripBom(String input) => input.startsWith('\uFEFF') ? input.substring(1) : input;

  /// Detects `,` vs `;` delimiter for a single [line], ignoring delimiters inside quotes.
  static String _detectLineDelimiter(String line) {
    var commas = 0;
    var semicolons = 0;
    var inQuotes = false;
    for (var i = 0; i < line.length; i++) {
      final char = line[i];
      if (char == '"') {
        inQuotes = !inQuotes;
      } else if (!inQuotes) {
        if (char == ',') commas++;
        if (char == ';') semicolons++;
      }
    }
    return semicolons > commas ? ';' : ',';
  }

  /// Detects the dominant delimiter (`,` vs `;`) across the first non-empty data lines starting at [startIndex].
  static String? _detectBodyDelimiter(List<String> lines, {required int startIndex}) {
    var totalCommas = 0;
    var totalSemicolons = 0;
    var sampled = 0;

    for (var i = startIndex; i < lines.length && sampled < 10; i++) {
      final line = lines[i];
      if (line.trim().isEmpty) continue;
      sampled++;
      var inQuotes = false;
      for (var j = 0; j < line.length; j++) {
        final char = line[j];
        if (char == '"') {
          inQuotes = !inQuotes;
        } else if (!inQuotes) {
          if (char == ',') totalCommas++;
          if (char == ';') totalSemicolons++;
        }
      }
    }

    if (sampled == 0 || (totalCommas == 0 && totalSemicolons == 0)) return null;
    return totalSemicolons > totalCommas ? ';' : ',';
  }

  /// Returns `true` when every cell in [row] is empty after trimming.
  static bool _isBlankRow(List<dynamic> row) => row.every((cell) => cell.toString().trim().isEmpty);

  /// Safely extracts and trims the string value at [index], or empty string when out of bounds.
  static String _cellAt(List<dynamic> row, int? index) {
    if (index == null || index < 0 || index >= row.length) return '';
    return row[index].toString().trim();
  }

  /// Returns `null` when [value] is empty, otherwise returns [value].
  static String? _nullIfEmpty(String value) => value.isEmpty ? null : value;

  /// Attempts to identify column indices from a header row; returns `null` when [row] does not look like a header.
  static _ColumnMap? _detectHeader(List<dynamic> row) {
    int? date;
    int? amount;
    int? description;
    int? category;
    int? subcategory;
    int? ledger;
    int? contacts;
    int? wallet;
    int? note;

    for (var i = 0; i < row.length; i++) {
      final normalized = row[i]
          .toString()
          .normalizeForSearch()
          .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      if (normalized.isEmpty) continue;

      if (date == null &&
          (normalized.startsWith('ngay') ||
              normalized == 'date' ||
              normalized.startsWith('date ') ||
              normalized == 'thoi gian')) {
        date = i;
      } else if (amount == null &&
          (normalized.contains('so tien') ||
              normalized.contains('amount') ||
              normalized == 'tien' ||
              normalized == 'thu chi')) {
        amount = i;
      } else if (description == null &&
          (normalized == 'noi dung' ||
              normalized == 'description' ||
              normalized == 'mo ta' ||
              normalized == 'dien giai')) {
        description = i;
      } else if (subcategory == null &&
          (normalized == 'danh muc con' || normalized == 'danh muc phu' || normalized == 'subcategory')) {
        subcategory = i;
      } else if (category == null &&
          (normalized == 'danh muc' || normalized == 'category' || normalized == 'hang muc')) {
        category = i;
      } else if (ledger == null && (normalized == 'so cai' || normalized == 'so' || normalized == 'ledger')) {
        ledger = i;
      } else if (contacts == null &&
          (normalized == 'nguoi gan kem' ||
              normalized == 'nguoi' ||
              normalized == 'contacts' ||
              normalized == 'contact' ||
              normalized == 'tag')) {
        contacts = i;
      } else if (wallet == null &&
          (normalized == 'vi' || normalized == 'tai khoan' || normalized == 'wallet' || normalized == 'account')) {
        wallet = i;
      } else if (note == null && (normalized == 'ghi chu' || normalized == 'note' || normalized == 'notes')) {
        note = i;
      }
    }

    if (date == null || amount == null) return null;
    return _ColumnMap(
      date: date,
      amount: amount,
      description: description,
      category: category,
      subcategory: subcategory,
      ledger: ledger,
      contacts: contacts,
      wallet: wallet,
      note: note,
    );
  }

  /// Parses Vietnamese (`dd/MM/yyyy`, `dd-MM-yyyy`, `dd.MM.yyyy`, `dd/MM/yy`), ISO (`yyyy-MM-dd`, `yyyy/MM/dd`),
  /// and US-Excel (`MM/dd/yyyy` when the second segment exceeds 12) dates with optional time.
  static ({DateTime date, bool hasExplicitTime})? _parseDate(String raw) {
    // Strip invisible characters (BOM, zero-width spaces, non-breaking spaces) and Excel's leading text apostrophe.
    var trimmed = raw.replaceAll(RegExp(r'[\u200B-\u200D\uFEFF]'), '').replaceAll('\u00A0', ' ').trim();
    if (trimmed.startsWith("'")) {
      trimmed = trimmed.substring(1).trim();
    }
    if (trimmed.isEmpty) return null;

    // Split optional time component (space or `T`).
    final dateTimeParts = trimmed.split(RegExp(r'[\sT]+'));
    final datePart = dateTimeParts.first;
    final timePart = dateTimeParts.length > 1 ? dateTimeParts[1] : null;

    var hour = 12;
    var minute = 0;
    var second = 0;
    var hasExplicitTime = false;
    if (timePart != null && timePart.isNotEmpty) {
      final cleanTime = timePart.replaceAll(RegExp(r'[Zz].*$'), '').replaceAll(RegExp(r'[+-]\d{2}:?\d{2}$'), '');
      final timeSegments = cleanTime.split(':');
      if (timeSegments.length >= 2) {
        final parsedHour = int.tryParse(timeSegments[0]);
        final parsedMinute = int.tryParse(timeSegments[1]);
        final parsedSecond = timeSegments.length >= 3 ? int.tryParse(timeSegments[2].split('.').first) : 0;
        if (parsedHour != null &&
            parsedMinute != null &&
            parsedSecond != null &&
            parsedHour >= 0 &&
            parsedHour <= 23 &&
            parsedMinute >= 0 &&
            parsedMinute <= 59 &&
            parsedSecond >= 0 &&
            parsedSecond <= 59) {
          hour = parsedHour;
          minute = parsedMinute;
          second = parsedSecond;
          hasExplicitTime = true;
        }
      }
    }

    // Match ISO: yyyy-MM-dd, yyyy/MM/dd, yyyy.MM.dd
    final isoMatch = RegExp(r'^(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})$').firstMatch(datePart);
    if (isoMatch != null) {
      final date = _buildValidDate(
        year: int.parse(isoMatch.group(1)!),
        month: int.parse(isoMatch.group(2)!),
        day: int.parse(isoMatch.group(3)!),
        hour: hour,
        minute: minute,
        second: second,
      );
      return date == null ? null : (date: date, hasExplicitTime: hasExplicitTime);
    }

    // Match DMY (or fallback MDY when Excel exports in US locale): dd/MM/yyyy, dd-MM-yyyy, dd.MM.yyyy, dd/MM/yy
    final dmyMatch = RegExp(r'^(\d{1,2})[-/.](\d{1,2})[-/.](\d{2}|\d{4})$').firstMatch(datePart);
    if (dmyMatch != null) {
      final first = int.parse(dmyMatch.group(1)!);
      final secondPart = int.parse(dmyMatch.group(2)!);
      final rawYear = int.parse(dmyMatch.group(3)!);
      final year = dmyMatch.group(3)!.length == 2 ? (rawYear >= 70 ? 1900 + rawYear : 2000 + rawYear) : rawYear;

      // Prefer Vietnamese dd/MM/yyyy first.
      final dmyDate = _buildValidDate(
        year: year,
        month: secondPart,
        day: first,
        hour: hour,
        minute: minute,
        second: second,
      );
      if (dmyDate != null) return (date: dmyDate, hasExplicitTime: hasExplicitTime);

      // Fallback for US-locale Excel export (MM/dd/yyyy) when day > 12 (e.g. `12/31/2026`).
      if (first <= 12 && secondPart > 12) {
        final mdyDate = _buildValidDate(
          year: year,
          month: first,
          day: secondPart,
          hour: hour,
          minute: minute,
          second: second,
        );
        return mdyDate == null ? null : (date: mdyDate, hasExplicitTime: hasExplicitTime);
      }
    }

    return null;
  }

  /// Constructs a local [DateTime] only when [year], [month], and [day] form a real calendar date.
  static DateTime? _buildValidDate({
    required int year,
    required int month,
    required int day,
    required int hour,
    required int minute,
    required int second,
  }) {
    if (year < 1970 || year > 2100 || month < 1 || month > 12 || day < 1 || day > 31) {
      return null;
    }
    final candidate = DateTime(year, month, day, hour, minute, second);
    if (candidate.year != year || candidate.month != month || candidate.day != day) {
      return null;
    }
    return candidate;
  }

  /// Parses a signed VND amount string into a signed integer (negative = expense, positive = income).
  static ({int? value, CsvImportErrorReason? error}) _parseSignedVndAmount(String raw) {
    var text = raw.trim();
    if (text.isEmpty) {
      return (value: null, error: CsvImportErrorReason.invalidAmount);
    }

    // Strip currency symbols and labels.
    text = text
        .replaceAll(RegExp(r'[₫đ]', caseSensitive: false), '')
        .replaceAll(RegExp(r'vnd', caseSensitive: false), '');
    text = text.replaceAll(RegExp(r'\s+'), '');

    var isNegative = false;
    if (text.startsWith('(') && text.endsWith(')') && text.length > 2) {
      isNegative = true;
      text = text.substring(1, text.length - 1);
    }
    if (text.startsWith('-')) {
      isNegative = !isNegative;
      text = text.substring(1);
    } else if (text.startsWith('+')) {
      text = text.substring(1);
    }

    if (text.isEmpty) {
      return (value: null, error: CsvImportErrorReason.invalidAmount);
    }

    // Handle optional zero fractional part (e.g. `150000.00` or `150,000.00` from Excel formatting).
    // Strictly match 1-2 zeros so 3-digit thousand groups like `150,000` or `50.000` are preserved.
    final dotZeroDecimal = RegExp(r'^[\d,]+\.0{1,2}$');
    final commaZeroDecimal = RegExp(r'^[\d.]+,0{1,2}$');
    if (dotZeroDecimal.hasMatch(text)) {
      text = text.substring(0, text.lastIndexOf('.'));
    } else if (commaZeroDecimal.hasMatch(text)) {
      text = text.substring(0, text.lastIndexOf(','));
    }

    // Reject non-zero fractional decimals (e.g. `150.5` or `150,50` where last group has 1-2 digits and is not `.00`).
    final nonZeroDecimal = RegExp(r'^[0-9]+([.,][0-9]{1,2})$');
    if (nonZeroDecimal.hasMatch(text)) {
      return (value: null, error: CsvImportErrorReason.invalidAmount);
    }

    // Remove thousand separators (`,` or `.`) and verify digits only.
    final digitsOnly = text.replaceAll(',', '').replaceAll('.', '');
    if (!RegExp(r'^\d+$').hasMatch(digitsOnly)) {
      return (value: null, error: CsvImportErrorReason.invalidAmount);
    }

    final magnitude = int.tryParse(digitsOnly);
    if (magnitude == null) {
      return (value: null, error: CsvImportErrorReason.invalidAmount);
    }
    if (magnitude == 0) {
      return (value: null, error: CsvImportErrorReason.zeroAmount);
    }

    return (value: isNegative ? -magnitude : magnitude, error: null);
  }

  /// Splits comma- or semicolon-separated contact names, deduplicating case-insensitively while preserving order.
  static List<String> _parseContacts(String raw) {
    if (raw.trim().isEmpty) return const <String>[];
    final seen = <String>{};
    final result = <String>[];
    for (final part in raw.split(RegExp(r'[,;]'))) {
      final trimmed = part.trim();
      if (trimmed.isEmpty) continue;
      final normalized = trimmed.toLowerCase();
      if (seen.add(normalized)) {
        result.add(trimmed);
      }
    }
    return result;
  }
}
