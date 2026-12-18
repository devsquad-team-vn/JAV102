package com.polycoffee.service.client;

import com.polycoffee.dao.DonHangDAO;
import com.polycoffee.dao.KhachHangDAO;
import com.polycoffee.dao.ViVoucherKhachHangDAO;
import com.polycoffee.entity.DonHang;
import com.polycoffee.entity.KhachHang;
import com.polycoffee.util.AuthUtil;
import com.polycoffee.util.CodeGeneratorUtil;
import com.polycoffee.util.DateUtil;
import com.polycoffee.util.FileUtil;
import com.polycoffee.util.MailUtil;
import com.polycoffee.util.ParamUtil;
import com.polycoffee.util.PasswordResetTokenUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import java.io.IOException;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

/**
 * Service quan ly Tai khoan Khach hang: Dang nhap, Dang ky, Kich hoat PIN 80mm, Ho so, Avatar & Quen MK OTP.
 * @author Nam (Nhóm PolyCoffee - JAV102)
 */
public class ClientAccountService {

    private final KhachHangDAO khachHangDAO = new KhachHangDAO();
    private final DonHangDAO donHangDAO = new DonHangDAO();
    private final ViVoucherKhachHangDAO viDAO = new ViVoucherKhachHangDAO();
    private final ClientCartService cartService;

    public ClientAccountService(ClientCartService cartService) {
        this.cartService = cartService;
    }

    public void activateByPin(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String step = ParamUtil.getString(req, "step");
        if ("confirm_otp".equalsIgnoreCase(step)) {
            confirmPinActivationOtp(req, resp);
            return;
        }
        requestPinActivationOtp(req, resp);
    }

