# LAB 7 — BÀI 4: THỰC HIỆN KIỂM THỬ, GHI NHẬN LỖI (BUG REPORT) VÀ VÒNG ĐỜI LỖI

> **Người thực hiện:** Quý *(Nhóm PolyCoffee - JAV102)*  
> **Đối tượng kiểm thử:** Hệ thống PolyCoffee phiên bản tổng hợp Lab 4–6 (`73` file Java main, `18` file Java test, `43` JSP)

---

## 1. TỔNG HỢP KẾT QUẢ THỰC THI KIỂM THỬ (TEST EXECUTION SUMMARY)

* **Tổng số Test Case thiết kế:** `25` Test Case chuẩn `TC_<MODULE>_<02d>` (`13` Test Case hệ thống/Voucher/Ca/Thống kê + `12` Test Case Tạo & xử lý hóa đơn) khớp 1-1 với `TEST_CASES_LAB7.csv` và `5` bộ kiểm thử tự động trong gói `com.polycoffee.test.lab7` (`src/test/java`).
* **Kết quả đợt chạy cuối cùng (sau khi fix toàn bộ bug):**
  * **Pass:** `25 / 25` (`100%`)
  * **Fail:** `0`
  * **Blocked:** `0`
* Trong quá trình kiểm thử ban đầu và kiểm thử đa vai trò trước nghiệm thu, nhóm đã phát hiện và khắc phục **8 lỗi thực tế** (`BUG-01` -> `BUG-08`).

---

## 2. DANH SÁCH GHI NHẬN LỖI (BUG REPORT CHI TIẾT)

> *(Đáp ứng yêu cầu tối thiểu 2 lỗi của Lab 7 — ghi nhận đầy đủ 8 Bug chuẩn mã `BUG-<02d>` đã phát hiện & xử lý dứt điểm)*

### BUG-01 — Lỗi xung đột Lombok & Constructor viết tay trên Entity (`COMPILATION_FAIL`)
* **Mô tả lỗi:** Khi biên dịch dự án trên môi trường JDK mới hoặc chạy IntelliJ Build, trình biên dịch báo lỗi `Constructor SanPham(...) is already defined` và `Constructor without parameters is already defined` tại lớp Entity đã gắn `@NoArgsConstructor`, `@AllArgsConstructor` nhưng viết trùng chữ ký thủ công hoặc tắt annotation processor không đồng bộ.
* **Steps to Reproduce:**
  1. Mở lớp Entity (ví dụ `SanPham.java`) đã khai báo annotation `@NoArgsConstructor` và `@AllArgsConstructor` của Lombok.
  2. Khai báo thêm constructor trùng chữ ký hoặc build trên cấu hình annotation processor chưa đồng bộ.
  3. Chạy lệnh biên dịch Maven `mvn clean test-compile`.
* **Actual Result:** Trình biên dịch báo lỗi trùng chữ ký Constructor (`already defined`), không build được dự án.
* **Expected Result:** Dự án biên dịch sạch `0` lỗi với đúng bộ annotation Lombok (`1.18.48`) hoặc tường minh không xung đột.
* **Severity:** **Critical** (Blocker) | **Priority:** **P1**
* **Trạng thái hiện tại:** **Closed** *(Đã rà soát toàn bộ 15 Entity, đồng bộ cấu hình `maven-compiler-plugin` với `lombok 1.18.48` trên JDK 21, xác minh `mvn clean test-compile` exit code `0`).*

### BUG-02 — Lỗi `com.sun.tools.javac.code.TypeTag :: UNKNOWN` khi dùng `javac` JDK 27 với Lombok cũ
* **Mô tả lỗi:** Biên dịch dự án bằng JDK 27 Early Access kèm Lombok phiên bản thấp gây crash Annotation Processor `java.lang.ExceptionInInitializerError`.
* **Steps to Reproduce:**
  1. Cấu hình Project SDK là `javac 27`.
  2. Thực hiện `Rebuild Project` trong IntelliJ IDEA.
