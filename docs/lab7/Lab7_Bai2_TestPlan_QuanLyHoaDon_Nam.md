# LAB 7 — BÀI 2: KẾ HOẠCH KIỂM THỬ (TEST PLAN) — CHỨC NĂNG QUẢN LÝ HÓA ĐƠN

> **Người lập kế hoạch:** Nam *(Nhóm PolyCoffee - JAV102)*  
> **Dự án:** PolyCoffee Web Application (`CODEJAV102`)  
> **Module trọng tâm:** Tạo, xử lý & quản lý Hóa đơn (`PosServlet`, `PosCounterOrderService`, `PosCheckoutService`, `PosCustomerVoucherService`, `BillAdminServlet`, `AuditLogServlet`, `DonHangDAO`, `ChiTietDonHangDAO`)

---

## 1. PHẠM VI KIỂM THỬ (TEST SCOPE)

* **Trong phạm vi kiểm thử (In-Scope):**
  * **Tạo hóa đơn tại quầy POS (`/employee/pos/create` & đơn nháp `pos-drafts.js`):** Khởi tạo `DON_HANG` ở trạng thái `PREPARING`, thanh toán `UNPAID`, liên kết ca đang mở `PHIEN_CA_LAM_VIEC` (`idCaLam`), giới hạn tối đa `3` đơn nháp cục bộ không tạo mã rác DB.
  * **Xử lý chi tiết món (`/employee/pos/add-item`, `/update-qty`):** Thêm đồ uống theo kích cỡ `KICH_CO_SAN_PHAM`, gộp số lượng nếu trùng kích cỡ/đường/đá/topping, tăng/giảm số lượng, xóa dòng khi `soLuong <= 0`, tự tính lại `tongTienMon` & `tongThanhToan`.
  * **Gắn khách hàng & Áp dụng Voucher (`/attach-customer`, `/apply-voucher`):** Tra cứu SĐT `KHACH_HANG`, xác thực PIN/4 số cuối SĐT trước khi đổi điểm, kiểm tra `donToiThieu` của `KHUYEN_MAI`, tính giảm giá `%` (có trần `giamToiDa`) hoặc tiền cố định.
  * **Thanh toán & Hủy đơn POS (`/checkout`, `/cancel`):** Thanh toán `CASH` / `QR_TRANSFER`, server tính lại giá từ DB, tính tiền thối lại, cộng điểm (`10.000đ = 1 điểm`), cập nhật doanh thu két ca làm; hủy đơn có ghi nhận `lyDoHuy`.
  * **Quản lý hóa đơn toàn quán (`/manager/bills`, `/detail`, `/update-status`, `/cancel`, `/confirm-refund`):** Lọc trạng thái, phân trang **10 đơn/trang**, duyệt & cập nhật trạng thái đơn Web (`PENDING_CONFIRM -> PREPARING -> READY -> COMPLETED`), hủy đơn kèm hoàn tiền `REFUNDED` & ghi `NHAT_KY_HE_THONG`, đẩy cập nhật real-time qua `@ServerEndpoint("/ws/orders")`.
* **Ngoài phạm vi kiểm thử (Out-of-Scope):**
  * Giao thức phần cứng máy in bill nhiệt ESC/POS vật lý.
  * Kiểm thử đối soát sao kê ngân hàng tự động từ API bên thứ ba ngoài luồng SePay Webhook/API đã tích hợp.

---

## 2. PHƯƠNG PHÁP TIẾP CẬN KIỂM THỬ (TEST APPROACH)

Nhóm áp dụng kết hợp **Kiểm thử thủ công (Manual Testing)** và **Kiểm thử tự động hóa mức đơn vị/DAO (Automation Testing bằng Java)**:

1. **Kiểm thử hộp đen (Black-Box Manual Testing) trên trình duyệt:**
   - Sử dụng kỹ thuật **Phân vùng tương đương (Equivalence Partitioning)** & **Phân tích giá trị biên (Boundary Value Analysis)** cho giá bán, số lượng (`0`, `1`, số âm), tiền khách đưa (`< tongThanhToan`, `= tongThanhToan`, `> tongThanhToan`), mức giảm Voucher, số đơn nháp tối đa (`3`).
   - Kiểm thử luồng End-to-End từ lúc Thu ngân mở ca -> tạo đơn -> thêm món -> thanh toán -> Quản lý xem trong `/manager/bills` và `/manager/statistics`.
2. **Kiểm thử tự động bằng Java (`TestLab7_Kiet_PosBill.java` trong `src/test/java`):**
   - Viết kịch bản kiểm thử lặp lại tự động khớp 1-1 mã `TC_BILL_01..12`: kiểm tra trạng thái khởi tạo, tính tổng tiền, chặn cập nhật trên đơn đã hoàn tất (`COMPLETED`), giới hạn đơn nháp, sinh 12 mã tham chiếu VietQR đồng thời, và kiểm tra tích hợp `DonHangDAO` / `ChiTietDonHangDAO` với SQL Server.

---

