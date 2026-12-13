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
  * `/khach-hang/vi-voucher`, `/khach-hang/doi-voucher`, `/khach-hang/thanh-toan` (tra cứu & đổi điểm nhận Voucher)
* **Nhân viên đã đăng nhập (`/employee/*` — `ADMIN`, `STAFF`):**
  * `/employee/pos` (bán hàng POS, tối đa 3 đơn nháp tại máy, tăng/giảm món, áp Voucher, thanh toán CASH/QR)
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
