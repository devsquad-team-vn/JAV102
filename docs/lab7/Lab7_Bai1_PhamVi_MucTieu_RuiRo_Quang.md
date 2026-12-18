# LAB 7 — BÀI 1: PHÂN TÍCH VÀ XÁC ĐỊNH PHẠM VI KIỂM THỬ (POLYCOFFEE)

> **Người thực hiện:** Quang *(Nhóm trưởng — Nhóm PolyCoffee - JAV102)*  
> **Đối tượng hệ thống:** Hệ thống quản lý & bán đồ uống đa kênh PolyCoffee (`Client -> Filter -> Servlet -> Service -> DAO -> Database`)

---

## 1. XÁC ĐỊNH PHẠM VI KIỂM THỬ (TEST SCOPE)

### 1.1. Các chức năng CẦN kiểm thử (In-Scope)
1. **Phân hệ Đăng nhập & Phân quyền (`AuthServlet`, `AuthFilter`, `AuthUtil`):**
   - Đăng nhập bằng `tenDangNhap` hoặc `email` với mật khẩu băm SHA-256, chặn tấn công Pass-the-Hash (`64 hex` / `$2a$`).
   - Chặn đăng nhập sai, khóa tạm thời **15 phút** sau **5 lần** nhập sai liên tiếp (`so_lan_sai_mk`, `khoa_den_luc`), tài khoản bị vô hiệu hóa (`dang_hoat_dong = 0`).
   - Phân quyền chuẩn **2 Role (`ADMIN` / `STAFF`)**: `ADMIN` truy cập toàn bộ `/manager/*` và `/employee/*`; `STAFF` truy cập `/employee/*` và bị `AuthFilter` chặn `403` (`/employee/pos?error=403`) khi vào `/manager/*`; người chưa đăng nhập bị chuyển về `/dang-nhap`.
2. **Phân hệ Quản lý Đồ uống & Danh mục (`CategoryServlet`, `DrinkServlet`, `ToppingServlet`, `SanPhamDAO`, `DanhMucDAO`):**
   - CRUD Danh mục, xóa thông minh (nếu đã có sản phẩm thì chuyển `INACTIVE` thay vì xóa cứng).
   - CRUD Đồ uống kèm upload ảnh (`FileUtil`), tự tạo kích cỡ mặc định (`Size M`), xóa thông minh (chuyển `DISCONTINUED` nếu đã phát sinh đơn hàng).
   - Tìm kiếm kết hợp 3 tiêu chí (Từ khóa, Danh mục, Trạng thái) và phân trang **10 món/trang**.
3. **Phân hệ Quản lý Nhân viên (`StaffServlet`, `NhanVienDAO`, `MailUtil`):**
   - Thêm mới & cập nhật nhân viên (`ADMIN`/`STAFF`), validate Email & SĐT 10 số bắt đầu bằng `0`, chặn trùng Email/Username.
   - Khóa / Mở khóa tài khoản (`updateStatus`), cấp lại mật khẩu ngẫu nhiên qua Jakarta Mail SMTP (`MailUtil.generateRandomPassword` >= 6 ký tự).
   - Tìm kiếm kết hợp theo Họ tên, Email, Trạng thái + phân trang **10 nhân viên/trang**.
4. **Phân hệ Tạo, Xử lý & Quản lý Hóa đơn (`PosServlet`, `PosCounterOrderService`, `PosCheckoutService`, `BillAdminServlet`, `AuditLogServlet`, `DonHangDAO`, `ChiTietDonHangDAO`):**
   - Tạo hóa đơn POS trên 3 Bill mở sẵn (`Bill 1/2/3` trong `pos-drafts.js`) không sinh mã rác DB, gắn bàn/thẻ rung, gắn SĐT khách hàng, liên kết `id_ca_lam` đang `OPEN`.
   - Thêm món theo kích cỡ, tăng/giảm số lượng, tự xóa dòng khi `soLuong <= 0`, áp dụng Voucher hợp lệ, tự động tính lại `tong_tien_mon` & `tong_thanh_toan` từ DB.
   - Thanh toán Tiền mặt / Chuyển khoản QR (`COMPLETED`, `PAID`), tính tiền thối lại, cộng điểm tích lũy, in Bill 80mm che SĐT khách (`091****678`), đồng bộ doanh thu két ca (`PHIEN_CA_LAM_VIEC`).
   - Xem danh sách hóa đơn phân trang (**10 đơn/trang**), xem chi tiết topping/đường/đá, cập nhật trạng thái đơn Web (`PENDING_CONFIRM -> PREPARING -> READY -> COMPLETED`), hủy đơn kèm `ly_do_huy`, hoàn tiền (`REFUNDED`) & ghi nhận `NHAT_KY_HE_THONG`.
5. **Phân hệ Mở rộng tích hợp (Ca làm việc, Thống kê SP, Đặt món Online, Ví Voucher & WebSocket):**
   - Kiểm tra Stored Procedure `sp_revenue_by_day` và `sp_top_5_best_selling_drinks`, đối soát két tiền phiên ca làm việc (tối đa `01` phiên `OPEN`), tạo mã nhận đồ `PC-xxx` / VietQR cho đơn Online và đẩy thông báo real-time qua `@ServerEndpoint("/ws/orders")`.

