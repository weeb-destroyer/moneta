import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../../../widgets/widgets.dart';
import '../bloc/workspace_settings_bloc.dart';
import '../models/models.dart';

/// Maximum number of lines allowed for helper text beneath form fields.
const _helperMaxLines = 2;

/// Border width highlighting the currently selected color swatch.
const _selectedSwatchBorderWidth = 2.0;

/// Hairline border width used for unselected color swatches.
const _unselectedSwatchBorderWidth = 1.0;

/// Opens a modal dialog for creating or editing a [Category] or subcategory.
///
/// Returns a validated [CategoryFormResult] when confirmed, or `null` if cancelled.
Future<CategoryFormResult?> showCategoryFormDialog(
  BuildContext context, {
  required CategoryFormMode mode,
  required List<Ledger> availableLedgers,
  required String initialLedgerId,
  Category? category,
  bool hasChildren = false,
  CategoryType initialType = CategoryType.expense,
}) {
  final bloc = context.read<WorkspaceSettingsBloc>();
  final isTypeLocked = mode == CategoryFormMode.edit && (hasChildren || (category?.transactionCount ?? 0) > 0);
  final isParentLocked = mode == CategoryFormMode.edit && hasChildren;
  final isLedgerLocked = mode == CategoryFormMode.edit;

  return showDialog<CategoryFormResult>(
    context: context,
    builder: (_) => BlocProvider<WorkspaceSettingsBloc>.value(
      value: bloc,
      child: _CategoryFormDialog(
        mode: mode,
        availableLedgers: availableLedgers,
        editingCategoryId: category?.id,
        initialLedgerId: mode == CategoryFormMode.edit ? (category?.ledgerId ?? initialLedgerId) : initialLedgerId,
        initialName: mode == CategoryFormMode.edit ? (category?.name ?? '') : '',
        initialType: mode == CategoryFormMode.edit ? (category?.type ?? initialType) : initialType,
        initialParentId: mode == CategoryFormMode.edit ? category?.parentId : null,
        initialColor: mode == CategoryFormMode.edit ? category?.color?.trim().toUpperCase() : null,
        isLedgerLocked: isLedgerLocked,
        isTypeLocked: isTypeLocked,
        isParentLocked: isParentLocked,
      ),
    ),
  );
}

/// Stateful modal form for creating or editing a category.
class _CategoryFormDialog extends StatefulWidget {
  /// Creates the category form dialog widget.
  const _CategoryFormDialog({
    required this.mode,
    required this.availableLedgers,
    required this.initialLedgerId,
    required this.initialName,
    required this.initialType,
    required this.isLedgerLocked,
    required this.isTypeLocked,
    required this.isParentLocked,
    this.editingCategoryId,
    this.initialParentId,
    this.initialColor,
  });

  /// Form operation mode controlling labels and submit text.
  final CategoryFormMode mode;

  /// Ledgers owned by the user that can host the category.
  final List<Ledger> availableLedgers;

  /// Identifier of the category being edited, or `null` when creating.
  final String? editingCategoryId;

  /// Initial owning ledger identifier.
  final String initialLedgerId;

  /// Initial value for the category name field.
  final String initialName;

  /// Initial category transaction direction.
  final CategoryType initialType;

  /// Initial parent category identifier, or `null` for a root category.
  final String? initialParentId;

  /// Initial optional `#RRGGBB` color string, or `null` for the default color.
  final String? initialColor;

  /// Whether the owning ledger dropdown must be disabled.
  final bool isLedgerLocked;

  /// Whether the category type dropdown must be disabled.
  final bool isTypeLocked;

  /// Whether the parent category dropdown must be disabled.
  final bool isParentLocked;

  @override
  State<_CategoryFormDialog> createState() => _CategoryFormDialogState();
}

/// State managing text controller ownership, dropdown linkage, and validation for [_CategoryFormDialog].
class _CategoryFormDialogState extends State<_CategoryFormDialog> {
  /// Controller owning the editable category name text.
  late final TextEditingController _nameController;

  /// Selected owning ledger identifier.
  late String _selectedLedgerId;

  /// Selected category transaction direction.
  late CategoryType _selectedType;

  /// Selected parent category identifier (`null` means root category).
  String? _selectedParentId;

  /// Selected optional `#RRGGBB` color string (`null` uses the semantic type default color).
  String? _selectedColor;

  /// Inline validation error shown beneath the name field after an invalid submit.
  String? _nameError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _selectedLedgerId = widget.initialLedgerId;
    _selectedType = widget.initialType;
    _selectedParentId = widget.initialParentId;
    _selectedColor = widget.initialColor?.isEmpty == true ? null : widget.initialColor;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  /// Returns eligible root parent categories matching [type] and [_selectedLedgerId], excluding the edited category.
  List<Category> _parentOptionsFor(List<Category> rootCategories, CategoryType type) {
    return rootCategories
        .where(
          (category) =>
              category.ledgerId == _selectedLedgerId &&
              category.type == type &&
              category.id != widget.editingCategoryId,
        )
        .toList(growable: false);
  }

