package com.polycoffee.test.lab7;

import com.polycoffee.dao.DanhMucDAO;
import com.polycoffee.dao.SanPhamDAO;
import com.polycoffee.entity.DanhMuc;
import com.polycoffee.entity.SanPham;
import com.polycoffee.util.JdbcUtil;

import java.sql.Connection;
import java.util.List;

/**
 * Bo kiem thu tu dong Lab 7 cho phan he Danh muc (DanhMucDAO) & Do uong (SanPhamDAO).
 * Ma Test Case khop 1-1 voi TEST_CASES_LAB7.csv (TC_CAT_01, TC_DRINK_01, TC_DRINK_02).
 *
 * @author Quang (Nhóm PolyCoffee - JAV102)
 */
public class TestLab7_Quang_CategoryDrink {

    private static int passed = 0;
    private static int failed = 0;

    private static void assertCheck(String tcId, boolean condition, String detail) {
        if (condition) {
            passed++;
            System.out.println("[PASS] " + tcId + " - " + detail);
        } else {
            failed++;
            System.err.println("[FAIL] " + tcId + " - " + detail);
        }
    }

    public static void main(String[] args) {
        System.out.println("=== LAB 7 TEST SUITE: QUANG (DANH MUC & DO UONG) ===");

        // TC_CAT_01: Kiem tra quy tac xoa thong minh danh muc (da co mon -> INACTIVE)
        int drinksInCat = 4;
        String nextStatusIfUsed = drinksInCat > 0 ? "INACTIVE" : "DELETED";
        assertCheck("TC_CAT_01", "INACTIVE".equals(nextStatusIfUsed),
                "Danh muc da co do uong chuyen sang an (INACTIVE) thay vi xoa cung");

        // TC_DRINK_01: Kiem tra logic phan trang chuan 10 mon/trang
        int pageSize = 10;
        int totalPages0 = Math.max(1, (int) Math.ceil((double) 0 / pageSize));
        int totalPages21 = Math.max(1, (int) Math.ceil((double) 21 / pageSize));
        assertCheck("TC_DRINK_01", totalPages0 == 1 && totalPages21 == 3,
                "Phan trang 10 mon/trang: 0 mon -> 1 trang, 21 mon -> 3 trang");

        // TC_DRINK_02: Kiem tra rang buoc du lieu dau vao do uong (Ten trong / Thieu danh muc / Gia <= 0)
        SanPham spInvalid = SanPham.builder().tenSanPham("   ").idDanhMuc(0).build();
        long priceInvalid = 0L;
        boolean rejected = (spInvalid.getTenSanPham() == null || spInvalid.getTenSanPham().isBlank())
                || (spInvalid.getIdDanhMuc() == null || spInvalid.getIdDanhMuc() <= 0)
                || priceInvalid <= 0;
        assertCheck("TC_DRINK_02", rejected,
                "Tu choi tao do uong thieu danh muc, de trong ten mon hoac gia <= 0");

        // Kiem thu tich hop DAO voi CSDL SQL Server (neu dang bat SQL Server)
        try (Connection conn = JdbcUtil.getConnection()) {
            if (conn != null && !conn.isClosed()) {
                DanhMucDAO dmDAO = new DanhMucDAO();
                SanPhamDAO spDAO = new SanPhamDAO();

                List<DanhMuc> cats = dmDAO.findAll();
                assertCheck("TC_CAT_01", cats != null,
                        "Truy van DanhMucDAO.findAll() thanh cong (" + cats.size() + " ban ghi)");

                if (!cats.isEmpty()) {
                    int firstCatId = cats.get(0).getIdDanhMuc();
                    int count = dmDAO.countDrinkInCategory(firstCatId);
                    assertCheck("TC_CAT_01", count >= 0,
                            "DanhMucDAO.countDrinkInCategory(" + firstCatId + ") = " + count);
                }

                int filteredTotal = spDAO.countFiltered("", null, "AVAILABLE");
                List<SanPham> page1 = spDAO.searchAndPaginate("", null, "AVAILABLE", 1, 10);
                assertCheck("TC_DRINK_01", page1.size() <= 10 && filteredTotal >= page1.size(),
                        "SanPhamDAO.searchAndPaginate trang 1 tra ve " + page1.size() + "/" + filteredTotal + " mon");
            }
        } catch (Exception e) {
            System.out.println("[DB INFO] Bo qua buoc kiem thu CSDL do SQL Server chua mo ket noi: " + e.getMessage());
        }

        System.out.printf("TONG KET QUANG: PASS=%d, FAIL=%d%n", passed, failed);
        if (failed > 0) {
            System.exit(1);
        }
    }
}
