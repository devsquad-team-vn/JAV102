# LAB 8 — BÀI 2: GIỚI THIỆU DỰ ÁN VÀ KIẾN TRÚC HỆ THỐNG POLYCOFFEE

> **Người thực hiện:** Kiệt *(Nhóm PolyCoffee - JAV102)*

---

## 1. GIỚI THIỆU DỰ ÁN

* **Tên dự án:** **PolyCoffee** — Hệ thống Quản lý & Đặt món Quán Cà Phê Đa Kênh (`CODEJAV102`).
* **Mục tiêu nghiệp vụ:**
  * Số hóa quy trình vận hành quán cà phê từ khâu bán hàng tại quầy (POS) đến đặt món Online (`WEB`) qua mã nhận đồ `PC-xxx` & VietQR.
  * Quản lý tập trung danh mục, đồ uống nhiều kích cỡ, topping, nhân viên, phiên ca làm việc trên máy POS, khách hàng tích điểm (tách điểm tiêu & điểm xét hạng) & ví voucher xếp chồng.
  * Cung cấp báo cáo doanh thu theo ngày và Top 5 món bán chạy trực quan bằng Chart.js hỗ trợ ra quyết định kinh doanh.
* **Phạm vi chức năng chính:**
  * *Kênh Công khai (`Client`):* Trang chủ, Đặt món Online (`PICKUP_AT_COUNTER`), Giỏ hàng Server (`HttpSession`), Ví Voucher & đổi điểm, Theo dõi trạng thái đơn real-time WebSocket.
  * *Kênh Nhân viên (`/employee/*`):* Đăng nhập, Bán hàng POS (3 Bill chờ sẵn `Bill 1/2/3` tại máy, in Bill 80mm che SĐT `091****678`), Hóa đơn cá nhân, Mở/Chốt phiên ca làm việc (tối đa `01` phiên `OPEN` tại quầy) & đối soát két tiền mù.
  * *Kênh Quản trị (`/manager/*`):* CRUD Danh mục, Đồ uống, Topping, Nhân viên (+ gửi Email reset mật khẩu), Khuyến mãi, Khách hàng, Quản lý Hóa đơn toàn quán (hủy có lý do & hoàn tiền `REFUNDED`), Thống kê Chart.js, Nhật ký hệ thống (`Append-Only`).
  * *Ngoài phạm vi xử lý hiện tại:* Không xây dựng Kho nguyên liệu BOM, Bảng lương/Chấm công HRM, Giao hàng/COD bên thứ ba hay tự động hoàn tiền qua cổng ngân hàng.
* **Đối tượng sử dụng (Chuẩn 2 Role nội bộ + Khách hàng):**
  1. **Quản lý (`ADMIN`):** Toàn quyền khu vực `/manager/*` và kế thừa toàn bộ khu vực vận hành `/employee/*`.
  2. **Nhân viên vận hành (`STAFF`):** Mở/chốt ca, thao tác bán hàng POS và theo dõi đơn cá nhân tại `/employee/*`; bị `AuthFilter` chặn `403` khi truy cập `/manager/*`.
  3. **Khách hàng (`Client`):** Đặt món Online tại quầy (`Click & Collect`), kích hoạt tài khoản bằng PIN Bill 80mm + OTP Gmail (thay SMS OTP ở quy mô học tập), tra cứu & đổi Voucher.
* **Tổng quan luồng hoạt động hệ thống:**
  `Người dùng (Trình duyệt)` -> `Filter (Utf8Filter, AuthFilter)` -> `Servlet Controller` -> `Service (Nghiệp vụ & Validate)` -> `DAO (JDBC)` -> `SQL Server (polycoffee)` -> `JSP (JSTL) / WebSocket (/ws/orders)` -> `Hiển thị kết quả cho Người dùng`.

---

## 2. KIẾN TRÚC HỆ THỐNG

