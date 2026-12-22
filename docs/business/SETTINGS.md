# Device Settings (Language & Appearance)

## Overview

Moneta stores interface preferences (language and theme appearance) at the device level, independent of the signed-in user account. Signing out or switching accounts does not reset these preferences.

## Supported Preferences

### Language (`Language`)

| Value | Behavior |
| --- | --- |
| `Language.system` (default) | Follows the browser/device locale (`MaterialApp.locale = null`). |
| `Language.vietnamese` | Forces Vietnamese (`Locale('vi')`). |
| `Language.english` | Forces English (`Locale('en')`). |

- Stored in `FlutterSecureStorage` under key `app_language` using the enum name.
- Unknown or missing stored values fall back to `Language.system`.

### Appearance (`AppAppearance`)

| Value | Behavior |
| --- | --- |
| `AppAppearance.system` (default) | Follows the operating system theme (`ThemeMode.system`). |
| `AppAppearance.light` | Always uses the light theme (`ThemeMode.light`). |
| `AppAppearance.dark` | Always uses the dark theme (`ThemeMode.dark`). |

- Stored in `FlutterSecureStorage` under key `app_appearance` using the enum name.
- Unknown or missing stored values fall back to `AppAppearance.system`.

## Lifecycle & User Flows

1. **Startup restoration**: `App` creates `SettingsBloc` and dispatches `SettingsEvent.loaded()`. Both `readLanguage()` and `readAppearance()` run before preference controls become interactive.
2. **Language selection**:
   - Available from the top bar on both `LoginScreen` and `HomeScreen`.
   - Opens `showLanguagePicker(context)` as a modal `SimpleDialog` listing all `Language.values` without replacing the current route or losing form state.
   - Selecting a value dispatches `SettingsEvent.languageChanged(language)`.
3. **Theme toggle**:
   - Available from the top bar on both `LoginScreen` and `HomeScreen` as an outlined icon button.
   - Toggles between `AppAppearance.light` and `AppAppearance.dark` based on the currently resolved `Theme.of(context).brightness`, dispatching `SettingsEvent.appearanceChanged(...)`.
4. **Controls disabled while busy**: Both the language selector and theme toggle are disabled while `SettingsState` is `initial` or `loading` to prevent concurrent writes.

## Persistence & Error Handling Rules

- A preference change is applied to UI state **only after persistence succeeds**. If saving fails, the previous active language or appearance remains unchanged.
- Storage read/write exceptions are mapped to `SettingsUnknownFailure` in `SettingsRepositoryImpl`.
- `App` wraps the router output in `BlocErrorListener<SettingsBloc, SettingsState>`:
  - `FailureType.network` uses the shared localized network error message.
  - All other failures display the localized settings error message (`settings_error`).

## Workspace Settings Screen (Phase 1 — Ledger Management)

Within the authenticated workspace shell (`HomeScreen`), the persistent sidebar (or drawer on compact/medium viewports) hosts five sections: **Overview** (default landing section), **Ledger**, **Budgets**, **Loans**, and **Settings**. **Overview**, **Ledger**, **Loans**, and **Settings** display live data backed by Supabase (see [LOANS.md](LOANS.md) and [ledger.md](ledger.md)), while **Budgets** remains an empty placeholder. **Overview** displays the user's total available balance (summing `current_balance_minor` across active wallets with `include_in_total = true`, grouped by currency when multiple currencies exist) along with a per-wallet breakdown showing excluded accounts. **Settings** displays live personal-ledger data loaded from Supabase and supports creating, editing, duplicating, and deleting ledgers:

1. **Automatic bootstrap**: If the signed-in user has no ledgers yet, `WorkspaceSettingsBloc` calls the `bootstrap_personal_ledger` RPC once and refreshes the ledger list.
2. **Ledgers card (`Các sổ cái`)**: Lists the user's ledgers with base currency code, transaction count, and active category count, and provides interactive **Create**, **Edit**, **Duplicate**, and **Delete** dialogs backed by Supabase (`create_ledger`, direct update with `ledgers_validate_update` trigger, `duplicate_ledger`, and `delete_ledger` with `ledgers_validate_delete` trigger). Editing base currency is locked once a ledger has transactions, and deleting is disabled in the UI and rejected by the database when only 1 ledger remains.
3. **Categories & Subcategories card (`Danh mục & Danh mục phụ`)**: Displays interactive ledger selector pills (with each ledger's active category count) above the **All / Expense / Income** filter bar so users can switch ledgers directly inside the card, groups root categories with their direct subcategories for the selected ledger, aggregates transaction counts across each parent and its subcategories, and provides interactive **Create**, **Edit**, and **Delete** dialogs backed by Supabase (`categories` table with RLS, `categories_validate_write`, and `categories_validate_delete` triggers). Starter categories can be edited and deleted when unused and without subcategories, except the protected system `"Khác"` / `"Other"` fallback categories (`is_system = true`), whose delete button is disabled in the UI and rejected by the database (`CategorySystemProtectedFailure`). Creating a category lets the user choose any owned ledger (updating available parent categories for that ledger), whereas editing locks the ledger field, locks category type once a category has subcategories or transactions, locks parent assignment for categories that already have subcategories, and disables deletion in the UI and database for categories with subcategories or recorded transactions.
4. **Accounts & Wallets card (`Tài khoản & Ví tiền`)**: Lists all active user-owned wallets (independent of any ledger) with type badge, currency code, transaction count, excluded-from-total indicator (when `include_in_total = false`), current balance, and opening balance formatted from minor units, and provides interactive **Create**, **Edit**, and **Delete** dialogs backed by Supabase (`wallets` table with owner-scoped RLS and `wallets_handle_write` trigger). Creating or editing a wallet lets the user toggle whether the wallet is included in the Home total balance (`include_in_total`, default `true`), choose wallet name, type, currency, and signed opening balance; editing locks currency once a wallet has recorded transactions and automatically adjusts the current balance when the opening balance changes; deleting is disabled in the UI and rejected by the database (`transactions_wallet_id_fkey` / `transactions_destination_wallet_id_fkey`) once a wallet has recorded transactions. Deleting a ledger does not delete wallets (only reverses the deleted ledger's transactions).
5. **Remaining non-interactive controls**: The sidebar currency display selector remains disabled (`onPressed: null`) until display-currency conversion is implemented. Existing sidebar language picker, appearance toggle, and sign-out controls remain interactive.
