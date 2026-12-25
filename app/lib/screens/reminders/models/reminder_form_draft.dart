/// Editable draft representing reminder form inputs and their presentation validation rules.
class ReminderFormDraft {
  /// Creates a reminder form draft.
  const ReminderFormDraft({required this.title, required this.remindAt, this.note = ''});

  /// Maximum allowed character count for [title] after trimming.
  static const int maxTitleLength = 200;

  /// Raw event title entered by the user.
  final String title;

  /// Selected event reminder date.
  final DateTime remindAt;

  /// Raw optional note entered by the user.
  final String note;

  /// Trimmed event title, or `null` when blank.
  String? get normalizedTitle {
    final trimmed = title.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Whether [title] is blank after trimming.
  bool get isTitleEmpty => normalizedTitle == null;

  /// Whether [normalizedTitle] exceeds [maxTitleLength].
  bool get isTitleTooLong => (normalizedTitle?.length ?? 0) > maxTitleLength;

  /// Trimmed note string, or `null` when blank.
  String? get normalizedNote {
    final trimmed = note.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Builds a validated [ReminderFormResult], or returns `null` when any validation rule fails.
  ReminderFormResult? toResult() {
    final resolvedTitle = normalizedTitle;
    if (resolvedTitle == null || isTitleTooLong) return null;
    return ReminderFormResult(title: resolvedTitle, remindAt: remindAt, note: normalizedNote);
  }
}

/// Validated submission payload returned when the user confirms the reminder form dialog.
class ReminderFormResult {
  /// Creates a validated reminder form result.
  const ReminderFormResult({required this.title, required this.remindAt, this.note});

  /// Trimmed non-empty event title.
  final String title;

  /// Scheduled event reminder timestamp.
  final DateTime remindAt;

  /// Optional trimmed note.
  final String? note;
}
