# Sổ thu chi cá nhân (Personal Ledger) — Giai đoạn 1

## 1. Tổng quan & Phạm vi

Tài liệu này mô tả thiết kế nghiệp vụ và hợp đồng dữ liệu cho **Giai đoạn 1** của tính năng sổ thu chi trong Moneta.

### Trong phạm vi Giai đoạn 1
- **Sổ thu chi cá nhân theo chủ sở hữu** (`ledgers.owner_id` gắn với Firebase Auth UID), hỗ trợ tạo mới, chỉnh sửa, nhân bản và xóa nhiều sổ cái (luôn giữ lại ít nhất 1 sổ).
- **Quản lý ví / nguồn tiền** (`wallets`), sẵn sàng cho đa tiền tệ.
- **Quản lý danh mục thu/chi** (`categories`), hỗ trợ phân cấp tối đa 2 cấp (Cha → Con).
- **Ghi chép giao dịch** (`transactions`): Chi tiêu (`expense`), Thu nhập (`income`), Chuyển tiền giữa các ví (`transfer`), và 4 loại dòng tiền nợ (`lend`, `borrow`, `repay_in`, `repay_out` — xem [LOANS.md](LOANS.md)).
- **Hỗ trợ báo cáo tách theo 2 mốc thời gian**:
  - `transacted_at`: ngày thực hiện giao dịch (dòng tiền thực sự ra/vào ví).
  - `incurred_at`: ngày hành động thực tế xảy ra (phục vụ báo cáo chi tiêu/thu nhập thực tế).
- **Nền tảng đa tiền tệ** ngay từ schema (minor units, mã ISO 4217, snapshot tỷ giá, tách số tiền đầu đi/đầu nhận khi chuyển tiền).
- **Tự động khởi tạo sổ mặc định** cùng ví và bộ danh mục cơ bản bằng RPC `bootstrap_personal_ledger`.
- **Tạo mới, nhân bản và xóa sổ cái** bằng RPC `create_ledger`, `duplicate_ledger` và `delete_ledger`.
- **Tự động đồng bộ số dư ví nguyên tử** qua trigger trong cùng database transaction.

### Ngoài phạm vi Giai đoạn 1 (để dành mở rộng)
Các tính năng sau **chưa triển khai** ở Giai đoạn 1, nhưng thiết kế hiện tại đã chừa đường mở rộng không phá vỡ dữ liệu cũ:
- **Chia sẻ sổ gia đình** (`ledger_members`, phân quyền `owner` / `member`).
- **Trả hộ / chia tiền** — đã triển khai ở Giai đoạn 2B, xem [SPLIT_BILLS.md](SPLIT_BILLS.md) (tái sử dụng `contacts`, `debts`, `debt_settlements`, và `transactions.group_id`).
- **Gắn thẻ người vào giao dịch (`transaction_contacts`)**: cho phép gắn một hoặc nhiều người (`contacts`) vào giao dịch **Chi tiêu (`expense`)** hoặc **Thu nhập (`income`)** chỉ để theo dõi thông tin (không tạo công nợ và không ảnh hưởng số dư ví). Hiển thị chip tên người trực tiếp trên từng dòng giao dịch ở màn hình Sổ cái. Migration: `supabase/migrations/20261224000001_transaction_contacts.sql`, RPC nguyên tử `set_transaction_contacts(p_transaction_id, p_contact_ids)`.
- **Sự kiện & Lịch nhắc (`reminders`)**: cho phép bật công tắc đặt ngày nhắc lại sự kiện trên giao dịch **Chi tiêu (`expense`)** (VD: ngày hết hạn/gia hạn subscription), hiển thị chip ngày nhắc trên dòng giao dịch và quản lý tập trung tại màn hình **Sự kiện** (xem [REMINDERS.md](REMINDERS.md)). Migration: `supabase/migrations/20261225000001_reminders.sql`, RPC nguyên tử `set_transaction_reminder`.
- **Bảng tỷ giá tự động & quy đổi tổng tài sản đa tiền tệ** (`exchange_rates`).

---

## 2. Quy ước đặt tên xuyên suốt các tầng

Tuân thủ quy tắc đồng bộ domain noun trong `AGENTS.md`:

