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

  /// Widget identities for the loans and debts screen and dialogs.
  static const loans = _LoansKeys();

  /// Widget identities for the reminders screen and form dialog.
  static const reminders = _RemindersKeys();

  /// Widget identities for the financial reports screen.
  static const reports = _ReportsKeys();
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

  /// Identifies the total available balance hero card on the Home overview screen.
  String get overviewTotalBalanceCard => 'homeOverviewTotalBalanceCard';

  /// Identifies the monthly parent-category expense donut chart card on the Home overview screen.
  String get overviewExpenseChartCard => 'homeOverviewExpenseChartCard';

  /// Identifies a legend row for parent category [id] inside the expense donut chart card.
  String overviewExpenseChartSlice(String id) => 'homeOverviewExpenseChartSlice_$id';

  /// Identifies the 6-month income vs. expense vertical bar chart card on the Home overview screen.
  String get overviewCashFlowChartCard => 'homeOverviewCashFlowChartCard';

  /// Identifies the wallet row for [id] on the Home overview screen.
  String overviewWalletRow(String id) => 'homeOverviewWalletRow_$id';

  /// Identifies the button navigating from Home overview to wallet settings.
  String get overviewManageWalletsButton => 'homeOverviewManageWalletsButton';

  /// Identifies the ledger selector dropdown inside the expense donut chart card.
  String get overviewExpenseLedgerSelector => 'homeOverviewExpenseLedgerSelector';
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

  /// Identifies the include-in-total toggle switch in the wallet form dialog.
  String get walletIncludeInTotalSwitch => 'settingsWalletIncludeInTotalSwitch';

  /// Identifies the default color swatch option in the wallet form dialog.
  String get walletColorDefault => 'settingsWalletColorDefault';

  /// Identifies a preset color swatch option in the wallet form dialog for [hex].
  String walletColorOption(String hex) => 'settingsWalletColorOption_$hex';

  /// Identifies the manual hex color input field in the wallet form dialog.
  String get walletColorHexField => 'settingsWalletColorHexField';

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

  /// Identifies the segmented toggle switching between transaction date and incurred date.
  String get dateBasisToggle => 'ledgerDateBasisToggle';

  /// Identifies the transaction content search input field.
  String get searchField => 'ledgerSearchField';

  /// Identifies the clear button inside the transaction content search input field.
  String get searchClearButton => 'ledgerSearchClearButton';

  /// Identifies the wallet filter dropdown inside the transactions card.
  String get walletFilter => 'ledgerWalletFilter';

  /// Identifies the category filter dropdown inside the transactions card.
  String get categoryFilter => 'ledgerCategoryFilter';

  /// Identifies the clear-filters button shown in the filtered empty state.
  String get searchEmptyClearButton => 'ledgerSearchEmptyClearButton';

  /// Identifies the previous-month navigation icon button.
  String get previousMonthButton => 'ledgerPreviousMonthButton';

  /// Identifies the month picker trigger button in the ledger header.
  String get monthPickerButton => 'ledgerMonthPickerButton';

  /// Identifies the next-month navigation icon button.
  String get nextMonthButton => 'ledgerNextMonthButton';

  /// Identifies the previous-year button inside the month picker dialog.
  String get monthPickerPreviousYearButton => 'ledgerMonthPickerPreviousYearButton';

  /// Identifies the next-year button inside the month picker dialog.
  String get monthPickerNextYearButton => 'ledgerMonthPickerNextYearButton';

  /// Identifies a selectable calendar month tile (`1`..`12`) inside the month picker dialog.
  String monthPickerOption(int month) => 'ledgerMonthPickerOption_$month';

  /// Identifies the current-month quick-jump button inside the month picker dialog.
  String get monthPickerCurrentMonthButton => 'ledgerMonthPickerCurrentMonthButton';

  /// Identifies the cancel button inside the month picker dialog.
  String get monthPickerCancelButton => 'ledgerMonthPickerCancelButton';

  /// Identifies the create-transaction button shown in the empty state.
  String get emptyCreateButton => 'ledgerEmptyCreateButton';

  /// Identifies the rendered row for transaction [id].
  String transactionRow(String id) => 'ledgerTransactionRow_$id';

  /// Identifies the day group header for local calendar [date].
  String dayGroupHeader(DateTime date) =>
      'ledgerDayGroupHeader_${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  /// Identifies the dedicated wallet column for transaction [id].
  String transactionWalletColumn(String id) => 'ledgerTransactionWallet_$id';

  /// Identifies the overflow actions menu button for transaction [id].
  String transactionActionsButton(String id) => 'ledgerTransactionActionsButton_$id';

  /// Identifies the move-to-top-of-day menu action for transaction [id].
  String moveTransactionToTopButton(String id) => 'ledgerMoveTransactionToTopButton_$id';

  /// Identifies the edit menu action for transaction [id].
  String editTransactionButton(String id) => 'ledgerEditTransactionButton_$id';

  /// Identifies the delete menu action for transaction [id].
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

  /// Identifies the quick-suggestion chip for [minorAmount] below the amount field.
  String formAmountSuggestionChip(int minorAmount) => 'ledgerTransactionFormAmountChip_$minorAmount';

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

  /// Identifies the split-bill toggle switch in the transaction form dialog.
  String get formSplitToggle => 'ledgerTransactionFormSplitToggle';

  /// Identifies the split-evenly button in the transaction form dialog.
  String get formSplitEvenButton => 'ledgerTransactionFormSplitEvenButton';

  /// Identifies the add-participant button in the transaction form dialog.
  String get formAddSplitParticipantButton => 'ledgerTransactionFormAddSplitParticipantButton';

  /// Identifies the contact dropdown for split participant row at [index].
  String formSplitParticipantContactField(int index) => 'ledgerTransactionFormSplitContactField_$index';

  /// Identifies the share amount input for split participant row at [index].
  String formSplitParticipantAmountField(int index) => 'ledgerTransactionFormSplitAmountField_$index';

  /// Identifies the remove icon button for split participant row at [index].
  String formSplitParticipantRemoveButton(int index) => 'ledgerTransactionFormSplitRemoveButton_$index';

  /// Identifies the inline quick-add contact toggle button in the transaction form dialog.
  String get formQuickAddContactButton => 'ledgerTransactionFormQuickAddContactButton';

  /// Identifies the inline quick-add contact name field in the transaction form dialog.
  String get formQuickAddContactNameField => 'ledgerTransactionFormQuickAddContactNameField';

  /// Identifies the inline quick-add contact save button in the transaction form dialog.
  String get formQuickAddContactSaveButton => 'ledgerTransactionFormQuickAddContactSaveButton';

  /// Identifies the warning banner shown when a split bill is locked by existing debt settlements.
  String get formSplitSettledBanner => 'ledgerTransactionFormSplitSettledBanner';

  /// Identifies the contact-tagging section in the transaction form dialog.
  String get formTagContactsSection => 'ledgerTransactionFormTagContactsSection';

  /// Identifies the contact picker dropdown in the contact-tagging section.
  String get formTagContactDropdown => 'ledgerTransactionFormTagContactDropdown';

  /// Identifies the selectable chip for tagging [contactId] in the transaction form dialog.
  String formTagContactChip(String contactId) => 'ledgerTransactionFormTagContactChip_$contactId';

  /// Identifies the quick-add contact toggle button in the contact-tagging section.
  String get formTagQuickAddContactButton => 'ledgerTransactionFormTagQuickAddContactButton';

  /// Identifies the quick-add contact name field in the contact-tagging section.
  String get formTagQuickAddContactNameField => 'ledgerTransactionFormTagQuickAddContactNameField';

  /// Identifies the quick-add contact save button in the contact-tagging section.
  String get formTagQuickAddContactSaveButton => 'ledgerTransactionFormTagQuickAddContactSaveButton';

  /// Identifies the rendered contact tag chip for [contactId] on transaction row [transactionId].
  String transactionTagChip(String transactionId, String contactId) =>
      'ledgerTransactionTagChip_${transactionId}_$contactId';

  /// Identifies the rendered debt counterparty contact chip on loan-linked transaction row [transactionId].
  String transactionDebtContactChip(String transactionId) => 'ledgerTransactionDebtContactChip_$transactionId';

  /// Identifies the event reminder toggle switch in the transaction form dialog.
  String get formReminderToggle => 'ledgerTransactionFormReminderToggle';

  /// Identifies the reminder date picker trigger in the transaction form dialog.
  String get formReminderDateField => 'ledgerTransactionFormReminderDateField';

  /// Identifies the optional reminder title text field in the transaction form dialog.
  String get formReminderTitleField => 'ledgerTransactionFormReminderTitleField';

  /// Identifies a quick preset chip adding [months] months to the transaction date for the reminder.
  String formReminderPresetChip(int months) => 'ledgerTransactionFormReminderPreset_$months';

  /// Identifies the rendered reminder chip on transaction row [transactionId].
  String transactionReminderChip(String transactionId) => 'ledgerTransactionReminderChip_$transactionId';

  /// Identifies the button opening the CSV import wizard on the ledger screen.
  String get importCsvButton => 'ledgerImportCsvButton';

  /// Identifies the file-picker button inside the CSV import dialog.
  String get importPickFileButton => 'ledgerImportPickFileButton';

  /// Identifies the continue button moving from entity resolution to preview.
  String get importContinueButton => 'ledgerImportContinueButton';

  /// Identifies the final confirm-import button in the CSV import preview step.
  String get importConfirmButton => 'ledgerImportConfirmButton';

  /// Identifies the close/done button on the CSV import completion step.
  String get importDoneButton => 'ledgerImportDoneButton';
}

