import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../base/base.dart';
import '../../constants/constants.dart';
import '../../di/injection.dart';
import '../../l10n/l10n.dart';
import '../../layout/layout.dart';
import '../../widgets/widgets.dart';
import 'bloc/reminders_bloc.dart';
import 'models/models.dart';
import 'widgets/reminder_delete_dialog.dart';
import 'widgets/reminder_form_dialog.dart';
import 'widgets/reminder_list_card.dart';
import 'widgets/reminders_summary_strip.dart';

/// Hairline border width for the empty state card.
const _hairlineWidth = 1.0;

/// Event reminders screen displaying scheduled dates (such as subscription expirations) with completion and CRUD actions.
class RemindersView extends StatelessWidget {
  /// Creates the reminders screen view.
  const RemindersView({super.key});

  /// Resolves a localized error message for [RemindersBloc] failures, returning `null` for shared network errors.
  String? _errorMessage(BuildContext context, AppError error, RemindersState state) {
    if (error.type == FailureType.network) return null;
    if (error.code == ReminderInvalidTransactionFailure.failureCode) {
      return context.l10n.reminders_error_invalidTransaction;
    }
    return switch (state.activeOperation) {
      null || RemindersOperation.load => context.l10n.reminders_loadError,
      RemindersOperation.deleteReminder => context.l10n.reminders_deleteError,
      RemindersOperation.createReminder ||
      RemindersOperation.updateReminder ||
      RemindersOperation.toggleStatus => context.l10n.reminders_saveError,
    };
  }

  /// Opens the create-reminder dialog and dispatches [RemindersEvent.reminderCreated].
  Future<void> _onCreateReminder(BuildContext context) async {
    final bloc = context.read<RemindersBloc>();
    final result = await showReminderFormDialog(context);
    if (result == null || bloc.isClosed) return;

    bloc.add(RemindersEvent.reminderCreated(title: result.title, remindAt: result.remindAt, note: result.note));
  }

  /// Opens the edit-reminder dialog for [reminder] and dispatches [RemindersEvent.reminderUpdated].
  Future<void> _onEditReminder(BuildContext context, Reminder reminder) async {
    final bloc = context.read<RemindersBloc>();
    final result = await showReminderFormDialog(context, initialReminder: reminder);
    if (result == null || bloc.isClosed) return;

    bloc.add(
      RemindersEvent.reminderUpdated(
        id: reminder.id,
        title: result.title,
        remindAt: result.remindAt,
        note: result.note,
      ),
    );
  }

  /// Opens the delete-reminder confirmation dialog for [reminder] and dispatches [RemindersEvent.reminderDeleted].
  Future<void> _onDeleteReminder(BuildContext context, Reminder reminder) async {
    final bloc = context.read<RemindersBloc>();
    final confirmed = await showDeleteReminderDialog(context, title: reminder.title);
    if (!confirmed || bloc.isClosed) return;

    bloc.add(RemindersEvent.reminderDeleted(reminder.id));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RemindersBloc>(
      create: (_) => getIt<RemindersBloc>()..add(const RemindersEvent.started()),
      child: BlocErrorListener<RemindersBloc, RemindersState>(
        messageBuilder: _errorMessage,
        child: Builder(
          builder: (innerContext) => _RemindersBody(
            onCreate: () => _onCreateReminder(innerContext),
            onEdit: (reminder) => _onEditReminder(innerContext, reminder),
            onDelete: (reminder) => _onDeleteReminder(innerContext, reminder),
          ),
        ),
      ),
    );
  }
}

/// Adaptive body of [RemindersView] scoped to narrow BLoC rebuilds.
class _RemindersBody extends StatelessWidget {
  /// Creates the reminders body.
  const _RemindersBody({required this.onCreate, required this.onEdit, required this.onDelete});

  /// Callback opening the create-reminder dialog.
  final VoidCallback onCreate;

  /// Callback opening the edit-reminder dialog.
  final ValueChanged<Reminder> onEdit;

  /// Callback opening the delete-reminder confirmation dialog.
  final ValueChanged<Reminder> onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;

    return AppAdaptiveLayout.builder(
      builder: (context, windowSize) {
        final padding = windowSize.isExpanded ? AppInsets.desktopPage : AppInsets.mobilePage;

        return BlocBuilder<RemindersBloc, RemindersState>(
          buildWhen: (previous, current) =>
              previous.status != current.status ||
              previous.reminders != current.reminders ||
              previous.filter != current.filter ||
              previous.activeOperation != current.activeOperation,
          builder: (context, state) {
            if ((state.isInitial || state.isLoading) &&
                state.reminders.isEmpty &&
                state.activeOperation == RemindersOperation.load) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.isFailure && state.reminders.isEmpty && state.activeOperation == RemindersOperation.load) {
              return Center(
                child: Padding(
                  padding: padding,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.reminders_loadError,
                        textAlign: TextAlign.center,
                        style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                      ),
                      AppGaps.contentBlock,
                      AppButton(
                        label: l10n.common_retry,
                        onPressed: () => context.read<RemindersBloc>().add(const RemindersEvent.retryRequested()),
                      ),
                    ],
                  ),
                ),
              );
            }

