part of 'ledger_bloc.dart';

/// Asynchronous operation currently executing in [LedgerBloc].
enum LedgerOperation {
  /// Initial load of ledgers, categories, wallets, and current-month transactions.
  load,

  /// Refreshing the active ledger's data.
  refresh,

  /// Switching to a different ledger.
  selectLedger,

  /// Switching to a different calendar month.
  changeMonth,

  /// Switching between transaction date and incurred date views.
  changeDateBasis,

  /// Filtering monthly transactions by description and note content.
  searchTransactions,

  /// Filtering monthly transactions by wallet, category, or clearing filters.
  filterTransactions,

  /// Creating a new transaction.
  createTransaction,

  /// Updating an existing transaction.
  updateTransaction,

  /// Deleting an existing transaction.
  deleteTransaction,

  /// Creating a new contact inline from the split-bill form.
  createContact,

  /// Loading split-bill participants for an anchor expense transaction.
  loadSplitParticipants,

  /// Creating a split-bill expense and linked receivable debts.
  createSplitExpense,

  /// Updating a split-bill expense and linked receivable debts.
  updateSplitExpense,

  /// Deleting a split-bill expense and linked receivable debts.
  deleteSplitExpense,

  /// Creating a receivable loan and linked `lend` transaction from the "Cho vay" category.
  createLendingDebt,
}

/// Presentation state for the transaction ledger screen and transaction creation flow.
@freezed
abstract class LedgerState with _$LedgerState, AppStatusMixin {
  const LedgerState._();

  /// Creates the ledger presentation state.
  const factory LedgerState({
    /// Status of the most recent asynchronous operation.
    @Default(AppStatus.initial) AppStatus status,

    /// Presentation error emitted by the most recent failed operation.
    AppError? error,

    /// Operation associated with the current loading/error/success transition.
    LedgerOperation? activeOperation,

    /// Calendar month currently displayed in the ledger view.
    required LedgerMonth selectedMonth,

    /// Timestamp basis used to filter and group transactions in [selectedMonth].
    @Default(TransactionDateBasis.incurredAt) TransactionDateBasis dateBasis,

    /// All ledgers owned by the signed-in user.
    @Default(<Ledger>[]) List<Ledger> ledgers,

    /// Identifier of the currently active ledger.
    String? selectedLedgerId,

    /// Whether transactions are aggregated across all user ledgers instead of a single ledger.
    @Default(true) bool showAllLedgers,

    /// Active categories belonging to [selectedLedgerId].
    @Default(<Category>[]) List<Category> categories,

    /// Active wallets belonging to [selectedLedgerId].
    @Default(<Wallet>[]) List<Wallet> wallets,

    /// Transactions belonging to [selectedLedgerId] within [selectedMonth].
    @Default(<Transaction>[]) List<Transaction> transactions,

    /// Trimmed search query filtering monthly transactions by description and note content.
    @Default('') String searchQuery,

    /// Optional wallet ID filtering monthly transactions (matches source or destination wallet).
    String? selectedWalletId,

    /// Optional category ID filtering monthly transactions (parent selection also includes its subcategories).
    String? selectedCategoryId,

    /// Active counterparty contacts available for split-bill forms.
    @Default(<Contact>[]) List<Contact> contacts,

    /// Identifier of the expense whose split participants were most recently requested.
    String? activeSplitTransactionId,

    /// Split-bill participants loaded for [activeSplitTransactionId].
    @Default(<SplitExpenseParticipant>[]) List<SplitExpenseParticipant> activeSplitParticipants,

    /// Whether split-bill participants are currently being fetched for [activeSplitTransactionId].
    @Default(false) bool isLoadingSplitParticipants,

    /// Last-used category ID keyed by [lastCategoryKey] for prefilling newly created transactions in this session.
    @Default(<String, String>{}) Map<String, String> lastCategoryIds,

    /// Cash-basis date of the most recently created transaction in this session for prefilling new transactions.
    DateTime? lastTransactedAt,

    /// Source wallet ID of the most recently created transaction in this session for prefilling new transactions.
    String? lastWalletId,

    /// Transactions across the most recent 6 calendar months for the overview cash-flow bar chart.
    @Default(<Transaction>[]) List<Transaction> recentTransactions,

    /// Whether [recentTransactions] is currently being loaded.
    @Default(false) bool isLoadingRecentTransactions,

    /// Active categories across all user ledgers used by Overview reports.
    @Default(<Category>[]) List<Category> allCategories,

    /// Independent ledger filter for Overview income/expense reports (`null` means all ledgers).
    String? overviewLedgerId,
  }) = _LedgerState;

  /// Builds the lookup key for [lastCategoryIds] scoped to [ledgerId] and [type].
  static String lastCategoryKey({required String ledgerId, required TransactionType type}) => '$ledgerId:${type.name}';