| Khái niệm | Bảng Supabase (`public`) | Domain (`domain/`) | Data (`data/`) |
| --- | --- | --- | --- |
| Sổ thu chi | `ledgers` | `Ledger`, `LedgerRepository`, `LedgerFailure` | `LedgerRepositoryImpl`, `LedgerDto` |
| Ví / Nguồn tiền | `wallets` | `Wallet`, `WalletRepository`, `WalletFailure` | `WalletRepositoryImpl`, `WalletDto` |
| Danh mục | `categories` | `Category`, `CategoryRepository`, `CategoryFailure` | `CategoryRepositoryImpl`, `CategoryDto` |
| Giao dịch | `transactions` | `Transaction`, `TransactionRepository`, `TransactionFailure` | `TransactionRepositoryImpl`, `TransactionDto` |

---

## 3. Xác thực & Bảo mật trên Supabase

Moneta xác thực người dùng bằng **Firebase Authentication (Google Sign-In)** và gửi **Firebase Auth ID Token** trong `SupabaseClient` (xem `docs/business/authentication.md` và `data/lib/src/data.dart`).

Vì vậy:
- Định danh người dùng trong PostgreSQL là **`owner_id text`** / **`created_by text`** (không dùng `uuid` và **không dùng `auth.uid()`**).
- Mọi chính sách Row Level Security (RLS) đối chiếu với **`(select auth.jwt() ->> 'sub')`**. Bọc trong subquery `(select ...)` để PostgreSQL đánh giá 1 lần mỗi câu truy vấn thay vì lặp lại trên từng dòng.
- Tất cả bảng trong schema `public` đều bật RLS, thu hồi quyền từ `anon`, và chỉ cấp quyền tối thiểu (`SELECT`, `INSERT`, `UPDATE`, `DELETE`) cho `TO authenticated` kèm điều kiện sở hữu.
- Các policy `UPDATE` luôn có đủ cả `USING` và `WITH CHECK`.
- Mọi RPC và trigger function đều chạy dưới **`SECURITY INVOKER`** với **`SET search_path = ''`** để không bao giờ bỏ qua RLS.

---

## 4. Mô hình thực thể & Quy tắc nghiệp vụ

### 4.1. Sổ thu chi (`ledgers`)

| Trường | Kiểu | Mô tả |
| --- | --- | --- |
| `id` | `uuid` (PK) | Khóa chính, sinh tự động bằng `gen_random_uuid()`. |
| `owner_id` | `text NOT NULL` | Firebase Auth UID của chủ sổ. |
| `name` | `text NOT NULL` | Tên sổ (1–100 ký tự sau `trim`). |
| `base_currency_code` | `text NOT NULL` | Mã tiền tệ gốc ISO 4217 in hoa 3 ký tự (mặc định `'VND'`), dùng làm đơn vị chung cho báo cáo. |
| `created_at` | `timestamptz NOT NULL` | Thời điểm tạo. |
| `updated_at` | `timestamptz NOT NULL` | Thời điểm cập nhật gần nhất (tự động qua trigger). |

**Quy tắc nghiệp vụ:**
- Mỗi người dùng mới gọi `bootstrap_personal_ledger` sẽ được tạo 1 sổ cá nhân mặc định (idempotent: nếu đã có sổ thì trả về sổ hiện có, tránh tạo trùng khi nhiều tab mở đồng thời).
- Người dùng có thể **tạo sổ mới** thông qua `create_ledger`: tự động khởi tạo bộ 14 danh mục thu/chi mặc định giống `bootstrap_personal_ledger` (ví thuộc cấp người dùng và dùng chung cho mọi sổ).
- Người dùng có thể **nhân bản sổ hiện có** thông qua `duplicate_ledger`:
  - Sao chép toàn bộ **danh mục đang hoạt động** (`is_archived = false`), bảo toàn cấu trúc phân cấp tối đa 2 cấp (Cha → Con).
  - **Không** sao chép ví (ví dùng chung cấp người dùng) và **không** sao chép giao dịch (`transactions`).
- **Bất biến (trigger `ledgers_validate_update`)**:
  - Không cho phép đổi `owner_id`.
  - Chuẩn hóa `name` (`trim`) và `base_currency_code` (`upper(trim(...))`).
  - Không cho phép đổi `base_currency_code` sau khi sổ đã có ít nhất 1 giao dịch (`transactions`). Tầng domain ánh xạ lỗi này sang `LedgerBaseCurrencyLockedFailure` (`LEDGER_BASE_CURRENCY_LOCKED`).
- **Xóa sổ cái (`delete_ledger` & trigger `ledgers_validate_delete`)**:
  - **Không cho phép xóa nếu chỉ còn 1 sổ cái duy nhất** thuộc chủ sở hữu (dùng `pg_advisory_xact_lock` theo UID để chống race condition). Tầng domain ánh xạ lỗi này sang `LedgerLastRemainingFailure` (`LEDGER_LAST_REMAINING`).
  - Xóa dữ liệu liên quan trong cùng transaction theo đúng thứ tự ràng buộc khóa ngoại (`transactions` → danh mục con → danh mục cha → `ledgers`). Khi xóa `transactions`, trigger tự động hoàn tác biến động số dư trên các ví liên quan; **không xóa ví** vì ví độc lập với sổ cái.