## 3. CHIẾN LƯỢC KIỂM THỬ (TEST STRATEGY)

Quá trình kiểm thử thực hiện theo mô hình V-Model 4 cấp độ từ dưới lên:
1. **Unit / DAO Testing (Mức thành phần):** Kiểm tra từng hàm DAO (`createWithBillDetails`, `updateTotal`, `addDrinkToBill`, `updateQuantity`, `cancelWithReason`, `findAllPaginated`).
2. **Integration Testing (Mức tích hợp):** Kiểm tra sự phối hợp giữa `PosServlet` -> `PosCounterOrderService` / `PosCheckoutService` -> `DonHangDAO` -> `PhienCaLamViecDAO` -> `KhachHangDAO` -> `NhatKyHeThongDAO` khi hoàn tất một hóa đơn.
3. **System Testing (Mức hệ thống):** Kiểm tra toàn bộ giao diện JSP/Bootstrap 5, validate HTML5 + Server-side (`Service`), thông báo lỗi/thành công, và phân quyền `AuthFilter` chuẩn **2 Role (`ADMIN` vs `STAFF`)**.
4. **Regression Testing (Kiểm thử hồi quy):** Sau mỗi lần dev sửa bug (nhất là trên `DonHangDAO` và tầng `service/pos`), chạy lại toàn bộ `mvn clean test-compile` và 5 lớp `TestLab7_*.java` + các Test Case trọng tâm trên UI.

---

## 4. NGUỒN LỰC KIỂM THỬ (TEST RESOURCES)

### 4.1. Nhân sự thực hiện (5 thành viên)
| Thành viên | Vai trò kiểm thử | Phân hệ phụ trách |
| :--- | :--- | :--- |
| **Quang** | Test Lead / Architect | Phạm vi rủi ro, CSDL 13 bảng, SePay Webhook, WebSocket, Hóa đơn Admin (`BillAdminServlet`) & HealthCheck |
| **Nam** | Test Planner / Security & Client QA | Kế hoạch kiểm thử, Đăng nhập/`AuthFilter` (2 Role `ADMIN`/`STAFF`), Nhân viên, Audit Log & Kênh Đặt món Online (`ClientOrderServlet` + `service/client`) |
| **Khoa** | Functional & CRUD Tester | Bộ Test Case tổng quát, CRUD Khách hàng, Khuyến mãi/Voucher, Đồ uống & Size, Upload ảnh & Layout/Assets |
| **Kiệt** | Core POS Tester | Engine POS (`PosServlet` + `service/pos`), Đơn hàng, Danh mục, Trang chủ & 12 Test Case Hóa đơn (`TestLab7_Kiet_PosBill`) |
| **Quý** | Execution & Defect Lead | Thực thi tổng hợp, lập Bug Report (`BUG-01..BUG-08`), theo dõi vòng đời lỗi, Phiên ca POS, Topping, Thống kê & Đóng gói WAR |

### 4.2. Môi trường & Công cụ kiểm thử
* **Phần cứng:** Laptop/PC RAM tối thiểu 8GB, Windows 11.
* **Phần mềm & Runtime:** JDK `21.0.12`, Apache Tomcat `10.1.x` (Jakarta EE 10 / Servlet 6.0), Microsoft SQL Server 2019/2022, trình duyệt Chrome / Edge bản mới nhất.
* **Công cụ hỗ trợ:** IntelliJ IDEA, Apache Maven, SQL Server Management Studio (SSMS) đối soát dữ liệu bảng `DON_HANG`/`CHI_TIET_DON_HANG`, Chrome DevTools (Network & Console), CSV/Word.

---

## 5. LỊCH TRÌNH & TIÊU CHÍ KẾT THÚC KIỂM THỬ (EXIT CRITERIA)

* **Lịch trình dự kiến (4 ngày):**
  * Ngày 1: Phân tích yêu cầu, chốt Test Scope & Test Plan.
  * Ngày 2: Thiết kế toàn bộ **25 Test Case** (`TEST_CASES_LAB7.csv`) + chuẩn bị dữ liệu SQL Server sạch (`sql/PolyCoffee_DB.sql`).
  * Ngày 3: Thực thi Test Case (Manual + 5 suite Automation Java), log Bug Report (`BUG-01..BUG-08`) & Dev sửa lỗi.
  * Ngày 4: Retest các bug đã fix, Regression Test toàn bộ & ký báo cáo nghiệm thu.
* **Tiêu chí kết thúc kiểm thử (Exit Criteria):**
  1. **100%** Test Case ưu tiên Cao (High/Critical) trong chức năng Tạo & xử lý hóa đơn đều đã được thực thi.
  2. Tỉ lệ **Pass >= 95%** trên tổng số 25 Test Case.
  3. **0 lỗi mức độ Critical hoặc High** còn mở (Open/In Progress); mọi lỗi đã phát hiện đều qua chu trình `Retest -> Closed`.
  4. Bộ mã nguồn biên dịch sạch (`mvn clean test-compile` exit code `0`), không còn lỗi SQL exception hoặc HTTP 500 trên các luồng chính.
