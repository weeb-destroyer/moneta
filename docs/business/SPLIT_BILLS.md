# Chia hóa đơn (Bill Splitting) — Giai đoạn 2B

## 1. Tổng quan & Nguyên tắc kế toán

Moneta hỗ trợ nghiệp vụ **Mình trả tiền trước, chia cho mọi người** ngay trong hộp thoại tạo/sửa giao dịch **Chi tiêu (`expense`)** ở màn hình **Sổ cái**.

Khi bật **Chia hóa đơn** cho một giao dịch chi tiêu tổng `T` với `K` người tham gia (tổng `K + 1` người tính cả bạn):

| Bản ghi được tạo | Số lượng | Số tiền | Tác động ví `wallet_id` | Tính vào tổng Chi tiêu tháng? |
| --- | --- | --- | --- | --- |
| `transactions` (`type = 'expense'`) | 1 | Phần của bạn (`T - sum(K người)`) | **Giảm** phần của bạn | **Có** |
| `transactions` (`type = 'lend'`) | `K` | Phần của từng người | **Giảm** phần của từng người | Không |
| `debts` (`direction = 'receivable'`) | `K` | Phần của từng người | Liên kết qua `origin_transaction_id` | Quản lý ở **Khoản vay** |

Toàn bộ `1 + K` giao dịch (`expense` + `K × lend`) được liên kết bằng chung một `transactions.group_id`. Tổng biến động trên ví bằng đúng tổng hóa đơn `T`, nhưng báo cáo Chi tiêu tháng chỉ ghi nhận đúng phần chi thực của bạn.

---

## 2. Quy tắc nghiệp vụ cốt lõi

1. **Phần của bạn bắt buộc dương (`my_share > 0`)**: Dòng `expense` đóng vai trò bản ghi neo trên Sổ cái để xem, sửa và xóa cả hóa đơn chia tiền. Nếu bạn trả hộ 100% (phần mình = `0`), hãy ghi nhận khoản **Cho vay** ở màn hình **Khoản vay**.
2. **Chia đều tự động & làm tròn**: Nút **Chia đều** điền sẵn `floor(T / (K + 1))` vào tất cả `K` ô tiền của người tham gia. Phần dư làm tròn (nếu có) tự động cộng vào **Phần của bạn** (`T - sum(K người)`). Người dùng có thể chỉnh tay từng ô số tiền sau khi điền tự động.
3. **Không trùng người liên hệ**: Mỗi `contact_id` chỉ được xuất hiện tối đa một lần trong cùng một hóa đơn chia tiền. Cho phép tạo nhanh người liên hệ mới ngay trong hộp thoại.
4. **Tiêu đề khoản nợ phải thu**: Nếu **Nội dung giao dịch (`description`)** để trống, hệ thống tự dùng tên danh mục đã chọn làm `debts.title` (cắt tối đa 150 ký tự).
5. **Chuyển đổi linh hoạt khi sửa**:
   - *Hóa đơn chia → Hóa đơn chia*: Cập nhật tổng tiền, danh sách người tham gia, số tiền từng người, ví, danh mục, ngày, mô tả và ghi chú nguyên tử.
   - *Chi tiêu thường → Hóa đơn chia*: Tạo `group_id` mới và bổ sung các cặp `lend`/`debt`.
   - *Hóa đơn chia → Chi tiêu thường*: Tắt **Chia hóa đơn** khi sửa sẽ xóa toàn bộ `lend`/`debt` liên quan, xóa `group_id` trên `expense` và trả lại đủ tổng tiền vào dòng `expense`.
6. **Bảo vệ khi đã phát sinh thu nợ (`debt_settlements`)**: Nếu bất kỳ khoản nợ phải thu nào trong hóa đơn chia tiền đã có đợt thu nợ, hệ thống **chặn sửa và xóa** hóa đơn đó (`TRANSACTION_SPLIT_SETTLED`). Người dùng cần xóa các đợt thu nợ liên quan ở màn hình **Khoản vay** trước.
7. **Bảo vệ xóa lẻ từ Sổ cái**: Trigger `transactions_validate_delete` chặn việc xóa trực tiếp dòng `expense` neo của hóa đơn chia tiền ngoài các RPC chia hóa đơn và `delete_ledger`.

---

## 3. Hợp đồng RPC Supabase

Migration: `supabase/migrations/20261223000001_split_expenses.sql` (không tạo bảng mới; mọi RPC chạy `SECURITY INVOKER` với `SET search_path = ''` và kiểm tra `(select auth.jwt() ->> 'sub')`).

| RPC | Hành vi |
| --- | --- |
| `public.get_split_expense_participants(p_transaction_id)` | Trả về danh sách người tham gia (`debt_id`, `contact_id`, `contact_name`, `transaction_id`, `amount_minor`, `remaining_minor`, `has_settlements`) cho dòng `expense` neo. |
| `public.create_split_expense(...)` | Tạo nguyên tử 1 `expense` neo + `K` cặp `lend` / `debts` (`receivable`) cùng `group_id`. |
| `public.update_split_expense(...)` | Khóa dòng `expense` và các `debts` liên quan (`FOR UPDATE`), từ chối nếu đã có `debt_settlements`, thay thế nguyên tử các dòng `lend`/`debts` và cập nhật `expense` (hỗ trợ chuyển đổi 2 chiều với chi tiêu thường). |
| `public.delete_split_expense(p_transaction_id)` | Khóa dòng `expense` và các `debts` liên quan, từ chối nếu đã có `debt_settlements`, xóa nguyên tử toàn bộ `debts`, `lend`, và `expense` neo để hoàn tác đủ số tiền về ví. |
