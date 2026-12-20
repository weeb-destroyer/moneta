part of 'workspace_settings_bloc.dart';

/// Filter applied to the categories section on the workspace settings screen.
enum CategoryFilter {
  /// Show both expense and income categories.
  all,

  /// Show only expense categories.
  expense,

  /// Show only income categories.
  income,
}

/// Identifies the asynchronous operation currently running or most recently completed.
enum WorkspaceSettingsOperation {
  /// Initial load, bootstrap, or retry of workspace settings.
  load,

  /// Creating a new ledger.
  createLedger,

  /// Updating an existing ledger.
  updateLedger,

  /// Duplicating an existing ledger.
  duplicateLedger,

  /// Deleting an existing ledger.
  deleteLedger,
}

/// Presentation state for the workspace settings screen.
@freezed
abstract class WorkspaceSettingsState with _$WorkspaceSettingsState, AppStatusMixin {
  const WorkspaceSettingsState._();

  /// Creates the workspace settings state.
  const factory WorkspaceSettingsState({
    /// Status of the most recent asynchronous operation.
    @Default(AppStatus.initial) AppStatus status,

    /// Operation associated with [status] and [error].
    WorkspaceSettingsOperation? activeOperation,

    /// Presentation error emitted by the most recent failed operation.
    AppError? error,

    /// Ledgers owned by the signed-in user.
    @Default(<Ledger>[]) List<Ledger> ledgers,

    /// Active ledger identifier whose categories and wallets are displayed.
    String? selectedLedgerId,

    /// Active categories belonging to [selectedLedgerId].
    @Default(<Category>[]) List<Category> categories,

    /// Active wallets belonging to [selectedLedgerId].
    @Default(<Wallet>[]) List<Wallet> wallets,

    /// Active filter tab for the categories card.
    @Default(CategoryFilter.all) CategoryFilter categoryFilter,
  }) = _WorkspaceSettingsState;

  /// Whether a ledger create, update, duplicate, or delete mutation is currently in flight.
  bool get isMutatingLedger =>
      isLoading && activeOperation != null && activeOperation != WorkspaceSettingsOperation.load;

  /// Whether ledgers may be deleted (requires more than one ledger to remain).
  bool get canDeleteLedger => ledgers.length > 1;

  /// Root categories paired with their direct subcategories, filtered by [categoryFilter].
  List<CategoryGroupViewModel> get filteredCategoryGroups {
    final childrenByParentId = <String, List<Category>>{};
    final roots = <Category>[];

    for (final category in categories) {
      final parentId = category.parentId;
      if (parentId == null) {
        roots.add(category);
      } else {
        (childrenByParentId[parentId] ??= <Category>[]).add(category);
      }
    }

    return roots
        .where((category) {
          return switch (categoryFilter) {
            CategoryFilter.all => true,
            CategoryFilter.expense => category.type == CategoryType.expense,
            CategoryFilter.income => category.type == CategoryType.income,
          };
        })
        .map(
          (root) => CategoryGroupViewModel(
            category: root,
            subcategories: List.unmodifiable(childrenByParentId[root.id] ?? const <Category>[]),
          ),
        )
        .toList(growable: false);
  }
}
