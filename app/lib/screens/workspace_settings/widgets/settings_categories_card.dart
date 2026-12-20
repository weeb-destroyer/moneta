import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../bloc/workspace_settings_bloc.dart';
import '../models/models.dart';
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

/// Displays grouped categories and subcategories with an interactive type filter and disabled CRUD controls.
class SettingsCategoriesCard extends StatelessWidget {
  /// Creates the categories settings card.
  const SettingsCategoriesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;

    return SettingsSectionCard(
      icon: LucideIcons.tag,
      title: l10n.settings_categories_title,
      subtitle: l10n.settings_categories_subtitle,
      actionLabel: l10n.settings_categories_createAction,
      actionKey: Key(AppKeys.workspaceSettings.createCategoryButton),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const _CategoryFilterBar(),
          AppGaps.items,
          BlocSelector<WorkspaceSettingsBloc, WorkspaceSettingsState, List<CategoryGroupViewModel>>(
            selector: (state) => state.filteredCategoryGroups,
            builder: (context, groups) {
              if (groups.isEmpty) {
                return Padding(
                  padding: AppInsets.listRow,
                  child: Text(
                    l10n.settings_categories_empty,
                    style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  ),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var index = 0; index < groups.length; index++) ...[
                    _CategoryRow(group: groups[index]),
                    if (index < groups.length - 1)
                      Divider(height: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
                  ],
                ],
              );
            },
          ),
        ],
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

/// Single root category row displaying its color indicator, type, transaction count, and subcategories.
class _CategoryRow extends StatelessWidget {
  /// Creates a category row for [group].
  const _CategoryRow({required this.group});

  /// Root category paired with its direct subcategories.
  final CategoryGroupViewModel group;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final financial = context.financialColors;
    final l10n = context.l10n;
    final category = group.category;
    final typeColor = category.type == CategoryType.income ? financial.positive : financial.negative;
    final dotColor = resolveOptionalHexColor(category.color, fallback: typeColor);
    final subcategorySummary = group.subcategories.map((child) => child.name).join(' · ');

    return Padding(
      padding: AppInsets.listRow,
      child: Row(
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
                if (subcategorySummary.isNotEmpty) ...[
                  AppGaps.textPair,
                  Text(
                    subcategorySummary,
                    style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.settings_action_edit,
            onPressed: null,
            icon: const Icon(LucideIcons.pencil, size: AppSize.smallIconSize),
          ),
          if (!category.isSystem)
            IconButton(
              tooltip: l10n.settings_action_delete,
              onPressed: null,
              icon: const Icon(LucideIcons.trash2, size: AppSize.smallIconSize),
            ),
        ],
      ),
    );
  }
}