  /// Returns the last-used category ID for [ledgerId] and [type], if recorded in this session.
  String? lastCategoryIdFor({required String ledgerId, required TransactionType type}) =>
      lastCategoryIds[lastCategoryKey(ledgerId: ledgerId, type: type)];

  /// Currently selected [Ledger], or the first available ledger when none is explicitly chosen.
  Ledger? get selectedLedger {
    final targetId = selectedLedgerId;
    if (targetId != null) {
      for (final ledger in ledgers) {
        if (ledger.id == targetId) return ledger;
      }
    }
    return ledgers.isEmpty ? null : ledgers.first;
  }

  /// Lookup table mapping ledger IDs to [Ledger] records.
  Map<String, Ledger> get ledgerById => {for (final ledger in ledgers) ledger.id: ledger};

  /// Lookup table mapping category IDs to [Category] records for the active scope.
  Map<String, Category> get categoryById => {for (final category in categories) category.id: category};

  /// Lookup table mapping wallet IDs to [Wallet] records for the active scope.
  Map<String, Wallet> get walletById => {for (final wallet in wallets) wallet.id: wallet};

  /// Lookup table mapping contact IDs to [Contact] records owned by the user.
  Map<String, Contact> get contactById => {for (final contact in contacts) contact.id: contact};

  /// Shared base currency code for monthly KPI totals, or `null` when all-ledgers mode mixes currencies.
  String? get summaryCurrencyCode {
    if (!showAllLedgers) {
      return selectedLedger?.baseCurrencyCode;
    }
    final currencies = ledgers.map((ledger) => ledger.baseCurrencyCode.toUpperCase()).toSet();
    if (currencies.length == 1) return currencies.first;
    return null;
  }

  /// Base currency code across all user ledgers, or `null` when ledgers use different currencies.
  String? get allLedgersSummaryCurrencyCode {
    final currencies = ledgers.map((ledger) => ledger.baseCurrencyCode.toUpperCase()).toSet();
    if (currencies.length == 1) return currencies.first;
    return null;
  }

  /// Base currency code for Overview expense donut chart, or `null` when all-ledgers mode mixes currencies.
  String? get overviewSummaryCurrencyCode {
    final targetId = overviewLedgerId;
    if (targetId != null) {
      final ledger = ledgerById[targetId];
      if (ledger != null) return ledger.baseCurrencyCode;
    }
    return allLedgersSummaryCurrencyCode;
  }

  /// Recent 6-month transactions filtered by [overviewLedgerId] (`null` includes all ledgers).
  List<Transaction> get overviewRecentTransactions {
    final targetId = overviewLedgerId;
    if (targetId == null) return recentTransactions;
    return recentTransactions.where((tx) => tx.ledgerId == targetId).toList(growable: false);
  }

  /// Categories available to Overview reports, filtered by [overviewLedgerId] when set.
  List<Category> get overviewCategories {
    final source = allCategories.isNotEmpty ? allCategories : categories;
    final targetId = overviewLedgerId;
    if (targetId == null) return source;
    return source.where((category) => category.ledgerId == targetId).toList(growable: false);
  }

  /// Sum of income transactions in [transactions] expressed in base-currency minor units.
  int get totalIncomeBaseMinor =>
      transactions.where((tx) => tx.type == TransactionType.income).fold<int>(0, (sum, tx) => sum + tx.baseAmountMinor);

  /// Sum of expense transactions in [transactions] expressed in base-currency minor units.
  int get totalExpenseBaseMinor => transactions
      .where((tx) => tx.type == TransactionType.expense)
      .fold<int>(0, (sum, tx) => sum + tx.baseAmountMinor);

  /// Net cash flow (`income - expense`) in base-currency minor units, excluding transfers.
  int get netBaseMinor => totalIncomeBaseMinor - totalExpenseBaseMinor;

  /// Whether a non-empty transaction content search filter is currently active.
  bool get hasSearchQuery => searchQuery.trim().isNotEmpty;

  /// Whether any search query, wallet filter, or category filter is currently active.
  bool get hasActiveFilters => hasSearchQuery || selectedWalletId != null || selectedCategoryId != null;

  /// Category IDs to match for [selectedCategoryId], including child categories when a parent is selected.
  List<String>? get activeFilterCategoryIds => resolveFilterCategoryIds(selectedCategoryId, categories);

  /// Resolves [categoryId] into a list of matching category IDs (including child categories), or `null` when unset.
  static List<String>? resolveFilterCategoryIds(String? categoryId, List<Category> categories) {
    if (categoryId == null) return null;
    return <String>[
      categoryId,
      for (final category in categories)
        if (category.parentId == categoryId) category.id,
    ];
  }

  /// Whether a transaction or split-expense creation request is currently in flight.
  bool get isCreatingTransaction =>
      isLoading &&
      (activeOperation == LedgerOperation.createTransaction || activeOperation == LedgerOperation.createSplitExpense);

  /// Whether an inline contact creation request is currently in flight.
  bool get isCreatingContact => isLoading && activeOperation == LedgerOperation.createContact;
}
