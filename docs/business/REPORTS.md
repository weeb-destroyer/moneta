# Financial Reports (`Báo cáo`)

This document describes the business rules and user-facing behavior of the **Reports** (`Báo cáo`) section in Moneta (renamed from the previous `Budgets` / `Ngân sách` placeholder).

## 1. Purpose

The Reports screen gives users a monthly snapshot of:

- **Opening balance (`Số dư đầu kỳ`)** and **Closing balance (`Số dư cuối kỳ`)** for every active wallet in the selected calendar month, along with **Net change (`Biến động`)** during that month.
- **Total assets (`Tổng tài sản`)** aggregated across included wallets (grouped by ISO 4217 currency code when wallets span multiple currencies), displaying closing total, opening total, and net change.
- **Report-local wallet inclusion controls** so users can temporarily include or exclude individual wallets from Total Assets without modifying their persisted wallet settings.

## 2. Period Selection

- Reports are scoped to a single local calendar month (`[YYYY-MM-01 00:00:00, next month 00:00:00)`), defaulting to the current calendar month.
- Users can step to the previous or next month, or pick any month and year via the shared month picker dialog.

## 3. Opening & Closing Balance Calculation

Wallet balances are derived on an **accrual basis (`incurred_at`)** while applying the exact same signed wallet delta rules as the database trigger (`sync_wallet_balances_on_transaction`):

- For each transaction on or after the selected month's start (`incurred_at >= month.startAt`):
  - `expense`, `lend`, `repay_out`, `transfer`: `-amount_minor` on `wallet_id`
  - `income`, `borrow`, `repay_in`: `+amount_minor` on `wallet_id`
  - `transfer`: `+destination_amount_minor` on `destination_wallet_id`
- Transactions with `month.startAt <= incurred_at < month.endAt` contribute to `periodDelta`.
- Transactions with `incurred_at >= month.endAt` contribute to `afterPeriodDelta`.
- For each active wallet:
  - `closingBalanceMinor = wallet.currentBalanceMinor - afterPeriodDelta`
  - `openingBalanceMinor = closingBalanceMinor - periodDelta`
  - `netChangeMinor = closingBalanceMinor - openingBalanceMinor`

`TransactionApiClient.getAll` paginates in 1,000-row batches so viewing historical months with more than 1,000 subsequent transactions remains accurate.

## 4. Total Assets & Wallet Inclusion Option

- By default, each wallet's inclusion in Total Assets follows its persisted `wallet.includeInTotal` setting from Workspace Settings (`Cài đặt`). Wallets configured as excluded from total balance are excluded by default.
- Directly on the Reports screen, each wallet row provides a switch to include or exclude that wallet from Total Assets for the current report session.
  - These toggles are **report-local only** and do not mutate `wallets.include_in_total` or affect the Home Overview screen.
  - Excluded wallets remain visible in the breakdown list with muted styling so users can still inspect their opening/closing balances and re-enable them at any time.
  - Whenever at least one wallet differs from its persisted default, a **Reset defaults (`Đặt lại mặc định`)** action appears in the Total Assets card to restore all wallets to their Workspace Settings defaults.
- Total Assets sums opening and closing balances of all currently included wallets, grouped by currency code when multiple currencies are present.
