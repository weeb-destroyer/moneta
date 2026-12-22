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

/// Subtle shadow opacity for selected segmented filter tabs.
const _activeTabShadowAlpha = 0.06;

/// Blur radius for selected segmented filter tabs.
const _activeTabShadowBlurRadius = 4.0;

/// Vertical shadow offset for selected segmented filter tabs.
const _activeTabShadowOffsetY = 1.0;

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
    final colors = context.colorScheme;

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
        final filterBar = DecoratedBox(
          decoration: BoxDecoration(color: colors.surfaceContainer, borderRadius: AppCorner.navItem),
          child: Padding(
            padding: AppInsets.segmentedControl,
            child: Wrap(
              spacing: AppGapSize.textPair,
              runSpacing: AppGapSize.textPair,
              children: [
                for (final filter in LoansFilter.values)
                  _LoansFilterTab(filter: filter, isSelected: view.filter == filter),
              ],
            ),
          ),
        );

        final viewModeToggle = DecoratedBox(
          decoration: BoxDecoration(color: colors.surfaceContainer, borderRadius: AppCorner.navItem),
          child: Padding(
            padding: AppInsets.segmentedControl,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ViewModeTab(
                  key: Key(AppKeys.loans.viewModeByDebt),
                  label: l10n.loans_viewMode_byDebt,
                  isSelected: view.viewMode == LoansViewMode.byDebt,
                  onTap: () => context.read<LoansBloc>().add(const LoansEvent.viewModeChanged(LoansViewMode.byDebt)),
                ),
                AppGaps.textPair,
                _ViewModeTab(
                  key: Key(AppKeys.loans.viewModeByContact),
                  label: l10n.loans_viewMode_byContact,
                  isSelected: view.viewMode == LoansViewMode.byContact,
                  onTap: () => context.read<LoansBloc>().add(const LoansEvent.viewModeChanged(LoansViewMode.byContact)),
                ),
              ],
            ),
          ),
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

/// Individual segmented tab inside the Loans filter bar.
class _LoansFilterTab extends StatelessWidget {
  /// Creates a filter tab for [filter].
  const _LoansFilterTab({required this.filter, required this.isSelected});

  /// Filter represented by this tab.
  final LoansFilter filter;

  /// Whether this tab is currently active.
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;

    final label = switch (filter) {
      LoansFilter.all => l10n.loans_filter_all,
      LoansFilter.receivable => l10n.loans_filter_receivable,
      LoansFilter.payable => l10n.loans_filter_payable,
      LoansFilter.settled => l10n.loans_filter_settled,
    };

    final key = switch (filter) {
      LoansFilter.all => Key(AppKeys.loans.filterAll),
      LoansFilter.receivable => Key(AppKeys.loans.filterReceivable),
      LoansFilter.payable => Key(AppKeys.loans.filterPayable),
      LoansFilter.settled => Key(AppKeys.loans.filterSettled),
    };

    return _SegmentedPill(
      key: key,
      label: label,
      isSelected: isSelected,
      activeColor: colors.primary,
      onTap: () => context.read<LoansBloc>().add(LoansEvent.filterChanged(filter)),
    );
  }
}

/// Individual tab toggling between debt-list and contact-grouped views.
class _ViewModeTab extends StatelessWidget {
  /// Creates a view mode tab.
  const _ViewModeTab({required this.label, required this.isSelected, required this.onTap, super.key});

  /// Localized tab label.
  final String label;

  /// Whether this view mode is active.
  final bool isSelected;

  /// Callback invoked when tapped.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _SegmentedPill(label: label, isSelected: isSelected, activeColor: context.colorScheme.primary, onTap: onTap);
  }
}

/// Shared visual pill button used inside segmented bars on the Loans screen.
class _SegmentedPill extends StatelessWidget {
  /// Creates a segmented pill button.
  const _SegmentedPill({
    required this.label,
    required this.isSelected,
    required this.activeColor,
    required this.onTap,
    super.key,
  });

  /// Display text.
  final String label;

  /// Whether this pill is selected.
  final bool isSelected;

  /// Accent color for the active label.
  final Color activeColor;

  /// Tap callback.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return DecoratedBox(
      decoration: isSelected
          ? BoxDecoration(
              color: colors.surfaceContainerLowest,
              borderRadius: AppCorner.compactControl,
              boxShadow: [
                BoxShadow(
                  color: colors.shadow.withValues(alpha: _activeTabShadowAlpha),
                  blurRadius: _activeTabShadowBlurRadius,
                  offset: const Offset(0, _activeTabShadowOffsetY),
                ),
              ],
            )
          : const BoxDecoration(),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: AppCorner.compactControl,
        child: InkWell(
          borderRadius: AppCorner.compactControl,
          onTap: onTap,
          child: Padding(
            padding: AppInsets.segmentedTab,
            child: Text(
              label,
              style: isSelected
                  ? context.textTheme.labelMedium?.semiBold.copyWith(color: activeColor)
                  : context.textTheme.labelMedium?.medium.copyWith(color: colors.onSurfaceVariant),
            ),
          ),
        ),
      ),
    );
  }
}
