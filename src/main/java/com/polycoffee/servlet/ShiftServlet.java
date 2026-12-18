package com.polycoffee.servlet;

import com.polycoffee.dao.NhanVienDAO;
import com.polycoffee.dao.NhatKyHeThongDAO;
import com.polycoffee.dao.PhienCaLamViecDAO;
import com.polycoffee.entity.NhanVien;
import com.polycoffee.entity.NhatKyHeThong;
import com.polycoffee.entity.PhienCaLamViec;
import com.polycoffee.util.AuthUtil;
import com.polycoffee.util.CodeGeneratorUtil;
import com.polycoffee.util.ParamUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * Servlet quan ly Phien ca lam viec & doi soat ket tien POS (PHIEN_CA_LAM_VIEC - Lab 5).
 *
 * @author Quý (Nhóm PolyCoffee - JAV102)
 */
@WebServlet({"/employee/shift", "/employee/shift/open", "/employee/shift/close"})
public class ShiftServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final PhienCaLamViecDAO shiftDAO = new PhienCaLamViecDAO();
    private final NhanVienDAO nhanVienDAO = new NhanVienDAO();
    private final NhatKyHeThongDAO nhatKyDAO = new NhatKyHeThongDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        NhanVien current = AuthUtil.getUser(req);
        boolean isAdmin = current != null && "ADMIN".equalsIgnoreCase(current.getVaiTro());

        PhienCaLamViec myOpenShift = current != null ? shiftDAO.findOpenShiftByStaff(current.getIdNhanVien()) : null;
        List<PhienCaLamViec> allOpenShifts = shiftDAO.findAllOpenShifts();
        List<PhienCaLamViec> otherOpenShifts = new ArrayList<>();
        Set<Integer> overdueShiftIds = new HashSet<>();
        for (PhienCaLamViec os : allOpenShifts) {
            if (PhienCaLamViecDAO.isOverdueShift(os)) {
                overdueShiftIds.add(os.getIdCaLam());
            }
            if (isAdmin && current != null && (os.getIdNhanVien() == null || !os.getIdNhanVien().equals(current.getIdNhanVien()))) {
                otherOpenShifts.add(os);
            }
        }

        List<PhienCaLamViec> allShifts = shiftDAO.findAll();
        if (current != null && !isAdmin) {
            List<PhienCaLamViec> filteredShifts = new ArrayList<>();
            for (PhienCaLamViec s : allShifts) {
                if (s.getIdNhanVien() != null && s.getIdNhanVien().equals(current.getIdNhanVien())) {
                    filteredShifts.add(s);
                }
            }
            allShifts = filteredShifts;
        }

        req.setAttribute("openShift", myOpenShift);
        req.setAttribute("myOpenShiftOverdue", PhienCaLamViecDAO.isOverdueShift(myOpenShift));
        req.setAttribute("otherOpenShifts", otherOpenShifts);
        req.setAttribute("openShiftsCount", allOpenShifts.size());
        req.setAttribute("overdueShiftIds", overdueShiftIds);
        req.setAttribute("isAdminShiftView", isAdmin);
        req.setAttribute("shifts", allShifts);
        req.setAttribute("returnTo", ParamUtil.getString(req, "returnTo"));

        Map<Integer, String> staffMap = new HashMap<>();
        for (NhanVien nv : nhanVienDAO.findAll()) {
            staffMap.put(nv.getIdNhanVien(), nv.getHoTen());
        }
        req.setAttribute("staffMap", staffMap);
        req.getRequestDispatcher("/views/shift/shift-view.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String uri = req.getRequestURI();
        NhanVien current = AuthUtil.getUser(req);
        if (current == null) {
            resp.sendRedirect(req.getContextPath() + "/dang-nhap");
            return;
        }

        if (uri.contains("/open")) {
            synchronized (ShiftServlet.class) {
                PhienCaLamViec existingOwn = shiftDAO.findOpenShiftByStaff(current.getIdNhanVien());
                if (existingOwn != null) {
                    resp.sendRedirect(req.getContextPath() + "/employee/shift?msg=already_open");
                    return;
                }
                long rawStart = ParamUtil.getLong(req, "tienDauCa");
                if (rawStart < 0L) {
                    resp.sendRedirect(req.getContextPath() + "/employee/shift?msg=invalid_amount");
                    return;
                }
                long tienDauCa = rawStart;
                String ma = CodeGeneratorUtil.nextShiftCode();
                shiftDAO.create(PhienCaLamViec.builder()
                        .maCaLam(ma)
                        .idNhanVien(current.getIdNhanVien())
                        .thoiGianMoCa(new Date())
                        .tienDauCa(tienDauCa)
                        .tongTienMatHt(0L)
                        .tongTienQrHt(0L)
                        .trangThai("OPEN")
                        .build());
                logAction(req, current, "OPEN_SHIFT", ma, null,
                        "{\"tien_dau_ca\":" + tienDauCa + ",\"trang_thai\":\"OPEN\"}");
                String returnTo = ParamUtil.getString(req, "returnTo");
                if ("pos".equals(returnTo)) {
                    resp.sendRedirect(req.getContextPath() + "/employee/pos?msg=shift_opened");
                } else if ("online".equals(returnTo)) {
                    resp.sendRedirect(req.getContextPath() + "/employee/pos/online-orders?msg=shift_opened");
                } else {
                    resp.sendRedirect(req.getContextPath() + "/employee/shift?msg=opened");
                }
            }
        } else if (uri.contains("/close")) {
            synchronized (ShiftServlet.class) {
                int idCa = ParamUtil.getInt(req, "idCaLam");
                PhienCaLamViec ca = idCa > 0 ? shiftDAO.findById(idCa) : null;
                if (ca != null && "OPEN".equals(ca.getTrangThai())) {
                    boolean isOwner = ca.getIdNhanVien() != null && ca.getIdNhanVien().equals(current.getIdNhanVien());
                    boolean isAdmin = "ADMIN".equalsIgnoreCase(current.getVaiTro());
                    if (!isOwner && !isAdmin) {
                        resp.sendRedirect(req.getContextPath() + "/employee/shift?msg=forbidden_close");
                        return;
                    }
                    long rawActual = ParamUtil.getLong(req, "tienMatThucTe");
                    if (rawActual < 0L) {
                        resp.sendRedirect(req.getContextPath() + "/employee/shift?msg=invalid_amount");
                        return;
                    }
                    long tienThucTe = rawActual;
                    String ghiChu = ParamUtil.getString(req, "ghiChuChenhLech");
                    if (!isOwner && isAdmin) {
                        String prefix = "[Admin chốt hộ: " + current.getHoTen() + "]";
                        ghiChu = (ghiChu != null && !ghiChu.isBlank())
                                ? (prefix + " " + ghiChu.trim())
                                : prefix;
                    }
                    long expectedCash = (ca.getTienDauCa() != null ? ca.getTienDauCa() : 0L)
                            + (ca.getTongTienMatHt() != null ? ca.getTongTienMatHt() : 0L);
                    String oldJson = "{\"trang_thai\":\"OPEN\",\"tien_mat_du_kien\":" + expectedCash + "}";
                    ca.setThoiGianKetCa(new Date());
                    ca.setTienMatThucTe(tienThucTe);
                    ca.setGhiChuChenhLech(ghiChu);
                    ca.setTrangThai("CLOSED");
                    shiftDAO.update(ca);
                    logAction(req, current, "CLOSE_SHIFT", ca.getMaCaLam(), oldJson,
                            "{\"trang_thai\":\"CLOSED\",\"tien_mat_thuc_te\":" + tienThucTe + ",\"ghi_chu\":\"" + esc(ghiChu) + "\"}");
                    resp.sendRedirect(req.getContextPath() + "/employee/shift?msg=closed");
                } else {
                    resp.sendRedirect(req.getContextPath() + "/employee/shift?msg=notfound");
                }
            }
        }
    }

    private void logAction(HttpServletRequest req, NhanVien actor, String action, String maBanGhi, String cu, String moi) {
        try {
            nhatKyDAO.create(NhatKyHeThong.builder()
                    .idNhanVien(actor.getIdNhanVien())
                    .loaiHanhDong(action)
                    .bangTacDong("PHIEN_CA_LAM_VIEC")
                    .maBanGhi(maBanGhi)
                    .duLieuCu(cu)
                    .duLieuMoi(moi)
                    .diaChiIp(req.getRemoteAddr())
                    .thoiGian(new Date())
                    .build());
        } catch (Exception ignored) {
        }
    }

    private String esc(String s) {
        return s == null ? "" : s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