/// Stable identities for the loans and debts screen and dialogs.
class _LoansKeys {
  /// Creates loans widget identities.
  const _LoansKeys();

  /// Identifies the primary button that opens the create-debt dialog.
  String get createDebtButton => 'loansCreateDebtButton';

  /// Identifies the empty-state button that opens the create-debt dialog.
  String get emptyCreateDebtButton => 'loansEmptyCreateDebtButton';

  /// Identifies the view mode toggle showing individual debts.
  String get viewModeByDebt => 'loansViewModeByDebt';

  /// Identifies the view mode toggle grouping debts by contact.
  String get viewModeByContact => 'loansViewModeByContact';

  /// Identifies the filter tab showing all debts.
  String get filterAll => 'loansFilterAll';

  /// Identifies the filter tab showing open/partial receivable debts.
  String get filterReceivable => 'loansFilterReceivable';

  /// Identifies the filter tab showing open/partial payable debts.
  String get filterPayable => 'loansFilterPayable';

  /// Identifies the filter tab showing settled debts.
  String get filterSettled => 'loansFilterSettled';

  /// Identifies the contact filter dropdown in the loans toolbar.
  String get contactFilterField => 'loansContactFilterField';

  /// Identifies the rendered card/row for debt [id].
  String debtRow(String id) => 'loansDebtRow_$id';

