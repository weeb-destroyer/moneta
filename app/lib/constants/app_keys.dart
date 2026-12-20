/// Stable widget identities shared across screens and tests.
abstract final class AppKeys {
  /// Widget identities for the login screen.
  static const login = _LoginKeys();

  /// Widget identities for the home screen.
  static const home = _HomeKeys();

  /// Widget identities for the workspace settings screen.
  static const workspaceSettings = _WorkspaceSettingsKeys();

  /// Widget identities for the transaction ledger screen and form dialog.
  static const ledger = _LedgerKeys();
}

/// Stable identities for the login flow.
class _LoginKeys {
  /// Creates login widget identities.
  const _LoginKeys();

  /// Identifies the Google sign-in button.
  String get googleSignInButton => 'loginGoogleSignInButton';

  /// Identifies the top-bar language selector button.
  String get languageSelector => 'loginLanguageSelector';

  /// Identifies the top-bar appearance toggle button.
  String get themeToggle => 'loginThemeToggle';
}

/// Stable identities for the authenticated home screen.
class _HomeKeys {
  /// Creates home widget identities.
  const _HomeKeys();

  /// Identifies the sign-out action button.
  String get signOutButton => 'homeSignOutButton';

  /// Identifies the sidebar currency selector button.
  String get currencySelector => 'homeCurrencySelector';

  /// Identifies the sidebar language selector button.
  String get languageSelector => 'homeLanguageSelector';

  /// Identifies the sidebar appearance toggle button.
  String get themeToggle => 'homeThemeToggle';

  /// Identifies the top app bar button that opens the create-transaction dialog.
  String get createTransactionButton => 'homeCreateTransactionButton';
}

/// Stable identities for the workspace settings screen.
class _WorkspaceSettingsKeys {
  /// Creates workspace settings widget identities.
  const _WorkspaceSettingsKeys();

  /// Identifies the create-ledger button.
  String get createLedgerButton => 'settingsCreateLedgerButton';

  /// Identifies the edit-ledger icon button for the ledger with [id].
  String editLedgerButton(String id) => 'settingsEditLedgerButton_$id';

  /// Identifies the duplicate-ledger icon button for the ledger with [id].
  String duplicateLedgerButton(String id) => 'settingsDuplicateLedgerButton_$id';

  /// Identifies the delete-ledger icon button for the ledger with [id].
  String deleteLedgerButton(String id) => 'settingsDeleteLedgerButton_$id';

  /// Identifies the cancel button in the delete-ledger confirmation dialog.
  String get deleteLedgerCancelButton => 'settingsDeleteLedgerCancelButton';

  /// Identifies the confirm button in the delete-ledger confirmation dialog.
  String get deleteLedgerConfirmButton => 'settingsDeleteLedgerConfirmButton';

  /// Identifies the ledger name input field in the ledger form dialog.
  String get ledgerNameField => 'settingsLedgerNameField';

  /// Identifies the base currency dropdown in the ledger form dialog.
  String get ledgerCurrencyField => 'settingsLedgerCurrencyField';

  /// Identifies the cancel button in the ledger form dialog.
  String get ledgerFormCancelButton => 'settingsLedgerFormCancelButton';

  /// Identifies the submit button in the ledger form dialog.
  String get ledgerFormSubmitButton => 'settingsLedgerFormSubmitButton';

  /// Identifies the add-category button.
  String get createCategoryButton => 'settingsCreateCategoryButton';

  /// Identifies the edit-category icon button for the category with [id].
  String editCategoryButton(String id) => 'settingsEditCategoryButton_$id';

  /// Identifies the delete-category icon button for the category with [id].
  String deleteCategoryButton(String id) => 'settingsDeleteCategoryButton_$id';

  /// Identifies the category ledger dropdown in the category form dialog.
  String get categoryLedgerField => 'settingsCategoryLedgerField';

  /// Identifies the category name input field in the category form dialog.
  String get categoryNameField => 'settingsCategoryNameField';

  /// Identifies the category type dropdown in the category form dialog.
  String get categoryTypeField => 'settingsCategoryTypeField';

  /// Identifies the parent category dropdown in the category form dialog.
  String get categoryParentField => 'settingsCategoryParentField';

  /// Identifies the default color swatch option in the category form dialog.
  String get categoryColorDefault => 'settingsCategoryColorDefault';

  /// Identifies a preset color swatch option in the category form dialog for [hex].
  String categoryColorOption(String hex) => 'settingsCategoryColorOption_$hex';

  /// Identifies the cancel button in the category form dialog.
  String get categoryFormCancelButton => 'settingsCategoryFormCancelButton';

  /// Identifies the submit button in the category form dialog.
  String get categoryFormSubmitButton => 'settingsCategoryFormSubmitButton';

  /// Identifies the cancel button in the delete-category confirmation dialog.
  String get deleteCategoryCancelButton => 'settingsDeleteCategoryCancelButton';

  /// Identifies the confirm button in the delete-category confirmation dialog.
  String get deleteCategoryConfirmButton => 'settingsDeleteCategoryConfirmButton';

  /// Identifies the add-wallet button.
  String get createWalletButton => 'settingsCreateWalletButton';

  /// Identifies the edit-wallet icon button for the wallet with [id].
  String editWalletButton(String id) => 'settingsEditWalletButton_$id';

