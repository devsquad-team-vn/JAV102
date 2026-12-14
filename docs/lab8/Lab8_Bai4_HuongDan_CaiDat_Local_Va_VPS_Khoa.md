# LAB 8 — BÀI 4: HƯỚNG DẪN CÀI ĐẶT TRÊN MÁY LOCAL VÀ TRIỂN KHAI LÊN VPS/SERVER

> **Người thực hiện:** Khoa *(Nhóm PolyCoffee - JAV102)*  
> **Script đính kèm:** [`deploy/deploy-vps-ubuntu.sh`](file:///c:/JAV102/Lab8/0_Full_Code_Lab8/deploy/deploy-vps-ubuntu.sh) · [`deploy/nginx-polycoffee.conf`](file:///c:/JAV102/Lab8/0_Full_Code_Lab8/deploy/nginx-polycoffee.conf)

---

## PHẦN 1: CÀI ĐẶT VÀ CHẠY PROJECT TRÊN MÁY LOCAL

### 1.1. Yêu cầu phần mềm
* **Java Development Kit:** `JDK 21 LTS` (`21.0.12`)
* **IDE:** `IntelliJ IDEA` (đã bật plugin Lombok Annotation Processing)
* **Application Server:** `Apache Tomcat 10.1.x` *(lưu ý dùng Tomcat 10.1+ hỗ trợ `jakarta.servlet.*` & Jakarta WebSocket, không dùng Tomcat 9)*
* **Database Server:** `Microsoft SQL Server 2019 / 2022` + SQL Server Management Studio (SSMS)
* **Build tool:** Apache Maven `3.9+` (hoặc chạy script `deploy/build-war-and-publish.ps1`)

### 1.2. Các bước cấu hình & chạy Local
1. **Khởi tạo Cơ sở dữ liệu SQL Server:**
   - Bật giao thức TCP/IP (cổng `1433`) trong *SQL Server Configuration Manager* và kích hoạt chế độ đăng nhập *SQL Server and Windows Authentication mode*.
   - Mở SSMS, thực thi toàn bộ file [`sql/PolyCoffee_DB.sql`](file:///c:/JAV102/Lab8/0_Full_Code_Lab8/sql/PolyCoffee_DB.sql) để tạo database `polycoffee`, `13` bảng, `7` Index, dữ liệu mẫu và `2` Stored Procedures (`sp_revenue_by_day`, `sp_top_5_best_selling_drinks`).
2. **Import mã nguồn & cấu hình bảo mật cục bộ:**
   - Mở thư mục dự án trong IntelliJ IDEA, chọn `Load Maven Project` để tải toàn bộ thư viện trong `pom.xml`.
   - Bật **Enable annotation processing** trong `Settings -> Build, Execution, Deployment -> Compiler -> Annotation Processors` và chọn Project SDK = **JDK 21**.
   - Sao chép `src/main/resources/application-local.properties.example` thành `src/main/resources/application-local.properties` (hoặc đặt tại `C:/polycoffee_config/application-local.properties`) rồi điền `db.url`, `db.user`, `db.password`, `email.*`, `sepay.*`, `upload.dir` (`C:/polycoffee_images`). File `application-local.properties` đã được `.gitignore` chặn commit và script build WAR tự động loại trừ.
3. **Cấu hình Tomcat & Khởi chạy:**
   - Trong IntelliJ: `Run -> Edit Configurations -> + -> Tomcat Server -> Local` trỏ tới thư mục Tomcat 10.1, tab **Deployment** chọn `CODEJAV102:war exploded` với Application Context `/CODEJAV102`.
   - Bấm **Run** khởi động server.

### 1.3. Cách kiểm tra ứng dụng chạy thành công
1. Mở trình duyệt truy cập `http://localhost:8080/CODEJAV102/health` -> Trả về HTTP `200` và JSON `"status":"UP"`, `"database":"CONNECTED"`.
2. Truy cập `http://localhost:8080/CODEJAV102/trang-chu` -> Hiển thị giao diện Trang chủ + danh mục/đồ uống nổi bật.
3. Đăng nhập với tài khoản quản lý mẫu trong `PolyCoffee_DB.sql` (`admin@polycoffee.vn`) để vào đầy đủ tính năng `/manager/*` và `/employee/pos`.

---

## PHẦN 2: TRIỂN KHAI ỨNG DỤNG LÊN VPS LINUX (UBUNTU 20.04 / 22.04 LTS)

### 2.1. Chuẩn bị hạ tầng & đóng gói WAR
* **Cấu hình VPS khuyến nghị:** Ubuntu 20.04/22.04 LTS, RAM tối thiểu `1GB` (khuyến nghị `2GB+`), mở SSH port `22`, HTTP `80`, HTTPS `443`.
* **Đóng gói file WAR sạch tại máy local:** Chạy `deploy/build-war-and-publish.ps1` để biên dịch Java 21 và tạo `CODEJAV102.war` (tự động loại trừ `application-local.properties` và `PolyCoffee_DB.sql` khỏi gói WAR).

### 2.2. Các bước cài đặt & triển khai trên VPS
1. **Kết nối SSH vào VPS:**
   ```bash
   ssh username@ip_vps
   ```
2. **Cài đặt JDK 21, Tomcat 10.1, tạo thư mục upload & cấu hình biến môi trường:**
   - Upload `CODEJAV102.war` và thư mục `deploy/` lên VPS (qua `scp` hoặc `git clone`).
   - Chạy script tự động [`deploy/deploy-vps-ubuntu.sh`](file:///c:/JAV102/Lab8/0_Full_Code_Lab8/deploy/deploy-vps-ubuntu.sh):
     ```bash
     chmod +x deploy/deploy-vps-ubuntu.sh
     ./deploy/deploy-vps-ubuntu.sh
     ```
   - Mở `/opt/tomcat/bin/setenv.sh` và điền thông tin thực tế (`POLYCOFFEE_DB_URL`, `POLYCOFFEE_DB_USER`, `POLYCOFFEE_DB_PASSWORD`, `POLYCOFFEE_SMTP_USER`, `POLYCOFFEE_SMTP_PASS`, `POLYCOFFEE_SEPAY_TOKEN`, `UPLOAD_DIR="/var/polycoffee_images"`).
   - Cài SQL Server trên Ubuntu (`mssql-server`, `mssql-conf setup`), nạp `sql/PolyCoffee_DB.sql` qua `sqlcmd`.
3. **Cấu hình Nginx Reverse Proxy (HTTP + WebSocket) (`/etc/nginx/sites-available/polycoffee`):**
   - Dùng sẵn file [`deploy/nginx-polycoffee.conf`](file:///c:/JAV102/Lab8/0_Full_Code_Lab8/deploy/nginx-polycoffee.conf) chuyển tiếp `/` và `/ws/` (`Upgrade` + `Connection` header cho Jakarta WebSocket) tới `http://localhost:8080/CODEJAV102/`.
   - Kích hoạt và reload:
     ```bash
     sudo ln -sf /etc/nginx/sites-available/polycoffee /etc/nginx/sites-enabled/polycoffee
     sudo nginx -t
     sudo systemctl reload nginx
     ```
4. **Kiểm tra sau triển khai:**
   - Truy cập `http://<IP_VPS>/health` (HTTP `200`, `"status":"UP"`, `"database":"CONNECTED"`) và `http://<IP_VPS>/trang-chu`.
   - Kiểm tra Tomcat log tại `/opt/tomcat/logs/catalina.out` bảo đảm không có exception kết nối DB.
