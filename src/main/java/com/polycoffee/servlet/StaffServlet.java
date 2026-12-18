package com.polycoffee.servlet;

import com.polycoffee.dao.NhanVienDAO;
import com.polycoffee.dao.NhatKyHeThongDAO;
import com.polycoffee.entity.NhanVien;
import com.polycoffee.entity.NhatKyHeThong;
import com.polycoffee.util.AuthUtil;
import com.polycoffee.util.CodeGeneratorUtil;
import com.polycoffee.util.JdbcUtil;
import com.polycoffee.util.MailUtil;
import com.polycoffee.util.ParamUtil;
import com.polycoffee.websocket.OrderNotificationSocket;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.Date;
import java.util.List;

/**
 * Servlet quan ly Nhan vien, tim kiem phan trang 10 NV/trang va Cap lai mat khau Email (Lab 5 - Bai 2 & Bai 3).
 *
 * @author Nam (Nhóm PolyCoffee - JAV102)
 */
@WebServlet({"/manager/staff", "/manager/staff/add", "/manager/staff/edit",
        "/manager/staff/update-status", "/manager/staff/reset-password", "/manager/staff/delete"})
public class StaffServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final int PAGE_SIZE = 10;
    private static final String FLASH_MSG = "STAFF_FLASH_MSG";
    private static final String FLASH_ERR = "STAFF_FLASH_ERR";
    private static final Object ADMIN_MUTATION_LOCK = new Object();

    private final NhanVienDAO nhanVienDAO = new NhanVienDAO();
    private final NhatKyHeThongDAO nhatKyDAO = new NhatKyHeThongDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String uri = req.getRequestURI();
        if (uri.contains("/add") || uri.contains("/edit")) {
            if (uri.contains("/edit")) {
                int id = ParamUtil.getInt(req, "id");
                NhanVien nv = id > 0 ? nhanVienDAO.findById(id) : null;
                if (nv == null) {
                    req.getSession().setAttribute(FLASH_ERR, "Không tìm thấy nhân viên cần chỉnh sửa!");
                    resp.sendRedirect(req.getContextPath() + "/manager/staff");
                    return;
                }
                req.setAttribute("staff", nv);
            }
            req.getRequestDispatcher("/views/staff/staff-form.jsp").forward(req, resp);
            return;
        }
        HttpSession session = req.getSession(false);
        if (session != null) {
            Object msg = session.getAttribute(FLASH_MSG);
            if (msg != null) {
                req.setAttribute("message", msg);
                session.removeAttribute(FLASH_MSG);
            }
            Object err = session.getAttribute(FLASH_ERR);
            if (err != null) {
                req.setAttribute("error", err);
                session.removeAttribute(FLASH_ERR);
            }
        }
        listStaff(req);
        req.getRequestDispatcher("/views/staff/staff-list.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String uri = req.getRequestURI();
        if (uri.contains("/add")) {
            create(req, resp);
        } else if (uri.contains("/edit")) {
            edit(req, resp);
        } else if (uri.contains("/update-status")) {
            updateStatus(req, resp);
        } else if (uri.contains("/reset-password")) {
            resetPassword(req, resp);
        } else if (uri.contains("/delete")) {
            deleteStaff(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/manager/staff");
        }
    }

    private void listStaff(HttpServletRequest req) {
        String hoTen = ParamUtil.getString(req, "hoTen");
        String email = ParamUtil.getString(req, "email");
        String statusParam = ParamUtil.getString(req, "trangThai");
        Boolean activeFilter = null;
        if ("1".equals(statusParam) || "true".equalsIgnoreCase(statusParam)) {
            activeFilter = Boolean.TRUE;
        } else if ("0".equals(statusParam) || "false".equalsIgnoreCase(statusParam)) {
            activeFilter = Boolean.FALSE;
        }

        int page = Math.max(1, ParamUtil.getInt(req, "page"));
        int totalItems = nhanVienDAO.countFiltered(hoTen, email, activeFilter);
        int totalPages = Math.max(1, (int) Math.ceil((double) totalItems / PAGE_SIZE));
        if (page > totalPages) {
            page = totalPages;
        }

        List<NhanVien> staffList = nhanVienDAO.searchAndPaginate(hoTen, email, activeFilter, page, PAGE_SIZE);
        req.setAttribute("staffList", staffList);
        req.setAttribute("hoTen", hoTen);
        req.setAttribute("email", email);
        req.setAttribute("trangThai", statusParam);
        req.setAttribute("currentPage", page);
        req.setAttribute("totalPages", totalPages);
        req.setAttribute("totalItems", totalItems);
    }

    private NhanVien getStaffFromRequestAndValidate(HttpServletRequest req, HttpServletResponse resp, boolean isEdit)
            throws ServletException, IOException {
        int id = ParamUtil.getInt(req, "idNhanVien");
        String ma = ParamUtil.getString(req, "maNhanVien");
        String tenDangNhap = ParamUtil.getString(req, "tenDangNhap");
        String email = ParamUtil.getString(req, "email");
        String password = ParamUtil.getString(req, "password");
        String hoTen = ParamUtil.getString(req, "hoTen");
        String sdt = ParamUtil.getString(req, "soDienThoai");
        String diaChi = ParamUtil.getString(req, "diaChi");
        String vaiTro = ParamUtil.getString(req, "vaiTro");
        boolean active = ParamUtil.getBoolean(req, "dangHoatDong");

        boolean hasError = false;
        if (email == null || !email.matches("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$")) {
            req.setAttribute("emailError", "Email không đúng định dạng!");
            hasError = true;
        } else {
            NhanVien dup = nhanVienDAO.findByEmail(email.trim());
            if (dup != null && (!isEdit || !dup.getIdNhanVien().equals(id))) {
                req.setAttribute("emailError", "Email này đã được sử dụng bởi nhân viên khác!");
                hasError = true;
            }
        }
        if (!isEdit && (password == null || password.length() < 6)) {
            req.setAttribute("passwordError", "Mật khẩu phải có ít nhất 6 ký tự!");
            hasError = true;
        }
        if (hoTen == null || hoTen.isBlank()) {
            req.setAttribute("nameError", "Họ tên không được để trống!");
            hasError = true;
        }
        if (sdt == null || !sdt.matches("^0\\d{9}$")) {
            req.setAttribute("phoneError", "Số điện thoại phải gồm 10 chữ số bắt đầu bằng 0!");
            hasError = true;
        }
        if (vaiTro == null || (!"ADMIN".equals(vaiTro) && !"STAFF".equals(vaiTro))) {
            vaiTro = "STAFF";
        }
        if (ma == null || ma.isBlank()) {
            ma = CodeGeneratorUtil.nextStaffCode();
        }
        if (tenDangNhap == null || tenDangNhap.isBlank()) {
            tenDangNhap = email != null && email.contains("@") ? email.substring(0, email.indexOf('@')) : ma.toLowerCase();
        }

        NhanVien nv = NhanVien.builder()
                .idNhanVien(id > 0 ? id : null)
                .maNhanVien(ma)
                .tenDangNhap(tenDangNhap)
                .email(email)
                .matKhauBam(password != null ? AuthUtil.hashSha256(password) : null)
                .hoTen(hoTen)
                .soDienThoai(sdt)
                .diaChi(diaChi)
                .anhDaiDien("/assets/avatar/default.jpg")
                .vaiTro(vaiTro)
                .soLanSaiMk(0)
                .dangHoatDong(active)
                .ngayTao(new Date())
                .build();

        if (hasError) {
            req.setAttribute("staff", nv);
            req.getRequestDispatcher("/views/staff/staff-form.jsp").forward(req, resp);
            return null;
        }
        return nv;
    }

    private void create(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        NhanVien staff = getStaffFromRequestAndValidate(req, resp, false);
        if (staff == null) {
            return;
        }
        if (nhanVienDAO.findByEmail(staff.getEmail()) != null || nhanVienDAO.findByTenDangNhap(staff.getTenDangNhap()) != null) {
            req.setAttribute("emailError", "Email hoặc tên đăng nhập đã được sử dụng!");
            req.setAttribute("staff", staff);
            req.getRequestDispatcher("/views/staff/staff-form.jsp").forward(req, resp);
            return;
        }
        try {
            int rs = nhanVienDAO.create(staff);
            if (rs > 0) {
                logAction(req, "CREATE_STAFF", staff.getMaNhanVien(), null, "{\"email\":\"" + staff.getEmail() + "\",\"vai_tro\":\"" + staff.getVaiTro() + "\"}");
                resp.sendRedirect(req.getContextPath() + "/manager/staff?msg=created");
            } else {
                resp.sendRedirect(req.getContextPath() + "/manager/staff?msg=error");
            }
        } catch (Exception e) {
            req.setAttribute("error", "Lỗi tạo nhân viên: " + e.getMessage());
            req.setAttribute("staff", staff);
            req.getRequestDispatcher("/views/staff/staff-form.jsp").forward(req, resp);
        }
    }

    private void edit(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        NhanVien staff = getStaffFromRequestAndValidate(req, resp, true);
        if (staff == null) {
            return;
        }
        synchronized (ADMIN_MUTATION_LOCK) {
            NhanVien freshActor = verifyActiveAdminOrKick(req, resp);
            if (freshActor == null) {
                return;
            }
            NhanVien existing = staff.getIdNhanVien() != null ? nhanVienDAO.findById(staff.getIdNhanVien()) : null;
            if (existing != null && freshActor.getIdNhanVien().equals(existing.getIdNhanVien())) {
                if (!"ADMIN".equals(staff.getVaiTro()) || Boolean.FALSE.equals(staff.getDangHoatDong())) {
                    resp.sendRedirect(req.getContextPath() + "/manager/staff?msg=self_guard");
                    return;
                }
            }
            if (isLastActiveAdmin(existing) && (!"ADMIN".equals(staff.getVaiTro()) || Boolean.FALSE.equals(staff.getDangHoatDong()))) {
                resp.sendRedirect(req.getContextPath() + "/manager/staff?msg=last_admin_blocked");
                return;
            }

            String oldJson = existing != null
                    ? "{\"ho_ten\":\"" + esc(existing.getHoTen()) + "\",\"vai_tro\":\"" + existing.getVaiTro() + "\",\"dang_hoat_dong\":" + existing.getDangHoatDong() + "}"
                    : null;
            String newJson = "{\"ho_ten\":\"" + esc(staff.getHoTen()) + "\",\"vai_tro\":\"" + staff.getVaiTro() + "\",\"dang_hoat_dong\":" + staff.getDangHoatDong() + "}";
            int rs = nhanVienDAO.updateUserInfoSafelyAtomic(staff, freshActor.getIdNhanVien());
            if (rs > 0) {
                logAction(req, "UPDATE_STAFF", existing != null ? existing.getMaNhanVien() : String.valueOf(staff.getIdNhanVien()), oldJson, newJson);
                if (Boolean.FALSE.equals(staff.getDangHoatDong())) {
                    OrderNotificationSocket.broadcast("ACCOUNT_LOCKED",
                            String.valueOf(staff.getIdNhanVien()), "LOCKED",
                            "Tài khoản của bạn đã bị khóa bởi quản trị viên");
                }
                resp.sendRedirect(req.getContextPath() + "/manager/staff?msg=updated");
            } else {
                resp.sendRedirect(req.getContextPath() + "/manager/staff?msg=error");
            }
        }
    }

    private void updateStatus(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int userId = ParamUtil.getInt(req, "userId");
        int status = ParamUtil.getInt(req, "status");
        synchronized (ADMIN_MUTATION_LOCK) {
            NhanVien freshActor = verifyActiveAdminOrKick(req, resp);
            if (freshActor == null) {
                return;
            }
            if (freshActor.getIdNhanVien().equals(userId) && status != 1) {
                resp.sendRedirect(req.getContextPath() + "/manager/staff?msg=self_lock_blocked");
                return;
            }
            NhanVien existing = userId > 0 ? nhanVienDAO.findById(userId) : null;
            if (status != 1 && isLastActiveAdmin(existing)) {
                resp.sendRedirect(req.getContextPath() + "/manager/staff?msg=last_admin_blocked");
                return;
            }
            String oldJson = existing != null ? "{\"dang_hoat_dong\":" + existing.getDangHoatDong() + "}" : null;
            int rs = (status == 1)
                    ? nhanVienDAO.updateStatus(userId, true)
                    : nhanVienDAO.lockStaffSafelyAtomic(userId, freshActor.getIdNhanVien());
            if (rs > 0) {
                logAction(req, status == 1 ? "UNLOCK_STAFF" : "LOCK_STAFF",
                        existing != null ? existing.getMaNhanVien() : String.valueOf(userId),
                        oldJson, "{\"dang_hoat_dong\":" + (status == 1) + "}");
                if (status != 1) {
                    OrderNotificationSocket.broadcast("ACCOUNT_LOCKED",
                            String.valueOf(userId), "LOCKED",
                            "Tài khoản của bạn đã bị khóa bởi quản trị viên");
                }
            }
            resp.sendRedirect(req.getContextPath() + "/manager/staff?msg=" + (rs > 0 ? "status_ok" : "error"));
        }
    }

    private void resetPassword(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int userId = ParamUtil.getInt(req, "userId");
        NhanVien nv = userId > 0 ? nhanVienDAO.findById(userId) : null;
        HttpSession session = req.getSession(true);
        if (nv == null) {
            session.setAttribute(FLASH_ERR, "Không tìm thấy nhân viên cần cấp lại mật khẩu!");
            resp.sendRedirect(req.getContextPath() + "/manager/staff");
            return;
        }
        String newPass = MailUtil.generateRandomPassword(8);
        int rs = nhanVienDAO.updatePassword(userId, newPass);
        if (rs > 0) {
            boolean mailSent = MailUtil.sendResetPasswordEmail(nv.getEmail(), nv.getHoTen(), newPass);
            logAction(req, "RESET_PASSWORD", nv.getMaNhanVien(), "{\"mat_khau\":\"***\"}", "{\"mat_khau\":\"RESET\",\"smtp_sent\":" + mailSent + "}");
            if (mailSent) {
                session.setAttribute(FLASH_MSG, "Đã cấp lại mật khẩu ngẫu nhiên và gửi Email tới " + nv.getEmail() + "!");
            } else {
                session.setAttribute(FLASH_ERR, "Đã lưu mật khẩu tạm mới nhưng không thể gửi Email SMTP tới " + nv.getEmail() + ". Vui lòng kiểm tra cấu hình email.user / email.password!");
            }
        } else {
            session.setAttribute(FLASH_ERR, "Cấp lại mật khẩu thất bại!");
        }
        resp.sendRedirect(req.getContextPath() + "/manager/staff");
    }

    private void deleteStaff(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int userId = ParamUtil.getInt(req, "userId");
        if (userId <= 0) {
            userId = ParamUtil.getInt(req, "id");
        }
        synchronized (ADMIN_MUTATION_LOCK) {
            NhanVien freshActor = verifyActiveAdminOrKick(req, resp);
            if (freshActor == null) {
                return;
            }
            if (freshActor.getIdNhanVien().equals(userId)) {
                resp.sendRedirect(req.getContextPath() + "/manager/staff?msg=self_delete_blocked");
                return;
            }
            NhanVien existing = userId > 0 ? nhanVienDAO.findById(userId) : null;
            if (existing == null) {
                resp.sendRedirect(req.getContextPath() + "/manager/staff?msg=error");
                return;
            }
            if (isLastActiveAdmin(existing)) {
                resp.sendRedirect(req.getContextPath() + "/manager/staff?msg=last_admin_blocked");
                return;
            }

            if (hasLinkedHistory(userId)) {
                String oldJson = "{\"dang_hoat_dong\":" + existing.getDangHoatDong() + "}";
                int rs = nhanVienDAO.lockStaffSafelyAtomic(userId, freshActor.getIdNhanVien());
                if (rs > 0) {
                    logAction(req, "DEACTIVATE_STAFF", existing.getMaNhanVien(), oldJson, "{\"dang_hoat_dong\":false}");
                    OrderNotificationSocket.broadcast("ACCOUNT_LOCKED",
                            String.valueOf(userId), "LOCKED",
                            "Tài khoản của bạn đã bị khóa bởi quản trị viên");
                    resp.sendRedirect(req.getContextPath() + "/manager/staff?msg=soft_deleted");
                    return;
                }
                resp.sendRedirect(req.getContextPath() + "/manager/staff?msg=error");
                return;
            }

            try {
                String oldJson = "{\"ho_ten\":\"" + esc(existing.getHoTen()) + "\",\"vai_tro\":\"" + esc(existing.getVaiTro()) + "\"}";
                int rs = nhanVienDAO.delete(userId);
                if (rs > 0) {
                    logAction(req, "DELETE_STAFF", existing.getMaNhanVien(), oldJson, null);
                    OrderNotificationSocket.broadcast("ACCOUNT_LOCKED",
                            String.valueOf(userId), "LOCKED",
                            "Tài khoản của bạn đã bị xóa bởi quản trị viên");
                    resp.sendRedirect(req.getContextPath() + "/manager/staff?msg=deleted");
                    return;
                }
            } catch (Exception e) {
                int rs = nhanVienDAO.lockStaffSafelyAtomic(userId, freshActor.getIdNhanVien());
                if (rs > 0) {
                    logAction(req, "DEACTIVATE_STAFF", existing.getMaNhanVien(), null, "{\"dang_hoat_dong\":false}");
                    OrderNotificationSocket.broadcast("ACCOUNT_LOCKED",
                            String.valueOf(userId), "LOCKED",
                            "Tài khoản của bạn đã bị khóa bởi quản trị viên");
                    resp.sendRedirect(req.getContextPath() + "/manager/staff?msg=soft_deleted");
                    return;
                }
            }
            resp.sendRedirect(req.getContextPath() + "/manager/staff?msg=error");
        }
    }

    private NhanVien verifyActiveAdminOrKick(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        NhanVien actor = AuthUtil.getUser(req);
        NhanVien freshActor = (actor != null && actor.getIdNhanVien() != null)
                ? nhanVienDAO.findById(actor.getIdNhanVien()) : null;
        if (freshActor == null || !Boolean.TRUE.equals(freshActor.getDangHoatDong())) {
            AuthUtil.clear(req);
            HttpSession s = req.getSession(false);
            if (s != null) {
                s.invalidate();
            }
            resp.sendRedirect(req.getContextPath() + "/dang-nhap?msg=account_locked");
            return null;
        }
        AuthUtil.setUser(req, freshActor);
        if (!"ADMIN".equalsIgnoreCase(freshActor.getVaiTro())) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?error=403");
            return null;
        }
        return freshActor;
    }

    private boolean isLastActiveAdmin(NhanVien existing) {
        return existing != null
                && "ADMIN".equals(existing.getVaiTro())
                && Boolean.TRUE.equals(existing.getDangHoatDong())
                && countActiveAdmins() <= 1;
    }

    private int countActiveAdmins() {
        String sql = "SELECT COUNT(*) FROM dbo.NHAN_VIEN WHERE vai_tro = 'ADMIN' AND dang_hoat_dong = 1";
        try (Connection conn = JdbcUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (Exception ignored) {
        }
        return 1;
    }

    private boolean hasLinkedHistory(int userId) {
        String[] tables = {"dbo.PHIEN_CA_LAM_VIEC", "dbo.DON_HANG", "dbo.NHAT_KY_HE_THONG"};
        for (String tbl : tables) {
            String sql = "SELECT COUNT(*) FROM " + tbl + " WHERE id_nhan_vien = ?";
            try (Connection conn = JdbcUtil.getConnection();
                 PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, userId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        return true;
                    }
                }
            } catch (Exception e) {
                return true;
            }
        }
        return false;
    }

    private void logAction(HttpServletRequest req, String action, String maBanGhi, String cu, String moi) {
        try {
            NhanVien actor = AuthUtil.getUser(req);
            if (actor != null) {
                nhatKyDAO.create(NhatKyHeThong.builder()
                        .idNhanVien(actor.getIdNhanVien())
                        .loaiHanhDong(action)
                        .bangTacDong("NHAN_VIEN")
                        .maBanGhi(maBanGhi)
                        .duLieuCu(cu)
                        .duLieuMoi(moi)
                        .diaChiIp(req.getRemoteAddr())
                        .thoiGian(new Date())
                        .build());
            }
        } catch (Exception ignored) {
        }
    }

    private String esc(String s) {
        return s == null ? "" : s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
