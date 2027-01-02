# Khoản vay & Sổ nợ (Loans & Debts) — Giai đoạn 2A

## 1. Tổng quan & Nguyên tắc kế toán

Moneta quản lý các khoản **cho vay (`receivable`)** và **đi vay (`payable`)** theo **Cách B** — mở rộng trực tiếp `transactions.type` thay vì dùng ví ảo hệ thống:

| `transactions.type` | Ý nghĩa | Tác động ví `wallet_id` | Tính vào tổng Thu/Chi? |
| --- | --- | --- | --- |
| `lend` | Cho vay | **Giảm** `amount_minor` | Không |
| `borrow` | Đi vay | **Tăng** `amount_minor` | Không |
| `repay_in` | Thu nợ gốc | **Tăng** `amount_minor` | Không |
| `repay_out` | Trả nợ gốc | **Giảm** `amount_minor` | Không |

### Quy tắc nghiệp vụ cốt lõi
1. **Không làm sai lệch báo cáo Thu/Chi**: `get_ledger_summary` và `get_category_breakdown` chỉ tổng hợp `income` và `expense`.
2. **Tách tiền gốc và tiền lãi**: Khi thu/trả nợ kèm tiền lãi (`interest_minor > 0`), hệ thống tạo 1 giao dịch gốc (`repay_in` / `repay_out`) và 1 giao dịch lãi (`income` / `expense`, mặc định gắn vào danh mục `"Thu nợ"` / `"Trả nợ"` — dự phòng `"Khác"` nếu chưa có) liên kết cùng `group_id`.
3. **Hỗ trợ nợ cũ**: Có thể tắt tùy chọn **"Cập nhật số dư ví"** khi tạo khoản nợ hoặc ghi nhận thanh toán để theo dõi các khoản phát sinh trước khi dùng ứng dụng mà không làm thay đổi số dư ví thật.
4. **Đa tiền tệ & độc lập sổ cái**: `contacts`, `debts`, và `debt_settlements` thuộc cấp người dùng (`owner_id`), không gắn cứng vào một sổ cái duy nhất. Khi các khoản đang mở dùng nhiều loại tiền tệ khác nhau, dải KPI tổng gộp được ẩn đi kèm ghi chú rõ ràng.
5. **Bảo vệ tính nhất quán từ Sổ cái**: Giao dịch `lend`/`borrow`/`repay_in`/`repay_out` trên màn hình **Sổ cái** hiển thị rõ nhãn, dấu `+`/`-`, chip tên người liên quan khoản vay (kể cả trên giao dịch lãi phát sinh từ đợt thanh toán và khi người liên hệ đã lưu trữ), và **khóa nút Sửa/Xóa trực tiếp** (cùng trigger `transactions_validate_delete` ở database). Mọi thay đổi/xóa được thực hiện nguyên tử từ màn hình **Khoản vay**.

---

## 2. Mô hình dữ liệu & Hợp đồng RPC

Migration: `supabase/migrations/20261222000001_loans_and_debts.sql` (mọi bảng bật RLS theo `(select auth.jwt() ->> 'sub')`, mọi RPC chạy `SECURITY INVOKER` với `SET search_path = ''`).

### 2.1. Bảng mới
- **`public.contacts`**: `id`, `owner_id`, `name`, `phone`, `note`, `is_archived`, `created_at`, `updated_at`.
- **`public.debts`**: `id`, `owner_id`, `contact_id` (`ON DELETE RESTRICT`), `direction` (`'receivable'` | `'payable'`), `title`, `currency_code`, `principal_minor` (> 0), `remaining_minor` (`0..principal_minor`), `issued_at`, `due_at`, `status` (tự suy ra: `'open'` / `'partial'` / `'settled'`), `origin_transaction_id`, `note`.
- **`public.debt_settlements`**: `id`, `debt_id` (`ON DELETE CASCADE`), `principal_minor` (> 0), `interest_minor` (≥ 0), `settled_at`, `transaction_id`, `interest_transaction_id`, `note`.

### 2.2. Cột mở rộng trên `public.transactions`
- `group_id uuid` (nullable, partial index): nhóm cặp giao dịch gốc + lãi, và nhóm các giao dịch trong hóa đơn chia tiền Giai đoạn 2B (xem [SPLIT_BILLS.md](SPLIT_BILLS.md)).

### 2.3. RPC nguyên tử
| RPC | Hành vi |
| --- | --- |
| `public.create_debt(...)` | Tạo khoản nợ; nếu `p_record_transaction = true` thì tạo kèm giao dịch `lend` hoặc `borrow` và đồng bộ số dư ví. |
| `public.record_debt_settlement(...)` | Khóa dòng `debts` (`FOR UPDATE`), kiểm tra không vượt quá `remaining_minor`, tạo giao dịch gốc (và giao dịch lãi cùng `group_id` nếu có), lưu `debt_settlements` và trừ `remaining_minor`. |
| `public.delete_debt_settlement(p_settlement_id)` | Xóa đợt thanh toán, cộng lại `remaining_minor` (tự cập nhật `status`), và xóa giao dịch gốc/lãi liên quan để hoàn tác số dư ví. |
| `public.delete_debt(p_debt_id)` | Xóa khoản nợ (cascade xóa settlements) và xóa mọi giao dịch liên quan để hoàn tác số dư ví. |

---

## 3. Giao diện người dùng (`HomeSection.loans`)

- **Dải KPI tổng quan**: Tổng phải thu, Tổng phải trả, Chênh lệch ròng (ẩn khi lẫn nhiều loại tiền tệ).
- **2 chế độ xem**: **Theo khoản** (`byDebt`) và **Theo người** (`byContact`, gom công nợ và tính chênh lệch ròng theo từng loại tiền tệ cho mỗi liên hệ).
- **Bộ lọc**: `Tất cả`, `Phải thu`, `Phải trả`, `Đã tất toán`, kèm lọc theo người liên hệ.
- **Cảnh báo hạn trả**: Nhãn **Quá hạn** (`error`) và **Sắp đến hạn** trong vòng 7 ngày (`warning`).
- **Tạo nhanh người liên hệ**: Cho phép thêm `contact` mới ngay trong hộp thoại tạo khoản nợ.
- **Thứ tự hiển thị trên Sổ cái**: Thời điểm ghi nhận giao dịch khi tạo khoản vay (`issued_at`) và khi thanh toán nợ (`settled_at`) sử dụng cùng cơ chế `LedgerDayGroup.resolveTimestampForDate` như giao dịch thông thường (dùng giờ hiện tại nếu là hôm nay; với ngày khác thì tự cộng `+1 phút` sau giao dịch muộn nhất trong ngày đó hoặc mặc định `12:00:00`), giúp giao dịch khoản vay luôn xếp sau các giao dịch đã có trong cùng ngày.
- **Tạo khoản cho vay nhanh từ biểu mẫu giao dịch (danh mục `"Cho vay"`)**: Khi tạo giao dịch Chi tiêu mới trên màn hình Sổ cái và chọn danh mục `"Cho vay"` (hoặc danh mục con của `"Cho vay"`), biểu mẫu chuyển sang chế độ chọn tối đa 1 người đính kèm (ẩn tách hóa đơn/lịch nhắc) và tự động gọi `create_debt` (`direction = 'receivable'`, `record_transaction = true`) để vừa ghi giao dịch `lend` vừa tạo khoản cho vay. Nếu người dùng không chọn người đính kèm, hệ thống tự gom vào người liên hệ `"Không xác định"` (tự tạo mới nếu chưa tồn tại).
