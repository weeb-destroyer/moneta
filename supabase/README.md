# Supabase Setup & Verification Guide

Thư mục này chứa SQL migration cho backend Supabase PostgreSQL của Moneta.

## 1. Cấu hình Firebase Auth trên Supabase

Moneta dùng Firebase Authentication (Google Sign-In) và truyền Firebase Auth ID token vào `SupabaseClient` (`data/lib/src/data.dart`).

Trên Supabase Dashboard:
1. Vào **Authentication → Sign In / Providers → Third-party Auth**.
2. Thêm nhà cung cấp **Firebase** và nhập Firebase Project ID: `moneta-b40ec`.
3. Đảm bảo JWT của Firebase chứa claim `sub` (UID người dùng) và role `authenticated` theo hướng dẫn Firebase Third-party Auth của Supabase.

## 2. Áp dụng migration

### Cách 1: Supabase CLI
```sh
supabase db push
```
*(Nếu dùng local stack: `supabase start` rồi `supabase db reset`.)*

### Cách 2: SQL Editor trên Supabase Dashboard
Mở nội dung file [20261219000001_phase1_personal_ledger.sql](migrations/20261219000001_phase1_personal_ledger.sql) và chạy toàn bộ trong **SQL Editor**.

## 3. Kiểm tra nhanh sau khi chạy migration

### 3.1. Kiểm tra RLS đang bật trên đủ 4 bảng
```sql
select tablename, rowsecurity
from pg_tables
where schemaname = 'public'
  and tablename in ('ledgers', 'wallets', 'categories', 'transactions')
order by tablename;
```
Kỳ vọng: cả 4 bảng đều có `rowsecurity = true`.

### 3.2. Kiểm tra đối chiếu số dư ví
```sql
with deltas as (
  select
    wallet_id,
    sum(
      case
        when type = 'income' then amount_minor
        when type in ('expense', 'transfer') then -amount_minor
        else 0
      end
    ) as delta_minor
  from public.transactions
  group by wallet_id

  union all

  select
    destination_wallet_id as wallet_id,
    sum(destination_amount_minor) as delta_minor
  from public.transactions
  where type = 'transfer'
  group by destination_wallet_id
),
expected as (
  select
    w.id,
    w.name,
    w.current_balance_minor,
    w.opening_balance_minor + coalesce(sum(d.delta_minor), 0) as expected_balance_minor
  from public.wallets w
  left join deltas d on d.wallet_id = w.id
  group by w.id, w.name, w.current_balance_minor, w.opening_balance_minor
)
select *
from expected
where current_balance_minor <> expected_balance_minor;
```
Kỳ vọng: trả về **0 dòng** (số dư lưu trữ khớp tuyệt đối với tổng giao dịch).

### 3.3. Kiểm tra báo cáo tách theo 2 mốc ngày (`incurred_at` vs `transacted_at`)
```sql
-- Giả sử đã tạo giao dịch đi nhậu ngày 12/10, thanh toán ngày 14/10 (cùng số tiền 250000):
select * from public.get_ledger_summary(
  '<ledger_id>'::uuid,
  '2026-10-12T00:00:00+07:00'::timestamptz,
  '2026-10-13T00:00:00+07:00'::timestamptz,
  'incurred_at'
);

select * from public.get_ledger_summary(
  '<ledger_id>'::uuid,
  '2026-10-12T00:00:00+07:00'::timestamptz,
  '2026-10-13T00:00:00+07:00'::timestamptz,
  'transacted_at'
);
```
Kỳ vọng:
- Truy vấn theo `incurred_at` ngày `12/10` ghi nhận `250000` vào `total_expense_base_minor`.
- Truy vấn theo `transacted_at` ngày `12/10` trả về `0` (giao dịch nằm ở ngày `14/10`).

### 3.4. Chạy advisor bảo mật/hiệu năng
Sau khi áp dụng lên project Supabase thực tế, chạy `supabase db advisors` (hoặc kiểm tra **Database → Advisors** trên Dashboard) để xác nhận không có cảnh báo về RLS, `search_path`, hoặc index khóa ngoại.