            final now = DateTime.now();
            final filtered = state.filteredReminders;
            final groups = groupReminders(filtered, now: now);

            return SingleChildScrollView(
              padding: padding,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: AppContentWidth.reading),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _RemindersHeader(isCompact: windowSize.isCompact, isBusy: state.isMutating, onCreate: onCreate),
                      AppGaps.sections,
                      RemindersSummaryStrip(
                        overdueCount: state.overdueCount(now),
                        upcomingSoonCount: state.upcomingSoonCount(now),
                        pendingCount: state.pendingCount,
                        isCompact: windowSize.isCompact,
                      ),
                      AppGaps.sections,
                      Align(
                        alignment: Alignment.centerLeft,
                        child: AppSegmentedTabBar<RemindersFilter>(
                          selectedValue: state.filter,
                          enabled: !state.isLoading,
                          onSelected: (filter) =>
                              context.read<RemindersBloc>().add(RemindersEvent.filterChanged(filter)),
                          items: [
                            AppSegmentedTabItem(
                              key: Key(AppKeys.reminders.filterPending),
                              value: RemindersFilter.pending,
                              label: l10n.reminders_filter_pending,
                            ),
                            AppSegmentedTabItem(
                              key: Key(AppKeys.reminders.filterCompleted),
                              value: RemindersFilter.completed,
                              label: l10n.reminders_filter_completed,
                            ),
                            AppSegmentedTabItem(
                              key: Key(AppKeys.reminders.filterAll),
                              value: RemindersFilter.all,
                              label: l10n.reminders_filter_all,
                            ),
                          ],
                        ),
                      ),
                      AppGaps.contentBlock,
                      if (groups.isEmpty)
                        _RemindersEmptyCard(filter: state.filter, isBusy: state.isMutating, onCreate: onCreate)
                      else
                        ReminderListCard(
                          groups: groups,
                          now: now,
                          isBusy: state.isMutating,
                          onToggleStatus: (reminder, nextStatus) => context.read<RemindersBloc>().add(
                            RemindersEvent.reminderStatusToggled(id: reminder.id, status: nextStatus),
                          ),
                          onEdit: onEdit,
                          onDelete: onDelete,
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// Top header row showing screen title, subtitle, and create-reminder action button.
class _RemindersHeader extends StatelessWidget {
  /// Creates the reminders header.
  const _RemindersHeader({required this.isCompact, required this.isBusy, required this.onCreate});

  /// Whether the layout is compact.
  final bool isCompact;

  /// Whether a mutation is currently executing.
  final bool isBusy;

  /// Callback opening the create-reminder dialog.
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;

    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.reminders_title, style: context.textTheme.headlineSmall?.bold.copyWith(color: colors.onSurface)),
        AppGaps.textPair,
        Text(l10n.reminders_subtitle, style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
      ],
    );

    final createButton = AppButton(
      key: Key(AppKeys.reminders.createButton),
      icon: const Icon(LucideIcons.plus, size: AppSize.smallIconSize),
      label: l10n.reminders_createAction,
      isLoading: isBusy,
      onPressed: isBusy ? null : onCreate,
    );

    if (isCompact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [titleBlock, AppGaps.items, createButton],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: titleBlock),
        AppGaps.inlineControl,
        createButton,
      ],
    );
  }
}

/// Empty-state card shown when no reminders match the active filter.
class _RemindersEmptyCard extends StatelessWidget {
  /// Creates the empty-state card.
  const _RemindersEmptyCard({required this.filter, required this.isBusy, required this.onCreate});

  /// Active filter tab.
  final RemindersFilter filter;

  /// Whether a mutation is currently executing.
  final bool isBusy;

  /// Callback opening the create-reminder dialog.
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;

    final message = switch (filter) {
      RemindersFilter.completed => l10n.reminders_emptyCompleted,
      RemindersFilter.pending || RemindersFilter.all => l10n.reminders_emptyPending,
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: AppCorner.panel,
        border: Border.all(color: colors.outlineVariant, width: _hairlineWidth),
      ),
      child: Padding(
        padding: AppInsets.card,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.bellRing, size: AppSize.smallThumbnailSize, color: colors.onSurfaceVariant),
            AppGaps.items,
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
            if (filter != RemindersFilter.completed) ...[
              AppGaps.contentBlock,
              AppButton(
                key: Key(AppKeys.reminders.emptyCreateButton),
                variant: AppButtonVariant.tonal,
                icon: const Icon(LucideIcons.plus, size: AppSize.smallIconSize),
                label: l10n.reminders_createAction,
                onPressed: isBusy ? null : onCreate,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
