import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../../../widgets/widgets.dart';
import '../../ledger/models/models.dart';
import '../models/models.dart';

/// Earliest selectable year in the reminder date picker.
const _minPickerYear = 2000;

/// Number of years ahead of the current year allowed in the reminder date picker.
const _maxPickerYearOffset = 5;

/// Minimum number of text lines for the optional note field.
const _noteMinLines = 1;

/// Maximum number of text lines for the optional note field.
const _noteMaxLines = 3;

/// Opens a modal dialog for creating or editing a reminder and returns a validated [ReminderFormResult], or `null`.
Future<ReminderFormResult?> showReminderFormDialog(BuildContext context, {Reminder? initialReminder}) {
  return showDialog<ReminderFormResult>(
    context: context,
    builder: (_) => _ReminderFormDialog(initialReminder: initialReminder),
  );
}

/// Stateful modal form for creating or editing an event reminder.
class _ReminderFormDialog extends StatefulWidget {
  /// Creates the reminder form dialog.
  const _ReminderFormDialog({this.initialReminder});

  /// Existing reminder to edit, or `null` when creating a new standalone reminder.
  final Reminder? initialReminder;

  @override
  State<_ReminderFormDialog> createState() => _ReminderFormDialogState();
}

class _ReminderFormDialogState extends State<_ReminderFormDialog> {
  /// Controller owning the event title input.
  late final TextEditingController _titleController;

  /// Controller owning the optional note input.
  late final TextEditingController _noteController;

  /// Selected reminder date.
  late DateTime _remindAt;

  /// Inline validation error for the title field.
  String? _titleError;

  /// Whether the dialog is editing an existing reminder.
  bool get _isEditing => widget.initialReminder != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.initialReminder;
    if (existing != null) {
      _titleController = TextEditingController(text: existing.title);
      _noteController = TextEditingController(text: existing.note ?? '');
      _remindAt = existing.remindAt.toLocal();
    } else {
      final now = DateTime.now();
      _titleController = TextEditingController();
      _noteController = TextEditingController();
      _remindAt = TransactionFormDraft.addCalendarMonths(now, 1);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  /// Opens the Material date picker to update [_remindAt].
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _remindAt,
      firstDate: DateTime(_minPickerYear),
      lastDate: DateTime(now.year + _maxPickerYearOffset, DateTime.december, 31),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _remindAt = DateTime(picked.year, picked.month, picked.day, _remindAt.hour, _remindAt.minute, _remindAt.second);
    });
  }

  /// Validates the draft and pops a [ReminderFormResult] when valid.
  void _submit() {
    final l10n = context.l10n;
    final draft = ReminderFormDraft(title: _titleController.text, remindAt: _remindAt, note: _noteController.text);

    if (draft.isTitleEmpty) {
      setState(() => _titleError = l10n.reminders_form_titleRequired);
      return;
    }
    if (draft.isTitleTooLong) {
      setState(() => _titleError = l10n.reminders_form_titleTooLong);
      return;
    }

    final result = draft.toResult();
    if (result == null) return;
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final dateFormat = DateFormat(l10n.settings_shortDate);
    final presetMonths = const <int>[1, 3, 6, 12];

    return AlertDialog(
      title: Text(_isEditing ? l10n.reminders_editTitle : l10n.reminders_createTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppContentWidth.narrow),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: Key(AppKeys.reminders.formTitleField),
                controller: _titleController,
                autofocus: true,
                textInputAction: TextInputAction.next,
                onChanged: (_) {
                  if (_titleError != null) {
                    setState(() => _titleError = null);
                  }
                },
                decoration: InputDecoration(
                  labelText: l10n.reminders_form_titleLabel,
                  hintText: l10n.reminders_form_titleHint,
                  errorText: _titleError,
                  border: const OutlineInputBorder(),
                ),
              ),
              AppGaps.contentBlock,
              OutlinedButton(
                key: Key(AppKeys.reminders.formDateField),
                onPressed: _pickDate,
                style: OutlinedButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  minimumSize: const Size(0, AppSize.buttonHeight),
                  padding: AppInsets.compactControl,
                  side: BorderSide(color: colors.outline),
                  shape: const RoundedRectangleBorder(borderRadius: AppCorner.compactControl),
                ),
                child: Row(
                  children: [
                    Icon(LucideIcons.calendar, size: AppSize.smallIconSize, color: colors.onSurfaceVariant),
                    AppGaps.inlineItems,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.reminders_form_dateLabel,
                            style: context.textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
                          ),
                          Text(
                            dateFormat.format(_remindAt),
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurface,
                              fontFamily: AppFontFamily.mono,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              AppGaps.items,
              Wrap(
                spacing: AppGapSize.inlineItems,
                runSpacing: AppGapSize.inlineItems,
                children: [
                  for (final months in presetMonths)
                    ActionChip(
                      label: Text(
                        months == 12
                            ? l10n.ledger_form_reminder_presetOneYear
                            : l10n.ledger_form_reminder_presetMonths(months),
                      ),
                      onPressed: () {
                        setState(() {
                          _remindAt = TransactionFormDraft.addCalendarMonths(DateTime.now(), months);
                        });
                      },
                    ),
                ],
              ),
              AppGaps.contentBlock,
              TextField(
                key: Key(AppKeys.reminders.formNoteField),
                controller: _noteController,
                minLines: _noteMinLines,
                maxLines: _noteMaxLines,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: l10n.reminders_form_noteLabel,
                  hintText: l10n.reminders_form_noteHint,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        AppButton(
          key: Key(AppKeys.reminders.formCancelButton),
          variant: AppButtonVariant.tertiary,
          label: l10n.common_cancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppButton(
          key: Key(AppKeys.reminders.formSubmitButton),
          variant: AppButtonVariant.primary,
          label: _isEditing ? l10n.reminders_editSubmit : l10n.reminders_createSubmit,
          onPressed: _submit,
        ),
      ],
    );
  }
}
