package com.polycoffee.dao;

import com.polycoffee.entity.NhanVien;
import com.polycoffee.util.AuthUtil;
import com.polycoffee.util.JdbcUtil;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

/**
 * DAO thao tac CRUD voi bang NHAN_VIEN trong CSDL polycoffee.
 *
 * @author Nam (Nhóm PolyCoffee - JAV102)
 */
public class NhanVienDAO implements CrudDAO<NhanVien, Integer> {

    private Timestamp toTimestamp(Date date) {
        return date != null ? new Timestamp(date.getTime()) : null;
    }

    @Override
    public int create(NhanVien entity) {
        String sql = "INSERT INTO dbo.NHAN_VIEN " +
                "(ma_nhan_vien, ten_dang_nhap, email, mat_khau_bam, ho_ten, so_dien_thoai, " +
                "dia_chi, anh_dai_dien, vai_tro, so_lan_sai_mk, khoa_den_luc, dang_hoat_dong, ngay_tao) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try {
            return JdbcUtil.executeUpdate(sql,
                    entity.getMaNhanVien(),
                    entity.getTenDangNhap(),
                    entity.getEmail(),
                    entity.getMatKhauBam(),
                    entity.getHoTen(),
                    entity.getSoDienThoai(),
                    entity.getDiaChi(),
                    entity.getAnhDaiDien(),
                    entity.getVaiTro(),
                    entity.getSoLanSaiMk() != null ? entity.getSoLanSaiMk() : 0,
                    toTimestamp(entity.getKhoaDenLuc()),
                    entity.getDangHoatDong() != null ? entity.getDangHoatDong() : Boolean.TRUE,
                    entity.getNgayTao() != null ? toTimestamp(entity.getNgayTao()) : new Timestamp(System.currentTimeMillis()));
        } catch (SQLException e) {
            throw new RuntimeException("Loi them moi NHAN_VIEN: " + e.getMessage(), e);
        }
    }

    @Override
    public int update(NhanVien entity) {
        String sql = "UPDATE dbo.NHAN_VIEN " +
                "SET ma_nhan_vien = ?, ten_dang_nhap = ?, email = ?, mat_khau_bam = ?, ho_ten = ?, " +
                "so_dien_thoai = ?, dia_chi = ?, anh_dai_dien = ?, vai_tro = ?, " +
                "so_lan_sai_mk = ?, khoa_den_luc = ?, dang_hoat_dong = ? " +
                "WHERE id_nhan_vien = ?";
        try {
            return JdbcUtil.executeUpdate(sql,
                    entity.getMaNhanVien(),
                    entity.getTenDangNhap(),
                    entity.getEmail(),
                    entity.getMatKhauBam(),
                    entity.getHoTen(),
                    entity.getSoDienThoai(),
                    entity.getDiaChi(),
                    entity.getAnhDaiDien(),
                    entity.getVaiTro(),
                    entity.getSoLanSaiMk(),
                    toTimestamp(entity.getKhoaDenLuc()),
                    entity.getDangHoatDong(),
                    entity.getIdNhanVien());
        } catch (SQLException e) {
            throw new RuntimeException("Loi cap nhat NHAN_VIEN: " + e.getMessage(), e);
        }
    }

    @Override
    public int delete(Integer id) {
        String sql = "DELETE FROM dbo.NHAN_VIEN WHERE id_nhan_vien = ?";
        try {
            return JdbcUtil.executeUpdate(sql, id);
        } catch (SQLException e) {
            throw new RuntimeException("Loi xoa NHAN_VIEN: " + e.getMessage(), e);
        }
    }

    @Override
    public List<NhanVien> findAll() {
        String sql = "SELECT * FROM dbo.NHAN_VIEN ORDER BY id_nhan_vien ASC";
        return findBySql(sql);
    }

    @Override
    public NhanVien findById(Integer id) {
        String sql = "SELECT * FROM dbo.NHAN_VIEN WHERE id_nhan_vien = ?";
        List<NhanVien> list = findBySql(sql, id);
        return list.isEmpty() ? null : list.get(0);
    }

    @Override
    public List<NhanVien> findBySql(String sql, Object... values) {
        List<NhanVien> list = new ArrayList<>();
        try (ResultSet rs = JdbcUtil.executeQuery(sql, values);
             Statement stmt = rs.getStatement();
             Connection conn = stmt.getConnection()) {
            while (rs.next()) {
                NhanVien nv = new NhanVien();
                nv.setIdNhanVien(rs.getInt("id_nhan_vien"));
                nv.setMaNhanVien(rs.getString("ma_nhan_vien"));
                nv.setTenDangNhap(rs.getString("ten_dang_nhap"));
                nv.setEmail(rs.getString("email"));
                nv.setMatKhauBam(rs.getString("mat_khau_bam"));
                nv.setHoTen(rs.getNString("ho_ten"));
                nv.setSoDienThoai(rs.getString("so_dien_thoai"));
                nv.setDiaChi(rs.getNString("dia_chi"));
                nv.setAnhDaiDien(rs.getString("anh_dai_dien"));
                nv.setVaiTro(rs.getString("vai_tro"));
                nv.setSoLanSaiMk(rs.getInt("so_lan_sai_mk"));
                nv.setKhoaDenLuc(rs.getTimestamp("khoa_den_luc"));
                nv.setDangHoatDong(rs.getBoolean("dang_hoat_dong"));
                nv.setNgayTao(rs.getTimestamp("ngay_tao"));
                list.add(nv);
            }
        } catch (SQLException e) {
            throw new RuntimeException("Loi truy van NHAN_VIEN: " + e.getMessage(), e);
        }
        return list;
    }

    public NhanVien findByTenDangNhap(String tenDangNhap) {
        String sql = "SELECT * FROM dbo.NHAN_VIEN WHERE ten_dang_nhap = ?";
        List<NhanVien> list = findBySql(sql, tenDangNhap);
        return list.isEmpty() ? null : list.get(0);
    }

    /**
     * Tim nhan vien theo email hoac ten dang nhap (Lab 4 - Bai 3).
     */
    public NhanVien findByEmail(String email) {
        String sql = "SELECT * FROM dbo.NHAN_VIEN WHERE email = ? OR ten_dang_nhap = ?";
        List<NhanVien> list = findBySql(sql, email, email);
        return list.isEmpty() ? null : list.get(0);
    }

    /**
     * Lay danh sach nhan vien theo vai tro (Slide 5).
     */
    public List<NhanVien> findByRole(String vaiTro) {
        String sql = "SELECT * FROM dbo.NHAN_VIEN WHERE vai_tro = ? ORDER BY id_nhan_vien ASC";
        return findBySql(sql, vaiTro);
    }

    /**
     * Cap nhat thong tin co ban nhan vien khong ghi de mat khau (Slide 5).
     */
    public int updateUserInfo(NhanVien entity) {
        String sql = "UPDATE dbo.NHAN_VIEN " +
                "SET ho_ten = ?, email = ?, so_dien_thoai = ?, dia_chi = ?, vai_tro = ?, dang_hoat_dong = ? " +
                "WHERE id_nhan_vien = ?";
        try {
            return JdbcUtil.executeUpdate(sql,
                    entity.getHoTen(),
                    entity.getEmail(),
                    entity.getSoDienThoai(),
                    entity.getDiaChi(),
                    entity.getVaiTro(),
                    entity.getDangHoatDong(),
                    entity.getIdNhanVien());
        } catch (SQLException e) {
            throw new RuntimeException("Loi cap nhat thong tin NHAN_VIEN: " + e.getMessage(), e);
        }
    }

    /**
     * Khoa hoac mo khoa tai khoan nhan vien (Slide 5).
     */
    public int updateStatus(Integer id, boolean active) {
        String sql = "UPDATE dbo.NHAN_VIEN SET dang_hoat_dong = ? WHERE id_nhan_vien = ?";
        try {
            return JdbcUtil.executeUpdate(sql, active, id);
        } catch (SQLException e) {
            throw new RuntimeException("Loi cap nhat trang thai NHAN_VIEN: " + e.getMessage(), e);
        }
    }

    /**
     * Khoa tai khoan nhan vien nguyen tu: chi cho phep khi actor van la ADMIN hoat dong va he thong con it nhat 1 ADMIN khac.
     */
    public int lockStaffSafelyAtomic(int targetId, int actorId) {
        String sql = "UPDATE dbo.NHAN_VIEN " +
                "SET dang_hoat_dong = 0 " +
                "WHERE id_nhan_vien = ? " +
                "  AND id_nhan_vien <> ? " +
                "  AND EXISTS (" +
                "      SELECT 1 FROM dbo.NHAN_VIEN " +
                "      WHERE id_nhan_vien = ? AND vai_tro = 'ADMIN' AND dang_hoat_dong = 1" +
                "  ) " +
                "  AND (" +
                "      vai_tro <> 'ADMIN' " +
                "      OR (SELECT COUNT(*) FROM dbo.NHAN_VIEN WHERE vai_tro = 'ADMIN' AND dang_hoat_dong = 1 AND id_nhan_vien <> ?) >= 1" +
                "  )";
        try {
            return JdbcUtil.executeUpdate(sql, targetId, actorId, actorId, targetId);
        } catch (SQLException e) {
            throw new RuntimeException("Loi khoa tai khoan NHAN_VIEN nguyen tu: " + e.getMessage(), e);
        }
    }

    /**
     * Cap nhat thong tin nhan vien nguyen tu: xac minh actor van la ADMIN active va khong lam mat ADMIN cuoi cung.
     */
    public int updateUserInfoSafelyAtomic(NhanVien entity, int actorId) {
        boolean keepsActiveAdmin = "ADMIN".equals(entity.getVaiTro()) && Boolean.TRUE.equals(entity.getDangHoatDong());
        if (keepsActiveAdmin) {
            String sql = "UPDATE dbo.NHAN_VIEN " +
                    "SET ho_ten = ?, email = ?, so_dien_thoai = ?, dia_chi = ?, vai_tro = ?, dang_hoat_dong = ? " +
                    "WHERE id_nhan_vien = ? " +
                    "  AND EXISTS (SELECT 1 FROM dbo.NHAN_VIEN WHERE id_nhan_vien = ? AND vai_tro = 'ADMIN' AND dang_hoat_dong = 1)";
            try {
                return JdbcUtil.executeUpdate(sql,
                        entity.getHoTen(),
                        entity.getEmail(),
                        entity.getSoDienThoai(),
                        entity.getDiaChi(),
                        entity.getVaiTro(),
                        entity.getDangHoatDong(),
                        entity.getIdNhanVien(),
                        actorId);
            } catch (SQLException e) {
                throw new RuntimeException("Loi cap nhat thong tin NHAN_VIEN: " + e.getMessage(), e);
            }
        }
        String sql = "UPDATE dbo.NHAN_VIEN " +
                "SET ho_ten = ?, email = ?, so_dien_thoai = ?, dia_chi = ?, vai_tro = ?, dang_hoat_dong = ? " +
                "WHERE id_nhan_vien = ? " +
                "  AND id_nhan_vien <> ? " +
                "  AND EXISTS (SELECT 1 FROM dbo.NHAN_VIEN WHERE id_nhan_vien = ? AND vai_tro = 'ADMIN' AND dang_hoat_dong = 1) " +
                "  AND (" +
                "      vai_tro <> 'ADMIN' " +
                "      OR (SELECT COUNT(*) FROM dbo.NHAN_VIEN WHERE vai_tro = 'ADMIN' AND dang_hoat_dong = 1 AND id_nhan_vien <> ?) >= 1" +
                "  )";
        try {
            return JdbcUtil.executeUpdate(sql,
                    entity.getHoTen(),
                    entity.getEmail(),
                    entity.getSoDienThoai(),
                    entity.getDiaChi(),
                    entity.getVaiTro(),
                    entity.getDangHoatDong(),
                    entity.getIdNhanVien(),
                    actorId,
                    actorId,
                    entity.getIdNhanVien());
        } catch (SQLException e) {
            throw new RuntimeException("Loi cap nhat thong tin NHAN_VIEN nguyen tu: " + e.getMessage(), e);
        }
    }

    /**
     * Cap nhat mat khau moi sau khi reset ngau nhien va mo khoa brute-force (Lab 5 - Bai 3).
     */
    public int updatePassword(Integer idNhanVien, String newRawPassword) {
        String hashed = AuthUtil.hashSha256(newRawPassword);
        String sql = "UPDATE dbo.NHAN_VIEN SET mat_khau_bam = ?, so_lan_sai_mk = 0, khoa_den_luc = NULL WHERE id_nhan_vien = ?";
        try {
            return JdbcUtil.executeUpdate(sql, hashed, idNhanVien);
        } catch (SQLException e) {
            throw new RuntimeException("Loi cap nhat mat khau NHAN_VIEN: " + e.getMessage(), e);
        }
    }

    private void appendSearchFilter(StringBuilder where, List<Object> params,
                                    String hoTen, String email, Boolean dangHoatDong) {
        if (hoTen != null && !hoTen.isBlank()) {
            where.append(" AND ho_ten LIKE ?");
            params.add("%" + hoTen.trim() + "%");
        }
        if (email != null && !email.isBlank()) {
            where.append(" AND email LIKE ?");
            params.add("%" + email.trim() + "%");
        }
        if (dangHoatDong != null) {
            where.append(" AND dang_hoat_dong = ?");
            params.add(dangHoatDong);
        }
    }

    /**
     * Tim kiem ket hop 3 tieu chi (Ten, Email, Trang thai) + phan trang 10 NV/trang (Lab 5 - Bai 2).
     */
    public List<NhanVien> searchAndPaginate(String hoTen, String email, Boolean dangHoatDong, int page, int pageSize) {
        StringBuilder sql = new StringBuilder("SELECT * FROM dbo.NHAN_VIEN WHERE 1=1");
        List<Object> params = new ArrayList<>();
        appendSearchFilter(sql, params, hoTen, email, dangHoatDong);
        int offset = Math.max(0, (page - 1) * pageSize);
        sql.append(" ORDER BY id_nhan_vien ASC OFFSET ? ROWS FETCH NEXT ? ROWS ONLY");
        params.add(offset);
        params.add(pageSize);
        return findBySql(sql.toString(), params.toArray());
    }

    /**
     * Dem tong so nhan vien thoa dieu kien loc (Lab 5 - Bai 2).
     */
    public int countFiltered(String hoTen, String email, Boolean dangHoatDong) {
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM dbo.NHAN_VIEN WHERE 1=1");
        List<Object> params = new ArrayList<>();
        appendSearchFilter(sql, params, hoTen, email, dangHoatDong);
        try (ResultSet rs = JdbcUtil.executeQuery(sql.toString(), params.toArray());
             Statement stmt = rs.getStatement();
             Connection conn = stmt.getConnection()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            throw new RuntimeException("Loi dem NHAN_VIEN theo bo loc: " + e.getMessage(), e);
        }
        return 0;
    }
}
