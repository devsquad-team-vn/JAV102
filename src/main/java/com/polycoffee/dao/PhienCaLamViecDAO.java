package com.polycoffee.dao;

import com.polycoffee.entity.PhienCaLamViec;
import com.polycoffee.util.JdbcUtil;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

/**
 * DAO thao tac CRUD voi bang PHIEN_CA_LAM_VIEC trong CSDL polycoffee.
 *
 * @author Quý (Nhóm PolyCoffee - JAV102)
 */
public class PhienCaLamViecDAO implements CrudDAO<PhienCaLamViec, Integer> {

    private Timestamp toTimestamp(Date date) {
        return date != null ? new Timestamp(date.getTime()) : null;
    }

    @Override
    public int create(PhienCaLamViec entity) {
        String sql = "INSERT INTO dbo.PHIEN_CA_LAM_VIEC " +
                "(ma_ca_lam, id_nhan_vien, thoi_gian_mo_ca, thoi_gian_ket_ca, tien_dau_ca, " +
                "tong_tien_mat_ht, tong_tien_qr_ht, tien_mat_thuc_te, ghi_chu_chenh_lech, trang_thai) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try {
            return JdbcUtil.executeUpdate(sql,
                    entity.getMaCaLam(),
                    entity.getIdNhanVien(),
                    entity.getThoiGianMoCa() != null ? toTimestamp(entity.getThoiGianMoCa()) : new Timestamp(System.currentTimeMillis()),
                    toTimestamp(entity.getThoiGianKetCa()),
                    entity.getTienDauCa(),
                    entity.getTongTienMatHt() != null ? entity.getTongTienMatHt() : 0L,
                    entity.getTongTienQrHt() != null ? entity.getTongTienQrHt() : 0L,
                    entity.getTienMatThucTe(),
                    entity.getGhiChuChenhLech(),
                    entity.getTrangThai() != null ? entity.getTrangThai() : "OPEN");
        } catch (SQLException e) {
            throw new RuntimeException("Loi them moi PHIEN_CA_LAM_VIEC: " + e.getMessage(), e);
        }
    }

    @Override
    public int update(PhienCaLamViec entity) {
        String sql = "UPDATE dbo.PHIEN_CA_LAM_VIEC " +
                "SET ma_ca_lam = ?, id_nhan_vien = ?, thoi_gian_mo_ca = ?, thoi_gian_ket_ca = ?, " +
                "tien_dau_ca = ?, tong_tien_mat_ht = ?, tong_tien_qr_ht = ?, " +
                "tien_mat_thuc_te = ?, ghi_chu_chenh_lech = ?, trang_thai = ? " +
                "WHERE id_ca_lam = ?";
        try {
            return JdbcUtil.executeUpdate(sql,
                    entity.getMaCaLam(),
                    entity.getIdNhanVien(),
                    toTimestamp(entity.getThoiGianMoCa()),
                    toTimestamp(entity.getThoiGianKetCa()),
                    entity.getTienDauCa(),
                    entity.getTongTienMatHt(),
                    entity.getTongTienQrHt(),
                    entity.getTienMatThucTe(),
                    entity.getGhiChuChenhLech(),
                    entity.getTrangThai(),
                    entity.getIdCaLam());
        } catch (SQLException e) {
            throw new RuntimeException("Loi cap nhat PHIEN_CA_LAM_VIEC: " + e.getMessage(), e);
        }
    }

    @Override
    public int delete(Integer id) {
        String sql = "DELETE FROM dbo.PHIEN_CA_LAM_VIEC WHERE id_ca_lam = ?";
        try {
            return JdbcUtil.executeUpdate(sql, id);
        } catch (SQLException e) {
            throw new RuntimeException("Loi xoa PHIEN_CA_LAM_VIEC: " + e.getMessage(), e);
        }
    }

    @Override
    public List<PhienCaLamViec> findAll() {
        String sql = "SELECT * FROM dbo.PHIEN_CA_LAM_VIEC ORDER BY thoi_gian_mo_ca DESC";
        return findBySql(sql);
    }

    @Override
    public PhienCaLamViec findById(Integer id) {
        String sql = "SELECT * FROM dbo.PHIEN_CA_LAM_VIEC WHERE id_ca_lam = ?";
        List<PhienCaLamViec> list = findBySql(sql, id);
        return list.isEmpty() ? null : list.get(0);
    }

    @Override
    public List<PhienCaLamViec> findBySql(String sql, Object... values) {
        List<PhienCaLamViec> list = new ArrayList<>();
        try (ResultSet rs = JdbcUtil.executeQuery(sql, values);
             Statement stmt = rs.getStatement();
             Connection conn = stmt.getConnection()) {
            while (rs.next()) {
                PhienCaLamViec ca = new PhienCaLamViec();
                ca.setIdCaLam(rs.getInt("id_ca_lam"));
                ca.setMaCaLam(rs.getString("ma_ca_lam"));
                ca.setIdNhanVien(rs.getInt("id_nhan_vien"));
                ca.setThoiGianMoCa(rs.getTimestamp("thoi_gian_mo_ca"));
                ca.setThoiGianKetCa(rs.getTimestamp("thoi_gian_ket_ca"));
                ca.setTienDauCa(rs.getLong("tien_dau_ca"));
                ca.setTongTienMatHt(rs.getLong("tong_tien_mat_ht"));
                ca.setTongTienQrHt(rs.getLong("tong_tien_qr_ht"));
                long tienThucTe = rs.getLong("tien_mat_thuc_te");
                ca.setTienMatThucTe(rs.wasNull() ? null : tienThucTe);
                ca.setGhiChuChenhLech(rs.getNString("ghi_chu_chenh_lech"));
                ca.setTrangThai(rs.getString("trang_thai"));
                list.add(ca);
            }
        } catch (SQLException e) {
            throw new RuntimeException("Loi truy van PHIEN_CA_LAM_VIEC: " + e.getMessage(), e);
        }
        return list;
    }

    public PhienCaLamViec findByMaCaLam(String maCaLam) {
        String sql = "SELECT * FROM dbo.PHIEN_CA_LAM_VIEC WHERE ma_ca_lam = ?";
        List<PhienCaLamViec> list = findBySql(sql, maCaLam);
        return list.isEmpty() ? null : list.get(0);
    }

    public PhienCaLamViec findLatestOpenShift() {
        String sql = "SELECT TOP 1 * FROM dbo.PHIEN_CA_LAM_VIEC WHERE trang_thai = 'OPEN' ORDER BY thoi_gian_mo_ca DESC";
        List<PhienCaLamViec> list = findBySql(sql);
        return list.isEmpty() ? null : list.get(0);
    }

    public PhienCaLamViec findOpenShiftByStaff(int idNhanVien) {
        if (idNhanVien <= 0) {
            return null;
        }
        String sql = "SELECT TOP 1 * FROM dbo.PHIEN_CA_LAM_VIEC "
                + "WHERE id_nhan_vien = ? AND trang_thai = 'OPEN' ORDER BY thoi_gian_mo_ca DESC";
        List<PhienCaLamViec> list = findBySql(sql, idNhanVien);
        return list.isEmpty() ? null : list.get(0);
    }

    public List<PhienCaLamViec> findAllOpenShifts() {
        String sql = "SELECT * FROM dbo.PHIEN_CA_LAM_VIEC WHERE trang_thai = 'OPEN' ORDER BY thoi_gian_mo_ca DESC";
        return findBySql(sql);
    }

    public PhienCaLamViec resolveOpenShiftForActor(Integer idNhanVien) {
        if (idNhanVien != null && idNhanVien > 0) {
            PhienCaLamViec own = findOpenShiftByStaff(idNhanVien);
            if (own != null) {
                return own;
            }
        }
        return findLatestOpenShift();
    }

    public static boolean isOverdueShift(PhienCaLamViec ca) {
        if (ca == null || !"OPEN".equalsIgnoreCase(ca.getTrangThai()) || ca.getThoiGianMoCa() == null) {
            return false;
        }
        LocalDate openDate = ca.getThoiGianMoCa().toInstant().atZone(ZoneId.systemDefault()).toLocalDate();
        return openDate.isBefore(LocalDate.now());
    }

    public int addCashTotal(int idCaLam, long amount) {
        if (idCaLam <= 0 || amount <= 0L) {
            return 0;
        }
        String sql = "UPDATE dbo.PHIEN_CA_LAM_VIEC SET tong_tien_mat_ht = ISNULL(tong_tien_mat_ht, 0) + ? "
                + "WHERE id_ca_lam = ? AND trang_thai = 'OPEN'";
        try {
            return JdbcUtil.executeUpdate(sql, amount, idCaLam);
        } catch (SQLException e) {
            throw new RuntimeException("Loi cong tien mat PHIEN_CA_LAM_VIEC: " + e.getMessage(), e);
        }
    }

    public int addQrTotal(int idCaLam, long amount) {
        if (idCaLam <= 0 || amount <= 0L) {
            return 0;
        }
        String sql = "UPDATE dbo.PHIEN_CA_LAM_VIEC SET tong_tien_qr_ht = ISNULL(tong_tien_qr_ht, 0) + ? "
                + "WHERE id_ca_lam = ? AND trang_thai = 'OPEN'";
        try {
            return JdbcUtil.executeUpdate(sql, amount, idCaLam);
        } catch (SQLException e) {
            throw new RuntimeException("Loi cong tien QR PHIEN_CA_LAM_VIEC: " + e.getMessage(), e);
        }
    }

    public int subtractCashTotal(int idCaLam, long amount) {
        if (idCaLam <= 0 || amount <= 0L) {
            return 0;
        }
        String sql = "UPDATE dbo.PHIEN_CA_LAM_VIEC "
                + "SET tong_tien_mat_ht = CASE WHEN ISNULL(tong_tien_mat_ht, 0) >= ? THEN ISNULL(tong_tien_mat_ht, 0) - ? ELSE 0 END "
                + "WHERE id_ca_lam = ? AND trang_thai = 'OPEN'";
        try {
            return JdbcUtil.executeUpdate(sql, amount, amount, idCaLam);
        } catch (SQLException e) {
            throw new RuntimeException("Loi tru tien mat hoan tien PHIEN_CA_LAM_VIEC: " + e.getMessage(), e);
        }
    }

    public int subtractQrTotal(int idCaLam, long amount) {
        if (idCaLam <= 0 || amount <= 0L) {
            return 0;
        }
        String sql = "UPDATE dbo.PHIEN_CA_LAM_VIEC "
                + "SET tong_tien_qr_ht = CASE WHEN ISNULL(tong_tien_qr_ht, 0) >= ? THEN ISNULL(tong_tien_qr_ht, 0) - ? ELSE 0 END "
                + "WHERE id_ca_lam = ? AND trang_thai = 'OPEN'";
        try {
            return JdbcUtil.executeUpdate(sql, amount, amount, idCaLam);
        } catch (SQLException e) {
            throw new RuntimeException("Loi tru tien QR hoan tien PHIEN_CA_LAM_VIEC: " + e.getMessage(), e);
        }
    }
}