- `base_currency_code` được dùng làm chuẩn để lưu `base_amount_minor` trên mọi giao dịch.

---

### 4.2. Ví / Nguồn tiền (`wallets`)

| Trường | Kiểu | Mô tả |
| --- | --- | --- |
| `id` | `uuid` (PK) | Khóa chính. |
| `owner_id` | `text NOT NULL` | Firebase Auth UID của chủ ví (độc lập với sổ cái, dùng chung cho mọi sổ của người dùng). |
| `name` | `text NOT NULL` | Tên ví (1–100 ký tự sau `trim`). |
| `type` | `text NOT NULL` | Loại ví: `'cash'`, `'bank'`, `'e_wallet'`, `'credit_card'`, `'savings'`. |
| `currency_code` | `text NOT NULL` | Mã tiền tệ ISO 4217 của ví (mặc định `'VND'`). |
| `opening_balance_minor` | `bigint NOT NULL` | Số dư ban đầu theo đơn vị nhỏ nhất (minor units), mặc định `0`. |
| `current_balance_minor` | `bigint NOT NULL` | Số dư hiện tại theo đơn vị nhỏ nhất, tự động đồng bộ từ `opening_balance_minor` và các giao dịch. |
| `icon` | `text` | Tên biểu tượng UI (tùy chọn). |
| `color` | `text` | Mã màu hiển thị UI (tùy chọn). |
| `sort_order` | `integer NOT NULL` | Thứ tự sắp xếp hiển thị, mặc định `0`. |
| `is_archived` | `boolean NOT NULL` | Cờ lưu trữ (ẩn khỏi form tạo giao dịch mới nhưng vẫn giữ lịch sử). |
| `include_in_total` | `boolean NOT NULL` | Cờ tính vào tổng số tiền đang có trên màn hình Tổng quan (mặc định `true`; tắt để loại ví khỏi tổng). |
| `created_at` | `timestamptz NOT NULL` | Thời điểm tạo. |
| `updated_at` | `timestamptz NOT NULL` | Thời điểm cập nhật gần nhất. |

**Quy tắc nghiệp vụ:**
1. **Quy ước dấu số dư thống nhất cho mọi loại ví**:
   - `expense`: **giảm** `current_balance_minor` của `wallet_id`.
   - `income`: **tăng** `current_balance_minor` của `wallet_id`.
   - `transfer`: **giảm** `current_balance_minor` của `wallet_id` theo `amount_minor`, **tăng** `current_balance_minor` của `destination_wallet_id` theo `destination_amount_minor`.
   - Với **`credit_card`**: số dư âm thể hiện dư nợ (VD: quẹt thẻ chi `500.000 ₫` từ số dư `0` → `-500.000 ₫`); thanh toán sao kê thẻ tín dụng là một giao dịch `transfer` từ ngân hàng sang thẻ (đưa dư nợ về `0`).
2. **Số dư âm không bị chặn cứng**: cho phép `current_balance_minor < 0` (tầng UI có thể hiển thị cảnh báo nhẹ), thuận tiện khi người dùng ghi chi tiêu trước khi cập nhật số dư đầu kỳ hoặc thu nhập.
3. **Đồng bộ khi tạo và sửa `opening_balance_minor`**:
   - Khi `INSERT`: trigger luôn ép `current_balance_minor = opening_balance_minor`.
   - Khi `UPDATE` làm thay đổi `opening_balance_minor`: trigger tự động dịch chuyển `current_balance_minor` theo đúng chênh lệch `(new_opening - old_opening)`.
4. **Bất biến**:
   - Không cho phép đổi `owner_id`.
   - Không cho phép đổi `currency_code` sau khi ví đã phát sinh bất kỳ giao dịch nào (`wallet_id` hoặc `destination_wallet_id`).
5. **Lưu trữ thay vì xóa cứng**:
   - Ràng buộc `ON DELETE RESTRICT` từ `transactions` ngăn xóa cứng ví đã có giao dịch. Dùng `is_archived = true` để ẩn ví cũ khỏi form nhập liệu mới.

---

### 4.3. Danh mục (`categories`)