### 1.2. Các chức năng KHÔNG nằm trong phạm vi kiểm thử (Out-of-Scope)
- Giao dịch IPN ngân hàng/ví điện tử thật khi môi trường local không mở webhook công khai — kiểm thử sinh mã tham chiếu VietQR duy nhất và cơ chế xác minh cache/API SePay.
- Kiểm thử hiệu năng chịu tải lớn (Load/Stress Test > 1.000 kết nối đồng thời) và kiểm thử thâm nhập chuyên sâu (Penetration Test cấp hạ tầng).
- Giao nhận SMTP thật tới máy chủ mail doanh nghiệp khi chưa cấu hình `EMAIL_USER` / `EMAIL_PASSWORD` (kiểm thử sinh mật khẩu ngẫu nhiên và cấu trúc MIME message).
- Trình duyệt di động phiên bản quá cũ (IE11 hoặc Safari < 14).

---

## 2. MỤC TIÊU KIỂM THỬ (TEST OBJECTIVES)

1. **Đảm bảo đúng chức năng & nghiệp vụ (Functional Correctness):** 100% luồng nghiệp vụ cốt lõi (Đăng nhập RBAC 2 Role, Quản lý Đồ uống/Nhân viên, Tạo & Thanh toán Hóa đơn POS/Web) chạy đúng đặc tả Assignment và `RULES.md`.
2. **Đảm bảo tính toàn vẹn dữ liệu SQL Server:** Các ràng buộc `CHECK`, khóa ngoại (`FK`), snapshot `don_gia_chot`, tách đôi `diem_kha_dung`/`tong_diem_tich_luy`, tính toán tổng tiền hóa đơn và đối soát ca làm không bị lệch số liệu.
3. **Phát hiện & xử lý lỗi sớm trước khi nghiệm thu:** Phát hiện các lỗi giao diện, validation thiếu phía client/server, race condition két ca/voucher và lỗi phân quyền URL trước khi bàn giao hoặc triển khai VPS.
4. **Cung cấp căn cứ định lượng cho quyết định phát hành (Release Readiness):** Tạo bộ **25 Test Case** chuẩn hóa (`TC_<MODULE>_<02d>`) khớp 1-1 với 5 suite Automation Java để kiểm thử hồi quy sau mỗi lần sửa lỗi.

---

## 3. PHÂN TÍCH CÁC RỦI RO KIỂM THỬ (TESTING RISKS)

| STT | Rủi ro kiểm thử | Mức độ | Tác động nếu xảy ra | Biện pháp giảm thiểu |
| :-: | :--- | :---: | :--- | :--- |
| **1** | **Rủi ro môi trường & dữ liệu CSDL không đồng nhất giữa máy các thành viên** (SQL Server sai port 1433, thiếu script `PolyCoffee_DB.sql` hoặc dữ liệu mẫu) | **Cao** | Test Case báo lỗi giả (False Negative) do lỗi kết nối DB chứ không phải lỗi code. | Chuẩn hóa 1 script `sql/PolyCoffee_DB.sql` duy nhất, có dữ liệu seed cố định trước mỗi lượt Test Execution; tách thêm bộ kiểm thử logic Java trong `src/test/java`. |
| **2** | **Rủi ro bỏ sót trường hợp biên & dữ liệu bất hợp lệ (Negative/Boundary Cases)** | **Cao** | Người dùng nhập giá âm, số lượng `0`, voucher chưa đủ `donToiThieu` hoặc thêm món vào đơn đã thanh toán gây lỗi SQL hoặc sai doanh thu. | Thiết kế bắt buộc tối thiểu 40% Test Case thuộc nhóm Invalid / Exception / Boundary (đặc biệt trên Hóa đơn & Thanh toán). |
| **3** | **Rủi ro sai lệch tính toán tiền tệ, giảm giá Voucher & đối soát két tiền ca làm** | **Cao** | Doanh thu trên `DON_HANG` không khớp tổng `CHI_TIET_DON_HANG` hoặc lệch tiền mặt thực tế khi đóng ca / lost update khi thanh toán đồng thời. | Kiểm tra đối chiếu chéo trong `DonHangDAO.updateTotal()`, tính lại đơn giá server-side từ DB và kiểm thử concurrency cộng két ca / sinh mã VietQR. |
| **4** | **Rủi ro bảo mật phân quyền (Broken Access Control) trên URL trực tiếp** | **Trung bình** | Nhân viên `STAFF` gõ trực tiếp `/manager/staff` hoặc `/manager/bills/cancel` trên thanh địa chỉ trình duyệt. | Bổ sung Test Case `TC_AUTH_03` kiểm thử trực tiếp URL bằng tài khoản `STAFF` trên `AuthFilter`. |
| **5** | **Rủi ro thiếu thời gian Retest / Regression khi sửa bug sát hạn nộp** | **Trung bình** | Sửa lỗi chức năng này làm hỏng chức năng khác (ví dụ sửa `DonHangDAO` ảnh hưởng cả `PosServlet` và `ClientOrderServlet`). | Tự động hóa kiểm thử bằng 5 suite `TestLab7_*.java` và `mvn clean test-compile` sau mỗi bản vá. |