* **Actual Result:** Build thất bại với `java.lang.ExceptionInInitializerError: com.sun.tools.javac.code.TypeTag :: UNKNOWN`.
* **Expected Result:** Build dự án thành công `0` errors với phiên bản JDK LTS chuẩn (`JDK 21`) và Lombok tương thích (`1.18.48`).
* **Severity:** **Critical** | **Priority:** **P1**
* **Trạng thái hiện tại:** **Closed** *(Đã chuẩn hóa dùng JDK 21 LTS và nâng `lombok` lên `1.18.48` trong `pom.xml`).*

### BUG-03 — Lỗi gọi `sp_top_5_best_selling_drinks` sai số lượng tham số giữa CSDL bản cũ và DAO
* **Mô tả lỗi:** Khi nâng cấp từ Stored Procedure `sp_top_5_best_selling_drinks` bản cũ (`0` tham số) sang bản mới nhận 2 tham số ngày (`@tu_ngay DATE = NULL, @den_ngay DATE = NULL`), nếu máy thành viên chưa chạy lại script `PolyCoffee_DB.sql` mới nhất, lời gọi `{CALL dbo.sp_top_5_best_selling_drinks(?, ?)}` trong `StatisticDAO` sẽ ném `SQLException` khi mở trang Thống kê.
* **Steps to Reproduce:**
  1. Đăng nhập tài khoản `ADMIN` trên DB giữ bản Stored Procedure 0 tham số.
  2. Truy cập `/manager/statistics`.
* **Actual Result:** SQL Server ném `SQLException: Procedure sp_top_5_best_selling_drinks has no parameters and arguments were supplied`.
* **Expected Result:** Chuẩn hóa `sp_top_5_best_selling_drinks(@tu_ngay, @den_ngay)` trong `sql/PolyCoffee_DB.sql`, đồng thời `StatisticDAO` có cơ chế fallback an toàn sang truy vấn `SELECT TOP 5` tham số hóa nếu gặp DB bản cũ.
* **Severity:** **High** | **Priority:** **P1**
* **Trạng thái hiện tại:** **Closed** *(Đã đồng bộ Stored Procedure 2 tham số trong `sql/PolyCoffee_DB.sql` và giữ cơ chế fallback an toàn trong `StatisticDAO.getTop5BestSellingDrinks`).*

### BUG-04 — Thiếu tên package đầy đủ `com.polycoffee.entity.ChiTietDonHang` trong `DonHangDAO.createWithBillDetails`
* **Mô tả lỗi:** Trong quá trình bổ sung phương thức Lab 6 vào `DonHangDAO.java` mà không chỉnh sửa phần `import` đầu file Lab 3, chữ ký hàm `List<ChiTietDonHang>` gây lỗi biên dịch `cannot find symbol: class ChiTietDonHang`.
* **Steps to Reproduce:**
  1. Chạy `javac` / `mvn test-compile` biên dịch toàn bộ `src/main/java`.
* **Actual Result:** Lỗi tại `DonHangDAO.java`: `cannot find symbol: class ChiTietDonHang`.
* **Expected Result:** Biên dịch sạch `0` lỗi toàn bộ `73` file Java main + `18` file Java test.
* **Severity:** **High** | **Priority:** **P1**
* **Trạng thái hiện tại:** **Closed** *(Đã sửa thành `com.polycoffee.entity.ChiTietDonHang`, xác nhận `mvn clean test-compile` exit `0`).*

### BUG-05 — Vi phạm `CHECK` constraint cột `nguon_nhan` bảng `VI_VOUCHER_KHACH_HANG` khi lưu Voucher miễn phí
* **Mô tả lỗi:** Trong SQL `PolyCoffee_DB.sql`, cột `nguon_nhan` của bảng `VI_VOUCHER_KHACH_HANG` kiểm tra giá trị hợp lệ qua ràng buộc `CHECK (nguon_nhan IN ('COLLECT', 'REDEEM_POINTS', 'TIER_REWARD'))`. Nếu truyền giá trị lạ như `'PROMO_CAMPAIGN'` sẽ gây lỗi `INSERT` trên SQL Server.
* **Steps to Reproduce:**
  1. Vào `/khach-hang/vi-voucher`, đăng nhập khách hàng.
  2. Chọn lưu/đổi một Voucher có `diemCanDoi = 0`.