  /// Identifies the settle (collect/repay) button for debt [id].
  String settleDebtButton(String id) => 'loansSettleDebtButton_$id';

  /// Identifies the edit button for debt [id].
  String editDebtButton(String id) => 'loansEditDebtButton_$id';

  /// Identifies the delete button for debt [id].
  String deleteDebtButton(String id) => 'loansDeleteDebtButton_$id';

  /// Identifies the toggle button expanding settlement history for debt [id].
  String toggleSettlementsButton(String id) => 'loansToggleSettlementsButton_$id';

  /// Identifies the delete button for settlement [id].
  String deleteSettlementButton(String id) => 'loansDeleteSettlementButton_$id';

  /// Identifies the grouped card for contact [id].
  String contactGroupCard(String id) => 'loansContactGroupCard_$id';

  /// Identifies the contact dropdown in the debt form dialog.
  String get formContactField => 'loansFormContactField';

  /// Identifies the inline button to quickly create a new contact in the debt form dialog.
  String get formAddContactButton => 'loansFormAddContactButton';

  /// Identifies the inline new contact name field in the debt form dialog.
  String get formNewContactNameField => 'loansFormNewContactNameField';

  /// Identifies the inline save contact button in the debt form dialog.
  String get formSaveContactButton => 'loansFormSaveContactButton';

  /// Identifies the direction segmented control in the debt form dialog.
  String get formDirectionField => 'loansFormDirectionField';

  /// Identifies the title input field in the debt form dialog.
  String get formTitleField => 'loansFormTitleField';

  /// Identifies the principal amount field in the debt form dialog.
  String get formAmountField => 'loansFormAmountField';

  /// Identifies the record-to-wallet toggle switch in the debt form dialog.
  String get formRecordWalletSwitch => 'loansFormRecordWalletSwitch';

  /// Identifies the ledger dropdown in the debt form dialog.
  String get formLedgerField => 'loansFormLedgerField';

  /// Identifies the wallet dropdown in the debt form dialog.
  String get formWalletField => 'loansFormWalletField';

  /// Identifies the currency dropdown in the debt form dialog (legacy debts).
  String get formCurrencyField => 'loansFormCurrencyField';

  /// Identifies the issued-date picker button in the debt form dialog.
  String get formIssuedDateField => 'loansFormIssuedDateField';

  /// Identifies the due-date picker button in the debt form dialog.
  String get formDueDateField => 'loansFormDueDateField';

  /// Identifies the clear due-date button in the debt form dialog.
  String get formClearDueDateButton => 'loansFormClearDueDateButton';

  /// Identifies the note input field in the debt form dialog.
  String get formNoteField => 'loansFormNoteField';

  /// Identifies the cancel button in the debt form dialog.
  String get formCancelButton => 'loansFormCancelButton';

  /// Identifies the submit button in the debt form dialog.
  String get formSubmitButton => 'loansFormSubmitButton';

  /// Identifies the principal amount field in the settlement dialog.
  String get settlementPrincipalField => 'loansSettlementPrincipalField';

