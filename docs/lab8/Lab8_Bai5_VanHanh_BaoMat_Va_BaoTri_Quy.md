# LAB 8 — BÀI 5 (MỞ RỘNG): CẤU HÌNH VẬN HÀNH, BẢO MẬT, BẢO TRÌ VÀ ĐÓNG GÓI BÀN GIAO

> **Người thực hiện:** Quý *(Nhóm PolyCoffee - JAV102)*  
> **Script & Lớp liên quan:** [`deploy/build-war-and-publish.ps1`](file:///c:/JAV102/Lab8/0_Full_Code_Lab8/deploy/build-war-and-publish.ps1) · `AppConfig.java` · `EnvConfigUtil.java` · `HealthCheckServlet.java`

---

## 1. CẤU HÌNH VẬN HÀNH & BẢO MẬT SAU TRIỂN KHAI (SLIDE 8 — MỤC 6)

1. **Quản lý thông tin nhạy cảm qua Biến môi trường (`AppConfig` & `EnvConfigUtil`):**
   - Thứ tự ưu tiên đọc cấu hình: **Biến môi trường HĐH (`ENV`) -> JVM Property (`-D...`) -> `C:/polycoffee_config/application-local.properties` -> `/application.properties`**.
   - Tuyệt đối không commit mật khẩu SQL Server, Gmail App Password hay SePay Token lên Git và không đóng gói `application-local.properties` / `PolyCoffee_DB.sql` vào file `.war`.
   - Khai báo trong `/opt/tomcat/bin/setenv.sh` trên VPS:
     ```bash
     export POLYCOFFEE_DB_URL="jdbc:sqlserver://localhost:1433;database=polycoffee;encrypt=true;trustServerCertificate=true;"
     export POLYCOFFEE_DB_USER="polycoffee_app"
     export POLYCOFFEE_DB_PASSWORD="<STRONG_PASSWORD>"
     export POLYCOFFEE_SMTP_USER="no-reply@polycoffee.vn"
     export POLYCOFFEE_SMTP_PASS="<GMAIL_APP_PASSWORD>"
     export UPLOAD_DIR="/var/polycoffee_images"
     ```
2. **Chốt cứng các quy tắc bảo mật ứng dụng:**
   - **Phân quyền chuẩn 2 Role (`ADMIN` / `STAFF`):** `AuthFilter` chặn `STAFF` truy cập `/manager/*`.
   - **Chống Brute-Force & Pass-the-Hash:** Sai mật khẩu `5` lần khóa `15 phút` (`khoa_den_luc`); `AuthUtil.matchesPassword` từ chối chuỗi hash gửi trực tiếp; che mật khẩu `"********"` trong `NHAT_KY_HE_THONG`.
   - **Khóa cứng `sepay.bypass = false`:** `AppConfig.isSepayBypassAllowed()` luôn trả `false` khi vận hành thực tế.
   - **Cổng & Firewall:** Tomcat chạy nội bộ port `8080`, UFW chặn `8080` từ Internet, Nginx nhận lưu lượng qua port `80`/`443` (HTTPS Let's Encrypt `certbot --nginx`).

---

## 2. GIÁM SÁT, LOGGING & BẢO TRÌ HỆ THỐNG

* **Quản lý Service Tomcat & Nginx trên Ubuntu:**
  ```bash
  sudo systemctl status nginx
  sudo systemctl reload nginx
  /opt/tomcat/bin/shutdown.sh && /opt/tomcat/bin/startup.sh
  ```
* **Theo dõi Log & Health Check:**
  * Tomcat application log: `tail -f /opt/tomcat/logs/catalina.out`
  * Nginx access/error log: `tail -f /var/log/nginx/error.log`
  * Health check tự động: gọi `curl -i http://<IP_VPS>/health` (trả HTTP `200` khi DB `CONNECTED`, HTTP `503` khi DB lỗi/mất kết nối).
* **Nhật ký nghiệp vụ trong ứng dụng (`NHAT_KY_HE_THONG`):**
  * Toàn bộ thao tác quản trị & POS của nhân viên được ghi vết JSON (`Append-Only / Read-Only`) và tra cứu tại `/manager/audit-logs`.
* **Sao lưu cơ sở dữ liệu (Backup định kỳ):**
  * Lập cron chạy `sqlcmd` sao lưu SQL Server database `polycoffee` hàng ngày ra `.bak` trong `/var/backups/polycoffee/` kết hợp sao lưu thư mục ảnh `/var/polycoffee_images/`.

---

## 3. ĐỐI CHIẾU TIÊU CHÍ & ĐÓNG GÓI BÀN GIAO ASSIGNMENT (`Y1`–`Y4`, `N1`–`N4`)

| Hạng mục | Mô tả chuẩn theo `Assignment.pdf` | Trạng thái & Minh chứng thực tế trong gói Lab 8 |
| :--- | :--- | :--- |
| **`Y1`** | Đăng nhập / Đăng xuất | ✅ `AuthServlet` (`/dang-nhap`, `/dang-xuat`), khóa 15 phút sau 5 lần sai, đổi/quên mật khẩu OTP 6 số. |
| **`Y2`** | Phân quyền người dùng (ít nhất 2 role) | ✅ 2 Role nội bộ chuẩn **`ADMIN`** & **`STAFF`** qua `AuthFilter` (`403`) + kênh `KHACH_HANG`. |
| **`Y3`** | CRUD tối thiểu 3 thực thể chính | ✅ CRUD đầy đủ > 7 thực thể (`DanhMuc`, `SanPham`, `KichCoSanPham`, `Topping`, `NhanVien`, `KhachHang`, `KhuyenMai`, `DonHang`, `PhienCaLamViec`). |
| **`Y4`** | Validate dữ liệu phía Client và Server | ✅ HTML5/JS phía Client + kiểm tra chặt tại tầng `Service` (`ServiceResult`) & DAO. |
| **`N1`** | Mã nguồn dự án | ✅ [`0_Full_Code_Lab8/`](file:///c:/JAV102/Lab8/0_Full_Code_Lab8) (`75` file Java main + `18` file Java test + `43` JSP + `pom.xml`). |
| **`N2`** | CSDL dạng script có dữ liệu | ✅ [`sql/PolyCoffee_DB.sql`](file:///c:/JAV102/Lab8/0_Full_Code_Lab8/sql/PolyCoffee_DB.sql) (`13` bảng, `7` Index, `2` SP, Seed Data). |
| **`N3`** | File nén (zip/war) thư mục Publish | ✅ [`Lab8/CODEJAV102.war`](file:///c:/JAV102/Lab8/CODEJAV102.war) đóng gói sạch bởi `deploy/build-war-and-publish.ps1`. |
| **`N4`** | Tài liệu hướng dẫn cài đặt & triển khai | ✅ [`Lab8/BAO_CAO_LAB8.docx`](file:///c:/JAV102/Lab8/BAO_CAO_LAB8.docx), [`README.md`](file:///c:/JAV102/Lab8/0_Full_Code_Lab8/README.md) & `docs/lab8/*`. |
