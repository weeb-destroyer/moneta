# Sự kiện & Lịch nhắc (Event Reminders)

## 1. Tổng quan & Phạm vi

Tính năng **Sự kiện & Lịch nhắc (`reminders`)** giúp người dùng theo dõi các mốc thời gian quan trọng gắn với chi tiêu cá nhân (ví dụ: ngày hết hạn/gia hạn gói subscription như Netflix, iCloud+, tên miền, bảo hiểm) ngay trong ứng dụng.

### Trong phạm vi hiện tại (MVP)
- **Tạo/sửa lịch nhắc trực tiếp từ giao dịch Chi tiêu (`expense`)**:
  - Trên hộp thoại tạo/chỉnh sửa giao dịch có công tắc (Switch) **Nhắc lại sự kiện** (chỉ áp dụng cho `expense`).
  - Hỗ trợ chọn ngày nhắc (`remind_at`) cùng các nút chọn nhanh `+1 tháng`, `+3 tháng`, `+6 tháng`, `+1 năm` (tính từ ngày giao dịch).
  - Tên sự kiện tùy chọn (tối đa 200 ký tự); nếu để trống sẽ tự dùng `description` của giao dịch hoặc tên danh mục đang chọn.
  - Hiển thị chip lịch nhắc trực tiếp trên dòng giao dịch ở màn hình **Sổ cái**.
- **Màn hình Sự kiện (`RemindersView` — mục `Sự kiện` trên Sidebar)**:
  - Dải tóm tắt nhanh: số sự kiện **Quá hạn**, **7 ngày tới**, và **Đang theo dõi**.
  - Bộ lọc trạng thái: **Sắp tới** (`pending`), **Đã xong** (`completed`), **Tất cả**.
  - Nhóm hiển thị theo mốc thời gian: *Quá hạn* → *Hôm nay* → *7 ngày tới* → *Xa hơn* → *Đã hoàn thành*, kèm badge đếm ngược và số tiền từ giao dịch chi tiêu liên kết (nếu có).
  - Các thao tác: thêm sự kiện độc lập, đánh dấu hoàn thành / mở lại, chỉnh sửa tiêu đề/ngày/ghi chú, xóa sự kiện.
- **Hiển thị trong ứng dụng**: chưa gửi push notification hay email.

---

## 2. Mô hình dữ liệu & Quy tắc nghiệp vụ

Migration: `supabase/migrations/20261225000001_reminders.sql`.

### Bảng `public.reminders`

| Trường | Kiểu | Mô tả |
| --- | --- | --- |
| `id` | `uuid` (PK) | Khóa chính tự sinh (`gen_random_uuid()`). |
| `owner_id` | `text NOT NULL` | Firebase Auth UID của chủ sở hữu (mặc định `auth.jwt() ->> 'sub'`). |
| `transaction_id` | `uuid UNIQUE` (FK, nullable) | Tham chiếu tùy chọn 1-1 tới `public.transactions(id) ON DELETE CASCADE`. |
| `title` | `text NOT NULL` | Tên sự kiện (1–200 ký tự sau `trim`). |
| `remind_at` | `timestamptz NOT NULL` | Thời điểm nhắc sự kiện. |
| `status` | `text NOT NULL` | `'pending'` hoặc `'completed'` (mặc định `'pending'`). |
| `completed_at` | `timestamptz` (nullable) | Thời điểm hoàn thành (tự gán khi `status = 'completed'`, tự xóa khi về `'pending'`). |
| `note` | `text` (nullable) | Ghi chú tùy chọn. |
| `created_at` / `updated_at` | `timestamptz NOT NULL` | Dấu thời gian tạo và cập nhật gần nhất. |

### Quy tắc ràng buộc & Đồng bộ
1. **Phạm vi loại giao dịch**: Chỉ giao dịch `expense` mới được gắn `reminders` (kiểm tra trong trigger `validate_reminder_write` và RPC `set_transaction_reminder`). Nếu người dùng đổi loại giao dịch `expense` sang `income` hoặc `transfer`, trigger `transactions_cleanup_reminder_on_type_change` tự động xóa sự kiện liên kết.
2. **Xóa giao dịch gốc**: Khóa ngoại `ON DELETE CASCADE` đảm bảo khi xóa giao dịch chi tiêu gốc thì sự kiện đi kèm tự động bị xóa theo. Ngược lại, xóa sự kiện trên màn hình Sự kiện **không** xóa giao dịch gốc.
3. **Bảo mật RLS**: Mọi thao tác `SELECT`, `INSERT`, `UPDATE`, `DELETE` đều đối chiếu `owner_id = (select auth.jwt() ->> 'sub')`; mọi hàm trigger và RPC chạy với `SECURITY INVOKER` và `SET search_path = ''`.
4. **RPC nguyên tử `set_transaction_reminder`**:
   - Khi `p_remind_at` là `NULL`: xóa sự kiện đang gắn với `p_transaction_id`.
   - Khi `p_remind_at` khác `NULL`: upsert sự kiện cho giao dịch `expense`; nếu người dùng đổi ngày nhắc thì tự động đưa trạng thái về `'pending'`.
