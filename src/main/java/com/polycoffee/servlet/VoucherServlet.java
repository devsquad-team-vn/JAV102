package com.polycoffee.servlet;

import com.polycoffee.dao.DonHangDAO;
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
import java.time.LocalDate;
import java.time.ZoneId;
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
    private final DonHangDAO donHangDAO = new DonHangDAO();
    private final NhatKyHeThongDAO nhatKyDAO = new NhatKyHeThongDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String uri = req.getRequestURI();
        if (uri.contains("/add") || uri.contains("/edit")) {
            if (uri.contains("/edit")) {
                int id = ParamUtil.getInt(req, "id");
                KhuyenMai km = id > 0 ? khuyenMaiDAO.findById(id) : null;
                if (km == null) {
                    resp.sendRedirect(req.getContextPath() + "/manager/vouchers?msg=notfound");
                    return;
                }
                req.setAttribute("voucher", km);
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
        int pageSize = 10;
        int page = Math.max(1, ParamUtil.getInt(req, "page"));
        int totalItems = filtered.size();
        int totalPages = Math.max(1, (int) Math.ceil((double) totalItems / pageSize));
        if (page > totalPages) {
            page = totalPages;
        }
        int from = Math.min(totalItems, (page - 1) * pageSize);
        int to = Math.min(totalItems, from + pageSize);

        req.setAttribute("vouchers", filtered.subList(from, to));
        req.setAttribute("totalItems", totalItems);
        req.setAttribute("currentPage", page);
        req.setAttribute("totalPages", totalPages);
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
        long rawGiaTri = ParamUtil.getLong(req, "giaTriGiam");
        long rawGiamToiDa = ParamUtil.getLong(req, "giamToiDa");
        long rawDonToiThieu = ParamUtil.getLong(req, "donToiThieu");
        String phamVi = ParamUtil.getString(req, "phamViApDung");
        String hangToiThieu = ParamUtil.getString(req, "hangToiThieu");
        int rawDiemCanDoi = ParamUtil.getInt(req, "diemCanDoi");
        int rawTongLuot = ParamUtil.getInt(req, "tongLuotPhatHanh");
        int rawGioiHan = ParamUtil.getInt(req, "gioiHanMoiKhach");
        Date start = DateUtil.toDate(ParamUtil.getString(req, "ngayBatDau"), "yyyy-MM-dd");
        Date end = DateUtil.toDate(ParamUtil.getString(req, "ngayKetThuc"), "yyyy-MM-dd");
        int rawThuTu = ParamUtil.getInt(req, "thuTuHienThi");
        String trangThai = ParamUtil.getString(req, "trangThai");

        if (hangToiThieu != null && hangToiThieu.isBlank()) hangToiThieu = null;
        if (loaiGiam == null || (!"PERCENT".equals(loaiGiam) && !"FIXED_AMOUNT".equals(loaiGiam))) loaiGiam = "FIXED_AMOUNT";
        if (phamVi == null || phamVi.isBlank()) phamVi = "ALL";
        if (trangThai == null || trangThai.isBlank()) trangThai = "ACTIVE";

        Date effectiveStart = start != null ? start : new Date();
        Date effectiveEnd = end != null ? end : DateUtil.addDays(effectiveStart, 30);

        KhuyenMai existing = isEdit ? khuyenMaiDAO.findById(id) : null;
        KhuyenMai km = KhuyenMai.builder()
                .idKhuyenMai(isEdit ? id : null)
                .maCodeKm(code != null ? code.trim().toUpperCase() : "")
                .tenKhuyenMai(ten)
                .moTa(moTa)
                .loaiGiamGia(loaiGiam)
                .giaTriGiam(rawGiaTri)
                .giamToiDa(rawGiamToiDa > 0 ? rawGiamToiDa : null)
                .donToiThieu(rawDonToiThieu)
                .phamViApDung(phamVi)
                .hangToiThieu(hangToiThieu)
                .diemCanDoi(rawDiemCanDoi)
                .tongLuotPhatHanh(rawTongLuot)
                .soLuotDaDung(existing != null ? existing.getSoLuotDaDung() : 0)
                .gioiHanMoiKhach(rawGioiHan)
                .ngayBatDau(effectiveStart)
                .ngayKetThuc(effectiveEnd)
                .thuTuHienThi(rawThuTu)
                .trangThai(trangThai)
                .build();

        if (code == null || code.isBlank() || ten == null || ten.isBlank()) {
            req.setAttribute("error", "Mã code và tên khuyến mãi không được để trống!");
            req.setAttribute("voucher", km);
            req.getRequestDispatcher("/views/voucher/voucher-form.jsp").forward(req, resp);
            return;
        }
        if (rawGiaTri <= 0L) {
            req.setAttribute("error", "Giá trị giảm phải lớn hơn 0!");
            req.setAttribute("voucher", km);
            req.getRequestDispatcher("/views/voucher/voucher-form.jsp").forward(req, resp);
            return;
        }
        if ("PERCENT".equals(loaiGiam) && rawGiaTri > 100L) {
            req.setAttribute("error", "Phần trăm giảm giá phải từ 1% đến 100%!");
            req.setAttribute("voucher", km);
            req.getRequestDispatcher("/views/voucher/voucher-form.jsp").forward(req, resp);
            return;
        }
        if (rawDonToiThieu < 0L || rawGiamToiDa < 0L || rawDiemCanDoi < 0 || rawThuTu < 0) {
            req.setAttribute("error", "Đơn tối thiểu, giảm tối đa, điểm cần đổi và thứ tự hiển thị không được âm!");
            req.setAttribute("voucher", km);
            req.getRequestDispatcher("/views/voucher/voucher-form.jsp").forward(req, resp);
            return;
        }
        if (rawTongLuot <= 0 || rawGioiHan <= 0) {
            req.setAttribute("error", "Tổng lượt phát hành và giới hạn mỗi khách phải lớn hơn 0!");
            req.setAttribute("voucher", km);
            req.getRequestDispatcher("/views/voucher/voucher-form.jsp").forward(req, resp);
            return;
        }
        if (rawGioiHan > rawTongLuot) {
            req.setAttribute("error", "Giới hạn mỗi khách không được vượt quá tổng lượt phát hành!");
            req.setAttribute("voucher", km);
            req.getRequestDispatcher("/views/voucher/voucher-form.jsp").forward(req, resp);
            return;
        }
        int maxYear = LocalDate.now().getYear() + 5;
        int startYear = start != null ? start.toInstant().atZone(ZoneId.systemDefault()).toLocalDate().getYear() : maxYear;
        int endYear = end != null ? end.toInstant().atZone(ZoneId.systemDefault()).toLocalDate().getYear() : maxYear;
        if ((start != null && (startYear < 2020 || startYear > maxYear))
                || (end != null && (endYear < 2020 || endYear > maxYear))) {
            req.setAttribute("error", "Ngày áp dụng Voucher chỉ hợp lệ trong khoảng năm 2020 – " + maxYear + "!");
            req.setAttribute("voucher", km);
            req.getRequestDispatcher("/views/voucher/voucher-form.jsp").forward(req, resp);
            return;
        }
        if (start != null && end != null && end.before(start)) {
            req.setAttribute("error", "Ngày kết thúc phải lớn hơn hoặc bằng ngày bắt đầu!");
            req.setAttribute("voucher", km);
            req.getRequestDispatcher("/views/voucher/voucher-form.jsp").forward(req, resp);
            return;
        }
        boolean dupCode = isEdit
                ? !khuyenMaiDAO.findBySql("SELECT * FROM dbo.KHUYEN_MAI WHERE UPPER(ma_code_km) = UPPER(?) AND id_khuyen_mai <> ?", km.getMaCodeKm(), id).isEmpty()
                : !khuyenMaiDAO.findBySql("SELECT * FROM dbo.KHUYEN_MAI WHERE UPPER(ma_code_km) = UPPER(?)", km.getMaCodeKm()).isEmpty();
        if (dupCode) {
            req.setAttribute("error", "Mã khuyến mãi '" + km.getMaCodeKm() + "' đã tồn tại trên hệ thống!");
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
            req.setAttribute("error", "Không thể lưu khuyến mãi (vui lòng kiểm tra mã code và dữ liệu nhập).");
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
        boolean hasWalletRefs = !viDAO.findBySql("SELECT TOP 1 * FROM dbo.VI_VOUCHER_KHACH_HANG WHERE id_khuyen_mai = ?", id).isEmpty();
        boolean hasOrderRefs = !donHangDAO.findBySql("SELECT TOP 1 * FROM dbo.DON_HANG WHERE id_khuyen_mai = ?", id).isEmpty();
        if (hasWalletRefs || hasOrderRefs) {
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
