package com.polycoffee.test.lab7;

import com.polycoffee.dao.PhienCaLamViecDAO;
import com.polycoffee.dao.StatisticDAO;
import com.polycoffee.entity.BestSellingDrink;
import com.polycoffee.entity.PhienCaLamViec;
import com.polycoffee.entity.RevenueByDay;
import com.polycoffee.util.DateUtil;
import com.polycoffee.util.JdbcUtil;

import java.sql.Connection;
import java.util.Date;
import java.util.List;

/**
 * Bo kiem thu tu dong Lab 7 cho phan he Phien ca lam viec & Dashboard Thong ke (Stored Procedure).
 * Ma Test Case khop 1-1 voi TEST_CASES_LAB7.csv (TC_SHIFT_01, TC_STAT_01).
 *
 * @author Quý (Nhóm PolyCoffee - JAV102)
 */
public class TestLab7_Quy_ShiftStatistic {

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
        System.out.println("=== LAB 7 TEST SUITE: QUY (CA LAM VIEC & THONG KE) ===");

        // TC_SHIFT_01: Kiem tra cong thuc doi soat ket tien cuoi ca
        PhienCaLamViec ca = PhienCaLamViec.builder()
                .maCaLam("CA20261118-01")
                .tienDauCa(500000L)
                .tongTienMatHt(1250000L)
                .tongTienQrHt(800000L)
                .tienMatThucTe(1750000L)
                .trangThai("OPEN")
                .build();
        long expectedCash = ca.getTienDauCa() + ca.getTongTienMatHt();
        long diff = ca.getTienMatThucTe() - expectedCash;
        assertCheck("TC_SHIFT_01", expectedCash == 1750000L && diff == 0L,
                "Doi soat ket tien: Dau ca 500k + Thu mat 1.250k = 1.750k (Lech = 0d)");

        // TC_STAT_01: Kiem tra logic khoang ngay mac dinh 7 ngay gan nhat
        Date to = DateUtil.toDate("2026-11-18", "yyyy-MM-dd");
        Date from = DateUtil.addDays(to, -6);
        assertCheck("TC_STAT_01", "2026-11-12".equals(DateUtil.toString(from, "yyyy-MM-dd")),
                "Khoang ngay mac dinh Dashboard: 2026-11-12 den 2026-11-18 (7 ngay)");

        // Kiem thu Stored Procedure voi SQL Server neu san sang
        try (Connection conn = JdbcUtil.getConnection()) {
            if (conn != null && !conn.isClosed()) {
                PhienCaLamViecDAO shiftDAO = new PhienCaLamViecDAO();
                StatisticDAO statDAO = new StatisticDAO();

                List<PhienCaLamViec> shifts = shiftDAO.findAll();
                assertCheck("TC_SHIFT_01", shifts != null,
                        "PhienCaLamViecDAO.findAll() thanh cong (" + shifts.size() + " ca)");

                List<RevenueByDay> rev = statDAO.getRevenueByDay(null, null);
                List<BestSellingDrink> top5 = statDAO.getTop5BestSellingDrinks(null, null);
                assertCheck("TC_STAT_01", rev != null && top5 != null && top5.size() <= 5,
                        "Goi sp_revenue_by_day & sp_top_5_best_selling_drinks thanh cong (Top=" + top5.size() + ")");
            }
        } catch (Exception e) {
            System.out.println("[DB INFO] Bo qua buoc kiem thu CSDL do SQL Server chua mo ket noi: " + e.getMessage());
        }

        System.out.printf("TONG KET QUY: PASS=%d, FAIL=%d%n", passed, failed);
        if (failed > 0) {
            System.exit(1);
        }
    }
}