  /// Identifies the delete-wallet icon button for the wallet with [id].
  String deleteWalletButton(String id) => 'settingsDeleteWalletButton_$id';

  /// Identifies the wallet name input field in the wallet form dialog.
  String get walletNameField => 'settingsWalletNameField';

  /// Identifies the wallet type dropdown in the wallet form dialog.
  String get walletTypeField => 'settingsWalletTypeField';

  /// Identifies the wallet currency dropdown in the wallet form dialog.
  String get walletCurrencyField => 'settingsWalletCurrencyField';

  /// Identifies the wallet opening balance input field in the wallet form dialog.
  String get walletOpeningBalanceField => 'settingsWalletOpeningBalanceField';

  /// Identifies the cancel button in the wallet form dialog.
  String get walletFormCancelButton => 'settingsWalletFormCancelButton';

  /// Identifies the submit button in the wallet form dialog.
  String get walletFormSubmitButton => 'settingsWalletFormSubmitButton';

  /// Identifies the cancel button in the delete-wallet confirmation dialog.
  String get deleteWalletCancelButton => 'settingsDeleteWalletCancelButton';

  /// Identifies the confirm button in the delete-wallet confirmation dialog.
  String get deleteWalletConfirmButton => 'settingsDeleteWalletConfirmButton';

  /// Identifies the category ledger pill tab for the ledger with [id].
  String categoryLedgerTab(String id) => 'settingsCategoryLedgerTab_$id';

  /// Identifies the all-categories filter tab.
  String get categoryFilterAll => 'settingsCategoryFilterAll';

  /// Identifies the expense-categories filter tab.
  String get categoryFilterExpense => 'settingsCategoryFilterExpense';

  /// Identifies the income-categories filter tab.
  String get categoryFilterIncome => 'settingsCategoryFilterIncome';
}

/// Stable identities for the transaction ledger screen and transaction form dialog.
class _LedgerKeys {
  /// Creates ledger widget identities.
  const _LedgerKeys();

  /// Identifies the ledger switcher dropdown in the ledger header.
  String get ledgerSelector => 'ledgerSelector';

  /// Identifies the previous-month navigation icon button.
  String get previousMonthButton => 'ledgerPreviousMonthButton';

  /// Identifies the next-month navigation icon button.
  String get nextMonthButton => 'ledgerNextMonthButton';

  /// Identifies the quick-jump button returning to the current month.
  String get currentMonthButton => 'ledgerCurrentMonthButton';

  /// Identifies the create-transaction button shown in the empty state.
  String get emptyCreateButton => 'ledgerEmptyCreateButton';

  /// Identifies the rendered row for transaction [id].
  String transactionRow(String id) => 'ledgerTransactionRow_$id';

  /// Identifies the edit icon button for transaction [id].
  String editTransactionButton(String id) => 'ledgerEditTransactionButton_$id';

  /// Identifies the delete icon button for transaction [id].
  String deleteTransactionButton(String id) => 'ledgerDeleteTransactionButton_$id';

  /// Identifies the cancel button in the delete-transaction confirmation dialog.
  String get deleteCancelButton => 'ledgerDeleteTransactionCancelButton';

  /// Identifies the confirm button in the delete-transaction confirmation dialog.
  String get deleteConfirmButton => 'ledgerDeleteTransactionConfirmButton';

  /// Identifies the ledger dropdown in the transaction form dialog.
  String get formLedgerField => 'ledgerTransactionFormLedgerField';

  /// Identifies the transaction type segmented control in the transaction form dialog.
  String get formTypeField => 'ledgerTransactionFormTypeField';

  /// Identifies the amount text field in the transaction form dialog.
  String get formAmountField => 'ledgerTransactionFormAmountField';

  /// Identifies the source wallet dropdown in the transaction form dialog.
  String get formWalletField => 'ledgerTransactionFormWalletField';

  /// Identifies the destination wallet dropdown in the transaction form dialog.
  String get formDestinationWalletField => 'ledgerTransactionFormDestinationWalletField';

  /// Identifies the destination amount text field in the transaction form dialog.
  String get formDestinationAmountField => 'ledgerTransactionFormDestinationAmountField';

  /// Identifies the exchange rate text field in the transaction form dialog.
  String get formExchangeRateField => 'ledgerTransactionFormExchangeRateField';

  /// Identifies the category dropdown in the transaction form dialog.
  String get formCategoryField => 'ledgerTransactionFormCategoryField';

  /// Identifies the transacted date picker trigger in the transaction form dialog.
  String get formTransactedDateField => 'ledgerTransactionFormTransactedDateField';

  /// Identifies the incurred date picker trigger in the transaction form dialog.
  String get formIncurredDateField => 'ledgerTransactionFormIncurredDateField';

  /// Identifies the description text field in the transaction form dialog.
  String get formDescriptionField => 'ledgerTransactionFormDescriptionField';

  /// Identifies the note text field in the transaction form dialog.
  String get formNoteField => 'ledgerTransactionFormNoteField';

  /// Identifies the cancel button in the transaction form dialog.
  String get formCancelButton => 'ledgerTransactionFormCancelButton';

  /// Identifies the submit button in the transaction form dialog.
  String get formSubmitButton => 'ledgerTransactionFormSubmitButton';
}