| Trường | Kiểu | Mô tả |
| --- | --- | --- |
| `id` | `uuid` (PK) | Khóa chính. |
| `ledger_id` | `uuid NOT NULL` (FK) | Thuộc sổ nào (`ON DELETE CASCADE`). |
| `parent_id` | `uuid` (FK, nullable) | Danh mục cha (`ON DELETE RESTRICT`). `NULL` là danh mục gốc. |
| `name` | `text NOT NULL` | Tên danh mục (1–100 ký tự sau `trim`). |
| `type` | `text NOT NULL` | Loại danh mục: `'expense'` hoặc `'income'`. |
| `icon` | `text` | Tên biểu tượng UI (tùy chọn). |
| `color` | `text` | Mã màu hiển thị UI (tùy chọn). |
| `sort_order` | `integer NOT NULL` | Thứ tự sắp xếp hiển thị, mặc định `0`. |
| `is_system` | `boolean NOT NULL` | Đánh dấu danh mục hệ thống mặc định được bảo vệ (chỉ áp dụng cho danh mục `"Khác"` của `expense` và `income`, không được phép xóa trực tiếp). |
| `is_archived` | `boolean NOT NULL` | Cờ lưu trữ (ẩn khỏi form tạo giao dịch mới nhưng vẫn giữ trên lịch sử & báo cáo). |
| `created_at` | `timestamptz NOT NULL` | Thời điểm tạo. |
| `updated_at` | `timestamptz NOT NULL` | Thời điểm cập nhật gần nhất. |

**Quy tắc nghiệp vụ:**
- **Không gắn tiền tệ**: cùng một danh mục (VD: *"Ăn uống"*) dùng chung cho cả giao dịch VND, USD, JPY...
- **Phân cấp tối đa 2 cấp (Cha → Con)**:
  - `parent_id` không được trỏ về chính nó (`categories_no_self_parent`).
  - Danh mục cha phải thuộc cùng `ledger_id`, cùng `type`, và chính danh mục cha đó không được có `parent_id`. Tầng domain ánh xạ các lỗi này sang `CategoryInvalidParentFailure` (`CATEGORY_INVALID_PARENT`).
  - Một danh mục đang có danh mục con không được gắn `parent_id` để trở thành con của danh mục khác. Tầng domain ánh xạ lỗi này (cùng ràng buộc xóa danh mục đang có con `categories_parent_id_fkey`) sang `CategoryHasChildrenFailure` (`CATEGORY_HAS_CHILDREN`).
- **Bất biến**:
  - Không cho phép đổi `ledger_id`.
  - Không cho phép đổi `type` khi danh mục đã có danh mục con hoặc đã có giao dịch. Tầng domain ánh xạ lỗi này sang `CategoryTypeLockedFailure` (`CATEGORY_TYPE_LOCKED`).
- **Xóa danh mục & lưu trữ**: `ON DELETE RESTRICT` ngăn xóa cứng danh mục đã có danh mục con (`CategoryHasChildrenFailure` / `CATEGORY_HAS_CHILDREN`) hoặc đã được sử dụng trong `transactions` (`CategoryInUseFailure` / `CATEGORY_IN_USE`). Ngoài ra, trigger `categories_validate_delete` chặn xóa trực tiếp danh mục hệ thống được bảo vệ (`is_system = true`, tức danh mục `"Khác"` cho chi tiêu và thu nhập — ánh xạ sang `CategorySystemProtectedFailure` / `CATEGORY_SYSTEM_PROTECTED`; chỉ được xóa khi xóa toàn bộ sổ cái qua `delete_ledger`). Các danh mục khởi tạo còn lại (`is_system = false`) và danh mục người dùng tự tạo đều có thể chỉnh sửa và xóa khi chưa sử dụng và không có danh mục con. Với danh mục đã phát sinh giao dịch, dùng `is_archived = true` khi luồng lưu trữ được triển khai.

---

### 4.4. Giao dịch (`transactions`)