* **Actual Result:** SQL Server ném `SQLException: The INSERT statement conflicted with the CHECK constraint`.
* **Expected Result:** Truyền đúng mã nguồn nhận `'COLLECT'` / `'REDEEM_POINTS'` hợp lệ theo `PolyCoffee_DB.sql`, lưu vào ví khách hàng thành công ở trạng thái `'UNUSED'`.
* **Severity:** **Medium** | **Priority:** **P2**
* **Trạng thái hiện tại:** **Closed** *(Đã chuẩn hóa trong `ClientVoucherService` / `ClientOrderServlet`).*

### BUG-06 — Race condition cộng tiền két ca & thu thập Voucher trùng khi nhiều luồng gửi đồng thời (`CONCURRENCY`)
* **Mô tả lỗi:** Khi nhiều thu ngân cùng nhấn thanh toán `CASH` trên một ca `OPEN` hoặc khách hàng gửi nhiều request đổi/lưu cùng một Voucher đồng thời, logic đọc-tính-ghi cũ có thể gây mất cập nhật (`lost update`) tiền két ca hoặc vượt quá `gioi_han_moi_khach`.
* **Steps to Reproduce:**
  1. Gửi đồng thời 5 request checkout tiền mặt `25.000đ` trên cùng `idCaLam`.
  2. Gửi đồng thời 5 request `/khach-hang/doi-voucher` cho cùng `idKhachHang` & `idKhuyenMai`.
* **Actual Result:** Tiền két ca có thể cộng thiếu so với `+125.000đ`; khách hàng có thể lưu vượt giới hạn lượt cho phép.
* **Expected Result:** Két tiền ca tăng chính xác `+125.000đ` qua cập nhật atomic SQL (`tong_tien_mat_ht = ISNULL(tong_tien_mat_ht, 0) + ?`); số bản ghi lưu mới tuân thủ đúng `gioi_han_moi_khach` và trừ điểm atomic.
* **Severity:** **Critical** | **Priority:** **P1**
* **Trạng thái hiện tại:** **Closed** *(Đã áp dụng `PhienCaLamViecDAO.addCashTotal` atomic SQL, `KhachHangDAO.deductAvailablePointsAtomic` và khóa `REDEEM_LOCKS` theo `custId` trong `ClientVoucherService`).*

### BUG-07 — Kiểm soát truy cập IDOR theo SĐT, tài khoản bị khóa & chuyển trạng thái đơn hàng (`SECURITY`)
* **Mô tả lỗi:** Cần chặn triệt để trường hợp truyền tham số SĐT để xem ví/lịch sử đơn của người khác (IDOR), ngăn người dùng đã bị khóa phiên vẫn thực hiện POST thay đổi dữ liệu, và chặn nhảy trạng thái đơn không hợp lệ (ví dụ hủy ngược đơn `COMPLETED` từ kênh khách hàng).
* **Steps to Reproduce:**
  1. Gửi request tới `/khach-hang/vi-voucher` hoặc `/khach-hang/don-hang` kèm SĐT khách khác khi chưa đăng nhập đúng phiên.
  2. Gửi POST hủy đơn từ kênh khách hàng khi đơn đã `COMPLETED`.
* **Actual Result:** Có nguy cơ lộ thông tin ví/lịch sử đơn nếu không kiểm tra ownership session hoặc chuyển sai vòng đời đơn hàng.
* **Expected Result:** Chỉ chủ sở hữu hợp lệ trong session mới được xem/hủy/đánh giá đơn; từ chối chuyển trạng thái đơn không hợp lệ.
* **Severity:** **High** | **Priority:** **P1**
* **Trạng thái hiện tại:** **Closed** *(Đã xác thực ownership qua session trong `ClientAccountService` / `ClientOrderHistoryService` & `AuthFilter`).*

