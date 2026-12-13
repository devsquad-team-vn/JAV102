# LAB 8 — BÀI 3: MÔ TẢ CÔNG NGHỆ VÀ CẤU TRÚC SOURCE CODE

> **Người thực hiện:** Quang *(Nhóm trưởng — Nhóm PolyCoffee - JAV102)*

---

## 1. DANH SÁCH CÔNG NGHỆ SỬ DỤNG TRONG DỰ ÁN

| Thành phần | Công nghệ / Thư viện | Phiên bản & Vai trò trong dự án |
| :--- | :--- | :--- |
| **Ngôn ngữ lập trình** | Java (JDK LTS) | `JDK 21.0.12` — Nền tảng biên dịch & chạy ứng dụng ổn định (tương thích hoàn toàn Jakarta EE 10). |
| **Công nghệ Web & Real-time** | Jakarta Servlet, JSP + JSTL, Jakarta WebSocket | `jakarta.servlet-api:6.0.0`, `jakarta.servlet.jsp.jstl:3.0.1`, `jakarta.websocket-api:2.1.1` — Xây dựng tầng Controller, View MVC và kênh thông báo real-time `/ws/orders`. |
| **Giao diện Frontend** | Bootstrap 5 & Chart.js | `Bootstrap 5.3.3` + `Bootstrap Icons 1.11.3` + `Chart.js 4.4.1` — Responsive POS, Web Portal, Dashboard biểu đồ doanh thu. |
| **Application Server** | Apache Tomcat | `Tomcat 10.1.x` (hỗ trợ `jakarta.servlet.*` & WebSocket) — Quản lý vòng đời Servlet, Session và chạy file `.war`. |
| **Cơ sở dữ liệu & Driver** | Microsoft SQL Server + MSSQL JDBC | `SQL Server 2019/2022` + `mssql-jdbc:12.4.2.jre11` — Lưu trữ `13` bảng (`145` cột, `14` FK, `7` Index) & `2` Stored Procedures thống kê. |
| **Tiện ích bổ trợ** | Lombok, Jakarta Mail | `lombok:1.18.48` giảm code boilerplate; `com.sun.mail:jakarta.mail:2.0.1` gửi Email cấp lại mật khẩu / OTP. |
| **Công cụ phát triển** | IntelliJ IDEA, Maven, Git, GitHub | Quản lý dependency (`pom.xml`), build WAR (`build-war-and-publish.ps1`), phân nhánh & cộng tác 5 thành viên. |

---

## 2. CẤU TRÚC SOURCE CODE THEO MÔ HÌNH MVC 6 TẦNG (`0_Full_Code_Lab8/`)

```text
0_Full_Code_Lab8/
├── pom.xml                                  # Cau hinh Maven (WAR, JDK 21, Lombok 1.18.48, JSTL 3.0, JDBC, Mail, WebSocket)
├── README.md                                # Tai lieu tong quan chay du an
├── sql/
│   ├── PolyCoffee_DB.sql                    # Script chuan duy nhat: 13 bang, 7 Index, 2 SP & du lieu mau
│   └── PolyCoffee_Seed_RichData.sql         # Du lieu mo rong phuc vu thong ke / demo
├── deploy/                                  # Tai nguyen trien khai Lab 8 (VPS Ubuntu, Nginx + WS, Build WAR)
├── docs/                                    # Tai lieu Lab 7 (Kiem thu) & Lab 8 (Tai lieu ky thuat)
└── src/
    ├── main/
    │   ├── java/com/polycoffee/
    │   │   ├── entity/                      # 15 lop Entity (13 Entity DB + BestSellingDrink, RevenueByDay)
    │   │   ├── dto/                         # 3 DTO (PendingQrCheckout, WalletVoucherGroup, WebCartItem)
    │   │   ├── dao/                         # 15 lop DAO (CrudDAO + 13 DAO bang + StatisticDAO)
    │   │   ├── service/                     # 11 lop Service (client/* & pos/*)
    │   │   ├── servlet/                     # 17 Servlet (Auth, Home, Category, Drink, Topping, Staff, Voucher, Customer, Shift, Pos, BillAdmin, Statistic, ClientOrder, AuditLog, Image, SePayWebhook, HealthCheck)
    │   │   ├── filter/                      # 2 Filter: Utf8Filter (/*), AuthFilter (/manager/*, /employee/*, /pos/*)
    │   │   ├── util/                        # 11 Util: AppConfig, AuthUtil, CodeGeneratorUtil, DateUtil, EnvConfigUtil, FileUtil, JdbcUtil, MailUtil, ParamUtil, PasswordResetTokenUtil, SePayUtil
    │   │   └── websocket/                   # 1 WebSocket: OrderNotificationSocket (@ServerEndpoint("/ws/orders"))
    │   ├── resources/
    │   │   ├── application.properties       # Cau hinh mac dinh dung placeholder ${ENV_NAME:default}
    │   │   └── application-local.properties.example
    │   └── webapp/
    │       ├── index.jsp                    # Redirect toi /trang-chu
    │       ├── assets/                      # CSS/JS (portal.css, admin.css, pos-drafts.js, ...)
    │       └── views/                       # 42 trang JSP trong views/ (+ index.jsp = 43 JSP: auth, home, categories, topping, drink, staff, voucher, customer, shift, pos, bills, statistics, client, audit, layout)
    └── test/java/com/polycoffee/            # 13 Test*DAO (Lab 3) + 5 TestLab7_* (Lab 7) + 1 TestPosOnlineOrderFilter = 19 lop test
```

---

## 3. CÁC QUY ƯỚC CODE QUAN TRỌNG (THEO `RULES.md`)

1. **Quy ước đặt tên & Phân quyền (Naming & Role Convention):**
   - Package viết thường theo chuẩn `com.polycoffee.<layer>`.
   - Chỉ sử dụng đúng **2 vai trò nội bộ (`ADMIN`, `STAFF`)** và phân cụm URL rõ ràng (`/trang-chu`, `/employee/*`, `/manager/*`, `/khach-hang/*`).
   - Mã nghiệp vụ (`DM0001`, `SP0001`, `TP0001`, `NV0001`, `KH0001`, `CAyyyyMMdd-01`, `DHyyyyMMdd-0001`, `PC-001`) tự sinh tuần tự qua `CodeGeneratorUtil`.
   - Toàn bộ file đóng góp đều ghi `@author <Tên thành viên> (Nhóm PolyCoffee - JAV102)`.
2. **Quy ước View (JSP) & PRG:**
   - Không viết Java code xử lý SQL/nghiệp vụ trong JSP; chỉ dùng EL (`${...}`) và JSTL (`jakarta.tags.core`, `jakarta.tags.fmt`).
   - Mọi dữ liệu chuỗi xuất ra HTML đều bọc `<c:out value="..."/>` để phòng chống XSS; form CRUD tuân thủ mẫu **Post-Redirect-Get (PRG)**.
3. **Quy ước CSDL, Bảo mật & Test:**
   - Truy vấn SQL dùng `PreparedStatement` với tham số `?`, kiểm tra `wasNull()` cho cột nullable và đóng tài nguyên bằng `try-with-resources`.
   - Mọi lớp kiểm thử (`Test*DAO`, `TestLab7_*`) đặt trong `src/test/java` để không đóng gói thừa vào `.war`.
