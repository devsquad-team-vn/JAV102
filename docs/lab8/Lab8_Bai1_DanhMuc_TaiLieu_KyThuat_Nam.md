# LAB 8 — BÀI 1: PHÂN TÍCH VÀ LẬP DANH MỤC TÀI LIỆU KỸ THUẬT DỰ ÁN POLYCOFFEE

> **Người thực hiện:** Nam *(Nhóm PolyCoffee - JAV102)*  
> **Căn cứ:** `Lab8.pdf` (Bài 1) & `Slide 8 - Tài liệu và triển khai dự án`

---

## 1. ĐỐI TƯỢNG ĐỌC TÀI LIỆU KỸ THUẬT

Tài liệu kỹ thuật dự án **PolyCoffee (`CODEJAV102`)** phục vụ 4 nhóm đối tượng xuyên suốt vòng đời phần mềm:

1. **Lập trình viên mới hoặc thành viên tiếp nhận bảo trì (Developers):**
   - Hiểu nhanh kiến trúc MVC 6 tầng, luồng bắt buộc **`Client -> Filter -> Servlet -> Service -> DAO -> SQL Server -> Client`**.
   - Nắm rõ cách tổ chức package (`entity`, `dto`, `dao`, `service`, `servlet`, `filter`, `util`, `websocket`, `src/test/java`, `webapp/views`), quy ước đặt tên theo `RULES.md` và tiếp tục phát triển tính năng mà không phụ thuộc vào người viết cũ.
2. **Người triển khai và vận hành hệ thống (Deployers / SysAdmin):**
   - Biết yêu cầu phần mềm (JDK 21, Tomcat 10.1+, SQL Server, Nginx), biến môi trường (`AppConfig` / `EnvConfigUtil`), cách build `.war` sạch, cấu hình Reverse Proxy (HTTP + WebSocket) và giám sát `/health`.
   - Xử lý sự cố qua log Tomcat (`catalina.out`), Nginx và `NHAT_KY_HE_THONG`.
3. **Kiểm thử viên (Testers / QA):**
   - Hiểu đúng luồng nghiệp vụ, phân quyền chuẩn **2 Role (`ADMIN` vs `STAFF`)**, bộ 25 Test Case chuẩn `TC_<MODULE>_<02d>` và endpoint `/health` kiểm tra trạng thái hệ thống.
4. **Giảng viên hướng dẫn / Hội đồng nghiệm thu:**
   - Đánh giá tính hoàn chỉnh, khả năng kế thừa, chất lượng kỹ thuật, tiêu chí `Y1`–`Y4` và sản phẩm bàn giao `N1`–`N4`.

---

## 2. DANH MỤC CÁC LOẠI TÀI LIỆU KỸ THUẬT VÀ MỤC TIÊU

| STT | Loại tài liệu kỹ thuật | Vị trí trong dự án | Mục tiêu cốt lõi |
| :-: | :--- | :--- | :--- |
| **1** | **Tài liệu Tổng quan hệ thống** | `README.md`, `Lab8_Bai2_GioiThieu_Va_KienTruc_HeThong_Kiet.md`, `docs/YEU_CAU_KHACH_HANG.docx` | Giúp người đọc hình dung mục tiêu nghiệp vụ, phạm vi chức năng chính/ngoài phạm vi, các vai trò người dùng (`ADMIN`, `STAFF`, `Khách hàng`) và luồng hoạt động tổng quát của PolyCoffee. |
| **2** | **Tài liệu Kiến trúc & CSDL** | `Lab8_Bai2_GioiThieu_Va_KienTruc_HeThong_Kiet.md`, `Lab1/`, `Lab2/`, `sql/PolyCoffee_DB.sql` | Trình bày mô hình Client–Server, kiến trúc Java Servlet MVC 6 tầng + WebSocket, sơ đồ Use Case, ERD `13` bảng (`145` cột, `14` FK, `7` Index), `2` Stored Procedures và nguyên tắc phân tách trách nhiệm. |
| **3** | **Tài liệu Công nghệ & Cấu trúc Source Code** | `Lab8_Bai3_CongNghe_Va_CauTruc_SourceCode_Quang.md`, `pom.xml`, `RULES.md` | Liệt kê stack công nghệ (JDK 21, Jakarta EE 10, WebSocket 2.1, Tomcat 10.1, SQL Server JDBC, Lombok, JSTL, Chart.js, Jakarta Mail), cấu trúc mã nguồn (`75` main Java, `19` test Java, `43` JSP) và quy ước lập trình của nhóm. |
| **4** | **Tài liệu Cài đặt & Triển khai** | `Lab8_Bai4_HuongDan_CaiDat_Local_Va_VPS_Khoa.md`, `deploy/deploy-vps-ubuntu.sh`, `deploy/nginx-polycoffee.conf` | Hướng dẫn chi tiết từng bước cài đặt môi trường Local (IntelliJ + SQL Server + Tomcat) và triển khai file `CODEJAV102.war` lên VPS Ubuntu kết hợp Nginx Reverse Proxy hỗ trợ HTTP & WebSocket. |
| **5** | **Tài liệu Vận hành, Bảo mật & Bảo trì** | `Lab8_Bai5_VanHanh_BaoMat_Va_BaoTri_Quy.md`, `EnvConfigUtil.java`, `AppConfig.java`, `HealthCheckServlet.java` | Hướng dẫn cấu hình biến môi trường (không hard-code thông tin nhạy cảm vào Git/WAR), quản lý service Tomcat/Nginx, giám sát endpoint `/health` (`200`/`503`), theo dõi log, backup SQL Server và bàn giao `N1`–`N4`. |