| Trường | Kiểu | Mô tả |
| --- | --- | --- |
| `id` | `uuid` (PK) | Khóa chính. |
| `ledger_id` | `uuid NOT NULL` (FK) | Thuộc sổ nào (`ON DELETE CASCADE`). |
| `type` | `text NOT NULL` | `'expense'`, `'income'`, hoặc `'transfer'`. |
| `transacted_at` | `timestamptz NOT NULL` | **Ngày thực hiện giao dịch** (thời điểm tiền thực sự ra/vào ví). |
| `incurred_at` | `timestamptz NOT NULL` | **Ngày phát sinh thực tế** (ngày hành động tiêu dùng/thu nhập diễn ra). Mặc định bằng `transacted_at`. |
| `wallet_id` | `uuid NOT NULL` (FK) | Ví nguồn (`ON DELETE RESTRICT`). |
| `amount_minor` | `bigint NOT NULL` | Số tiền nguyên dương (> 0) theo đơn vị nhỏ nhất của `currency_code`. |
| `currency_code` | `text NOT NULL` | Mã tiền tệ ISO 4217 (phải khớp `wallets.currency_code` của `wallet_id`). |
| `exchange_rate` | `numeric(18, 8) NOT NULL` | Snapshot tỷ giá tại thời điểm ghi (`1 currency_code = exchange_rate × base_currency`). Mặc định `1`. |
| `base_amount_minor` | `bigint NOT NULL` | Số tiền quy đổi về `ledgers.base_currency_code`, luôn > 0. |
| `category_id` | `uuid` (FK, nullable) | Bắt buộc với `expense`/`income`; phải `NULL` với `transfer`. |
| `destination_wallet_id` | `uuid` (FK, nullable) | Ví đích — bắt buộc với `transfer` (khác `wallet_id`); phải `NULL` với `expense`/`income`. |
| `destination_amount_minor` | `bigint` (nullable) | Số tiền thực nhận ở ví đích — bắt buộc (> 0) với `transfer`; phải `NULL` với `expense`/`income`. |
| `destination_currency_code` | `text` (nullable) | Tiền tệ ví đích — bắt buộc với `transfer` (phải khớp `wallets.currency_code` của ví đích). |
| `description` | `text` (nullable) | Nội dung giao dịch ngắn gọn (tùy chọn, tối đa 200 ký tự sau `trim`). |
| `note` | `text` | Ghi chú tự do. |
| `search_text` | `text` (generated) | Cột sinh tự động (`GENERATED ALWAYS AS ... STORED`) gộp `description` và `note`, đã chuẩn hóa chữ thường, bỏ dấu tiếng Việt (kể cả `đ` → `d`) và rút gọn khoảng trắng bằng `public.normalize_search_text`; đánh chỉ mục `GIN (ledger_id, search_text gin_trgm_ops)` (migration `20261226000001_transaction_search.sql`). |
| `created_by` | `text NOT NULL` | Firebase Auth UID người tạo (mặc định `auth.jwt() ->> 'sub'`). |
| `created_at` | `timestamptz NOT NULL` | Thời điểm ghi bản ghi vào hệ thống. |
| `updated_at` | `timestamptz NOT NULL` | Thời điểm chỉnh sửa gần nhất. |

**Quy tắc nghiệp vụ & ràng buộc chéo (Trigger):**
1. Không cho phép đổi `ledger_id` hoặc `created_by` khi cập nhật.
2. Không cho phép tạo giao dịch mới (`INSERT`) hoặc đổi tham chiếu sang ví/danh mục đang `is_archived = true`. Vẫn cho phép sửa ghi chú/ngày của giao dịch cũ thuộc ví/danh mục đã lưu trữ sau đó.
3. `wallet_id` và `destination_wallet_id` (nếu có) phải thuộc cùng `owner_id` với sổ cái; `category_id` (nếu có) phải thuộc cùng `ledger_id`.
4. Với `expense`/`income`: `category.type` phải khớp `transaction.type`.
5. **Chuẩn hóa tiền tệ & tỷ giá**:
   - Tiền tệ lưu bằng **số nguyên minor units** (`bigint`), tuyệt đối không dùng `double`/`float`. Ví dụ: `VND`/`JPY` có `0` chữ số thập phân (`150.000 ₫` → `150000`), `USD`/`EUR` có `2` chữ số thập phân (`$12.50` → `1250`).
   - Khi `currency_code = ledger.base_currency_code`: bắt buộc `exchange_rate = 1` và `base_amount_minor = amount_minor`.
   - Khi `type = 'transfer'` và cùng tiền tệ (`currency_code = destination_currency_code`): bắt buộc `destination_amount_minor = amount_minor`.
   - Khi `type = 'transfer'` và khác tiền tệ (mở rộng Giai đoạn sau): `destination_amount_minor` cho phép lưu số tiền thực nhận theo tỷ giá thực tế ngân hàng.
6. **Đồng bộ số dư nguyên tử**:
   - Trigger `AFTER INSERT OR UPDATE OR DELETE` thu thập toàn bộ ví bị ảnh hưởng từ `OLD` và `NEW`, khóa theo thứ tự `ORDER BY id FOR UPDATE` để tránh deadlock khi có chuyển tiền đồng thời (A→B và B→A), hoàn tác ảnh hưởng `OLD` rồi áp dụng ảnh hưởng `NEW`.
