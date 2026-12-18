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
