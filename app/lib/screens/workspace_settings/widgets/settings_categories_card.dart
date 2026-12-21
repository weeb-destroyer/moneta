import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../bloc/workspace_settings_bloc.dart';
import '../models/models.dart';
import 'category_delete_dialog.dart';
import 'category_form_dialog.dart';
import 'settings_section_card.dart';

/// Hairline thickness for row dividers.
const _hairlineWidth = 1.0;

/// Single-line cap for category titles.
const _singleLine = 1;

/// Subtle shadow opacity for the selected filter pill.
const _activeTabShadowAlpha = 0.06;

/// Blur radius for the selected filter pill shadow.
const _activeTabShadowBlurRadius = 4.0;

/// Vertical offset for the selected filter pill shadow.
const _activeTabShadowOffsetY = 1.0;

/// Opacity applied to the category count suffix inside a selected ledger pill.
const _selectedLedgerCountAlpha = 0.85;

/// Displays grouped categories and subcategories with interactive filtering and CRUD controls.
class SettingsCategoriesCard extends StatelessWidget {
  /// Creates the categories settings card.
  const SettingsCategoriesCard({super.key});

  /// Opens the create-category dialog and dispatches creation when confirmed.
  Future<void> _onCreatePressed(
    BuildContext context, {
    required List<Ledger> ledgers,
    required String selectedLedgerId,
    required CategoryFilter activeFilter,
  }) async {
    final bloc = context.read<WorkspaceSettingsBloc>();
    final initialType = activeFilter == CategoryFilter.income ? CategoryType.income : CategoryType.expense;
    final result = await showCategoryFormDialog(
      context,
      mode: CategoryFormMode.create,
      availableLedgers: ledgers,
      initialLedgerId: selectedLedgerId,
      initialType: initialType,
    );
    if (result != null && !bloc.isClosed) {
      bloc.add(
        WorkspaceSettingsEvent.categoryCreated(
          ledgerId: result.ledgerId,
          name: result.name,
          type: result.type,
          parentId: result.parentId,
          color: result.color,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;

    return BlocSelector<
      WorkspaceSettingsBloc,
      WorkspaceSettingsState,
      ({
        List<CategoryGroupViewModel> groups,
        List<Ledger> ledgers,
        String? selectedLedgerId,
        CategoryFilter filter,
        bool isBusy,
        bool isCreating,
      })
    >(
      selector: (state) => (
        groups: state.filteredCategoryGroups,
        ledgers: state.ledgers,
        selectedLedgerId: state.selectedLedgerId,
        filter: state.categoryFilter,
        isBusy: state.isLoading,
        isCreating: state.isLoading && state.activeOperation == WorkspaceSettingsOperation.createCategory,
      ),
      builder: (context, view) {
        final selectedLedgerId = view.selectedLedgerId;

        return SettingsSectionCard(
          icon: LucideIcons.tag,
          title: l10n.settings_categories_title,
          subtitle: l10n.settings_categories_subtitle,
          actionLabel: l10n.settings_categories_createAction,
          actionKey: Key(AppKeys.workspaceSettings.createCategoryButton),
          isActionLoading: view.isCreating,
          onActionPressed: (view.isBusy || selectedLedgerId == null)
              ? null
              : () => _onCreatePressed(
                  context,
                  ledgers: view.ledgers,
                  selectedLedgerId: selectedLedgerId,
                  activeFilter: view.filter,
                ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (view.ledgers.isNotEmpty) ...[
                _CategoryLedgerBar(ledgers: view.ledgers, selectedLedgerId: selectedLedgerId, isBusy: view.isBusy),
                AppGaps.formField,
              ],
              const _CategoryFilterBar(),
              AppGaps.items,
              if (view.groups.isEmpty)
                Padding(
                  padding: AppInsets.listRow,
                  child: Text(
                    l10n.settings_categories_empty,
                    style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  ),
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var index = 0; index < view.groups.length; index++) ...[
                      _CategoryRow(group: view.groups[index], ledgers: view.ledgers, isBusy: view.isBusy),
                      if (index < view.groups.length - 1)
                        Divider(height: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
                    ],
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Horizontal wrap of ledger selector pills switching which ledger's categories are displayed.
class _CategoryLedgerBar extends StatelessWidget {
  /// Creates the ledger selector bar.
  const _CategoryLedgerBar({required this.ledgers, required this.selectedLedgerId, required this.isBusy});

  /// Ledgers owned by the user.
  final List<Ledger> ledgers;

  /// Currently selected ledger identifier.
  final String? selectedLedgerId;

  /// Whether an asynchronous workspace settings operation is currently in progress.
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppGapSize.inlineItems,
      runSpacing: AppGapSize.inlineItems,
      children: [
        for (final ledger in ledgers)
          _CategoryLedgerPill(ledger: ledger, isSelected: ledger.id == selectedLedgerId, isBusy: isBusy),
      ],
    );
  }
}

/// Individual ledger selector pill inside [_CategoryLedgerBar].
class _CategoryLedgerPill extends StatelessWidget {
  /// Creates a ledger pill for [ledger].
  const _CategoryLedgerPill({required this.ledger, required this.isSelected, required this.isBusy});

  /// Ledger represented by this pill.
  final Ledger ledger;

  /// Whether this ledger is currently active.
  final bool isSelected;

  /// Whether an asynchronous workspace settings operation is currently in progress.
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final foregroundColor = isSelected ? colors.onPrimary : colors.onSurface;
    final iconColor = isSelected ? colors.onPrimary : colors.primary;
    final countColor = isSelected
        ? colors.onPrimary.withValues(alpha: _selectedLedgerCountAlpha)
        : colors.onSurfaceVariant;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isSelected ? colors.primary : colors.surfaceContainerLowest,
        borderRadius: AppCorner.compactControl,
        border: isSelected ? null : Border.all(color: colors.outlineVariant, width: _hairlineWidth),
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: AppCorner.compactControl,
        child: InkWell(
          key: Key(AppKeys.workspaceSettings.categoryLedgerTab(ledger.id)),
          borderRadius: AppCorner.compactControl,
          onTap: (isBusy || isSelected)
              ? null
              : () => context.read<WorkspaceSettingsBloc>().add(WorkspaceSettingsEvent.ledgerSelected(ledger.id)),
          child: Padding(
            padding: AppInsets.segmentedTab,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.bookOpen, size: AppSize.smallIconSize, color: iconColor),
                AppGaps.inlineItems,
                Text(ledger.name, style: context.textTheme.labelLarge?.semiBold.copyWith(color: foregroundColor)),
                AppGaps.tightInlineItems,
                Text(
                  '(${ledger.categoryCount})',
                  style: context.textTheme.labelMedium?.medium.copyWith(color: countColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Segmented pill filter switching between All, Expense, and Income categories.
class _CategoryFilterBar extends StatelessWidget {
  /// Creates the category filter bar.
  const _CategoryFilterBar();

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return BlocSelector<WorkspaceSettingsBloc, WorkspaceSettingsState, CategoryFilter>(
      selector: (state) => state.categoryFilter,
      builder: (context, activeFilter) {
        return DecoratedBox(
          decoration: BoxDecoration(color: colors.surfaceContainer, borderRadius: AppCorner.navItem),
          child: Padding(
            padding: AppInsets.segmentedControl,
            child: Wrap(
              spacing: AppGapSize.textPair,
              runSpacing: AppGapSize.textPair,
              children: [
                for (final filter in CategoryFilter.values)
                  _CategoryFilterTab(filter: filter, isSelected: activeFilter == filter),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Individual tab inside [_CategoryFilterBar].
class _CategoryFilterTab extends StatelessWidget {
  /// Creates a filter tab for [filter].
  const _CategoryFilterTab({required this.filter, required this.isSelected});

  /// Filter represented by this tab.
  final CategoryFilter filter;

  /// Whether this filter is currently active.
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;

    final label = switch (filter) {
      CategoryFilter.all => l10n.settings_categories_filterAll,
      CategoryFilter.expense => l10n.settings_categories_filterExpense,
      CategoryFilter.income => l10n.settings_categories_filterIncome,
    };

    final key = switch (filter) {
      CategoryFilter.all => Key(AppKeys.workspaceSettings.categoryFilterAll),
      CategoryFilter.expense => Key(AppKeys.workspaceSettings.categoryFilterExpense),
      CategoryFilter.income => Key(AppKeys.workspaceSettings.categoryFilterIncome),
    };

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
          key: key,
          borderRadius: AppCorner.compactControl,
          onTap: () => context.read<WorkspaceSettingsBloc>().add(WorkspaceSettingsEvent.categoryFilterChanged(filter)),
          child: Padding(
            padding: AppInsets.segmentedTab,
            child: Text(
              label,
              style: isSelected
                  ? context.textTheme.labelMedium?.semiBold.copyWith(color: colors.primary)
                  : context.textTheme.labelMedium?.medium.copyWith(color: colors.onSurfaceVariant),
            ),
          ),
        ),
      ),
    );
  }
}

/// Single root category row displaying its color indicator, type, transaction count, actions, and subcategories.
class _CategoryRow extends StatelessWidget {
  /// Creates a category row for [group].
  const _CategoryRow({required this.group, required this.ledgers, required this.isBusy});

  /// Root category paired with its direct subcategories.
  final CategoryGroupViewModel group;

  /// Ledgers owned by the user, displayed in the edit dialog's locked ledger field.
  final List<Ledger> ledgers;

  /// Whether an asynchronous workspace settings operation is currently in progress.
  final bool isBusy;

  /// Opens the edit-category dialog and dispatches update when confirmed.
  Future<void> _onEditPressed(BuildContext context, Category category, {required bool hasChildren}) async {
    final bloc = context.read<WorkspaceSettingsBloc>();
    final result = await showCategoryFormDialog(
      context,
      mode: CategoryFormMode.edit,
      availableLedgers: ledgers,
      initialLedgerId: category.ledgerId,
      category: category,
      hasChildren: hasChildren,
    );
    if (result != null && !bloc.isClosed) {
      bloc.add(
        WorkspaceSettingsEvent.categoryUpdated(
          id: category.id,
          name: result.name,
          type: result.type,
          parentId: result.parentId,
          color: result.color,
        ),
      );
    }
  }

  /// Opens the delete-category confirmation dialog and dispatches deletion when confirmed.
  Future<void> _onDeletePressed(BuildContext context, Category category) async {
    final bloc = context.read<WorkspaceSettingsBloc>();
    final confirmed = await showDeleteCategoryDialog(context, category);
    if (confirmed && !bloc.isClosed) {
      bloc.add(WorkspaceSettingsEvent.categoryDeleted(category.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final financial = context.financialColors;
    final l10n = context.l10n;
    final category = group.category;
    final typeColor = category.type == CategoryType.income ? financial.positive : financial.negative;
    final dotColor = resolveOptionalHexColor(category.color, fallback: typeColor);
    final hasChildren = group.subcategories.isNotEmpty;
    final inUse = category.transactionCount > 0;
    final isProtectedSystem = category.isSystem;
    final canDelete = !isProtectedSystem && !hasChildren && !inUse;
    final deleteTooltip = isProtectedSystem
        ? l10n.settings_categories_cannotDeleteSystemTooltip
        : hasChildren
        ? l10n.settings_categories_cannotDeleteHasChildrenTooltip
        : inUse
        ? l10n.settings_categories_cannotDeleteInUseTooltip
        : l10n.settings_action_delete;

    return Padding(
      padding: AppInsets.listRow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: AppInsets.segmentedControl,
                child: SizedBox.square(
                  dimension: AppSize.colorDotSize,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: dotColor, borderRadius: AppCorner.colorDot),
                  ),
                ),
              ),
              AppGaps.inlineItems,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      category.name,
                      maxLines: _singleLine,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleSmall?.semiBold.copyWith(color: colors.onSurface),
                    ),
                    AppGaps.textPair,
                    Wrap(
                      spacing: AppGapSize.textPair,
                      runSpacing: AppGapSize.textPair,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          l10n.categoryTypeLabel(category.type),
                          style: context.textTheme.labelMedium?.semiBold.copyWith(color: typeColor),
                        ),
                        Text('·', style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                        Text(
                          l10n.settings_transactionCount(group.totalTransactionCount),
                          style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                key: Key(AppKeys.workspaceSettings.editCategoryButton(category.id)),
                tooltip: l10n.settings_action_edit,
                onPressed: isBusy ? null : () => _onEditPressed(context, category, hasChildren: hasChildren),
                icon: const Icon(LucideIcons.pencil, size: AppSize.smallIconSize),
              ),
              IconButton(
                key: Key(AppKeys.workspaceSettings.deleteCategoryButton(category.id)),
                tooltip: deleteTooltip,
                onPressed: (isBusy || !canDelete) ? null : () => _onDeletePressed(context, category),
                icon: const Icon(LucideIcons.trash2, size: AppSize.smallIconSize),
              ),
            ],
          ),
          if (hasChildren)
            for (final child in group.subcategories)
              _SubcategoryRow(
                subcategory: child,
                fallbackColor: dotColor,
                isBusy: isBusy,
                onEdit: () => _onEditPressed(context, child, hasChildren: false),
                onDelete: () => _onDeletePressed(context, child),
              ),
        ],
      ),
    );
  }
}

/// Compact indented row displaying a direct subcategory and its edit/delete actions.
class _SubcategoryRow extends StatelessWidget {
  /// Creates a subcategory row.
  const _SubcategoryRow({
    required this.subcategory,
    required this.fallbackColor,
    required this.isBusy,
    required this.onEdit,
    required this.onDelete,
  });

  /// Direct subcategory record displayed by this row.
  final Category subcategory;

  /// Parent dot color used when the subcategory does not override its own color.
  final Color fallbackColor;

  /// Whether an asynchronous workspace settings operation is currently in progress.
  final bool isBusy;

  /// Callback invoked when the edit action is tapped.
  final VoidCallback onEdit;

  /// Callback invoked when the delete action is tapped.
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final dotColor = resolveOptionalHexColor(subcategory.color, fallback: fallbackColor);
    final inUse = subcategory.transactionCount > 0;
    final isProtectedSystem = subcategory.isSystem;
    final canDelete = !isProtectedSystem && !inUse;
    final deleteTooltip = isProtectedSystem
        ? l10n.settings_categories_cannotDeleteSystemTooltip
        : inUse
        ? l10n.settings_categories_cannotDeleteInUseTooltip
        : l10n.settings_action_delete;

    return Padding(
      padding: AppInsets.compactDivider,
      child: Row(
        children: [
          AppGaps.mediaContent,
          Icon(LucideIcons.cornerDownRight, size: AppSize.smallIconSize, color: colors.onSurfaceVariant),
          AppGaps.inlineItems,
          SizedBox.square(
            dimension: AppSize.colorDotSize,
            child: DecoratedBox(
              decoration: BoxDecoration(color: dotColor, borderRadius: AppCorner.colorDot),
            ),
          ),
          AppGaps.inlineItems,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  subcategory.name,
                  maxLines: _singleLine,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodyMedium?.medium.copyWith(color: colors.onSurface),
                ),
                Text(
                  l10n.settings_transactionCount(subcategory.transactionCount),
                  style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          IconButton(
            key: Key(AppKeys.workspaceSettings.editCategoryButton(subcategory.id)),
            tooltip: l10n.settings_action_edit,
            onPressed: isBusy ? null : onEdit,
            icon: const Icon(LucideIcons.pencil, size: AppSize.smallIconSize),
          ),
          IconButton(
            key: Key(AppKeys.workspaceSettings.deleteCategoryButton(subcategory.id)),
            tooltip: deleteTooltip,
            onPressed: (isBusy || !canDelete) ? null : onDelete,
            icon: const Icon(LucideIcons.trash2, size: AppSize.smallIconSize),
          ),
        ],
      ),
    );
  }
}
