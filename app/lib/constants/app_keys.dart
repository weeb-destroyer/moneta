/// Stable widget identities shared across screens and tests.
abstract final class AppKeys {
  /// Widget identities for the login screen.
  static const login = _LoginKeys();

  /// Widget identities for the home screen.
  static const home = _HomeKeys();

  /// Widget identities for the workspace settings screen.
  static const workspaceSettings = _WorkspaceSettingsKeys();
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

  /// Identifies the category ledger pill tab for the ledger with [id].
  String categoryLedgerTab(String id) => 'settingsCategoryLedgerTab_$id';

  /// Identifies the all-categories filter tab.
  String get categoryFilterAll => 'settingsCategoryFilterAll';

  /// Identifies the expense-categories filter tab.
  String get categoryFilterExpense => 'settingsCategoryFilterExpense';

  /// Identifies the income-categories filter tab.
  String get categoryFilterIncome => 'settingsCategoryFilterIncome';
}