  /// Ensures [candidateParentId] belongs to the eligible parent list for [type].
  String? _sanitizeParentId(List<Category> rootCategories, String? candidateParentId, CategoryType type) {
    if (candidateParentId == null) return null;
    final exists = _parentOptionsFor(rootCategories, type).any((category) => category.id == candidateParentId);
    return exists ? candidateParentId : null;
  }

  /// Validates the current draft and pops a [CategoryFormResult] when valid.
  void _submit(List<Category> rootCategories) {
    final l10n = context.l10n;
    final sanitizedParentId = _sanitizeParentId(rootCategories, _selectedParentId, _selectedType);
    final draft = CategoryFormDraft(
      ledgerId: _selectedLedgerId,
      name: _nameController.text,
      type: _selectedType,
      parentId: sanitizedParentId,
      color: _selectedColor,
    );

    if (draft.isNameEmpty) {
      setState(() => _nameError = l10n.common_error_required);
      return;
    }

    if (draft.isNameTooLong) {
      setState(() => _nameError = l10n.settings_categories_nameTooLong);
      return;
    }

    if (!draft.isValid) {
      setState(() => _nameError = l10n.common_error_required);
      return;
    }

    Navigator.of(context).pop(
      CategoryFormResult(
        ledgerId: draft.ledgerId,
        name: draft.normalizedName,
        type: draft.type,
        parentId: draft.parentId,
        color: draft.normalizedColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final financial = context.financialColors;
    final typeColor = _selectedType == CategoryType.income ? financial.positive : financial.negative;
    final normalizedSelectedColor = _selectedColor?.toUpperCase();
    final colorChoices = <String>[
      ...presetCategoryColors,
      if (normalizedSelectedColor != null && !presetCategoryColors.contains(normalizedSelectedColor))
        normalizedSelectedColor,
    ];

    final title = widget.mode == CategoryFormMode.create
        ? l10n.settings_categories_createTitle
        : l10n.settings_categories_editTitle;
    final submitLabel = widget.mode == CategoryFormMode.create
        ? l10n.settings_categories_createSubmit
        : l10n.settings_categories_editSubmit;

    return BlocSelector<
      WorkspaceSettingsBloc,
      WorkspaceSettingsState,
      ({List<Category> rootCategories, bool isSwitchingLedger})
    >(
      selector: (state) => (
        rootCategories: state.rootCategories,
        isSwitchingLedger: state.isLoading && state.activeOperation == WorkspaceSettingsOperation.selectLedger,
      ),
      builder: (context, view) {
        final parentOptions = _parentOptionsFor(view.rootCategories, _selectedType);
        final effectiveParentId = _sanitizeParentId(view.rootCategories, _selectedParentId, _selectedType);

        return AlertDialog(
          title: Text(title),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppContentWidth.narrow),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownMenu<String>(
                    key: Key(AppKeys.workspaceSettings.categoryLedgerField),
                    initialSelection: _selectedLedgerId,
                    expandedInsets: EdgeInsets.zero,
                    menuHeight: AppSize.dropdownMenuMaxHeight,
                    requestFocusOnTap: false,
                    enableFilter: false,
                    enableSearch: false,
                    enabled: !(widget.isLedgerLocked || view.isSwitchingLedger),
                    label: Text(l10n.settings_categories_ledgerLabel),
                    helperText: widget.isLedgerLocked ? l10n.settings_categories_ledgerLockedHint : null,
                    inputDecorationTheme: const InputDecorationTheme(
                      border: OutlineInputBorder(),
                      helperMaxLines: _helperMaxLines,
                    ),
                    dropdownMenuEntries: [
                      for (final ledger in widget.availableLedgers)
                        DropdownMenuEntry<String>(value: ledger.id, label: ledger.name),
                    ],
                    onSelected: (value) {
                      if (value == null || value == _selectedLedgerId) return;
                      setState(() {
                        _selectedLedgerId = value;
                        _selectedParentId = null;
                      });
                      context.read<WorkspaceSettingsBloc>().add(WorkspaceSettingsEvent.ledgerSelected(value));
                    },
                  ),
                  AppGaps.contentBlock,
                  TextField(
                    key: Key(AppKeys.workspaceSettings.categoryNameField),
                    controller: _nameController,
                    autofocus: true,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) {
                      if (!view.isSwitchingLedger) {
                        _submit(view.rootCategories);
                      }
                    },
                    onChanged: (_) {
                      if (_nameError != null) {
                        setState(() => _nameError = null);
                      }
                    },
                    decoration: InputDecoration(
                      labelText: l10n.settings_categories_nameLabel,
                      hintText: l10n.settings_categories_nameHint,
                      errorText: _nameError,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  AppGaps.contentBlock,
                  Text(
                    l10n.settings_categories_typeLabel,
                    style: context.textTheme.labelLarge?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  AppGaps.items,
                  SegmentedButton<CategoryType>(
                    key: Key(AppKeys.workspaceSettings.categoryTypeField),
                    showSelectedIcon: false,
                    segments: [
                      for (final type in CategoryType.values)
                        ButtonSegment<CategoryType>(value: type, label: Text(l10n.categoryTypeLabel(type))),
                    ],
                    selected: <CategoryType>{_selectedType},
                    onSelectionChanged: widget.isTypeLocked
                        ? null
                        : (selection) {
                            if (selection.isEmpty) return;
                            final value = selection.first;
                            if (value == _selectedType) return;
                            setState(() {
                              _selectedType = value;
                              _selectedParentId = _sanitizeParentId(view.rootCategories, _selectedParentId, value);
                            });
                          },
                  ),
                  if (widget.isTypeLocked) ...[
                    AppGaps.textPair,
                    Text(
                      l10n.settings_categories_typeLockedHint,
                      style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                  AppGaps.contentBlock,
                  KeyedSubtree(
                    key: Key(AppKeys.workspaceSettings.categoryParentField),
                    child: DropdownMenu<String?>(
                      key: ValueKey((_selectedLedgerId, _selectedType, effectiveParentId, parentOptions.length)),
                      initialSelection: effectiveParentId,
                      expandedInsets: EdgeInsets.zero,
                      menuHeight: AppSize.dropdownMenuMaxHeight,
                      requestFocusOnTap: false,
                      enableFilter: false,
                      enableSearch: false,
                      enabled: !(widget.isParentLocked || view.isSwitchingLedger),
                      label: Text(l10n.settings_categories_parentLabel),
                      helperText: widget.isParentLocked ? l10n.settings_categories_parentLockedHint : null,
                      inputDecorationTheme: const InputDecorationTheme(
                        border: OutlineInputBorder(),
                        helperMaxLines: _helperMaxLines,
                      ),
                      dropdownMenuEntries: [
                        DropdownMenuEntry<String?>(value: null, label: l10n.settings_categories_parentNone),
                        for (final parent in parentOptions)
                          DropdownMenuEntry<String?>(value: parent.id, label: parent.name),
                      ],
                      onSelected: (value) => setState(() => _selectedParentId = value),
                    ),
                  ),
                  AppGaps.contentBlock,
                  Text(
                    l10n.settings_categories_colorLabel,
                    style: context.textTheme.labelLarge?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  AppGaps.items,
                  Wrap(
                    spacing: AppGapSize.inlineItems,
                    runSpacing: AppGapSize.inlineItems,
                    children: [
                      _ColorSwatchOption(
                        key: Key(AppKeys.workspaceSettings.categoryColorDefault),
                        tooltip: l10n.settings_categories_colorDefault,
                        color: typeColor,
                        isSelected: normalizedSelectedColor == null,
                        onTap: () => setState(() => _selectedColor = null),
                      ),
                      for (final hex in colorChoices)
                        _ColorSwatchOption(
                          key: Key(AppKeys.workspaceSettings.categoryColorOption(hex)),
                          tooltip: hex,
                          color: resolveOptionalHexColor(hex, fallback: typeColor),
                          isSelected: normalizedSelectedColor == hex,
                          onTap: () => setState(() => _selectedColor = hex),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            AppButton(
              key: Key(AppKeys.workspaceSettings.categoryFormCancelButton),
              variant: AppButtonVariant.tertiary,
              label: l10n.common_cancel,
              onPressed: () => Navigator.of(context).pop(),
            ),
            AppButton(
              key: Key(AppKeys.workspaceSettings.categoryFormSubmitButton),
              variant: AppButtonVariant.primary,
              label: submitLabel,
              isLoading: view.isSwitchingLedger,
              onPressed: view.isSwitchingLedger ? null : () => _submit(view.rootCategories),
            ),
          ],
        );
      },
    );
  }
}

/// Interactive color swatch button used in the category form dialog.
class _ColorSwatchOption extends StatelessWidget {
  /// Creates a color swatch option.
  const _ColorSwatchOption({
    required this.tooltip,
    required this.color,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  /// Accessible tooltip describing this swatch.
  final String tooltip;

  /// Rendered swatch fill color.
  final Color color;

  /// Whether this swatch is currently selected.
  final bool isSelected;

  /// Callback invoked when the user taps this swatch.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final checkColor = ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? colors.surfaceContainerLowest
        : colors.onSurface;

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        selected: isSelected,
        label: tooltip,
        child: Material(
          color: color,
          borderRadius: AppCorner.compactControl,
          child: InkWell(
            borderRadius: AppCorner.compactControl,
            onTap: onTap,
            child: Container(
              width: AppSize.smallButtonHeight,
              height: AppSize.smallButtonHeight,
              decoration: BoxDecoration(
                borderRadius: AppCorner.compactControl,
                border: Border.all(
                  color: isSelected ? colors.onSurface : colors.outlineVariant,
                  width: isSelected ? _selectedSwatchBorderWidth : _unselectedSwatchBorderWidth,
                ),
              ),
              child: isSelected ? Icon(LucideIcons.check, size: AppSize.smallIconSize, color: checkColor) : null,
            ),
          ),
        ),
      ),
    );
  }
}
