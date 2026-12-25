import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../../../models/models.dart';
import '../../../widgets/widgets.dart';
import '../models/models.dart';

/// Hairline thickness for card borders and row dividers.
const _hairlineWidth = 1.0;

/// Single-line cap for titles and metadata badges.
const _singleLine = 1;

/// Maximum lines shown for optional reminder notes.
const _noteMaxLines = 2;

/// Card rendering timeline-grouped event reminders with completion toggle, edit, and delete actions.
class ReminderListCard extends StatelessWidget {
  /// Creates a reminder list card.
  const ReminderListCard({
    required this.groups,
    required this.now,
    required this.isBusy,
    required this.onToggleStatus,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  /// Ordered non-empty timeline groups of reminders to display.
  final List<ReminderGroup> groups;

  /// Current local timestamp used to compute countdown labels.
  final DateTime now;

  /// Whether a reminder mutation is currently in progress.
  final bool isBusy;

  /// Callback invoked when the user toggles a reminder's completion status.
  final void Function(Reminder reminder, ReminderStatus nextStatus) onToggleStatus;

  /// Callback invoked when the user taps the edit action on a reminder.
  final ValueChanged<Reminder> onEdit;

  /// Callback invoked when the user taps the delete action on a reminder.
  final ValueChanged<Reminder> onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: AppCorner.panel,
        border: Border.all(color: colors.outlineVariant, width: _hairlineWidth),
      ),
      child: ClipRRect(
        borderRadius: AppCorner.panel,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var groupIndex = 0; groupIndex < groups.length; groupIndex++) ...[
              if (groupIndex > 0)
                Divider(height: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
              _BucketGroupHeader(bucket: groups[groupIndex].bucket, count: groups[groupIndex].reminders.length),
              for (var itemIndex = 0; itemIndex < groups[groupIndex].reminders.length; itemIndex++) ...[
                Divider(height: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
                _ReminderListRow(
                  reminder: groups[groupIndex].reminders[itemIndex],
                  now: now,
                  isBusy: isBusy,
                  onToggleStatus: onToggleStatus,
                  onEdit: onEdit,
                  onDelete: onDelete,
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

/// Section header dividing each [ReminderTimeBucket] group.
class _BucketGroupHeader extends StatelessWidget {
  /// Creates a bucket group header.
  const _BucketGroupHeader({required this.bucket, required this.count});

  /// Time bucket represented by this header.
  final ReminderTimeBucket bucket;

  /// Number of reminders inside this group.
  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final financial = context.financialColors;

    final (label, icon, accentColor) = switch (bucket) {
      ReminderTimeBucket.overdue => (l10n.reminders_group_overdue, LucideIcons.circleAlert, financial.negative),
      ReminderTimeBucket.today => (l10n.reminders_group_today, LucideIcons.calendarClock, financial.warning),
      ReminderTimeBucket.upcomingSoon => (l10n.reminders_group_upcomingSoon, LucideIcons.clock, colors.primary),
      ReminderTimeBucket.later => (l10n.reminders_group_later, LucideIcons.calendar, colors.onSurfaceVariant),
      ReminderTimeBucket.completed => (l10n.reminders_group_completed, LucideIcons.circleCheck, financial.positive),
    };

    return ColoredBox(
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: AppInsets.compactControl,
        child: Row(
          children: [
            Icon(icon, size: AppSize.smallIconSize, color: accentColor),
            AppGaps.inlineItems,
            Expanded(
              child: Text(
                label,
                maxLines: _singleLine,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.labelLarge?.semiBold.copyWith(color: accentColor),
              ),
            ),
            AppGaps.inlineItems,
            Text(
              '$count',
              style: context.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontFamily: AppFontFamily.mono,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Single event reminder row displaying status toggle, title, countdown badge, linked amount, and actions.
class _ReminderListRow extends StatelessWidget {
  /// Creates a reminder row.
  const _ReminderListRow({
    required this.reminder,
    required this.now,
    required this.isBusy,
    required this.onToggleStatus,
    required this.onEdit,
    required this.onDelete,
  });

  /// Reminder rendered by this row.
  final Reminder reminder;

  /// Reference local time for countdown badges.
  final DateTime now;

  /// Whether a mutation is currently executing.
  final bool isBusy;

  /// Callback toggling pending/completed status.
  final void Function(Reminder reminder, ReminderStatus nextStatus) onToggleStatus;

  /// Callback opening the edit dialog.
  final ValueChanged<Reminder> onEdit;

  /// Callback opening the delete confirmation dialog.
  final ValueChanged<Reminder> onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final financial = context.financialColors;
    final dateFormat = DateFormat(l10n.settings_shortDate);

    final isCompleted = reminder.status == ReminderStatus.completed;
    final dayOffset = reminderDayOffset(reminder.remindAt, now: now);

    final (badgeLabel, badgeBg, badgeFg) = _resolveCountdownBadge(
      context: context,
      isCompleted: isCompleted,
      dayOffset: dayOffset,
    );

    final amountMinor = reminder.transactionAmountMinor;
    final currencyCode = reminder.transactionCurrencyCode;
    final linkedAmountText = (amountMinor != null && currencyCode != null && currencyCode.isNotEmpty)
        ? formatMinorCurrency(amountMinor, currencyCode)
        : null;
    final note = reminder.note?.trim();

    final toggleButton = IconButton(
      key: Key(AppKeys.reminders.toggleCompleteButton(reminder.id)),
      tooltip: isCompleted ? l10n.reminders_action_markPending : l10n.reminders_action_markCompleted,
      onPressed: isBusy
          ? null
          : () => onToggleStatus(reminder, isCompleted ? ReminderStatus.pending : ReminderStatus.completed),
      icon: Icon(
        isCompleted ? LucideIcons.circleCheck : LucideIcons.circle,
        size: AppSize.navIconSize,
        color: isCompleted ? financial.positive : colors.onSurfaceVariant,
      ),
    );

    final infoColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: AppGapSize.inlineItems,
          runSpacing: AppGapSize.textPair,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              reminder.title,
              maxLines: _singleLine,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.bodyMedium?.semiBold.copyWith(
                color: isCompleted ? colors.onSurfaceVariant : colors.onSurface,
                decoration: isCompleted ? TextDecoration.lineThrough : null,
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(color: badgeBg, borderRadius: AppCorner.badge),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppGapSize.inlineItems, vertical: AppGapSize.textPair),
                child: Text(badgeLabel, style: context.textTheme.labelSmall?.semiBold.copyWith(color: badgeFg)),
              ),
            ),
          ],
        ),
        AppGaps.textPair,
        Wrap(
          spacing: AppGapSize.inlineControl,
          runSpacing: AppGapSize.textPair,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.calendar, size: AppSize.colorDotSize, color: colors.onSurfaceVariant),
                AppGaps.tightInlineItems,
                Text(
                  dateFormat.format(reminder.remindAt.toLocal()),
                  style: context.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontFamily: AppFontFamily.mono,
                  ),
                ),
              ],
            ),
            if (linkedAmountText != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.receiptText, size: AppSize.colorDotSize, color: colors.onSurfaceVariant),
                  AppGaps.tightInlineItems,
                  Text(
                    linkedAmountText,
                    style: context.textTheme.bodySmall?.semiBold.copyWith(
                      color: financial.negative,
                      fontFamily: AppFontFamily.mono,
                    ),
                  ),
                ],
              ),
          ],
        ),
        if (note != null && note.isNotEmpty) ...[
          AppGaps.textPair,
          Text(
            note,
            maxLines: _noteMaxLines,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ],
    );

    final actionButtons = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          key: Key(AppKeys.reminders.editButton(reminder.id)),
          tooltip: l10n.settings_action_edit,
          onPressed: isBusy ? null : () => onEdit(reminder),
          icon: const Icon(LucideIcons.pencil, size: AppSize.smallIconSize),
        ),
        IconButton(
          key: Key(AppKeys.reminders.deleteButton(reminder.id)),
          tooltip: l10n.settings_action_delete,
          onPressed: isBusy ? null : () => onDelete(reminder),
          icon: const Icon(LucideIcons.trash2, size: AppSize.smallIconSize),
        ),
      ],
    );

    return Padding(
      key: Key(AppKeys.reminders.reminderRow(reminder.id)),
      padding: AppInsets.card,
      child: AppAdaptiveLayout.builder(
        builder: (context, windowSize) {
          if (windowSize.isCompact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    toggleButton,
                    AppGaps.inlineItems,
                    Expanded(child: infoColumn),
                  ],
                ),
                Align(alignment: Alignment.centerRight, child: actionButtons),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              toggleButton,
              AppGaps.inlineItems,
              Expanded(child: infoColumn),
              AppGaps.inlineControl,
              actionButtons,
            ],
          );
        },
      ),
    );
  }

  /// Resolves localized countdown label and container/foreground colors for this reminder.
  (String label, Color bg, Color fg) _resolveCountdownBadge({
    required BuildContext context,
    required bool isCompleted,
    required int dayOffset,
  }) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final financial = context.financialColors;

    if (isCompleted) {
      return (l10n.reminders_status_completed, financial.positiveContainer, financial.onPositiveContainer);
    }
    if (dayOffset < 0) {
      return (l10n.reminders_badge_overdueDays(-dayOffset), financial.negativeContainer, financial.onNegativeContainer);
    }
    if (dayOffset == 0) {
      return (l10n.reminders_badge_today, financial.warningContainer, financial.onWarningContainer);
    }
    if (dayOffset <= upcomingSoonDaysWindow) {
      return (l10n.reminders_badge_inDays(dayOffset), financial.warningContainer, financial.onWarningContainer);
    }
    return (l10n.reminders_badge_inDays(dayOffset), colors.secondaryContainer, colors.onSecondaryContainer);
  }
}
