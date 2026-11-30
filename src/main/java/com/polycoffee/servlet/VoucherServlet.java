package com.polycoffee.servlet;

import com.polycoffee.dao.KhuyenMaiDAO;
import com.polycoffee.dao.NhatKyHeThongDAO;
import com.polycoffee.dao.ViVoucherKhachHangDAO;
import com.polycoffee.entity.KhuyenMai;
import com.polycoffee.entity.NhanVien;
import com.polycoffee.entity.NhatKyHeThong;
import com.polycoffee.util.AuthUtil;
import com.polycoffee.util.DateUtil;
import com.polycoffee.util.ParamUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Locale;

/**
 * Servlet quan ly CRUD chuong trinh Khuyen mai / Voucher (KHUYEN_MAI - Lab 5).
 *
 * @author Khoa (Nhóm PolyCoffee - JAV102)
 */
@WebServlet({"/manager/vouchers", "/manager/vouchers/add", "/manager/vouchers/edit", "/manager/vouchers/delete"})
public class VoucherServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final KhuyenMaiDAO khuyenMaiDAO = new KhuyenMaiDAO();
    private final ViVoucherKhachHangDAO viDAO = new ViVoucherKhachHangDAO();
    private final NhatKyHeThongDAO nhatKyDAO = new NhatKyHeThongDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String uri = req.getRequestURI();
        if (uri.contains("/add") || uri.contains("/edit")) {
            int id = ParamUtil.getInt(req, "id");
            if (id > 0) {
                req.setAttribute("voucher", khuyenMaiDAO.findById(id));
            }
            req.getRequestDispatcher("/views/voucher/voucher-form.jsp").forward(req, resp);
            return;
        }
        String keyword = ParamUtil.getString(req, "keyword");
        String status = ParamUtil.getString(req, "status");
        String kwLower = keyword != null ? keyword.trim().toLowerCase(Locale.ROOT) : "";
        String statusTrim = status != null ? status.trim().toUpperCase(Locale.ROOT) : "";

        List<KhuyenMai> all = khuyenMaiDAO.findAll();
        List<KhuyenMai> filtered = new ArrayList<>();
        for (KhuyenMai km : all) {
            boolean matchKw = kwLower.isEmpty()
                    || (km.getMaCodeKm() != null && km.getMaCodeKm().toLowerCase(Locale.ROOT).contains(kwLower))
                    || (km.getTenKhuyenMai() != null && km.getTenKhuyenMai().toLowerCase(Locale.ROOT).contains(kwLower));
            boolean matchSt = statusTrim.isEmpty() || statusTrim.equalsIgnoreCase(km.getTrangThai());
            if (matchKw && matchSt) {
                filtered.add(km);
            }
        }
        req.setAttribute("vouchers", filtered);
        req.setAttribute("keyword", keyword);
        req.setAttribute("status", statusTrim);
        req.getRequestDispatcher("/views/voucher/voucher-list.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String uri = req.getRequestURI();
        if (uri.contains("/add")) {
            saveOrUpdate(req, resp, false);
        } else if (uri.contains("/edit")) {
            saveOrUpdate(req, resp, true);
        } else if (uri.contains("/delete")) {
            delete(req, resp);
        }
    }

    private void saveOrUpdate(HttpServletRequest req, HttpServletResponse resp, boolean isEdit)
            throws ServletException, IOException {
        int id = ParamUtil.getInt(req, "idKhuyenMai");
        String code = ParamUtil.getString(req, "maCodeKm");
        String ten = ParamUtil.getString(req, "tenKhuyenMai");
        String moTa = ParamUtil.getString(req, "moTa");
        String loaiGiam = ParamUtil.getString(req, "loaiGiamGia");
        long giaTri = Math.max(0L, ParamUtil.getLong(req, "giaTriGiam"));
        long giamToiDa = Math.max(0L, ParamUtil.getLong(req, "giamToiDa"));
        long donToiThieu = Math.max(0L, ParamUtil.getLong(req, "donToiThieu"));
        String phamVi = ParamUtil.getString(req, "phamViApDung");
        String hangToiThieu = ParamUtil.getString(req, "hangToiThieu");
        int diemCanDoi = Math.max(0, ParamUtil.getInt(req, "diemCanDoi"));
        int tongLuot = Math.max(1, ParamUtil.getInt(req, "tongLuotPhatHanh"));
        int gioiHan = Math.max(1, ParamUtil.getInt(req, "gioiHanMoiKhach"));
        Date start = DateUtil.toDate(ParamUtil.getString(req, "ngayBatDau"), "yyyy-MM-dd");
        Date end = DateUtil.toDate(ParamUtil.getString(req, "ngayKetThuc"), "yyyy-MM-dd");
        String trangThai = ParamUtil.getString(req, "trangThai");

        if (start == null) start = new Date();
        if (end == null || end.before(start)) end = DateUtil.addDays(start, 30);
        if (hangToiThieu != null && hangToiThieu.isBlank()) hangToiThieu = null;
        if (loaiGiam == null || (!"PERCENT".equals(loaiGiam) && !"FIXED_AMOUNT".equals(loaiGiam))) loaiGiam = "FIXED_AMOUNT";
        if (phamVi == null || phamVi.isBlank()) phamVi = "ALL";
        if (trangThai == null || trangThai.isBlank()) trangThai = "ACTIVE";

        KhuyenMai existing = isEdit ? khuyenMaiDAO.findById(id) : null;
        KhuyenMai km = KhuyenMai.builder()
                .idKhuyenMai(isEdit ? id : null)
                .maCodeKm(code != null ? code.trim().toUpperCase() : "")
                .tenKhuyenMai(ten)
                .moTa(moTa)
                .loaiGiamGia(loaiGiam)
                .giaTriGiam(giaTri)
                .giamToiDa(giamToiDa > 0 ? giamToiDa : null)
                .donToiThieu(donToiThieu)
                .phamViApDung(phamVi)
                .hangToiThieu(hangToiThieu)
                .diemCanDoi(diemCanDoi)
                .tongLuotPhatHanh(tongLuot)
                .soLuotDaDung(existing != null ? existing.getSoLuotDaDung() : 0)
                .gioiHanMoiKhach(gioiHan)
                .ngayBatDau(start)
                .ngayKetThuc(end)
                .trangThai(trangThai)
                .build();

        if (code == null || code.isBlank() || ten == null || ten.isBlank()) {
            req.setAttribute("error", "Mã code và tên khuyến mãi không được để trống!");
            req.setAttribute("voucher", km);
            req.getRequestDispatcher("/views/voucher/voucher-form.jsp").forward(req, resp);
            return;
        }

        try {
            String oldJson = existing != null
                    ? "{\"ten_khuyen_mai\":\"" + esc(existing.getTenKhuyenMai()) + "\",\"gia_tri_giam\":" + existing.getGiaTriGiam() + ",\"trang_thai\":\"" + existing.getTrangThai() + "\"}"
                    : null;
            int rs = isEdit ? khuyenMaiDAO.update(km) : khuyenMaiDAO.create(km);
            if (rs > 0) {
                logAction(req, isEdit ? "UPDATE_VOUCHER" : "CREATE_VOUCHER", km.getMaCodeKm(), oldJson,
                        "{\"ten_khuyen_mai\":\"" + esc(km.getTenKhuyenMai()) + "\",\"gia_tri_giam\":" + km.getGiaTriGiam() + ",\"trang_thai\":\"" + km.getTrangThai() + "\"}");
            }
            resp.sendRedirect(req.getContextPath() + "/manager/vouchers?msg=" + (rs > 0 ? "ok" : "error"));
        } catch (Exception e) {
            req.setAttribute("error", "Lỗi lưu khuyến mãi: " + e.getMessage());
            req.setAttribute("voucher", km);
            req.getRequestDispatcher("/views/voucher/voucher-form.jsp").forward(req, resp);
        }
    }

    private void delete(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int id = ParamUtil.getInt(req, "id");
        KhuyenMai km = id > 0 ? khuyenMaiDAO.findById(id) : null;
        if (km == null) {
            resp.sendRedirect(req.getContextPath() + "/manager/vouchers?msg=notfound");
            return;
        }
        boolean hasWalletRefs = !viDAO.findBySql("SELECT * FROM dbo.VI_VOUCHER_KHACH_HANG WHERE id_khuyen_mai = ?", id).isEmpty();
        if (hasWalletRefs) {
            String oldJson = "{\"trang_thai\":\"" + km.getTrangThai() + "\"}";
            km.setTrangThai("INACTIVE");
            khuyenMaiDAO.update(km);
            logAction(req, "DEACTIVATE_VOUCHER", km.getMaCodeKm(), oldJson, "{\"trang_thai\":\"INACTIVE\"}");
        } else {
            String oldJson = "{\"ten_khuyen_mai\":\"" + esc(km.getTenKhuyenMai()) + "\",\"ma_code_km\":\"" + esc(km.getMaCodeKm()) + "\"}";
            khuyenMaiDAO.delete(id);
            logAction(req, "DELETE_VOUCHER", km.getMaCodeKm(), oldJson, null);
        }
        resp.sendRedirect(req.getContextPath() + "/manager/vouchers?msg=deleted");
    }

    private void logAction(HttpServletRequest req, String action, String maBanGhi, String cu, String moi) {
        try {
            NhanVien actor = AuthUtil.getUser(req);
            if (actor != null) {
                nhatKyDAO.create(NhatKyHeThong.builder()
                        .idNhanVien(actor.getIdNhanVien())
                        .loaiHanhDong(action)
                        .bangTacDong("KHUYEN_MAI")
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
