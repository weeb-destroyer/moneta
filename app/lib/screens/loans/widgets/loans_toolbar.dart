import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../../../widgets/widgets.dart';
import '../bloc/loans_bloc.dart';
import '../models/models.dart';

/// Toolbar hosting the view-mode toggle, direction/status filter tabs, contact filter, and create action.
class LoansToolbar extends StatelessWidget {
  /// Creates the loans screen toolbar.
  const LoansToolbar({required this.isCompact, required this.onCreateDebt, super.key});

  /// Whether controls stack vertically on narrow viewports.
  final bool isCompact;

  /// Callback invoked when the user taps the primary add-loan button.
  final VoidCallback onCreateDebt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocSelector<
      LoansBloc,
      LoansState,
      ({LoansViewMode viewMode, LoansFilter filter, String? selectedContactId, List<Contact> contacts, bool isLoading})
    >(
      selector: (state) => (
        viewMode: state.viewMode,
        filter: state.filter,
        selectedContactId: state.selectedContactId,
        contacts: state.contacts,
        isLoading: state.isLoading,
      ),
      builder: (context, view) {
        final filterBar = AppSegmentedTabBar<LoansFilter>(
          selectedValue: view.filter,
          items: [
            AppSegmentedTabItem(
              key: Key(AppKeys.loans.filterAll),
              value: LoansFilter.all,
              label: l10n.loans_filter_all,
            ),
            AppSegmentedTabItem(
              key: Key(AppKeys.loans.filterReceivable),
              value: LoansFilter.receivable,
              label: l10n.loans_filter_receivable,
            ),
            AppSegmentedTabItem(
              key: Key(AppKeys.loans.filterPayable),
              value: LoansFilter.payable,
              label: l10n.loans_filter_payable,
            ),
            AppSegmentedTabItem(
              key: Key(AppKeys.loans.filterSettled),
              value: LoansFilter.settled,
              label: l10n.loans_filter_settled,
            ),
          ],
          onSelected: (filter) => context.read<LoansBloc>().add(LoansEvent.filterChanged(filter)),
        );

        final viewModeToggle = AppSegmentedTabBar<LoansViewMode>(
          selectedValue: view.viewMode,
          items: [
            AppSegmentedTabItem(
              key: Key(AppKeys.loans.viewModeByDebt),
              value: LoansViewMode.byDebt,
              label: l10n.loans_viewMode_byDebt,
            ),
            AppSegmentedTabItem(
              key: Key(AppKeys.loans.viewModeByContact),
              value: LoansViewMode.byContact,
              label: l10n.loans_viewMode_byContact,
            ),
          ],
          onSelected: (mode) => context.read<LoansBloc>().add(LoansEvent.viewModeChanged(mode)),
        );

        final contactDropdown = view.contacts.isEmpty
            ? const SizedBox.shrink()
            : KeyedSubtree(
                key: Key(AppKeys.loans.contactFilterField),
                child: DropdownMenu<String?>(
                  key: ValueKey((view.selectedContactId, view.contacts.length)),
                  initialSelection: view.selectedContactId,
                  menuHeight: AppSize.dropdownMenuMaxHeight,
                  requestFocusOnTap: false,
                  enableFilter: false,
                  enableSearch: false,
                  enabled: !view.isLoading,
                  label: Text(l10n.loans_filter_contactLabel),
                  inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
                  dropdownMenuEntries: [
                    DropdownMenuEntry<String?>(value: null, label: l10n.loans_filter_contactAll),
                    for (final contact in view.contacts)
                      DropdownMenuEntry<String?>(value: contact.id, label: contact.name),
                  ],
                  onSelected: (value) {
                    if (value == view.selectedContactId) return;
                    context.read<LoansBloc>().add(LoansEvent.contactFilterChanged(value));
                  },
                ),
              );

        final createButton = AppButton(
          key: Key(AppKeys.loans.createDebtButton),
          size: AppButtonSize.small,
          icon: const Icon(LucideIcons.plus, size: AppSize.smallIconSize),
          label: l10n.loans_createAction,
          onPressed: view.isLoading ? null : onCreateDebt,
        );

        if (isCompact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: viewModeToggle),
                  AppGaps.inlineControl,
                  createButton,
                ],
              ),
              AppGaps.formField,
              filterBar,
              if (view.contacts.isNotEmpty) ...[AppGaps.formField, contactDropdown],
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppGapSize.contentGroup,
              runSpacing: AppGapSize.formField,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppGapSize.contentGroup,
                  runSpacing: AppGapSize.formField,
                  children: [viewModeToggle, if (view.contacts.isNotEmpty) contactDropdown],
                ),
                createButton,
              ],
            ),
            AppGaps.formField,
            Align(alignment: Alignment.centerLeft, child: filterBar),
          ],
        );
      },
    );
  }
}