### BUG-08 — Ví Voucher hiển thị tách rời thẻ trùng nhau & vẫn hiện mã đã lưu trong Kho Voucher (`UX/UI`)
* **Mô tả lỗi:** Khi khách hàng sở hữu nhiều mã giống nhau (ví dụ `BAC15K` x2 `UNUSED`), tab `Ví của tôi` hiển thị tách làm 2 thẻ rời; đồng thời `Kho Voucher & Đổi điểm` và trang chủ vẫn hiện mã đã lưu khiến khách bấm lưu lại bị báo lỗi `Bạn đã thu thập tối đa lượt cho phép của mã này`.
* **Steps to Reproduce:**
  1. Đăng nhập tài khoản thành viên `0912345678` (`KH001`) đang có `BAC15K` (x2) và `VANG30K` (x1).
  2. Mở `/khach-hang/vi-voucher` kiểm tra Tab 1 (`Ví của tôi`) và Tab 2 (`Kho Voucher & Đổi điểm`).
* **Actual Result:** Tab 1 hiện 2 thẻ `BAC15K` riêng biệt; Tab 2 vẫn hiện `BAC15K` và `VANG30K`.
* **Expected Result:** Tab 1 gom các voucher giống nhau thành **1 thẻ xếp chồng** có icon số lượng (`×2`); Tab 2 & `/trang-chu` tự động ẩn các mã khách đã lưu hoặc hết lượt thu thập.
* **Severity:** **Medium** | **Priority:** **P2**
* **Trạng thái hiện tại:** **Closed** *(Đã gộp `WalletVoucherGroup` + `.voucher-stack-wrap` trong `ClientVoucherService.java`, `HomeServlet.java`, `wallet.jsp`, `portal.css`, `checkout.jsp`).*

---

## 3. MÔ TẢ VÒNG ĐỜI CỦA LỖI (BUG LIFE CYCLE)

Dựa theo chuẩn quy trình kiểm thử **Slide 7 (Trang 39)**, mọi lỗi phát hiện trong dự án PolyCoffee đi qua các trạng thái sau từ lúc phát hiện đến khi đóng:

```text
[Phát hiện lỗi] ──> NEW ──> (Xác nhận lỗi) ──> IN PROGRESS ──> FIXED ──> RETEST
                                                                           │
                       ┌─────────────── (Vẫn còn lỗi / Failed) ────────────┤
                       ▼                                                   │ (Đạt / Passed)
                    REOPEN ──────────────────────────────────────────>  CLOSED
```

1. **New (Mới ghi nhận):** Tester (Quý / Kiệt) phát hiện sai lệch giữa `Actual Result` và `Expected Result`, lập Bug Report đầy đủ mô tả, bước tái hiện (`Steps to Reproduce`), mức độ nghiêm trọng (`Severity`) và giao cho Dev phụ trách phân hệ đó.
2. **In Progress (Đang xử lý):** Developer tiếp nhận lỗi, phân tích nguyên nhân gốc rễ (Debug mã nguồn/SQL) và tiến hành chỉnh sửa code *(nếu lỗi không hợp lệ hoặc ngoài phạm vi có thể đánh dấu `Rejected` / `Deferred` sau khi Test Lead duyệt)*.
3. **Fixed (Đã sửa):** Developer hoàn tất bản vá, chạy kiểm tra sơ bộ không còn lỗi biên dịch/runtime cục bộ và cập nhật trạng thái sang `Fixed`.
4. **Retest (Kiểm thử lại):** Tester thực hiện chạy lại đúng Test Case đã gây ra lỗi trước đó trên bản build mới nhất, kết hợp **Regression Testing** trên các mô-đun liên quan.
   - Nếu vẫn sai -> chuyển lại **`Reopen`** và trả về Developer.
   - Nếu kết quả thực tế khớp 100% `Expected Result` và không phát sinh lỗi mới -> chuyển sang bước cuối.
5. **Closed (Đóng lỗi):** Tester xác nhận bản sửa đạt tiêu chuẩn nghiệm thu, cập nhật trạng thái Test Case sang **PASS** và đóng Bug Report.