  /// Identifies the optional interest amount field in the settlement dialog.
  String get settlementInterestField => 'loansSettlementInterestField';

  /// Identifies the record-to-wallet switch in the settlement dialog.
  String get settlementRecordWalletSwitch => 'loansSettlementRecordWalletSwitch';

  /// Identifies the ledger dropdown in the settlement dialog.
  String get settlementLedgerField => 'loansSettlementLedgerField';

  /// Identifies the wallet dropdown in the settlement dialog.
  String get settlementWalletField => 'loansSettlementWalletField';

  /// Identifies the interest category dropdown in the settlement dialog.
  String get settlementInterestCategoryField => 'loansSettlementInterestCategoryField';

  /// Identifies the settled-date picker button in the settlement dialog.
  String get settlementDateField => 'loansSettlementDateField';

  /// Identifies the note field in the settlement dialog.
  String get settlementNoteField => 'loansSettlementNoteField';

  /// Identifies the cancel button in the settlement dialog.
  String get settlementCancelButton => 'loansSettlementCancelButton';

  /// Identifies the submit button in the settlement dialog.
  String get settlementSubmitButton => 'loansSettlementSubmitButton';

  /// Identifies the cancel button in delete confirmation dialogs.
  String get deleteCancelButton => 'loansDeleteCancelButton';

  /// Identifies the confirm button in delete confirmation dialogs.
  String get deleteConfirmButton => 'loansDeleteConfirmButton';
}

/// Stable identities for the event reminders screen and dialogs.
class _RemindersKeys {
  /// Creates reminder widget identities.
  const _RemindersKeys();

  /// Identifies the primary button that opens the create-reminder dialog.
  String get createButton => 'remindersCreateButton';

  /// Identifies the empty-state button that opens the create-reminder dialog.
  String get emptyCreateButton => 'remindersEmptyCreateButton';

  /// Identifies the filter tab showing pending/upcoming and overdue reminders.
  String get filterPending => 'remindersFilterPending';

  /// Identifies the filter tab showing completed reminders.
  String get filterCompleted => 'remindersFilterCompleted';

  /// Identifies the filter tab showing all reminders.
  String get filterAll => 'remindersFilterAll';

  /// Identifies the rendered card/row for reminder [id].
  String reminderRow(String id) => 'remindersRow_$id';

  /// Identifies the toggle-complete button for reminder [id].
  String toggleCompleteButton(String id) => 'remindersToggleComplete_$id';

  /// Identifies the edit button for reminder [id].
  String editButton(String id) => 'remindersEdit_$id';

  /// Identifies the delete button for reminder [id].
  String deleteButton(String id) => 'remindersDelete_$id';

  /// Identifies the title input field in the reminder form dialog.
  String get formTitleField => 'remindersFormTitleField';

  /// Identifies the date picker trigger in the reminder form dialog.
  String get formDateField => 'remindersFormDateField';

  /// Identifies the note input field in the reminder form dialog.
  String get formNoteField => 'remindersFormNoteField';

  /// Identifies the cancel button in the reminder form dialog.
  String get formCancelButton => 'remindersFormCancelButton';

  /// Identifies the submit button in the reminder form dialog.
  String get formSubmitButton => 'remindersFormSubmitButton';

  /// Identifies the cancel button in the delete-reminder confirmation dialog.
  String get deleteCancelButton => 'remindersDeleteCancelButton';

  /// Identifies the confirm button in the delete-reminder confirmation dialog.
  String get deleteConfirmButton => 'remindersDeleteConfirmButton';
}

/// Stable identities for the financial reports screen.
class _ReportsKeys {
  /// Creates financial reports widget identities.
  const _ReportsKeys();

  /// Identifies the previous-month navigation icon button in the reports header.
  String get previousMonthButton => 'reportsPreviousMonthButton';

  /// Identifies the month picker trigger button in the reports header.
  String get monthPickerButton => 'reportsMonthPickerButton';

  /// Identifies the next-month navigation icon button in the reports header.
  String get nextMonthButton => 'reportsNextMonthButton';

  /// Identifies the total assets summary hero card.
  String get totalAssetsCard => 'reportsTotalAssetsCard';

  /// Identifies the button resetting temporary wallet inclusion overrides back to wallet settings defaults.
  String get resetWalletSelectionButton => 'reportsResetWalletSelectionButton';

  /// Identifies the balance row for wallet [id].
  String walletRow(String id) => 'reportsWalletRow_$id';

  /// Identifies the include-in-total switch for wallet [id].
  String walletIncludeSwitch(String id) => 'reportsWalletIncludeSwitch_$id';

  /// Identifies the button navigating from the empty wallets state to workspace settings.
  String get manageWalletsButton => 'reportsManageWalletsButton';
}