7. **Hiển thị & thao tác trên ứng dụng (Giai đoạn 1)**:
   - Nút **Thêm giao dịch** hiển thị trên thanh tiêu đề (AppBar) ở mọi mục trong không gian làm việc để ghi nhanh giao dịch `expense`, `income`, hoặc `transfer`.
   - Giao dịch được hiển thị tại màn hình **Sổ cái** (`Sổ cái` / `Ledger`), **mặc định lọc và hiển thị các giao dịch trong tháng dương lịch hiện tại** theo khoảng nửa mở `[startAt, endAt)` của mốc thời gian đang chọn (**Ngày phát sinh** `incurred_at` làm mặc định, cho phép chuyển đổi trực tiếp sang **Ngày thực hiện** `transacted_at` để lọc, tổng hợp KPI và nhóm theo ngày thực hiện), kèm bộ chọn tháng/năm trực tiếp dạng **month picker** (chuyển năm, chọn nhanh 1 trong 12 tháng, hoặc quay nhanh về tháng hiện tại), nút chuyển tháng trước/sau, và tùy chọn **Tất cả sổ cái** để xem gộp giao dịch của mọi sổ (hiển thị kèm tên sổ trên từng dòng và ẩn dải tổng hợp KPI khi các sổ dùng khác đơn vị tiền tệ gốc).
   - Danh sách giao dịch được **nhóm theo ngày** (theo `transacted_at` hoặc `incurred_at` tùy chế độ hiển thị đang chọn, theo giờ địa phương, sắp xếp ngày mới nhất lên đầu kèm số lượng giao dịch trong ngày), và **tách thông tin ví** (tên ví hoặc tuyến chuyển tiền `ví nguồn → ví đích`) thành một cột riêng tách biệt khỏi cột nội dung/danh mục.
   - Khi giao dịch có **Nội dung giao dịch** (`description`), nội dung này hiển thị làm tiêu đề chính của dòng giao dịch và danh mục/loại giao dịch hiển thị ở dòng phụ bên dưới. Các giao dịch liên kết với khoản vay (`lend`, `borrow`, `repay_in`, `repay_out`, và giao dịch lãi từ thanh toán nợ) tự động hiển thị chip tên người liên quan khoản vay trên dòng giao dịch.
   - Màn hình **Sổ cái** hỗ trợ **tìm kiếm nội dung giao dịch** (`description` và `note`, hỗ trợ gõ tiếng Việt không dấu/có dấu và chuỗi con thông qua cột `search_text` kết hợp `pg_trgm` + `unaccent`, debounce 300ms) và **lọc theo ví** (khớp cả `wallet_id` lẫn `destination_wallet_id`) cùng **lọc theo danh mục** (chọn danh mục cha sẽ bao gồm cả các danh mục con) trong tháng đang chọn. Bộ lọc được giữ nguyên khi chuyển tháng hoặc đổi mốc thời gian; khi chuyển sang sổ cái khác, bộ lọc danh mục sẽ tự đặt lại nếu không thuộc sổ mới.
   - Mỗi dòng giao dịch trên màn hình **Sổ cái** có một nút menu thao tác (`...`) mở ra 3 hành động **Đưa lên đầu**, **Chỉnh sửa** và **Xóa** (bị vô hiệu hóa với giao dịch dòng tiền nợ `lend`/`borrow`/`repay_in`/`repay_out`):
     - **Đưa lên đầu**: cập nhật mốc thời gian đang xem (`incurred_at` hoặc `transacted_at`; đồng bộ cả hai với `transfer` hoặc khi 2 mốc đang trùng nhau) bằng thời gian của giao dịch muộn nhất khác trong cùng ngày cộng thêm `1 giây` (giới hạn tối đa `23:59:59`). Mục này bị vô hiệu hóa khi giao dịch đã đứng đầu ngày.
     - **Chỉnh sửa**: mở hộp thoại biểu mẫu với toàn bộ thông tin giao dịch hiện tại được điền sẵn và khóa trường **Sổ cái** (do ràng buộc không cho chuyển giao dịch sang sổ khác). Khi lưu thành công, trigger cơ sở dữ liệu tự động hoàn tác ảnh hưởng số dư cũ và áp dụng ảnh hưởng mới, đồng thời giao diện tải lại số dư ví và danh sách giao dịch trong tháng.
     - **Xóa**: mở hộp thoại xác nhận trước khi xóa vĩnh viễn giao dịch; khi xác nhận, trigger cơ sở dữ liệu tự động hoàn tác biến động số dư ví và giao diện tải lại danh sách giao dịch cùng số dư ví.
   - **Import giao dịch hàng loạt từ CSV (VND)**: Nút **Import CSV** trên thanh điều khiển màn hình **Sổ cái** mở hộp thoại wizard hỗ trợ định dạng CSV 9 cột xuất từ Excel (`ngày`, `số tiền (âm/dương)`, `nội dung`, `danh mục`, `danh mục con`, `sổ cái`, `người gắn kèm`, `ví`, `ghi chú`), tự động bỏ UTF-8 BOM và nhận diện dấu phân cách `,` hoặc `;`. Số tiền âm tạo giao dịch `expense`, số tiền dương tạo giao dịch `income` theo đơn vị `VND` (`exchange_rate = 1`, `base_amount_minor = amount_minor`, `incurred_at = transacted_at`). Các tên Sổ cái, Ví, Danh mục, Danh mục con hoặc Người gắn kèm chưa tồn tại trong Moneta cho phép người dùng tùy chọn **Tạo mới** hoặc **Ánh xạ sang mục có sẵn** (hoặc bỏ qua thẻ/dùng danh mục cha). Các dòng sai định dạng (sai ngày, số tiền bằng 0 hoặc không hợp lệ, nội dung > 200 ký tự, danh mục con không có danh mục cha, thiếu sổ cái/ví mặc định) tự động bị bỏ qua kèm báo cáo chi tiết số dòng và lý do trước và sau khi import.
   - Các lỗi ràng buộc từ cơ sở dữ liệu được tầng domain ánh xạ sang `TransactionArchivedWalletFailure` (`TRANSACTION_ARCHIVED_WALLET`), `TransactionArchivedCategoryFailure` (`TRANSACTION_ARCHIVED_CATEGORY`), `TransactionInvalidReferenceFailure` (`TRANSACTION_INVALID_REFERENCE`), và `TransactionInvalidAmountFailure` (`TRANSACTION_INVALID_AMOUNT`).

