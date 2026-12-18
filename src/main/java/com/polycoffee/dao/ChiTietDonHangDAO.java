package com.polycoffee.dao;

import com.polycoffee.entity.ChiTietDonHang;
import com.polycoffee.util.JdbcUtil;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.Collection;
import java.util.Collections;
import java.util.List;

/**
 * DAO thao tac CRUD voi bang CHI_TIET_DON_HANG trong CSDL polycoffee.
 *
 * @author Kiệt (Nhóm PolyCoffee - JAV102)
 */
public class ChiTietDonHangDAO implements CrudDAO<ChiTietDonHang, Long> {

    @Override
    public int create(ChiTietDonHang entity) {
        String sql = "INSERT INTO dbo.CHI_TIET_DON_HANG " +
                     "(id_don_hang, id_kich_co_sp, so_luong, don_gia_chot, tong_tien_topping, " +
                     "muc_duong, muc_da, ghi_chu_pha_che) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try {
            return JdbcUtil.executeUpdate(sql,
                    entity.getIdDonHang(),
                    entity.getIdKichCoSp(),
                    entity.getSoLuong(),
                    entity.getDonGiaChot(),
                    entity.getTongTienTopping() != null ? entity.getTongTienTopping() : 0L,
                    entity.getMucDuong(),
                    entity.getMucDa(),
                    entity.getGhiChuPhaChe());
        } catch (SQLException e) {
            throw new RuntimeException("Loi them moi CHI_TIET_DON_HANG: " + e.getMessage(), e);
        }
    }

    @Override
    public int update(ChiTietDonHang entity) {
        String sql = "UPDATE dbo.CHI_TIET_DON_HANG " +
                     "SET id_don_hang = ?, id_kich_co_sp = ?, so_luong = ?, don_gia_chot = ?, " +
                     "tong_tien_topping = ?, muc_duong = ?, muc_da = ?, ghi_chu_pha_che = ? " +
                     "WHERE id_ct_don_hang = ?";
        try {
            return JdbcUtil.executeUpdate(sql,
                    entity.getIdDonHang(),
                    entity.getIdKichCoSp(),
                    entity.getSoLuong(),
                    entity.getDonGiaChot(),
                    entity.getTongTienTopping(),
                    entity.getMucDuong(),
                    entity.getMucDa(),
                    entity.getGhiChuPhaChe(),
                    entity.getIdCtDonHang());
        } catch (SQLException e) {
            throw new RuntimeException("Loi cap nhat CHI_TIET_DON_HANG: " + e.getMessage(), e);
        }
    }

    @Override
    public int delete(Long id) {
        String sql = "DELETE FROM dbo.CHI_TIET_DON_HANG WHERE id_ct_don_hang = ?";
        try {
            return JdbcUtil.executeUpdate(sql, id);
        } catch (SQLException e) {
            throw new RuntimeException("Loi xoa CHI_TIET_DON_HANG: " + e.getMessage(), e);
        }
    }

    @Override
    public List<ChiTietDonHang> findAll() {
        String sql = "SELECT * FROM dbo.CHI_TIET_DON_HANG ORDER BY id_ct_don_hang ASC";
        return findBySql(sql);
    }

    @Override
    public ChiTietDonHang findById(Long id) {
        String sql = "SELECT * FROM dbo.CHI_TIET_DON_HANG WHERE id_ct_don_hang = ?";
        List<ChiTietDonHang> list = findBySql(sql, id);
        return list.isEmpty() ? null : list.get(0);
    }

    @Override
    public List<ChiTietDonHang> findBySql(String sql, Object... values) {
        List<ChiTietDonHang> list = new ArrayList<>();
        try (ResultSet rs = JdbcUtil.executeQuery(sql, values);
             Statement stmt = rs.getStatement();
             Connection conn = stmt.getConnection()) {
            while (rs.next()) {
                ChiTietDonHang ct = new ChiTietDonHang();
                ct.setIdCtDonHang(rs.getLong("id_ct_don_hang"));
                ct.setIdDonHang(rs.getLong("id_don_hang"));
                ct.setIdKichCoSp(rs.getInt("id_kich_co_sp"));
                ct.setSoLuong(rs.getInt("so_luong"));
                ct.setDonGiaChot(rs.getLong("don_gia_chot"));
                ct.setTongTienTopping(rs.getLong("tong_tien_topping"));
                ct.setMucDuong(rs.getNString("muc_duong"));
                ct.setMucDa(rs.getNString("muc_da"));
                ct.setGhiChuPhaChe(rs.getNString("ghi_chu_pha_che"));
                list.add(ct);
            }
        } catch (SQLException e) {
            throw new RuntimeException("Loi truy van CHI_TIET_DON_HANG: " + e.getMessage(), e);
        }
        return list;
    }

    public List<ChiTietDonHang> findByDonHang(Long idDonHang) {
        String sql = "SELECT * FROM dbo.CHI_TIET_DON_HANG WHERE id_don_hang = ?";
        return findBySql(sql, idDonHang);
    }

    /**
     * Tai danh sach chi tiet theo tap id_don_hang trong 1 truy van IN (...).
     */
    public List<ChiTietDonHang> findByDonHangIds(Collection<Long> ids) {
        if (ids == null || ids.isEmpty()) {
            return new ArrayList<>();
        }
        String placeholders = String.join(",", Collections.nCopies(ids.size(), "?"));
        String sql = "SELECT * FROM dbo.CHI_TIET_DON_HANG WHERE id_don_hang IN (" + placeholders + ")";
        return findBySql(sql, ids.toArray());
    }

    // ==================== LAB 6: THEM / TANG GIAM MON TRONG POS ====================

    public boolean addDrinkToBill(Long billId, Integer idKichCoSp) {
        if (billId == null || idKichCoSp == null) {
            return false;
        }
        DonHangDAO donHangDAO = new DonHangDAO();
        com.polycoffee.entity.DonHang bill = donHangDAO.findById(billId);
        if (bill == null || !DonHangDAO.STATUS_WAITING.equals(bill.getTrangThaiDon())) {
            return false;
        }
        com.polycoffee.entity.KichCoSanPham kc = new KichCoSanPhamDAO().findById(idKichCoSp);
        if (kc == null || !"AVAILABLE".equals(kc.getTrangThai())) {
            return false;
        }
        com.polycoffee.entity.SanPham sp = new SanPhamDAO().findById(kc.getIdSanPham());
        com.polycoffee.entity.DanhMuc dm = (sp != null && sp.getIdDanhMuc() != null)
                ? new DanhMucDAO().findById(sp.getIdDanhMuc()) : null;
        if (sp == null || !"AVAILABLE".equals(sp.getTrangThai())
                || dm == null || !"ACTIVE".equals(dm.getTrangThai())) {
            return false;
        }

        List<ChiTietDonHang> existing = findBySql(
                "SELECT * FROM dbo.CHI_TIET_DON_HANG WHERE id_don_hang = ? AND id_kich_co_sp = ? "
                        + "AND ISNULL(tong_tien_topping, 0) = 0 "
                        + "AND ISNULL(ghi_chu_pha_che, N'') = N'' "
                        + "AND (muc_duong IS NULL OR muc_duong IN (N'100%', N'Không áp dụng')) "
                        + "AND (muc_da IS NULL OR muc_da IN (N'100%', N'Không áp dụng'))",
                billId, idKichCoSp);
        int rs;
        if (existing.isEmpty()) {
            rs = create(ChiTietDonHang.builder()
                    .idDonHang(billId)
                    .idKichCoSp(idKichCoSp)
                    .soLuong(1)
                    .donGiaChot(kc.getGiaBan())
                    .tongTienTopping(0L)
                    .mucDuong("100%")
                    .mucDa("100%")
                    .build());
        } else {
            ChiTietDonHang ct = existing.get(0);
            ct.setSoLuong((ct.getSoLuong() != null ? ct.getSoLuong() : 0) + 1);
            rs = update(ct);
        }
        if (rs > 0) {
            donHangDAO.updateTotal(billId);
            return true;
        }
        return false;
    }

    public boolean updateQuantity(Long billId, Integer idKichCoSp, int quantity) {
        if (billId == null || idKichCoSp == null) {
            return false;
        }
        DonHangDAO donHangDAO = new DonHangDAO();
        com.polycoffee.entity.DonHang bill = donHangDAO.findById(billId);
        if (bill == null || !DonHangDAO.STATUS_WAITING.equals(bill.getTrangThaiDon())) {
            return false;
        }

        List<ChiTietDonHang> existing = findBySql(
                "SELECT * FROM dbo.CHI_TIET_DON_HANG WHERE id_don_hang = ? AND id_kich_co_sp = ? "
                        + "AND ISNULL(tong_tien_topping, 0) = 0 "
                        + "AND ISNULL(ghi_chu_pha_che, N'') = N'' "
                        + "AND (muc_duong IS NULL OR muc_duong IN (N'100%', N'Không áp dụng')) "
                        + "AND (muc_da IS NULL OR muc_da IN (N'100%', N'Không áp dụng'))",
                billId, idKichCoSp);
        if (existing.isEmpty()) {
            return false;
        }
        ChiTietDonHang ct = existing.get(0);
        int rs = (quantity <= 0)
                ? delete(ct.getIdCtDonHang())
                : update(ChiTietDonHang.builder()
                .idCtDonHang(ct.getIdCtDonHang())
                .idDonHang(ct.getIdDonHang())
                .idKichCoSp(ct.getIdKichCoSp())
                .soLuong(quantity)
                .donGiaChot(ct.getDonGiaChot())
                .tongTienTopping(ct.getTongTienTopping())
                .mucDuong(ct.getMucDuong())
                .mucDa(ct.getMucDa())
                .ghiChuPhaChe(ct.getGhiChuPhaChe())
                .build());
        if (rs > 0) {
            donHangDAO.updateTotal(billId);
            return true;
        }
        return false;
    }

    /**
     * Them dong CHI_TIET_DON_HANG va tra ve ID tu tang de gan CHI_TIET_TOPPING (REQ-03, REQ-04).
     */
    public long createReturningId(ChiTietDonHang entity) {
        String sql = "INSERT INTO dbo.CHI_TIET_DON_HANG "
                + "(id_don_hang, id_kich_co_sp, so_luong, don_gia_chot, tong_tien_topping, muc_duong, muc_da, ghi_chu_pha_che) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = JdbcUtil.getConnection();
             java.sql.PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setLong(1, entity.getIdDonHang());
            ps.setInt(2, entity.getIdKichCoSp());
            ps.setInt(3, entity.getSoLuong());
            ps.setLong(4, entity.getDonGiaChot());
            ps.setLong(5, entity.getTongTienTopping() != null ? entity.getTongTienTopping() : 0L);
            ps.setNString(6, entity.getMucDuong());
            ps.setNString(7, entity.getMucDa());
            ps.setNString(8, entity.getGhiChuPhaChe());
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                return rs.next() ? rs.getLong(1) : -1L;
            }
        } catch (SQLException e) {
            throw new RuntimeException("Loi them CHI_TIET_DON_HANG co sinh ID: " + e.getMessage(), e);
        }
    }

    /**
     * Them mon tuy chinh Duong/Da/Topping tuan thu co choPhepDuongDa & choPhepTopping (REQ-03, REQ-04).
     */
    public boolean addDrinkWithOptions(Long billId, Integer idKichCoSp, int qty,
                                       String mucDuong, String mucDa, String ghiChu, String[] toppingIds) {
        if (billId == null || idKichCoSp == null || qty <= 0) {
            return false;
        }
        DonHangDAO donHangDAO = new DonHangDAO();
        com.polycoffee.entity.DonHang bill = donHangDAO.findById(billId);
        if (bill == null || !DonHangDAO.STATUS_WAITING.equals(bill.getTrangThaiDon())) {
            return false;
        }
        com.polycoffee.entity.KichCoSanPham kc = new KichCoSanPhamDAO().findById(idKichCoSp);
        if (kc == null || !"AVAILABLE".equals(kc.getTrangThai())) {
            return false;
        }
        com.polycoffee.entity.SanPham sp = new SanPhamDAO().findById(kc.getIdSanPham());
        com.polycoffee.entity.DanhMuc dm = (sp != null && sp.getIdDanhMuc() != null)
                ? new DanhMucDAO().findById(sp.getIdDanhMuc()) : null;
        if (sp == null || !"AVAILABLE".equals(sp.getTrangThai())
                || dm == null || !"ACTIVE".equals(dm.getTrangThai())) {
            return false;
        }

        boolean allowSugarIce = !Boolean.FALSE.equals(sp.getChoPhepDuongDa());
        boolean allowTopping = !Boolean.FALSE.equals(sp.getChoPhepTopping());
        String effectiveSugar = allowSugarIce ? (mucDuong != null && !mucDuong.isBlank() ? mucDuong.trim() : "100%") : "Không áp dụng";
        String effectiveIce = allowSugarIce ? (mucDa != null && !mucDa.isBlank() ? mucDa.trim() : "100%") : "Không áp dụng";
        String cleanNote = (ghiChu != null && !ghiChu.isBlank()) ? ghiChu.trim() : null;

        ToppingDAO toppingDAO = new ToppingDAO();
        List<com.polycoffee.entity.Topping> selectedToppings = new ArrayList<>();
        java.util.Set<Integer> seenIds = new java.util.TreeSet<>();
        long totalToppingPrice = 0L;
        if (allowTopping && toppingIds != null) {
            for (String tidStr : toppingIds) {
                try {
                    int tid = Integer.parseInt(tidStr.trim());
                    if (!seenIds.add(tid)) {
                        continue;
                    }
                    com.polycoffee.entity.Topping tp = toppingDAO.findById(tid);
                    if (tp != null && "AVAILABLE".equals(tp.getTrangThai())) {
                        selectedToppings.add(tp);
                        totalToppingPrice += tp.getGiaTopping();
                    }
                } catch (Exception ignored) {
                }
            }
        }
        selectedToppings.sort(java.util.Comparator.comparingInt(com.polycoffee.entity.Topping::getIdTopping));
        String targetToppingSig = buildToppingSignatureFromEntities(selectedToppings);

        // Tim dong CHI_TIET_DON_HANG trung khop 100% cau hinh (Size + Duong + Da + Ghi chu + Topping) de gop so luong
        ChiTietToppingDAO ctTpDAO = new ChiTietToppingDAO();
        List<ChiTietDonHang> sameSizeLines = findBySql(
                "SELECT * FROM dbo.CHI_TIET_DON_HANG WHERE id_don_hang = ? AND id_kich_co_sp = ?",
                billId, idKichCoSp);
        for (ChiTietDonHang line : sameSizeLines) {
            if (normOpt(line.getMucDuong()).equalsIgnoreCase(normOpt(effectiveSugar))
                    && normOpt(line.getMucDa()).equalsIgnoreCase(normOpt(effectiveIce))
                    && normOpt(line.getGhiChuPhaChe()).equalsIgnoreCase(normOpt(cleanNote))) {
                List<com.polycoffee.entity.ChiTietTopping> lineTps = ctTpDAO.findByCtDonHang(line.getIdCtDonHang());
                String lineTpSig = buildToppingSignatureFromDetails(lineTps);
                if (targetToppingSig.equals(lineTpSig)) {
                    line.setSoLuong((line.getSoLuong() != null ? line.getSoLuong() : 0) + qty);
                    int updated = update(line);
                    if (updated > 0) {
                        donHangDAO.updateTotal(billId);
                        return true;
                    }
                }
            }
        }

        long ctId = createReturningId(ChiTietDonHang.builder()
                .idDonHang(billId)
                .idKichCoSp(idKichCoSp)
                .soLuong(qty)
                .donGiaChot(kc.getGiaBan())
                .tongTienTopping(totalToppingPrice)
                .mucDuong(effectiveSugar)
                .mucDa(effectiveIce)
                .ghiChuPhaChe(cleanNote)
                .build());
        if (ctId <= 0) {
            return false;
        }

        if (!selectedToppings.isEmpty()) {
            for (com.polycoffee.entity.Topping tp : selectedToppings) {
                ctTpDAO.create(com.polycoffee.entity.ChiTietTopping.builder()
                        .idCtDonHang(ctId)
                        .idTopping(tp.getIdTopping())
                        .soLuong(1)
                        .donGiaChot(tp.getGiaTopping())
                        .build());
            }
        }
        donHangDAO.updateTotal(billId);
        return true;
    }

    private String normOpt(String s) {
        return s == null ? "" : s.trim();
    }

    private String buildToppingSignatureFromEntities(List<com.polycoffee.entity.Topping> list) {
        if (list == null || list.isEmpty()) {
            return "";
        }
        List<Integer> ids = new ArrayList<>();
        for (com.polycoffee.entity.Topping tp : list) {
            if (tp != null && tp.getIdTopping() != null) {
                ids.add(tp.getIdTopping());
            }
        }
        java.util.Collections.sort(ids);
        StringBuilder sb = new StringBuilder();
        for (Integer id : ids) {
            if (sb.length() > 0) sb.append(',');
            sb.append(id);
        }
        return sb.toString();
    }

    private String buildToppingSignatureFromDetails(List<com.polycoffee.entity.ChiTietTopping> list) {
        if (list == null || list.isEmpty()) {
            return "";
        }
        List<Integer> ids = new ArrayList<>();
        for (com.polycoffee.entity.ChiTietTopping tp : list) {
            if (tp != null && tp.getIdTopping() != null) {
                ids.add(tp.getIdTopping());
            }
        }
        java.util.Collections.sort(ids);
        StringBuilder sb = new StringBuilder();
        for (Integer id : ids) {
            if (sb.length() > 0) sb.append(',');
            sb.append(id);
        }
        return sb.toString();
    }

    /**
     * Tang/giam/xoa dong chi tiet don hang theo khoa chinh id_ct_don_hang.
     */
    public boolean updateQuantityByDetailId(Long idCtDonHang, int quantity) {
        ChiTietDonHang ct = idCtDonHang != null ? findById(idCtDonHang) : null;
        if (ct == null) {
            return false;
        }
        DonHangDAO donHangDAO = new DonHangDAO();
        com.polycoffee.entity.DonHang bill = donHangDAO.findById(ct.getIdDonHang());
        if (bill == null || !DonHangDAO.STATUS_WAITING.equals(bill.getTrangThaiDon())) {
            return false;
        }
        int rs;
        if (quantity <= 0) {
            rs = delete(idCtDonHang);
        } else {
            ct.setSoLuong(quantity);
            rs = update(ct);
        }
        if (rs > 0) {
            donHangDAO.updateTotal(ct.getIdDonHang());
            return true;
        }
        return false;
    }

    /**
     * Xoa toan bo mon & topping trong mot hoa don dang cho (WAITING) tren POS va dat lai tong tien = 0.
     */
    public boolean clearBillItems(Long billId) {
        if (billId == null) {
            return false;
        }
        DonHangDAO donHangDAO = new DonHangDAO();
        com.polycoffee.entity.DonHang bill = donHangDAO.findById(billId);
        if (bill == null || !DonHangDAO.STATUS_WAITING.equals(bill.getTrangThaiDon())) {
            return false;
        }
        try {
            JdbcUtil.executeUpdate(
                    "DELETE FROM dbo.CHI_TIET_TOPPING WHERE id_ct_don_hang IN "
                            + "(SELECT id_ct_don_hang FROM dbo.CHI_TIET_DON_HANG WHERE id_don_hang = ?)",
                    billId);
            JdbcUtil.executeUpdate("DELETE FROM dbo.CHI_TIET_DON_HANG WHERE id_don_hang = ?", billId);
            JdbcUtil.executeUpdate(
                    "UPDATE dbo.DON_HANG SET diem_su_dung = 0, tien_giam_diem = 0 WHERE id_don_hang = ?",
                    billId);
            donHangDAO.updateTotal(billId);
            return true;
        } catch (SQLException e) {
            throw new RuntimeException("Loi xoa tat ca mon trong don hang: " + e.getMessage(), e);
        }
    }
}
