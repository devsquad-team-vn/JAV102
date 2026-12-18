# PolyCoffee — Hệ thống Quản lý & Đặt món Quán Cà Phê Đa Kênh (JAV102)

> **Tác giả tổng hợp:** Quang *(Nhóm trưởng)* cùng nhóm PolyCoffee: Nam, Khoa, Kiệt, Quý  
> **Kiến trúc:** `Client -> Filter -> Servlet -> Service -> DAO -> SQL Server (polycoffee) -> JSP/WebSocket`  
> **Công nghệ:** Java 21 · Jakarta Servlet 6.0 / JSP + JSTL 3.0 · Jakarta WebSocket 2.1 · JDBC · Microsoft SQL Server · Apache Tomcat 10.1+ · Bootstrap 5 · Chart.js

---

## 1. Giới thiệu nhanh
**PolyCoffee** là ứng dụng web mô hình **Client–Server + Servlet MVC 6 tầng** phục vụ quản lý bán hàng quán cà phê từ quầy POS đến kênh đặt món Online (`WEB`), tích hợp quản lý phiên ca làm việc, ví voucher thành viên xếp chồng, gửi Email khôi phục mật khẩu, thông báo real-time WebSocket (`/ws/orders`) và dashboard thống kê doanh thu.

## 2. Phân quyền chuẩn 2 Role (`ADMIN` / `STAFF`) & Các đường dẫn chính
* **Công khai (`Public` & Kênh Khách hàng):**
  * `/trang-chu`, `/dang-nhap`, `/dang-xuat`, `/quen-mat-khau`, `/health`
  * `/khach-hang/menu`, `/khach-hang/dat-mon` (Giỏ hàng Server `HttpSession`, đặt đơn `Click & Collect` + mã nhận đồ `PC-xxx` + VietQR)
  * `/khach-hang/vi-voucher`, `/khach-hang/doi-voucher`, `/khach-hang/thanh-toan` (tra cứu & đổi điểm nhận Voucher), `/khach-hang/kich-hoat-tai-khoan` (kích hoạt 2 bước: PIN Bill 6 số + OTP Gmail thay cho SMS ở bản demo)
* **Nhân viên đã đăng nhập (`/employee/*` — `ADMIN`, `STAFF`):**
  * `/employee/pos` (bán hàng POS với 3 Bill chờ sẵn `Bill 1/2/3`, tăng/giảm món, áp Voucher, thanh toán CASH/QR, in Bill 80mm che SĐT `091****678`)
  * `/employee/my-bills` (hóa đơn cá nhân)
  * `/employee/shift` (mở/chốt phiên ca làm việc — tối đa `01` phiên `OPEN` trên máy POS, đối soát két tiền)
* **Quản trị viên (`/manager/*` — chỉ `ADMIN`; tài khoản `STAFF` bị `AuthFilter` chặn `403`):**
  * `/manager/categories`, `/manager/drinks`, `/manager/toppings`
  * `/manager/staff`, `/manager/customers`, `/manager/vouchers`
  * `/manager/bills`, `/manager/statistics`, `/manager/audit-logs`

## 3. Chạy dự án trên máy Local
1. Chạy script [`sql/PolyCoffee_DB.sql`](sql/PolyCoffee_DB.sql) trên SQL Server để tạo database `polycoffee` (`13` bảng, `7` Index, `2` Stored Procedures `sp_revenue_by_day`, `sp_top_5_best_selling_drinks` và dữ liệu mẫu).
2. Sao chép `src/main/resources/application-local.properties.example` thành `src/main/resources/application-local.properties` (hoặc `C:/polycoffee_config/application-local.properties`) và điền thông tin SQL Server / SMTP / SePay, hoặc truyền qua biến môi trường (`EnvConfigUtil` / `AppConfig`).
3. Build WAR sạch (không đóng gói `application-local.properties` hay `PolyCoffee_DB.sql`) bằng Maven (`mvn clean package`) hoặc script [`deploy/build-war-and-publish.ps1`](deploy/build-war-and-publish.ps1).
4. Deploy `CODEJAV102.war` lên **Apache Tomcat 10.1+** (JDK 21) và truy cập `http://localhost:8080/CODEJAV102/trang-chu`.
5. Kiểm tra endpoint trạng thái hệ thống tại `http://localhost:8080/CODEJAV102/health`.

## 4. Phân công 5 thành viên & Phạm vi Module (Assignment 2 — 183 file sạch)

| Làn | Thành viên | Vai trò | Số file | Phạm vi nghiệp vụ & module phụ trách |
| :-: | :--- | :--- | :-: | :--- |
| **1** | **Quang** | Nhóm trưởng *(Kiến trúc & Trọng điểm)* | **22** | Kiến trúc MVC & CSDL 13 bảng (`PolyCoffee_DB.sql`, 2 SP), `CrudDAO`, `JdbcUtil`, `SePayUtil`, `SePayWebhookServlet`, `OrderNotificationSocket` (`/ws/orders`), `BillAdminServlet` & `views/bills/*`, `HealthCheckServlet`, `deploy/nginx-polycoffee.conf`, `README.md` |
| **2** | **Nam** | Bảo mật & Engine Đặt hàng Online | **46** | `Utf8Filter`, `AuthFilter` (2 Role `ADMIN`/`STAFF`), `AuthUtil`, `MailUtil`, `EnvConfigUtil`, `AppConfig`, `AuthServlet`, `StaffServlet`, `AuditLogServlet`, toàn bộ `ClientOrderServlet` + `3 DTO` + `6 Client*Service` + `views/client/*` & `views/auth/*` |
| **3** | **Khoa** | CRUD Quản trị & Layout/Assets | **63** | `CustomerServlet`, `VoucherServlet`, `DrinkServlet`, `ImageServlet`, `FileUtil`, `DateUtil`, Entity/DAO & Test cho Khách hàng, Khuyến mãi, Ví Voucher, Đồ uống/Size, `7 views/layout/*`, `25 assets/*`, `deploy/deploy-vps-ubuntu.sh` |
| **4** | **Kiệt** | Engine POS Thu ngân & Đơn hàng | **29** | `DonHang`, `ChiTietDonHang`, `DanhMuc` + DAO/Test, `PosServlet` + `5 Pos*Service` + `pos-drafts.js` + `views/pos/*`, `CategoryServlet`, `HomeServlet`, `TestPosOnlineOrderFilter` |
| **5** | **Quý** | Ca làm việc, Topping & Thống kê | **23** | `ShiftServlet` (`PhienCaLamViecDAO`), `ToppingServlet` (`ToppingDAO`, `ChiTietToppingDAO`), `StatisticServlet` (`StatisticDAO` gọi 2 SP + `Chart.js`), Bug Report Lab 7 & `deploy/build-war-and-publish.ps1` |