### 2.1. Mô hình tổng thể: Client–Server kết hợp Java Servlet MVC 6 tầng + WebSocket
```text
┌─────────────────────────┐     HTTP/HTTPS + WS (80/443)    ┌──────────────────────────────────────────┐
│   CLIENT (Trình duyệt)  │ ──────────────────────────────> │   REVERSE PROXY (Nginx trên VPS Ubuntu)  │
│  Chrome / Edge / Mobile │ <────────────────────────────── │     Forward / & /ws/ -> localhost:8080   │
└─────────────────────────┘                                 └────────────────────┬─────────────────────┘
                                                                                 │
                                                            ┌────────────────────▼─────────────────────┐
                                                            │     APPLICATION SERVER (Tomcat 10.1)     │
                                                            │  ┌────────────────────────────────────┐  │
                                                            │  │  Filters: Utf8Filter, AuthFilter   │  │
                                                            │  ├────────────────────────────────────┤  │
                                                            │  │  Controller: 17 Servlets + 1 WS    │  │
                                                            │  │  Service: 11 Service Classes       │  │
                                                            │  │  Model: 15 Entities, 3 DTO, 15 DAO │  │
                                                            │  │  View: 43 JSPs + Bootstrap 5       │  │
                                                            │  └─────────────────┬──────────────────┘  │
                                                            └────────────────────┼─────────────────────┘
                                                                                 │ JDBC (TCP 1433)
                                                            ┌────────────────────▼─────────────────────┐
                                                            │        DATABASE (SQL Server)             │
                                                            │  polycoffee (13 bảng, 7 Index, 2 SP)     │
                                                            └──────────────────────────────────────────┘
```

### 2.2. Mô tả các thành phần chính
1. **Client (Browser):** Hiển thị HTML5/CSS3/Bootstrap 5/Chart.js; gửi request GET/POST và kết nối WebSocket `/ws/orders` tới Server; kiểm tra validate bước đầu trên Form/Modal.
2. **Server (Apache Tomcat 10.1 + Java Web MVC 6 tầng):**
   - **Filter (`Utf8Filter`, `AuthFilter`):** Ép UTF-8 toàn ứng dụng (`/*`) và kiểm soát xác thực + phân quyền `ADMIN`/`STAFF` tập trung trên `/manager/*`, `/employee/*`, `/pos/*`.
   - **Controller (`17 Servlets` + `OrderNotificationSocket`):** Tiếp nhận HTTP request / WebSocket message, điều phối qua tầng Service và forward/redirect (chuẩn PRG) tới JSP hoặc trả JSON (`/health`, API POS).
   - **Service (`11` lớp trong `service/client` & `service/pos`):** Chứa nghiệp vụ, validate server-side, chống race condition, tính toán giá từ DB và ghi `NHAT_KY_HE_THONG`.
   - **Model (`15` Entity, `3` DTO, `15` DAO):** Ánh xạ 13 bảng SQL Server + 2 model thống kê (`BestSellingDrink`, `RevenueByDay`), thực thi SQL/Stored Procedure qua `JdbcUtil`.
   - **View (`43` JSP + JSTL):** Hiển thị dữ liệu thuần túy (`<c:out>` chống XSS, `fmt:formatNumber`/`fmt:formatDate`).
3. **Database (Microsoft SQL Server):** CSDL `polycoffee` gồm `13` bảng (`145` cột, `14` FK), `7` Index (gồm Filtered Unique Index `UX_KHACH_HANG_Email`) và `2` Stored Procedures (`sp_revenue_by_day`, `sp_top_5_best_selling_drinks`).

### 2.3. Nguyên tắc thiết kế cốt lõi
* **Phân tách rõ trách nhiệm (Separation of Concerns):** JSP không chứa scriptlet `<% ... %>` truy vấn DB; toàn bộ truy vấn SQL nằm trong tầng `dao`, nghiệp vụ nằm trong tầng `service` / Controller mỏng.
* **Bảo mật mặc định:** Kiểm soát phiên & vai trò (`ADMIN`/`STAFF`) tại `AuthFilter`, băm mật khẩu SHA-256 + chặn Pass-the-Hash + khóa Brute-Force 5 lần / 15 phút ở `AuthUtil`, ngăn SQL Injection bằng `PreparedStatement` tham số hóa `?`.
* **Quản trị cấu hình an toàn:** Đọc cấu hình DB/SMTP/SePay/Upload qua `AppConfig` & `EnvConfigUtil`, tuyệt đối không đóng gói `application-local.properties` hay `PolyCoffee_DB.sql` vào file `.war`.