---

## 5. Quy tắc 2 mốc thời gian & Báo cáo tách

| Chế độ báo cáo | Cột thời gian (`p_date_basis`) | Câu hỏi trả lời | Ứng dụng |
| --- | --- | --- | --- |
| **Theo ngày phát sinh** *(Accrual)* | `incurred_at` | *"Tháng 10 thực tế tôi đã tiêu bao nhiêu?"* | Tổng kết thu/chi theo tháng, biểu đồ cơ cấu danh mục |
| **Theo ngày giao dịch** *(Cash)* | `transacted_at` | *"Tháng 10 tiền thực tế ra/vào ví bao nhiêu?"* | Sao kê ví, đối chiếu lịch sử chuyển khoản ngân hàng |

- **Ví dụ tiêu trước — trả sau**: Đi nhậu ngày `12/10`, ngày `14/10` mới chuyển tiền trả bạn → ghi `expense` với `incurred_at = 12/10`, `transacted_at = 14/10`.
- **Ví dụ trả trước — dùng sau**: Mua vé máy bay ngày `10/10` cho chuyến đi `20/12` → ghi `expense` với `transacted_at = 10/10`, `incurred_at = 20/12`.
- **Mặc định**: Nếu client không truyền `incurred_at`, trigger tự gán `incurred_at = transacted_at`.
- **Chuyển tiền (`transfer`)**: Luôn bắt buộc `incurred_at = transacted_at` và **không tính vào tổng thu/tổng chi** để tránh đếm trùng.

---

## 6. Dữ liệu khởi tạo mặc định (`bootstrap_personal_ledger`)

Khi người dùng đăng nhập lần đầu và gọi `bootstrap_personal_ledger(p_name, p_base_currency_code)`:

- **1 sổ mặc định**: `name = 'Sổ cá nhân'`, `base_currency_code = 'VND'`.
- **2 ví mặc định**:
  1. `Tiền mặt` (`type = 'cash'`, `icon = 'banknote'`)
  2. `Tài khoản ngân hàng` (`type = 'bank'`, `icon = 'landmark'`)
- **Danh mục chi tiêu mặc định (`expense`)**:
  1. Ăn uống (`utensils`)
  2. Đi chợ / Nhu yếu phẩm (`shopping-basket`)
  3. Nhà ở & Hóa đơn (`house`)
  4. Di chuyển (`car`)
  5. Mua sắm (`shopping-bag`)
  6. Sức khỏe (`heart-pulse`)
  7. Học tập / Phát triển (`graduation-cap`)
  8. Giải trí (`gamepad-2`)
  9. Quà tặng / Hiếu hỉ (`gift`)
  10. Khác (`ellipsis`)
