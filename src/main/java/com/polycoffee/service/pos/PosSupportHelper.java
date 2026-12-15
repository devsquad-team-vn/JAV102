package com.polycoffee.service.pos;

import com.polycoffee.dao.NhatKyHeThongDAO;
import com.polycoffee.entity.KhachHang;
import com.polycoffee.entity.NhanVien;
import com.polycoffee.entity.NhatKyHeThong;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.Date;

/**
 * Lop ho tro dung chung cho cac Service POS: ghi AuditLog, phan hang, JSON va escape chuoi.
 * @author Kiệt (Nhóm PolyCoffee - JAV102)
 */
public class PosSupportHelper {

    private final NhatKyHeThongDAO nhatKyDAO = new NhatKyHeThongDAO();

    public int tierRank(String tier) {
        if ("Kim Cương".equalsIgnoreCase(tier)) return 4;
        if ("Vàng".equalsIgnoreCase(tier)) return 3;
        if ("Bạc".equalsIgnoreCase(tier)) return 2;
        return 1;
    }

    public void logAction(HttpServletRequest req, NhanVien user, String action, String maBanGhi, String moi) {
        logAction(req, user, action, maBanGhi, null, moi);
    }

    public void logAction(HttpServletRequest req, NhanVien user, String action, String maBanGhi, String cu, String moi) {
        logAction(req, user, "DON_HANG", action, maBanGhi, cu, moi);
    }

    public void logAction(HttpServletRequest req, NhanVien user, String tableName, String action, String maBanGhi, String cu, String moi) {
        try {
            nhatKyDAO.create(NhatKyHeThong.builder()
                    .idNhanVien(user.getIdNhanVien())
                    .loaiHanhDong(action)
                    .bangTacDong(tableName)
                    .maBanGhi(maBanGhi)
                    .duLieuCu(cu)
                    .duLieuMoi(moi)
                    .diaChiIp(req.getRemoteAddr())
                    .thoiGian(new Date())
                    .build());
        } catch (Exception ignored) {
        }
    }

    public void writeJson(HttpServletResponse resp, String json) throws IOException {
        resp.setContentType("application/json; charset=UTF-8");
        resp.setCharacterEncoding("UTF-8");
        resp.getWriter().write(json);
    }

    public String customerToJson(KhachHang kh, boolean verified) {
        return "{\"idKhachHang\":" + kh.getIdKhachHang()
                + ",\"hoTen\":\"" + esc(kh.getHoTen()) + "\""
                + ",\"soDienThoai\":\"" + esc(kh.getSoDienThoai()) + "\""
                + ",\"hangThanhVien\":\"" + esc(kh.getHangThanhVien()) + "\""
                + ",\"diemKhaDung\":" + (kh.getDiemKhaDung() != null ? kh.getDiemKhaDung() : 0)
                + ",\"verified\":" + verified + "}";
    }

    public String esc(String s) {
        return s == null ? "" : s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
