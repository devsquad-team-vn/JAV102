package com.polycoffee.servlet;

import com.polycoffee.dao.KhachHangDAO;
import com.polycoffee.dao.NhatKyHeThongDAO;
import com.polycoffee.entity.KhachHang;
import com.polycoffee.entity.NhanVien;
import com.polycoffee.entity.NhatKyHeThong;
import com.polycoffee.util.AuthUtil;
import com.polycoffee.util.CodeGeneratorUtil;
import com.polycoffee.util.ParamUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.security.SecureRandom;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Locale;

/**
 * Servlet quan ly CRM Khach hang, tao nhanh sinh PIN & dieu chinh diem tich luy (tach danh sach & form).
 *
 * @author Kiệt (Nhóm PolyCoffee - JAV102)
 */
@WebServlet({"/manager/customers", "/manager/customers/add", "/manager/customers/edit", "/manager/customers/toggle-status"})
public class CustomerServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final SecureRandom RANDOM = new SecureRandom();
    private final KhachHangDAO khachHangDAO = new KhachHangDAO();
    private final NhatKyHeThongDAO nhatKyDAO = new NhatKyHeThongDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String uri = req.getRequestURI();
        String ctx = req.getContextPath() != null ? req.getContextPath() : "";

        if (uri.endsWith("/add")) {
            req.getRequestDispatcher("/views/customer/customer-form.jsp").forward(req, resp);
            return;
        }

        int id = ParamUtil.getInt(req, "id");
        if (uri.endsWith("/edit") || id > 0) {
            KhachHang kh = id > 0 ? khachHangDAO.findById(id) : null;
            if (kh == null) {
                resp.sendRedirect(ctx + "/manager/customers?msg=notfound");
                return;
            }
            req.setAttribute("customer", kh);
            req.getRequestDispatcher("/views/customer/customer-form.jsp").forward(req, resp);
            return;
        }

        String keyword = ParamUtil.getString(req, "keyword");
        String tier = ParamUtil.getString(req, "tier");
        String status = ParamUtil.getString(req, "status");
        String kwLower = keyword != null ? keyword.trim().toLowerCase(Locale.ROOT) : "";
        String tierTrim = tier != null ? tier.trim() : "";
        String statusTrim = status != null ? status.trim() : "";

        List<KhachHang> all = khachHangDAO.findAll();
        List<KhachHang> filtered = new ArrayList<>();
        for (KhachHang kh : all) {
            boolean matchKw = kwLower.isEmpty()
                    || (kh.getSoDienThoai() != null && kh.getSoDienThoai().toLowerCase(Locale.ROOT).contains(kwLower))
                    || (kh.getHoTen() != null && kh.getHoTen().toLowerCase(Locale.ROOT).contains(kwLower))
                    || (kh.getMaKhachHang() != null && kh.getMaKhachHang().toLowerCase(Locale.ROOT).contains(kwLower));
            boolean matchTier = tierTrim.isEmpty() || tierTrim.equalsIgnoreCase(kh.getHangThanhVien());
            boolean matchStatus = statusTrim.isEmpty()
                    || ("1".equals(statusTrim) && Boolean.TRUE.equals(kh.getDangHoatDong()))
                    || ("0".equals(statusTrim) && !Boolean.TRUE.equals(kh.getDangHoatDong()));
            if (matchKw && matchTier && matchStatus) {
                filtered.add(kh);
            }
        }
        int pageSize = 10;
        int page = Math.max(1, ParamUtil.getInt(req, "page"));
        int totalItems = filtered.size();
        int totalPages = Math.max(1, (int) Math.ceil((double) totalItems / pageSize));
        if (page > totalPages) {
            page = totalPages;
        }
        int from = Math.min(totalItems, (page - 1) * pageSize);
        int to = Math.min(totalItems, from + pageSize);

        req.setAttribute("customers", filtered.subList(from, to));
        req.setAttribute("totalItems", totalItems);
        req.setAttribute("currentPage", page);
        req.setAttribute("totalPages", totalPages);
        req.setAttribute("keyword", keyword);
        req.setAttribute("tier", tierTrim);
        req.setAttribute("status", statusTrim);
        req.getRequestDispatcher("/views/customer/customer-list.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String uri = req.getRequestURI();
        if (uri.contains("/add")) {
            createQuickCustomer(req, resp);
        } else if (uri.contains("/edit")) {
            updateCustomer(req, resp);
        } else if (uri.contains("/toggle-status")) {
            toggleCustomerStatus(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/manager/customers");
        }
    }

    private void createQuickCustomer(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String sdt = ParamUtil.getString(req, "soDienThoai");
        String hoTen = ParamUtil.getString(req, "hoTen");
        String email = ParamUtil.getString(req, "email");
        KhachHang draft = KhachHang.builder()
                .soDienThoai(sdt)
                .hoTen(hoTen)
                .email(email)
                .dangHoatDong(true)
                .build();

        if (sdt == null || !sdt.matches("^0\\d{9}$") || hoTen == null || hoTen.isBlank()) {
            req.setAttribute("error", "Dữ liệu không hợp lệ (SĐT phải gồm 10 số bắt đầu bằng 0 và Họ tên không trống)!");
            req.setAttribute("customer", draft);
            req.getRequestDispatcher("/views/customer/customer-form.jsp").forward(req, resp);
            return;
        }
        if (khachHangDAO.findBySoDienThoai(sdt) != null) {
            req.setAttribute("error", "Số điện thoại '" + sdt + "' đã đăng ký thành viên!");
            req.setAttribute("customer", draft);
            req.getRequestDispatcher("/views/customer/customer-form.jsp").forward(req, resp);
            return;
        }
        String cleanEmail = (email != null && !email.isBlank()) ? email.trim() : null;
        if (cleanEmail != null && !khachHangDAO.findBySql(
                "SELECT * FROM dbo.KHACH_HANG WHERE LOWER(email) = LOWER(?)", cleanEmail).isEmpty()) {
            req.setAttribute("error", "Email '" + cleanEmail + "' đã được sử dụng bởi thành viên khác!");
            req.setAttribute("customer", draft);
            req.getRequestDispatcher("/views/customer/customer-form.jsp").forward(req, resp);
            return;
        }
        String pin = String.format("%06d", RANDOM.nextInt(1_000_000));
        String ma = CodeGeneratorUtil.nextCustomerCode();
        KhachHang kh = KhachHang.builder()
                .maKhachHang(ma)
                .soDienThoai(sdt)
                .hoTen(hoTen.trim())
                .email(cleanEmail)
                .diemKhaDung(0)
                .tongDiemTichLuy(0)
                .hangThanhVien("Đồng")
                .maPinKichHoat(pin)
                .daKichHoat(false)
                .soLanSaiMk(0)
                .dangHoatDong(true)
                .ngayTao(new Date())
                .build();
        try {
            khachHangDAO.create(kh);
        } catch (Exception e) {
            req.setAttribute("error", "Không thể tạo khách hàng (SĐT hoặc Email đã tồn tại)!");
            req.setAttribute("customer", draft);
            req.getRequestDispatcher("/views/customer/customer-form.jsp").forward(req, resp);
            return;
        }
        logAction(req, "CREATE_CUSTOMER", ma, null,
                "{\"ho_ten\":\"" + esc(kh.getHoTen()) + "\",\"sdt\":\"" + esc(sdt) + "\"}");
        resp.sendRedirect(req.getContextPath() + "/manager/customers?msg=created");
    }

    private void updateCustomer(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int id = ParamUtil.getInt(req, "idKhachHang");
        KhachHang kh = id > 0 ? khachHangDAO.findById(id) : null;
        if (kh == null) {
            resp.sendRedirect(req.getContextPath() + "/manager/customers?msg=notfound");
            return;
        }
        String hoTen = ParamUtil.getString(req, "hoTen");
        String email = ParamUtil.getString(req, "email");
        int diem = Math.max(0, ParamUtil.getInt(req, "diemKhaDung"));
        int tongDiem = Math.max(diem, ParamUtil.getInt(req, "tongDiemTichLuy"));
        boolean active = ParamUtil.getBoolean(req, "dangHoatDong");

        if (hoTen == null || hoTen.isBlank()) {
            kh.setHoTen("");
            kh.setEmail(email);
            kh.setDiemKhaDung(diem);
            kh.setTongDiemTichLuy(tongDiem);
            kh.setDangHoatDong(active);
            req.setAttribute("error", "Họ tên khách hàng không được để trống!");
            req.setAttribute("customer", kh);
            req.getRequestDispatcher("/views/customer/customer-form.jsp").forward(req, resp);
            return;
        }

        String cleanEmail = (email != null && !email.isBlank()) ? email.trim() : null;
        if (cleanEmail != null && !khachHangDAO.findBySql(
                "SELECT * FROM dbo.KHACH_HANG WHERE LOWER(email) = LOWER(?) AND id_khach_hang <> ?",
                cleanEmail, id).isEmpty()) {
            kh.setHoTen(hoTen.trim());
            kh.setEmail(cleanEmail);
            kh.setDiemKhaDung(diem);
            kh.setTongDiemTichLuy(tongDiem);
            kh.setDangHoatDong(active);
            req.setAttribute("error", "Email '" + cleanEmail + "' đã được sử dụng bởi thành viên khác!");
            req.setAttribute("customer", kh);
            req.getRequestDispatcher("/views/customer/customer-form.jsp").forward(req, resp);
            return;
        }

        String oldJson = "{\"ho_ten\":\"" + esc(kh.getHoTen()) + "\",\"diem_kha_dung\":" + kh.getDiemKhaDung()
                + ",\"tong_diem\":" + kh.getTongDiemTichLuy() + ",\"hang\":\"" + esc(kh.getHangThanhVien())
                + "\",\"dang_hoat_dong\":" + kh.getDangHoatDong() + "}";

        kh.setHoTen(hoTen.trim());
        kh.setEmail(cleanEmail);
        kh.setDiemKhaDung(diem);
        kh.setTongDiemTichLuy(tongDiem);
        kh.setHangThanhVien(resolveTier(tongDiem));
        kh.setDangHoatDong(active);
        try {
            khachHangDAO.update(kh);
        } catch (Exception e) {
            req.setAttribute("error", "Không thể cập nhật khách hàng (Email có thể đã bị trùng)!");
            req.setAttribute("customer", kh);
            req.getRequestDispatcher("/views/customer/customer-form.jsp").forward(req, resp);
            return;
        }
        String newJson = "{\"ho_ten\":\"" + esc(kh.getHoTen()) + "\",\"diem_kha_dung\":" + diem
                + ",\"tong_diem\":" + tongDiem + ",\"hang\":\"" + esc(kh.getHangThanhVien())
                + "\",\"dang_hoat_dong\":" + active + "}";
        logAction(req, "UPDATE_CUSTOMER", kh.getMaKhachHang(), oldJson, newJson);
        resp.sendRedirect(req.getContextPath() + "/manager/customers?msg=updated");
    }

    private void toggleCustomerStatus(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int id = ParamUtil.getInt(req, "idKhachHang");
        KhachHang kh = id > 0 ? khachHangDAO.findById(id) : null;
        if (kh == null) {
            resp.sendRedirect(req.getContextPath() + "/manager/customers?msg=notfound");
            return;
        }
        String activeParam = ParamUtil.getString(req, "active");
        boolean nextActive = "true".equalsIgnoreCase(activeParam) || "1".equals(activeParam);
        String oldJson = "{\"dang_hoat_dong\":" + kh.getDangHoatDong() + "}";
        kh.setDangHoatDong(nextActive);
        int rs = khachHangDAO.update(kh);
        if (rs > 0) {
            logAction(req, nextActive ? "UNLOCK_CUSTOMER" : "LOCK_CUSTOMER", kh.getMaKhachHang(),
                    oldJson, "{\"dang_hoat_dong\":" + nextActive + "}");
            resp.sendRedirect(req.getContextPath() + "/manager/customers?msg=status_ok");
        } else {
            resp.sendRedirect(req.getContextPath() + "/manager/customers?msg=error");
        }
    }

    private String resolveTier(int totalPoints) {
        if (totalPoints >= 1000) return "Kim Cương";
        if (totalPoints >= 400) return "Vàng";
        if (totalPoints >= 100) return "Bạc";
        return "Đồng";
    }

    private void logAction(HttpServletRequest req, String action, String maBanGhi, String cu, String moi) {
        try {
            NhanVien actor = AuthUtil.getUser(req);
            if (actor != null) {
                nhatKyDAO.create(NhatKyHeThong.builder()
                        .idNhanVien(actor.getIdNhanVien())
                        .loaiHanhDong(action)
                        .bangTacDong("KHACH_HANG")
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