    private void requestPinActivationOtp(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String phone = ParamUtil.getString(req, "soDienThoai");
        String pin = ParamUtil.getString(req, "maPinKichHoat");
        String email = ParamUtil.getString(req, "email");
        String cleanPhone = phone != null ? phone.trim() : "";
        String cleanPin = pin != null ? pin.trim() : "";
        String cleanEmail = email != null ? email.trim() : "";

        KhachHang kh = !cleanPhone.isEmpty() ? khachHangDAO.findBySoDienThoai(cleanPhone) : null;
        if (kh == null) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/kich-hoat-tai-khoan?msg=pin_notfound");
            return;
        }
        if (Boolean.TRUE.equals(kh.getDaKichHoat())
                || (kh.getMatKhauBam() != null && !kh.getMatKhauBam().isBlank())) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/kich-hoat-tai-khoan?soDienThoai=" + cleanPhone + "&msg=already_activated");
            return;
        }
        if (cleanEmail.isEmpty() && kh.getEmail() != null && !kh.getEmail().isBlank()) {
            cleanEmail = kh.getEmail().trim();
        }
        Date now = new Date();
        if (kh.getKhoaDenLuc() != null && kh.getKhoaDenLuc().after(now)) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/kich-hoat-tai-khoan?soDienThoai=" + cleanPhone + "&msg=pin_locked");
            return;
        }
        if (cleanPin.isEmpty() || kh.getMaPinKichHoat() == null || !kh.getMaPinKichHoat().equalsIgnoreCase(cleanPin)) {
            int fails = (kh.getSoLanSaiMk() != null ? kh.getSoLanSaiMk() : 0) + 1;
            kh.setSoLanSaiMk(fails);
            if (fails >= 5) {
                kh.setKhoaDenLuc(new Date(System.currentTimeMillis() + 15L * 60 * 1000));
            }
            khachHangDAO.update(kh);
            resp.sendRedirect(req.getContextPath() + "/khach-hang/kich-hoat-tai-khoan?soDienThoai=" + cleanPhone + "&msg=pin_wrong");
            return;
        }
        if (!cleanEmail.matches("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$")) {
            req.setAttribute("prefillPhone", cleanPhone);
            req.setAttribute("prefillPin", cleanPin);
            req.setAttribute("prefillEmail", cleanEmail);
            req.setAttribute("error", "Địa chỉ Gmail/Email không đúng định dạng. Vui lòng kiểm tra lại!");
            req.getRequestDispatcher("/views/auth/activate.jsp").forward(req, resp);
            return;
        }
        List<KhachHang> emailDup = khachHangDAO.findBySql(
                "SELECT * FROM dbo.KHACH_HANG WHERE LOWER(email) = LOWER(?) AND id_khach_hang <> ?",
                cleanEmail, kh.getIdKhachHang());
        if (!emailDup.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/kich-hoat-tai-khoan?soDienThoai=" + cleanPhone + "&msg=pin_email_exists");
            return;
        }

        if ((kh.getSoLanSaiMk() != null && kh.getSoLanSaiMk() > 0) || kh.getKhoaDenLuc() != null) {
            kh.setSoLanSaiMk(0);
            kh.setKhoaDenLuc(null);
            khachHangDAO.update(kh);
        }

        String otp = PasswordResetTokenUtil.createOtp("ACTIVATE", kh.getIdKhachHang(), cleanEmail);
        boolean sent = MailUtil.sendActivationOtpEmail(cleanEmail, kh.getHoTen(), otp);
        if (!sent) {
            req.setAttribute("prefillPhone", cleanPhone);
            req.setAttribute("prefillPin", cleanPin);
            req.setAttribute("prefillEmail", cleanEmail);
            req.setAttribute("error", "Không thể gửi mã OTP tới Gmail lúc này. Vui lòng kiểm tra cấu hình Gmail SMTP hoặc kết nối mạng và thử lại!");
            req.getRequestDispatcher("/views/auth/activate.jsp").forward(req, resp);
            return;
        }

        HttpSession session = req.getSession(true);
        session.setAttribute("ACTIVATE_PENDING_CUST_ID", kh.getIdKhachHang());
        session.setAttribute("ACTIVATE_PENDING_PHONE", cleanPhone);
        session.setAttribute("ACTIVATE_PENDING_EMAIL", cleanEmail);

        req.setAttribute("otpStep", true);
        req.setAttribute("prefillPhone", cleanPhone);
        req.setAttribute("prefillEmail", cleanEmail);
        req.setAttribute("customerName", kh.getHoTen());
        req.setAttribute("message", "Mã PIN hợp lệ! Đã gửi mã OTP 6 số (hiệu lực 15 phút) tới Gmail " + cleanEmail
                + ". Vui lòng kiểm tra hộp thư và nhập mã OTP để hoàn tất kích hoạt.");
        req.getRequestDispatcher("/views/auth/activate.jsp").forward(req, resp);
    }

    private void confirmPinActivationOtp(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        Integer pendingCustId = (session != null && session.getAttribute("ACTIVATE_PENDING_CUST_ID") instanceof Integer)
                ? (Integer) session.getAttribute("ACTIVATE_PENDING_CUST_ID") : null;
        String pendingPhone = session != null && session.getAttribute("ACTIVATE_PENDING_PHONE") instanceof String
                ? (String) session.getAttribute("ACTIVATE_PENDING_PHONE") : null;
        String pendingEmail = session != null && session.getAttribute("ACTIVATE_PENDING_EMAIL") instanceof String
                ? (String) session.getAttribute("ACTIVATE_PENDING_EMAIL") : null;

        if (pendingCustId == null || pendingPhone == null || pendingEmail == null) {
            req.setAttribute("error", "Phiên xác thực kích hoạt đã hết hạn. Vui lòng nhập lại SĐT, Mã PIN hóa đơn và Gmail để nhận OTP mới!");
            req.getRequestDispatcher("/views/auth/activate.jsp").forward(req, resp);
            return;
        }

        String otpCode = ParamUtil.getString(req, "otpCode");
        String newPass = ParamUtil.getString(req, "matKhau");
        String confirmPass = ParamUtil.getString(req, "xacNhanMatKhau");
        String cleanOtp = otpCode != null ? otpCode.trim() : "";

        if (newPass == null || newPass.length() < 6
                || (confirmPass != null && !confirmPass.isEmpty() && !newPass.equals(confirmPass))) {
            req.setAttribute("otpStep", true);
            req.setAttribute("prefillPhone", pendingPhone);
            req.setAttribute("prefillEmail", pendingEmail);
            req.setAttribute("prefillOtp", cleanOtp);
            req.setAttribute("error", "Mật khẩu mới phải từ 6 ký tự trở lên và khớp với phần xác nhận!");
            req.getRequestDispatcher("/views/auth/activate.jsp").forward(req, resp);
            return;
        }

        PasswordResetTokenUtil.OtpCheckResult otpResult = PasswordResetTokenUtil.consumeOtp("ACTIVATE", pendingEmail, cleanOtp);
        if (!otpResult.valid()) {
            if (!otpResult.exhausted()) {
                req.setAttribute("otpStep", true);
                req.setAttribute("prefillPhone", pendingPhone);
                req.setAttribute("prefillEmail", pendingEmail);
            } else {
                session.removeAttribute("ACTIVATE_PENDING_CUST_ID");
                session.removeAttribute("ACTIVATE_PENDING_PHONE");
                session.removeAttribute("ACTIVATE_PENDING_EMAIL");
            }
            req.setAttribute("error", otpResult.errorMessage());
            req.getRequestDispatcher("/views/auth/activate.jsp").forward(req, resp);
            return;
        }

        KhachHang kh = khachHangDAO.findById(otpResult.token().accountId());
        if (kh == null || Boolean.TRUE.equals(kh.getDaKichHoat())
                || (kh.getMatKhauBam() != null && !kh.getMatKhauBam().isBlank())) {
            session.removeAttribute("ACTIVATE_PENDING_CUST_ID");
            session.removeAttribute("ACTIVATE_PENDING_PHONE");
            session.removeAttribute("ACTIVATE_PENDING_EMAIL");
            resp.sendRedirect(req.getContextPath() + "/khach-hang/kich-hoat-tai-khoan?soDienThoai=" + pendingPhone + "&msg=already_activated");
            return;
        }

        List<KhachHang> emailDup = khachHangDAO.findBySql(
                "SELECT * FROM dbo.KHACH_HANG WHERE LOWER(email) = LOWER(?) AND id_khach_hang <> ?",
                pendingEmail, kh.getIdKhachHang());
        if (!emailDup.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/kich-hoat-tai-khoan?soDienThoai=" + pendingPhone + "&msg=pin_email_exists");
            return;
        }

        kh.setEmail(pendingEmail);
        kh.setMatKhauBam(AuthUtil.hashSha256(newPass));
        kh.setDaKichHoat(true);
        kh.setMaPinKichHoat(null);
        kh.setSoLanSaiMk(0);
        kh.setKhoaDenLuc(null);
        khachHangDAO.update(kh);

        session.removeAttribute("ACTIVATE_PENDING_CUST_ID");
        session.removeAttribute("ACTIVATE_PENDING_PHONE");
        session.removeAttribute("ACTIVATE_PENDING_EMAIL");

        req.getSession(true);
        req.changeSessionId();
        cartService.switchCartScopeOnAuthChange(req, resp, kh);
        resp.sendRedirect(req.getContextPath() + "/khach-hang/kich-hoat-tai-khoan?soDienThoai=" + pendingPhone + "&msg=pin_activated");
    }

    public void customerLogin(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String identity = ParamUtil.getString(req, "identity");
        String password = ParamUtil.getString(req, "matKhau");
        if (identity == null || identity.isBlank() || password == null || password.isBlank()) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/dang-nhap?msg=login_failed");
            return;
        }
        List<KhachHang> found = khachHangDAO.findBySql(
                "SELECT * FROM dbo.KHACH_HANG WHERE so_dien_thoai = ? OR LOWER(email) = LOWER(?)",
                identity.trim(), identity.trim());
        if (found.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/dang-nhap?msg=login_failed");
            return;
        }
        KhachHang kh = found.get(0);
        Date now = new Date();
        if (kh.getKhoaDenLuc() != null && kh.getKhoaDenLuc().after(now)) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/dang-nhap?msg=locked");
            return;
        }
        if (Boolean.FALSE.equals(kh.getDaKichHoat()) || Boolean.FALSE.equals(kh.getDangHoatDong())
                || !AuthUtil.matchesPassword(password, kh.getMatKhauBam())) {
            int fails = (kh.getSoLanSaiMk() != null ? kh.getSoLanSaiMk() : 0) + 1;
            kh.setSoLanSaiMk(fails);
            if (fails >= 5) {
                kh.setKhoaDenLuc(new Date(System.currentTimeMillis() + 15L * 60 * 1000));
            }
            khachHangDAO.update(kh);
            resp.sendRedirect(req.getContextPath() + "/khach-hang/dang-nhap?msg=login_failed");
            return;
        }
        if (kh.getMatKhauBam() != null && kh.getMatKhauBam().startsWith("$2a$10$PolyCoffee")) {
            kh.setMatKhauBam(AuthUtil.hashSha256(password));
        }
        kh.setSoLanSaiMk(0);
        kh.setKhoaDenLuc(null);
        khachHangDAO.update(kh);
        req.getSession(true);
        req.changeSessionId();
        cartService.switchCartScopeOnAuthChange(req, resp, kh);
        resp.sendRedirect(req.getContextPath() + "/khach-hang/vi-voucher");
    }

    public void customerRegister(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String hoTen = ParamUtil.getString(req, "hoTen");
        String sdt = ParamUtil.getString(req, "soDienThoai");
        String email = ParamUtil.getString(req, "email");
        String matKhau = ParamUtil.getString(req, "matKhau");
        if (hoTen == null || hoTen.isBlank() || sdt == null || !sdt.matches("^0\\d{9}$")
                || email == null || !email.matches("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$")
                || matKhau == null || matKhau.length() < 6) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/dang-nhap?tab=register&msg=reg_invalid");
            return;
        }
        List<KhachHang> dups = khachHangDAO.findBySql(
                "SELECT * FROM dbo.KHACH_HANG WHERE so_dien_thoai = ? OR LOWER(email) = LOWER(?)",
                sdt.trim(), email.trim());
        if (!dups.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/dang-nhap?tab=register&msg=reg_exists");
            return;
        }
        String maKh = CodeGeneratorUtil.nextCustomerCode();
        khachHangDAO.create(KhachHang.builder()
                .maKhachHang(maKh)
                .soDienThoai(sdt.trim())
                .hoTen(hoTen.trim())
                .email(email.trim())
                .matKhauBam(AuthUtil.hashSha256(matKhau))
                .diemKhaDung(0)
                .tongDiemTichLuy(0)
                .hangThanhVien("Đồng")
                .daKichHoat(true)
                .soLanSaiMk(0)
                .dangHoatDong(true)
                .ngayTao(new Date())
                .build());
        KhachHang created = khachHangDAO.findBySoDienThoai(sdt.trim());
        if (created != null) {
            req.getSession(true);
            req.changeSessionId();
            cartService.switchCartScopeOnAuthChange(req, resp, created);
            resp.sendRedirect(req.getContextPath() + "/khach-hang/ho-so?msg=registered");
            return;
        }
        resp.sendRedirect(req.getContextPath() + "/khach-hang/dang-nhap?msg=registered");
    }

    public void showCustomerProfile(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        if (!(session.getAttribute("customer") instanceof KhachHang)) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/dang-nhap?msg=require_login");
            return;
        }
        KhachHang logged = (KhachHang) session.getAttribute("customer");
        KhachHang kh = khachHangDAO.findById(logged.getIdKhachHang());
        if (kh == null) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/dang-nhap?msg=require_login");
            return;
        }
        session.setAttribute("customer", kh);
        session.setAttribute("clientPhone", kh.getSoDienThoai());

        List<DonHang> orders = donHangDAO.findByCustomerId(kh.getIdKhachHang());
        int totalOrders = orders.size();
        int completedOrders = 0;
        long totalSpent = 0L;
        for (DonHang dh : orders) {
            boolean isPaid = "PAID".equals(dh.getTrangThaiTt());
            boolean isCancelled = DonHangDAO.STATUS_CANCEL.equals(dh.getTrangThaiDon());
            if (isPaid || DonHangDAO.STATUS_FINISH.equals(dh.getTrangThaiDon())) {
                completedOrders++;
            }
            if (isPaid && !isCancelled && dh.getTongThanhToan() != null) {
                totalSpent += dh.getTongThanhToan();
            }
        }
        int unusedVoucherCount = viDAO.findBySql(
                "SELECT * FROM dbo.VI_VOUCHER_KHACH_HANG WHERE id_khach_hang = ? AND trang_thai = 'UNUSED'",
                kh.getIdKhachHang()).size();

        int totalPts = kh.getTongDiemTichLuy() != null ? kh.getTongDiemTichLuy() : 0;
        String nextTierName = "Đã đạt hạng cao nhất";
        int nextTierTarget = 1000;
        int tierProgressPct = 100;
        if (totalPts < 100) {
            nextTierName = "Bạc (100 điểm)";
            nextTierTarget = 100;
            tierProgressPct = Math.min(100, totalPts);
        } else if (totalPts < 400) {
            nextTierName = "Vàng (400 điểm)";
            nextTierTarget = 400;
            tierProgressPct = Math.min(100, (int) Math.round(((double) (totalPts - 100) / 300.0) * 100));
        } else if (totalPts < 1000) {
            nextTierName = "Kim Cương (1.000 điểm)";
            nextTierTarget = 1000;
            tierProgressPct = Math.min(100, (int) Math.round(((double) (totalPts - 400) / 600.0) * 100));
        }

        req.setAttribute("profileCustomer", kh);
        req.setAttribute("totalOrders", totalOrders);
        req.setAttribute("completedOrders", completedOrders);
        req.setAttribute("totalSpent", totalSpent);
        req.setAttribute("unusedVoucherCount", unusedVoucherCount);
        req.setAttribute("nextTierName", nextTierName);
        req.setAttribute("nextTierTarget", nextTierTarget);
        req.setAttribute("tierProgressPct", tierProgressPct);
        req.getRequestDispatcher("/views/client/profile.jsp").forward(req, resp);
    }

    public void updateCustomerProfile(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, ServletException {
        HttpSession session = req.getSession();
        if (!(session.getAttribute("customer") instanceof KhachHang)) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/dang-nhap?msg=require_login");
            return;
        }
        KhachHang logged = (KhachHang) session.getAttribute("customer");
        KhachHang kh = khachHangDAO.findById(logged.getIdKhachHang());
        if (kh == null) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/dang-nhap?msg=require_login");
            return;
        }

        String action = ParamUtil.getString(req, "action");
        if ("change-password".equals(action)) {
            String oldPw = ParamUtil.getString(req, "matKhauCu");
            String newPw = ParamUtil.getString(req, "matKhauMoi");
            String confirmPw = ParamUtil.getString(req, "xacNhanMatKhau");
            if (oldPw == null || !AuthUtil.matchesPassword(oldPw, kh.getMatKhauBam())) {
                resp.sendRedirect(req.getContextPath() + "/khach-hang/ho-so?tab=password&msg=wrong_old_pw");
                return;
            }
            if (newPw == null || newPw.length() < 6 || !newPw.equals(confirmPw)) {
                resp.sendRedirect(req.getContextPath() + "/khach-hang/ho-so?tab=password&msg=invalid_new_pw");
                return;
            }
            kh.setMatKhauBam(AuthUtil.hashSha256(newPw));
            kh.setSoLanSaiMk(0);
            kh.setKhoaDenLuc(null);
            khachHangDAO.update(kh);
            session.setAttribute("customer", kh);
            resp.sendRedirect(req.getContextPath() + "/khach-hang/ho-so?tab=password&msg=pw_changed");
            return;
        }

        String hoTen = ParamUtil.getString(req, "hoTen");
        String sdt = ParamUtil.getString(req, "soDienThoai");
        String email = ParamUtil.getString(req, "email");
        String ngaySinhStr = ParamUtil.getString(req, "ngaySinh");
        String anhDaiDien = ParamUtil.getString(req, "anhDaiDien");

        if (hoTen == null || hoTen.isBlank()
                || sdt == null || !sdt.trim().matches("^0\\d{9}$")
                || email == null || !email.trim().matches("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$")) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/ho-so?msg=invalid_info");
            return;
        }

        List<KhachHang> dups = khachHangDAO.findBySql(
                "SELECT * FROM dbo.KHACH_HANG WHERE (so_dien_thoai = ? OR LOWER(email) = LOWER(?)) AND id_khach_hang <> ?",
                sdt.trim(), email.trim(), kh.getIdKhachHang());
        if (!dups.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/ho-so?msg=dup_info");
            return;
        }

        String oldAvatar = kh.getAnhDaiDien();
        String ct = req.getContentType();
        boolean isMultipart = ct != null && ct.toLowerCase().startsWith("multipart/");
        String newAvatar = null;
        if (isMultipart) {
            Part avatarPart = req.getPart("avatarFile");
            if (avatarPart != null && avatarPart.getSize() > 0) {
                String uploaded = FileUtil.upload(req, "avatarFile");
                if (uploaded == null || uploaded.isBlank()) {
                    resp.sendRedirect(req.getContextPath() + "/khach-hang/ho-so?msg=invalid_avatar");
                    return;
                }
                newAvatar = uploaded;
            }
        }
        if (newAvatar == null && anhDaiDien != null && !anhDaiDien.isBlank()) {
            String trimmedAv = anhDaiDien.trim();
            if ((trimmedAv.startsWith("/assets/avatar/") && !trimmedAv.contains(".."))
                    || trimmedAv.equals(oldAvatar)) {
                newAvatar = trimmedAv;
            }
        }

        Date dob = kh.getNgaySinh();
        if (ngaySinhStr != null && !ngaySinhStr.isBlank()) {
            try {
                LocalDate parsedDob = LocalDate.parse(ngaySinhStr.trim());
                LocalDate minDob = LocalDate.of(1920, 1, 1);
                LocalDate maxDob = LocalDate.now();
                if (parsedDob.isBefore(minDob) || parsedDob.isAfter(maxDob)) {
                    resp.sendRedirect(req.getContextPath() + "/khach-hang/ho-so?msg=invalid_dob");
                    return;
                }
                dob = Date.from(parsedDob.atStartOfDay(ZoneId.systemDefault()).toInstant());
            } catch (Exception ex) {
                resp.sendRedirect(req.getContextPath() + "/khach-hang/ho-so?msg=invalid_dob");
                return;
            }
        }
        kh.setHoTen(hoTen.trim());
        kh.setSoDienThoai(sdt.trim());
        kh.setEmail(email.trim());
        kh.setNgaySinh(dob != null ? dob : kh.getNgaySinh());
        if (newAvatar != null) {
            kh.setAnhDaiDien(newAvatar);
            if (oldAvatar != null && oldAvatar.startsWith("/uploads/") && !oldAvatar.equals(newAvatar)) {
                FileUtil.delete(req, oldAvatar);
            }
        }
        khachHangDAO.update(kh);
        session.setAttribute("customer", kh);
        session.setAttribute("clientPhone", kh.getSoDienThoai());
        resp.sendRedirect(req.getContextPath() + "/khach-hang/ho-so?msg=profile_updated");
    }

    public void handleCustomerForgotPassword(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String sdt = ParamUtil.getString(req, "soDienThoai");
        String email = ParamUtil.getString(req, "email");
        String cleanPhone = sdt != null ? sdt.trim() : "";
        String cleanEmail = email != null ? email.trim() : "";

        List<KhachHang> matched = new ArrayList<>();
        if (!cleanPhone.isEmpty() && !cleanEmail.isEmpty()) {
            matched = khachHangDAO.findBySql(
                    "SELECT * FROM dbo.KHACH_HANG WHERE so_dien_thoai = ? AND LOWER(email) = LOWER(?)",
                    cleanPhone, cleanEmail);
        } else if (!cleanPhone.isEmpty()) {
            matched = khachHangDAO.findBySql("SELECT * FROM dbo.KHACH_HANG WHERE so_dien_thoai = ?", cleanPhone);
        } else if (!cleanEmail.isEmpty()) {
            matched = khachHangDAO.findBySql("SELECT * FROM dbo.KHACH_HANG WHERE LOWER(email) = LOWER(?)", cleanEmail);
        }

        if (matched.isEmpty()) {
            req.setAttribute("error", "Không tìm thấy tài khoản khớp với Số điện thoại và Email đã nhập!");
            req.getRequestDispatcher("/views/auth/customer_forgot_password.jsp").forward(req, resp);
            return;
        }

        KhachHang kh = matched.get(0);
        String targetMail = (kh.getEmail() != null && !kh.getEmail().isBlank()) ? kh.getEmail().trim() : cleanEmail;
        if (targetMail.isBlank()) {
            req.setAttribute("error", "Tài khoản này chưa cập nhật Email nên không thể gửi mã OTP khôi phục. Vui lòng liên hệ quầy POS để xác minh!");
            req.getRequestDispatcher("/views/auth/customer_forgot_password.jsp").forward(req, resp);
            return;
        }

        String otp = PasswordResetTokenUtil.createOtp("CUSTOMER", kh.getIdKhachHang(), targetMail);
        boolean sent = MailUtil.sendPasswordResetOtpEmail(targetMail, kh.getHoTen(), otp);
        if (sent) {
            req.setAttribute("otpStep", true);
            req.setAttribute("prefillEmail", targetMail);
            req.setAttribute("message", "Đã gửi mã OTP 6 số (hiệu lực 15 phút) tới Email " + targetMail + ". Vui lòng kiểm tra hộp thư và nhập mã xác nhận!");
        } else {
            req.setAttribute("error", "Không thể gửi Email OTP khôi phục lúc này. Vui lòng kiểm tra cấu hình Gmail SMTP!");
        }
        req.getRequestDispatcher("/views/auth/customer_forgot_password.jsp").forward(req, resp);
    }

    public void handleCustomerResetPassword(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String email = ParamUtil.getString(req, "email");
        String otpCode = ParamUtil.getString(req, "otpCode");
        String newPw = ParamUtil.getString(req, "matKhauMoi");
        String confirmPw = ParamUtil.getString(req, "xacNhanMatKhau");
        String cleanEmail = email != null ? email.trim() : "";
        String cleanOtp = otpCode != null ? otpCode.trim() : "";

        if (cleanEmail.isEmpty()) {
            req.setAttribute("error", "Vui lòng yêu cầu mã OTP trước khi đặt lại mật khẩu!");
            req.getRequestDispatcher("/views/auth/customer_forgot_password.jsp").forward(req, resp);
            return;
        }
        if (newPw == null || newPw.length() < 6 || !newPw.equals(confirmPw)) {
            req.setAttribute("otpStep", true);
            req.setAttribute("prefillEmail", cleanEmail);
            req.setAttribute("prefillOtp", cleanOtp);
            req.setAttribute("error", "Mật khẩu mới phải từ 6 ký tự và khớp với phần xác nhận!");
            req.getRequestDispatcher("/views/auth/customer_forgot_password.jsp").forward(req, resp);
            return;
        }

        PasswordResetTokenUtil.OtpCheckResult otpResult = PasswordResetTokenUtil.consumeOtp("CUSTOMER", cleanEmail, cleanOtp);
        if (!otpResult.valid()) {
            if (!otpResult.exhausted()) {
                req.setAttribute("otpStep", true);
                req.setAttribute("prefillEmail", cleanEmail);
            }
            req.setAttribute("error", otpResult.errorMessage());
            req.getRequestDispatcher("/views/auth/customer_forgot_password.jsp").forward(req, resp);
            return;
        }

        KhachHang kh = khachHangDAO.findById(otpResult.token().accountId());
        if (kh == null) {
            req.setAttribute("error", "Không tìm thấy tài khoản khách hàng cho mã OTP này!");
            req.getRequestDispatcher("/views/auth/customer_forgot_password.jsp").forward(req, resp);
            return;
        }

        kh.setMatKhauBam(AuthUtil.hashSha256(newPw));
        kh.setDaKichHoat(true);
        kh.setSoLanSaiMk(0);
        kh.setKhoaDenLuc(null);
        khachHangDAO.update(kh);
        resp.sendRedirect(req.getContextPath() + "/khach-hang/dang-nhap?msg=reset_ok");
    }
}
