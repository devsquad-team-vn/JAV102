package com.polycoffee.dao;

import com.polycoffee.entity.DonHang;
import com.polycoffee.util.JdbcUtil;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

/**
 * DAO thao tac CRUD voi bang DON_HANG trong CSDL polycoffee.
 *
 * @author Kiệt (Nhóm PolyCoffee - JAV102)
 */
public class DonHangDAO implements CrudDAO<DonHang, Long> {

    private Timestamp toTimestamp(Date date) {
        return date != null ? new Timestamp(date.getTime()) : null;
    }

    private Integer getNullableInt(ResultSet rs, String col) throws SQLException {
        int val = rs.getInt(col);
        return rs.wasNull() ? null : val;
    }

    private Long getNullableLong(ResultSet rs, String col) throws SQLException {
        long val = rs.getLong(col);
        return rs.wasNull() ? null : val;
    }

    @Override
    public int create(DonHang entity) {
        String sql = "INSERT INTO dbo.DON_HANG " +
                     "(ma_don_hang, id_khach_hang, id_nhan_vien, id_ca_lam, id_khuyen_mai, kenh_ban, " +
                     "hinh_thuc_phuc_vu, so_ban_the_rung, gio_hen_lay, ma_nhan_do, tong_tien_mon, " +
                     "tien_giam_voucher, diem_su_dung, tien_giam_diem, tong_thanh_toan, diem_cong_them, " +
                     "phuong_thuc_tt, tien_khach_dua, tien_thoi_lai, trang_thai_tt, trang_thai_don, " +
                     "ly_do_huy, ghi_chu_hoan_tien, so_sao_danh_gia, noi_dung_danh_gia, ngay_tao) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try {
            return JdbcUtil.executeUpdate(sql,
                    entity.getMaDonHang(),
                    entity.getIdKhachHang(),
                    entity.getIdNhanVien(),
                    entity.getIdCaLam(),
                    entity.getIdKhuyenMai(),
                    entity.getKenhBan(),
                    entity.getHinhThucPhucVu(),
                    entity.getSoBanTheRung(),
                    toTimestamp(entity.getGioHenLay()),
                    entity.getMaNhanDo(),
                    entity.getTongTienMon(),
                    entity.getTienGiamVoucher() != null ? entity.getTienGiamVoucher() : 0L,
                    entity.getDiemSuDung() != null ? entity.getDiemSuDung() : 0,
                    entity.getTienGiamDiem() != null ? entity.getTienGiamDiem() : 0L,
                    entity.getTongThanhToan(),
                    entity.getDiemCongThem() != null ? entity.getDiemCongThem() : 0,
                    entity.getPhuongThucTt(),
                    entity.getTienKhachDua(),
                    entity.getTienThoiLai(),
                    entity.getTrangThaiTt(),
                    entity.getTrangThaiDon(),
                    entity.getLyDoHuy(),
                    entity.getGhiChuHoanTien(),
                    entity.getSoSaoDanhGia(),
                    entity.getNoiDungDanhGia(),
                    entity.getNgayTao() != null ? toTimestamp(entity.getNgayTao()) : new Timestamp(System.currentTimeMillis()));
        } catch (SQLException e) {
            throw new RuntimeException("Loi them moi DON_HANG: " + e.getMessage(), e);
        }
    }

    @Override
    public int update(DonHang entity) {
        String sql = "UPDATE dbo.DON_HANG " +
                     "SET ma_don_hang = ?, id_khach_hang = ?, id_nhan_vien = ?, id_ca_lam = ?, id_khuyen_mai = ?, " +
                     "kenh_ban = ?, hinh_thuc_phuc_vu = ?, so_ban_the_rung = ?, gio_hen_lay = ?, ma_nhan_do = ?, " +
                     "tong_tien_mon = ?, tien_giam_voucher = ?, diem_su_dung = ?, tien_giam_diem = ?, " +
                     "tong_thanh_toan = ?, diem_cong_them = ?, phuong_thuc_tt = ?, tien_khach_dua = ?, " +
                     "tien_thoi_lai = ?, trang_thai_tt = ?, trang_thai_don = ?, ly_do_huy = ?, " +
                     "ghi_chu_hoan_tien = ?, so_sao_danh_gia = ?, noi_dung_danh_gia = ? " +
                     "WHERE id_don_hang = ?";
        try {
            return JdbcUtil.executeUpdate(sql,
                    entity.getMaDonHang(),
                    entity.getIdKhachHang(),
                    entity.getIdNhanVien(),
                    entity.getIdCaLam(),
                    entity.getIdKhuyenMai(),
                    entity.getKenhBan(),
                    entity.getHinhThucPhucVu(),
                    entity.getSoBanTheRung(),
                    toTimestamp(entity.getGioHenLay()),
                    entity.getMaNhanDo(),
                    entity.getTongTienMon(),
                    entity.getTienGiamVoucher(),
                    entity.getDiemSuDung(),
                    entity.getTienGiamDiem(),
                    entity.getTongThanhToan(),
                    entity.getDiemCongThem(),
                    entity.getPhuongThucTt(),
                    entity.getTienKhachDua(),
                    entity.getTienThoiLai(),
                    entity.getTrangThaiTt(),
                    entity.getTrangThaiDon(),
                    entity.getLyDoHuy(),
                    entity.getGhiChuHoanTien(),
                    entity.getSoSaoDanhGia(),
                    entity.getNoiDungDanhGia(),
                    entity.getIdDonHang());
        } catch (SQLException e) {
            throw new RuntimeException("Loi cap nhat DON_HANG: " + e.getMessage(), e);
        }
    }

    @Override
    public int delete(Long id) {
        String sql = "DELETE FROM dbo.DON_HANG WHERE id_don_hang = ?";
        try {
            return JdbcUtil.executeUpdate(sql, id);
        } catch (SQLException e) {
            throw new RuntimeException("Loi xoa DON_HANG: " + e.getMessage(), e);
        }
    }

    @Override
    public List<DonHang> findAll() {
        String sql = "SELECT * FROM dbo.DON_HANG ORDER BY ngay_tao DESC";
        return findBySql(sql);
    }

    @Override
    public DonHang findById(Long id) {
        String sql = "SELECT * FROM dbo.DON_HANG WHERE id_don_hang = ?";
        List<DonHang> list = findBySql(sql, id);
        return list.isEmpty() ? null : list.get(0);
    }

    @Override
    public List<DonHang> findBySql(String sql, Object... values) {
        List<DonHang> list = new ArrayList<>();
        try (ResultSet rs = JdbcUtil.executeQuery(sql, values);
             Statement stmt = rs.getStatement();
             Connection conn = stmt.getConnection()) {
            while (rs.next()) {
                DonHang dh = new DonHang();
                dh.setIdDonHang(rs.getLong("id_don_hang"));
                dh.setMaDonHang(rs.getString("ma_don_hang"));
                dh.setIdKhachHang(getNullableInt(rs, "id_khach_hang"));
                dh.setIdNhanVien(getNullableInt(rs, "id_nhan_vien"));
                dh.setIdCaLam(getNullableInt(rs, "id_ca_lam"));
                dh.setIdKhuyenMai(getNullableInt(rs, "id_khuyen_mai"));
                dh.setKenhBan(rs.getString("kenh_ban"));
                dh.setHinhThucPhucVu(rs.getString("hinh_thuc_phuc_vu"));
                dh.setSoBanTheRung(rs.getNString("so_ban_the_rung"));
                dh.setGioHenLay(rs.getTimestamp("gio_hen_lay"));
                dh.setMaNhanDo(rs.getString("ma_nhan_do"));
                dh.setTongTienMon(rs.getLong("tong_tien_mon"));
                dh.setTienGiamVoucher(rs.getLong("tien_giam_voucher"));
                dh.setDiemSuDung(rs.getInt("diem_su_dung"));
                dh.setTienGiamDiem(rs.getLong("tien_giam_diem"));
                dh.setTongThanhToan(rs.getLong("tong_thanh_toan"));
                dh.setDiemCongThem(rs.getInt("diem_cong_them"));
                dh.setPhuongThucTt(rs.getString("phuong_thuc_tt"));
                dh.setTienKhachDua(getNullableLong(rs, "tien_khach_dua"));
                dh.setTienThoiLai(getNullableLong(rs, "tien_thoi_lai"));
                dh.setTrangThaiTt(rs.getString("trang_thai_tt"));
                dh.setTrangThaiDon(rs.getString("trang_thai_don"));
                dh.setLyDoHuy(rs.getNString("ly_do_huy"));
                dh.setGhiChuHoanTien(rs.getNString("ghi_chu_hoan_tien"));
                dh.setSoSaoDanhGia(getNullableInt(rs, "so_sao_danh_gia"));
                dh.setNoiDungDanhGia(rs.getNString("noi_dung_danh_gia"));
                dh.setNgayTao(rs.getTimestamp("ngay_tao"));
                list.add(dh);
            }
        } catch (SQLException e) {
            throw new RuntimeException("Loi truy van DON_HANG: " + e.getMessage(), e);
        }
        return list;
    }

    public DonHang findByMaDonHang(String maDonHang) {
        String sql = "SELECT * FROM dbo.DON_HANG WHERE ma_don_hang = ?";
        List<DonHang> list = findBySql(sql, maDonHang);
        return list.isEmpty() ? null : list.get(0);
    }

    public List<DonHang> findByTrangThaiDon(String trangThaiDon) {
        String sql = "SELECT * FROM dbo.DON_HANG WHERE trang_thai_don = ? ORDER BY ngay_tao ASC";
        return findBySql(sql, trangThaiDon);
    }

    // ==================== LAB 6: POS, HOA DON & PHAN TRANG ====================

    public static final String STATUS_PENDING = "PENDING_CONFIRM";
    public static final String STATUS_WAITING = "PREPARING";
    public static final String STATUS_READY = "READY";
    public static final String STATUS_FINISH = "COMPLETED";
    public static final String STATUS_CANCEL = "CANCELLED";

    public long createWithBillDetails(DonHang bill, List<com.polycoffee.entity.ChiTietDonHang> billDetails) {
        String sql = "INSERT INTO dbo.DON_HANG ("
                + "ma_don_hang, id_khach_hang, id_nhan_vien, id_ca_lam, id_khuyen_mai, "
                + "kenh_ban, hinh_thuc_phuc_vu, so_ban_the_rung, gio_hen_lay, ma_nhan_do, "
                + "tong_tien_mon, tien_giam_voucher, diem_su_dung, tien_giam_diem, "
                + "tong_thanh_toan, diem_cong_them, phuong_thuc_tt, tien_khach_dua, tien_thoi_lai, "
                + "trang_thai_tt, trang_thai_don, ly_do_huy, ghi_chu_hoan_tien, so_sao_danh_gia, noi_dung_danh_gia, ngay_tao"
                + ") VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        long generatedId = -1L;
        try (java.sql.Connection conn = JdbcUtil.getConnection();
             java.sql.PreparedStatement ps = conn.prepareStatement(sql, java.sql.Statement.RETURN_GENERATED_KEYS)) {

            ps.setString(1, bill.getMaDonHang());
            setNullableInt(ps, 2, bill.getIdKhachHang());
            setNullableInt(ps, 3, bill.getIdNhanVien());
            setNullableInt(ps, 4, bill.getIdCaLam());
            setNullableInt(ps, 5, bill.getIdKhuyenMai());
            ps.setString(6, bill.getKenhBan() != null ? bill.getKenhBan() : "POS");
            ps.setString(7, bill.getHinhThucPhucVu() != null ? bill.getHinhThucPhucVu() : "DINE_IN");
            ps.setNString(8, bill.getSoBanTheRung());
            if (bill.getGioHenLay() != null) {
                ps.setTimestamp(9, new java.sql.Timestamp(bill.getGioHenLay().getTime()));
            } else {
                ps.setNull(9, java.sql.Types.TIMESTAMP);
            }
            ps.setString(10, bill.getMaNhanDo());
            ps.setLong(11, bill.getTongTienMon() != null ? bill.getTongTienMon() : 0L);
            ps.setLong(12, bill.getTienGiamVoucher() != null ? bill.getTienGiamVoucher() : 0L);
            ps.setInt(13, bill.getDiemSuDung() != null ? bill.getDiemSuDung() : 0);
            ps.setLong(14, bill.getTienGiamDiem() != null ? bill.getTienGiamDiem() : 0L);
            ps.setLong(15, bill.getTongThanhToan() != null ? bill.getTongThanhToan() : 0L);
            ps.setInt(16, bill.getDiemCongThem() != null ? bill.getDiemCongThem() : 0);
            ps.setString(17, bill.getPhuongThucTt() != null ? bill.getPhuongThucTt() : "CASH");
            ps.setLong(18, bill.getTienKhachDua() != null ? bill.getTienKhachDua() : 0L);
            ps.setLong(19, bill.getTienThoiLai() != null ? bill.getTienThoiLai() : 0L);
            ps.setString(20, bill.getTrangThaiTt() != null ? bill.getTrangThaiTt() : "UNPAID");
            ps.setString(21, bill.getTrangThaiDon() != null ? bill.getTrangThaiDon() : STATUS_WAITING);
            ps.setNString(22, bill.getLyDoHuy());
            ps.setNString(23, bill.getGhiChuHoanTien());
            setNullableInt(ps, 24, bill.getSoSaoDanhGia());
            ps.setNString(25, bill.getNoiDungDanhGia());
            java.util.Date created = bill.getNgayTao() != null ? bill.getNgayTao() : new java.util.Date();
            ps.setTimestamp(26, new java.sql.Timestamp(created.getTime()));

            ps.executeUpdate();
            try (java.sql.ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) {
                    generatedId = rs.getLong(1);
                }
            }
        } catch (java.sql.SQLException e) {
            throw new RuntimeException("Loi tao hoa don va sinh ID DON_HANG: " + e.getMessage(), e);
        }

        if (generatedId > 0 && billDetails != null && !billDetails.isEmpty()) {
            ChiTietDonHangDAO ctDAO = new ChiTietDonHangDAO();
            for (com.polycoffee.entity.ChiTietDonHang ct : billDetails) {
                ct.setIdDonHang(generatedId);
                ctDAO.create(ct);
            }
            updateTotal(generatedId);
        }
        return generatedId;
    }

    public int updateTotal(long billId) {
        String sumSql = "SELECT ISNULL(SUM(CAST(so_luong AS BIGINT) * (don_gia_chot + ISNULL(tong_tien_topping, 0))), 0) "
                + "FROM dbo.CHI_TIET_DON_HANG WHERE id_don_hang = ?";
        long subtotal = 0L;
        try (java.sql.ResultSet rs = JdbcUtil.executeQuery(sumSql, billId);
             java.sql.Statement stmt = rs.getStatement();
             java.sql.Connection conn = stmt.getConnection()) {
            if (rs.next()) {
                subtotal = rs.getLong(1);
            }
        } catch (java.sql.SQLException e) {
            throw new RuntimeException("Loi tinh tong tien don hang: " + e.getMessage(), e);
        }

        DonHang current = findById(billId);
        Integer idKm = current != null ? current.getIdKhuyenMai() : null;
        long voucherDisc = (current != null && current.getTienGiamVoucher() != null) ? current.getTienGiamVoucher() : 0L;
        if (subtotal <= 0L) {
            idKm = null;
            voucherDisc = 0L;
        } else if (idKm != null) {
            com.polycoffee.entity.KhuyenMai km = new KhuyenMaiDAO().findById(idKm);
            if (km == null || (km.getDonToiThieu() != null && subtotal < km.getDonToiThieu())) {
                idKm = null;
                voucherDisc = 0L;
            } else {
                if ("PERCENT".equals(km.getLoaiGiamGia())) {
                    voucherDisc = (subtotal * km.getGiaTriGiam()) / 100L;
                    if (km.getGiamToiDa() != null && km.getGiamToiDa() > 0 && voucherDisc > km.getGiamToiDa()) {
                        voucherDisc = km.getGiamToiDa();
                    }
                } else {
                    voucherDisc = km.getGiaTriGiam();
                }
                voucherDisc = Math.min(subtotal, Math.max(0L, voucherDisc));
            }
        } else {
            voucherDisc = Math.min(subtotal, Math.max(0L, voucherDisc));
        }

        int reqPts = (current != null && current.getDiemSuDung() != null) ? current.getDiemSuDung() : 0;
        long afterVoucher = Math.max(0L, subtotal - voucherDisc);
        int effectivePts = Math.max(0, (int) Math.min(reqPts, (afterVoucher / 2L) / 1000L));
        long pointDisc = effectivePts * 1000L;
        long totalPay = Math.max(0L, afterVoucher - pointDisc);

        String updateSql = "UPDATE dbo.DON_HANG "
                + "SET tong_tien_mon = ?, id_khuyen_mai = ?, tien_giam_voucher = ?, "
                + "diem_su_dung = ?, tien_giam_diem = ?, tong_thanh_toan = ? "
                + "WHERE id_don_hang = ?";
        try (java.sql.Connection conn = JdbcUtil.getConnection();
             java.sql.PreparedStatement ps = conn.prepareStatement(updateSql)) {
            ps.setLong(1, subtotal);
            setNullableInt(ps, 2, idKm);
            ps.setLong(3, voucherDisc);
            ps.setInt(4, effectivePts);
            ps.setLong(5, pointDisc);
            ps.setLong(6, totalPay);
            ps.setLong(7, billId);
            return ps.executeUpdate();
        } catch (java.sql.SQLException e) {
            throw new RuntimeException("Loi cap nhat tong thanh toan DON_HANG: " + e.getMessage(), e);
        }
    }

    public int updateStatus(long billId, String status) {
        String sql = STATUS_FINISH.equals(status)
                ? "UPDATE dbo.DON_HANG SET trang_thai_don = ?, trang_thai_tt = 'PAID' WHERE id_don_hang = ?"
                : "UPDATE dbo.DON_HANG SET trang_thai_don = ? WHERE id_don_hang = ?";
        try {
            return JdbcUtil.executeUpdate(sql, status, billId);
        } catch (java.sql.SQLException e) {
            throw new RuntimeException("Loi cap nhat trang thai DON_HANG: " + e.getMessage(), e);
        }
    }

    public void restoreBenefitsOnCancel(long billId) {
        DonHang bill = findById(billId);
        if (bill == null || STATUS_CANCEL.equals(bill.getTrangThaiDon())) {
            return;
        }
        KhachHangDAO khDAO = new KhachHangDAO();
        com.polycoffee.entity.KhachHang kh = bill.getIdKhachHang() != null
                ? khDAO.findById(bill.getIdKhachHang()) : null;

        if (kh != null) {
            int usedPts = bill.getDiemSuDung() != null ? bill.getDiemSuDung() : 0;
            int earnedUndo = ("PAID".equals(bill.getTrangThaiTt()) && bill.getDiemCongThem() != null)
                    ? bill.getDiemCongThem() : 0;
            if (usedPts > 0 || earnedUndo > 0) {
                int curAvail = kh.getDiemKhaDung() != null ? kh.getDiemKhaDung() : 0;
                int curTotal = kh.getTongDiemTichLuy() != null ? kh.getTongDiemTichLuy() : 0;
                int nextAvail = Math.max(0, curAvail + usedPts - earnedUndo);
                int nextTotal = Math.max(0, curTotal - earnedUndo);
                kh.setDiemKhaDung(nextAvail);
                kh.setTongDiemTichLuy(nextTotal);
                kh.setHangThanhVien(nextTotal >= 1000 ? "Kim Cương"
                        : (nextTotal >= 400 ? "Vàng" : (nextTotal >= 100 ? "Bạc" : "Đồng")));
                khDAO.update(kh);
            }
        }

        if (bill.getIdKhuyenMai() != null) {
            KhuyenMaiDAO kmDAO = new KhuyenMaiDAO();
            com.polycoffee.entity.KhuyenMai km = kmDAO.findById(bill.getIdKhuyenMai());
            if (km != null && km.getSoLuotDaDung() != null && km.getSoLuotDaDung() > 0) {
                km.setSoLuotDaDung(km.getSoLuotDaDung() - 1);
                kmDAO.update(km);
            }
            if (kh != null) {
                ViVoucherKhachHangDAO viDAO = new ViVoucherKhachHangDAO();
                List<com.polycoffee.entity.ViVoucherKhachHang> usedList = viDAO.findBySql(
                        "SELECT * FROM dbo.VI_VOUCHER_KHACH_HANG WHERE id_khach_hang = ? AND id_khuyen_mai = ? AND trang_thai = 'USED'",
                        kh.getIdKhachHang(), bill.getIdKhuyenMai());
                if (!usedList.isEmpty()) {
                    com.polycoffee.entity.ViVoucherKhachHang vv = usedList.get(0);
                    vv.setTrangThai("UNUSED");
                    viDAO.update(vv);
                }
            }
        }

        try {
            JdbcUtil.executeUpdate(
                    "UPDATE dbo.DON_HANG SET diem_su_dung = 0, tien_giam_diem = 0, diem_cong_them = 0 WHERE id_don_hang = ?",
                    billId);
        } catch (java.sql.SQLException e) {
            throw new RuntimeException("Loi dat lai diem khi huy DON_HANG: " + e.getMessage(), e);
        }
    }

    public int cancelWithReason(long billId, String reason) {
        return cancelOrRefund(billId, reason, null);
    }

    public List<DonHang> findByUserId(int idNhanVien) {
        String sql = "SELECT * FROM dbo.DON_HANG WHERE id_nhan_vien = ? ORDER BY ngay_tao DESC, id_don_hang DESC";
        return findBySql(sql, idNhanVien);
    }

    public List<DonHang> findByCustomerId(int idKhachHang) {
        String sql = "SELECT * FROM dbo.DON_HANG WHERE id_khach_hang = ? ORDER BY ngay_tao DESC, id_don_hang DESC";
        return findBySql(sql, idKhachHang);
    }

    public DonHang findByIdAndUserId(long billId, int idNhanVien) {
        String sql = "SELECT * FROM dbo.DON_HANG WHERE id_don_hang = ? AND id_nhan_vien = ?";
        List<DonHang> list = findBySql(sql, billId, idNhanVien);
        return list.isEmpty() ? null : list.get(0);
    }

    public List<DonHang> findAllPaginated(String status, int page, int pageSize) {
        StringBuilder sb = new StringBuilder("SELECT * FROM dbo.DON_HANG WHERE 1=1");
        java.util.List<Object> params = new java.util.ArrayList<>();
        if (status != null && !status.isBlank()) {
            sb.append(" AND trang_thai_don = ?");
            params.add(status.trim());
        }
        sb.append(" ORDER BY ngay_tao DESC, id_don_hang DESC OFFSET ? ROWS FETCH NEXT ? ROWS ONLY");
        int offset = Math.max(0, (page - 1) * pageSize);
        params.add(offset);
        params.add(pageSize);
        return findBySql(sb.toString(), params.toArray());
    }

    public int countAllFiltered(String status) {
        StringBuilder sb = new StringBuilder("SELECT COUNT(*) FROM dbo.DON_HANG WHERE 1=1");
        java.util.List<Object> params = new java.util.ArrayList<>();
        if (status != null && !status.isBlank()) {
            sb.append(" AND trang_thai_don = ?");
            params.add(status.trim());
        }
        try (java.sql.ResultSet rs = JdbcUtil.executeQuery(sb.toString(), params.toArray());
             java.sql.Statement stmt = rs.getStatement();
             java.sql.Connection conn = stmt.getConnection()) {
            return rs.next() ? rs.getInt(1) : 0;
        } catch (java.sql.SQLException e) {
            throw new RuntimeException("Loi dem hoa don: " + e.getMessage(), e);
        }
    }

    private void setNullableInt(java.sql.PreparedStatement ps, int index, Integer value) throws java.sql.SQLException {
        if (value != null) {
            ps.setInt(index, value);
        } else {
            ps.setNull(index, java.sql.Types.INTEGER);
        }
    }

    private String truncate(String s, int max) {
        if (s == null) {
            return null;
        }
        return s.length() <= max ? s : s.substring(0, max);
    }

    /**
     * Huy don va ghi nhan REFUND_PENDING neu da thanh toan (cho Admin xac nhan REFUNDED),
     * dong thoi hoan tra diem/voucher cho khach hang va bo sung nhan vien/ca neu don chua gan.
     */
    public int cancelOrRefund(long billId, String reason, String refundNote) {
        return cancelOrRefund(billId, reason, refundNote, null, null);
    }

    public int cancelOrRefund(long billId, String reason, String refundNote, Integer actorStaffId, Integer openShiftId) {
        DonHang targetBill = findById(billId);
        if (targetBill == null || STATUS_CANCEL.equals(targetBill.getTrangThaiDon())) {
            return 0;
        }
        restoreBenefitsOnCancel(billId);
        boolean hasPaidAmount = targetBill.getTongThanhToan() != null
                && targetBill.getTongThanhToan() > 0L;
        String paidNote = !hasPaidAmount
                ? null
                : ((refundNote != null && !refundNote.isBlank())
                    ? truncate(refundNote.trim(), 300)
                    : "REFUND_PENDING: Chờ hoàn tiền sau hủy đơn");
        String unpaidNote = (hasPaidAmount && refundNote != null && !refundNote.isBlank())
                ? truncate(refundNote.trim(), 300)
                : null;
        String sql = "UPDATE dbo.DON_HANG SET trang_thai_don = ?, ly_do_huy = ?, "
                + "ghi_chu_hoan_tien = CASE WHEN trang_thai_tt = 'PAID' THEN ? ELSE ? END, "
                + "id_nhan_vien = COALESCE(id_nhan_vien, ?), "
                + "id_ca_lam = COALESCE(id_ca_lam, ?) "
                + "WHERE id_don_hang = ? AND trang_thai_don <> 'CANCELLED'";
        try (Connection conn = JdbcUtil.getConnection();
             java.sql.PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, STATUS_CANCEL);
            ps.setNString(2, truncate(reason, 300));
            ps.setNString(3, paidNote);
            ps.setNString(4, unpaidNote);
            setNullableInt(ps, 5, actorStaffId);
            setNullableInt(ps, 6, openShiftId);
            ps.setLong(7, billId);
            return ps.executeUpdate();
        } catch (java.sql.SQLException e) {
            throw new RuntimeException("Loi huy/hoan tien DON_HANG: " + e.getMessage(), e);
        }
    }

    /**
     * Luu danh gia 1-5 sao cua khach hang sau khi hoan tat don (REQ-19).
     */
    public int updateRating(long billId, int stars, String review) {
        int safeStars = Math.max(1, Math.min(5, stars));
        String sql = "UPDATE dbo.DON_HANG SET so_sao_danh_gia = ?, noi_dung_danh_gia = ? "
                + "WHERE id_don_hang = ? AND trang_thai_don = 'COMPLETED'";
        try {
            return JdbcUtil.executeUpdate(sql, safeStars, review, billId);
        } catch (java.sql.SQLException e) {
            throw new RuntimeException("Loi luu danh gia DON_HANG: " + e.getMessage(), e);
        }
    }

    /**
     * Dem so luong don hang theo tung trang_thai_don trong 1 truy van GROUP BY.
     */
    public Map<String, Integer> countByStatus() {
        Map<String, Integer> map = new HashMap<>();
        String sql = "SELECT trang_thai_don, COUNT(*) AS cnt FROM dbo.DON_HANG GROUP BY trang_thai_don";
        try (ResultSet rs = JdbcUtil.executeQuery(sql);
             Statement stmt = rs.getStatement();
             Connection conn = stmt.getConnection()) {
            while (rs.next()) {
                String st = rs.getString("trang_thai_don");
                if (st != null) {
                    map.put(st, rs.getInt("cnt"));
                }
            }
        } catch (SQLException e) {
            throw new RuntimeException("Loi thong ke don hang theo trang thai: " + e.getMessage(), e);
        }
        return map;
    }

    /**
     * Chuyen trang thai don POS tu PREPARING sang COMPLETED + PAID nguyen tu (chong thanh toan trung).
     */
    public boolean markPosBillPaidAtomic(DonHang bill) {
        if (bill == null || bill.getIdDonHang() == null) {
            return false;
        }
        String sql = "UPDATE dbo.DON_HANG SET phuong_thuc_tt = ?, tien_khach_dua = ?, tien_thoi_lai = ?, "
                + "trang_thai_tt = 'PAID', trang_thai_don = ?, diem_cong_them = ?, id_ca_lam = ? "
                + "WHERE id_don_hang = ? AND trang_thai_don = ?";
        try {
            return JdbcUtil.executeUpdate(
                    sql,
                    bill.getPhuongThucTt(),
                    bill.getTienKhachDua(),
                    bill.getTienThoiLai(),
                    STATUS_FINISH,
                    bill.getDiemCongThem() != null ? bill.getDiemCongThem() : 0,
                    bill.getIdCaLam(),
                    bill.getIdDonHang(),
                    STATUS_WAITING) > 0;
        } catch (SQLException e) {
            throw new RuntimeException("Loi chot thanh toan nguyen tu DON_HANG: " + e.getMessage(), e);
        }
    }

    /**
     * Dem nhanh so don Online can xu ly (PENDING_CONFIRM, PREPARING, READY).
     */
    public int countActiveOnlineOrders() {
        String sql = "SELECT COUNT(*) FROM dbo.DON_HANG WHERE kenh_ban = 'WEB' AND trang_thai_tt <> 'UNPAID' "
                + "AND trang_thai_don IN ('PENDING_CONFIRM', 'PREPARING', 'READY')";
        try (ResultSet rs = JdbcUtil.executeQuery(sql);
             Statement stmt = rs.getStatement();
             Connection conn = stmt.getConnection()) {
            return rs.next() ? rs.getInt(1) : 0;
        } catch (SQLException e) {
            throw new RuntimeException("Loi dem don Online dang hoat dong: " + e.getMessage(), e);
        }
    }

    /**
     * Tong hop diem danh gia trung binh va so luong danh gia theo tung san pham (chi tinh don COMPLETED, khử trùng đơn nhiều size).
     */
    public Map<Integer, Map<String, Object>> findProductRatingSummaryMap() {
        Map<Integer, Map<String, Object>> map = new HashMap<>();
        String sql = "SELECT t.id_san_pham, COUNT(*) AS review_count, AVG(CAST(t.so_sao_danh_gia AS FLOAT)) AS avg_rating "
                + "FROM ("
                + "    SELECT DISTINCT d.id_don_hang, kc.id_san_pham, d.so_sao_danh_gia "
                + "    FROM dbo.DON_HANG d "
                + "    JOIN dbo.CHI_TIET_DON_HANG ct ON ct.id_don_hang = d.id_don_hang "
                + "    JOIN dbo.KICH_CO_SAN_PHAM kc ON kc.id_kich_co_sp = ct.id_kich_co_sp "
                + "    WHERE d.trang_thai_don = 'COMPLETED' "
                + "      AND d.so_sao_danh_gia IS NOT NULL "
                + "      AND d.so_sao_danh_gia BETWEEN 1 AND 5"
                + ") t "
                + "GROUP BY t.id_san_pham";
        try (ResultSet rs = JdbcUtil.executeQuery(sql);
             Statement stmt = rs.getStatement();
             Connection conn = stmt.getConnection()) {
            while (rs.next()) {
                int productId = rs.getInt("id_san_pham");
                int count = rs.getInt("review_count");
                double avgRaw = rs.getDouble("avg_rating");
                double avgRounded = Math.round(avgRaw * 10.0) / 10.0;
                Map<String, Object> summary = new HashMap<>();
                summary.put("count", count);
                summary.put("avg", avgRounded);
                summary.put("avgText", String.format(Locale.US, "%.1f", avgRounded));
                map.put(productId, summary);
            }
        } catch (SQLException e) {
            throw new RuntimeException("Loi tong hop danh gia san pham: " + e.getMessage(), e);
        }
        return map;
    }

    /**
     * Lay danh sach danh gia cong khai cua khach hang da mua san pham (chi tinh don COMPLETED, khong lo thong tin nhay cam).
     */
    public List<Map<String, Object>> findProductReviews(int productId, int limit) {
        int safeLimit = Math.max(1, Math.min(limit, 500));
        List<Map<String, Object>> reviews = new ArrayList<>();
        String sql = "SELECT TOP (?) d.id_don_hang, d.so_sao_danh_gia, d.noi_dung_danh_gia, d.ngay_tao, "
                + "ISNULL(NULLIF(LTRIM(RTRIM(kh.ho_ten)), N''), N'Khách hàng PolyCoffee') AS ten_khach, "
                + "ISNULL(NULLIF(LTRIM(RTRIM(kh.hang_thanh_vien)), N''), N'Thành viên') AS hang_tv, "
                + "MIN(kc.ten_kich_co) AS ten_kich_co "
                + "FROM dbo.DON_HANG d "
                + "JOIN dbo.CHI_TIET_DON_HANG ct ON ct.id_don_hang = d.id_don_hang "
                + "JOIN dbo.KICH_CO_SAN_PHAM kc ON kc.id_kich_co_sp = ct.id_kich_co_sp "
                + "LEFT JOIN dbo.KHACH_HANG kh ON kh.id_khach_hang = d.id_khach_hang "
                + "WHERE kc.id_san_pham = ? "
                + "  AND d.trang_thai_don = 'COMPLETED' "
                + "  AND d.so_sao_danh_gia IS NOT NULL "
                + "  AND d.so_sao_danh_gia BETWEEN 1 AND 5 "
                + "GROUP BY d.id_don_hang, d.so_sao_danh_gia, d.noi_dung_danh_gia, d.ngay_tao, kh.ho_ten, kh.hang_thanh_vien "
                + "ORDER BY d.ngay_tao DESC, d.id_don_hang DESC";
        try (ResultSet rs = JdbcUtil.executeQuery(sql, safeLimit, productId);
             Statement stmt = rs.getStatement();
             Connection conn = stmt.getConnection()) {
            while (rs.next()) {
                String customerName = rs.getNString("ten_khach");
                if (customerName == null || customerName.trim().isEmpty()) {
                    customerName = "Khách hàng PolyCoffee";
                } else {
                    customerName = customerName.trim();
                }

                String avatarInitial = "K";
                String[] nameParts = customerName.split("\\s+");
                if (nameParts.length > 0 && !nameParts[nameParts.length - 1].isEmpty()) {
                    avatarInitial = nameParts[nameParts.length - 1].substring(0, 1).toUpperCase(Locale.forLanguageTag("vi-VN"));
                }

                String rawTier = rs.getNString("hang_tv");
                String tierLabel = normalizeCustomerTierLabel(rawTier);

                String rawComment = rs.getNString("noi_dung_danh_gia");
                String comment = rawComment != null ? rawComment.trim() : "";

                String rawSize = rs.getNString("ten_kich_co");
                String sizeName = rawSize != null ? rawSize.trim() : "";

                Timestamp ts = rs.getTimestamp("ngay_tao");
                Date orderDate = ts != null ? new Date(ts.getTime()) : null;

                Map<String, Object> item = new HashMap<>();
                item.put("customerName", customerName);
                item.put("avatarInitial", avatarInitial);
                item.put("tier", tierLabel);
                item.put("stars", rs.getInt("so_sao_danh_gia"));
                item.put("comment", comment);
                item.put("sizeName", sizeName);
                item.put("orderDate", orderDate);
                reviews.add(item);
            }
        } catch (SQLException e) {
            throw new RuntimeException("Loi truy van danh gia san pham: " + e.getMessage(), e);
        }
        return reviews;
    }

    private String normalizeCustomerTierLabel(String rawTier) {
        if (rawTier == null || rawTier.trim().isEmpty()) {
            return "Thành viên";
        }
        String trimmed = rawTier.trim();
        switch (trimmed.toUpperCase(Locale.ROOT)) {
            case "BRONZE":
            case "THANH_VIEN":
            case "MEMBER":
                return "Thành viên";
            case "SILVER":
                return "Bạc";
            case "GOLD":
                return "Vàng";
            case "DIAMOND":
            case "VIP":
                return "VIP";
            default:
                return trimmed;
        }
    }
}