- **Danh mục thu nhập mặc định (`income`)**:
  1. Lương (`briefcase`)
  2. Thưởng (`trophy`)
  3. Kinh doanh / Làm thêm (`wallet`)
  4. Khác (`ellipsis`)

---

## 7. Hợp đồng RPC Supabase

Tất cả RPC chạy với `SECURITY INVOKER` và `SET search_path = ''`.

| RPC | Tham số | Kết quả | Hành vi |
| --- | --- | --- | --- |
| `public.bootstrap_personal_ledger` | `p_name text = 'Sổ cá nhân'`, `p_base_currency_code text = 'VND'` | `uuid` (`ledger_id`) | Dùng `pg_advisory_xact_lock` theo UID. Nếu người dùng đã có sổ thì trả về sổ cũ nhất; nếu chưa thì tạo sổ + ví mặc định + danh mục mặc định. |
| `public.create_ledger` | `p_name text`, `p_base_currency_code text = 'VND'` | `uuid` (`ledger_id`) | Tạo sổ mới thuộc người dùng hiện tại + 2 ví mặc định (theo `p_base_currency_code`) + 14 danh mục mặc định. |
| `public.duplicate_ledger` | `p_source_ledger_id uuid`, `p_name text`, `p_base_currency_code text = null` | `uuid` (`ledger_id`) | Kiểm tra quyền sở hữu sổ nguồn, tạo sổ mới (dùng `p_base_currency_code` hoặc kế thừa từ sổ nguồn), sao chép ví đang hoạt động với số dư 0 và cây danh mục 2 cấp đang hoạt động. Không sao chép giao dịch. |
| `public.delete_ledger` | `p_ledger_id uuid` | `void` | Dùng `pg_advisory_xact_lock` theo UID, chặn xóa nếu chủ sở hữu chỉ còn 1 sổ (`22023`), sau đó xóa `transactions`, `categories` (con trước cha), `wallets` và `ledgers` nguyên tử. |
| `public.get_ledger_summary` | `p_ledger_id uuid`, `p_start_at timestamptz`, `p_end_at timestamptz`, `p_date_basis text = 'incurred_at'` | `total_income_base_minor`, `total_expense_base_minor`, `net_base_minor`, `transaction_count` | Tổng hợp thu/chi theo khoảng nửa mở `[p_start_at, p_end_at)` (loại trừ `transfer`). |
| `public.get_category_breakdown` | `p_ledger_id uuid`, `p_start_at timestamptz`, `p_end_at timestamptz`, `p_type text = 'expense'`, `p_date_basis text = 'incurred_at'` | `category_id`, `category_name`, `parent_id`, `icon`, `color`, `total_base_minor`, `transaction_count` | Phân tích cơ cấu thu hoặc chi theo danh mục trong `[p_start_at, p_end_at)`, sắp xếp giảm dần theo `total_base_minor`. |
| `public.import_transactions` | `p_rows jsonb` (mảng tối đa 500 phần tử) | `integer` (số giao dịch đã chèn) | Chèn nguyên tử lô giao dịch `expense`/`income` cùng danh sách `contact_ids` vào `transactions` và `transaction_contacts` dưới quyền RLS người gọi (`SECURITY INVOKER`), kích hoạt đầy đủ trigger kiểm tra ràng buộc và đồng bộ số dư ví. |

---

## 8. Lộ trình mở rộng (không phá vỡ Giai đoạn 1)

- **Giai đoạn 2 — Sổ nợ & Trả hộ / Chia tiền**:
  - **2A (Đã triển khai — xem [LOANS.md](LOANS.md))**: Theo Cách B (mở rộng `transactions.type` với `lend`, `borrow`, `repay_in`, `repay_out` và thêm `group_id`), triển khai bảng `contacts`, `debts`, `debt_settlements` và 4 RPC nguyên tử (`create_debt`, `record_debt_settlement`, `delete_debt_settlement`, `delete_debt`).
  - **2B (Chưa triển khai)**: Trả hộ / chia tiền ngay trong form chi tiêu (sử dụng chung `group_id`).
  - **2C (Chưa triển khai)**: Cấn trừ nợ 2 chiều theo `contact`, xóa nợ (`written_off`), lịch trả góp định kỳ.
- **Giai đoạn 3 — Sổ gia đình & Đa tiền tệ hoàn chỉnh**:
  - Thêm bảng `ledger_members` (`ledger_id`, `user_id`, `role`) và cập nhật RLS predicate từ `owner_id` sang kiểm tra membership.
  - Thêm bảng `exchange_rates` để gợi ý tỷ giá tự động và quy đổi tổng tài sản giữa các ví khác tiền tệ về `ledgers.base_currency_code`.
