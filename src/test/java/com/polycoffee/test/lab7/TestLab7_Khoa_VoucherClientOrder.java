package com.polycoffee.test.lab7;

import com.polycoffee.dao.KhuyenMaiDAO;
import com.polycoffee.dto.WalletVoucherGroup;
import com.polycoffee.entity.KhuyenMai;
import com.polycoffee.entity.ViVoucherKhachHang;
import com.polycoffee.util.DateUtil;
import com.polycoffee.util.JdbcUtil;

import java.sql.Connection;
import java.util.Date;
import java.util.List;

/**
 * Bo kiem thu tu dong Lab 7 cho phan he DateUtil, Khuyen mai (Voucher), Vi Voucher & Dat mon Online.
 * Ma Test Case khop 1-1 voi TEST_CASES_LAB7.csv (TC_KM_01, TC_KM_02, TC_KM_03).
 *
 * @author Khoa (Nhóm PolyCoffee - JAV102)
 */
public class TestLab7_Khoa_VoucherClientOrder {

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

    private static long computeVoucherDiscount(KhuyenMai km, long subtotal) {
        if (km == null || !"ACTIVE".equals(km.getTrangThai())) {
            return 0L;
        }
        if (km.getDonToiThieu() != null && subtotal < km.getDonToiThieu()) {
            return 0L;
        }
        long discount;
        if ("PERCENT".equals(km.getLoaiGiamGia())) {
            discount = (subtotal * km.getGiaTriGiam()) / 100L;
            if (km.getGiamToiDa() != null && km.getGiamToiDa() > 0 && discount > km.getGiamToiDa()) {
                discount = km.getGiamToiDa();
            }
        } else {
            discount = km.getGiaTriGiam();
        }
        return Math.min(discount, subtotal);
    }

    public static void main(String[] args) {
        System.out.println("=== LAB 7 TEST SUITE: KHOA (DATEUTIL, VOUCHER & ONLINE ORDER) ===");

        // TC_KM_01: Tinh giam gia theo % co gioi han tran giamToiDa
        KhuyenMai percentVoucher = KhuyenMai.builder()
                .maCodeKm("POLY20")
                .loaiGiamGia("PERCENT")
                .giaTriGiam(20L)
                .giamToiDa(30000L)
                .donToiThieu(50000L)
                .trangThai("ACTIVE")
                .build();
        long d1 = computeVoucherDiscount(percentVoucher, 200000L);
        assertCheck("TC_KM_01", d1 == 30000L,
                "Giam 20% cua 200.000d bi tran giamToiDa = 30.000d");

        // TC_KM_02: DateUtil parse ngay nghiem ngat (lenient=false) & phan loai Voucher theo donToiThieu
        Date dOk = DateUtil.toDate("2026-11-18", "yyyy-MM-dd");
        Date dBad = DateUtil.toDate("2026-02-30", "yyyy-MM-dd");
        long dUnderMin = computeVoucherDiscount(percentVoucher, 42000L);
        assertCheck("TC_KM_02", dOk != null && dBad == null
                        && "2026-11-18".equals(DateUtil.toString(dOk, "yyyy-MM-dd"))
                        && dUnderMin == 0L,
                "DateUtil tu choi 2026-02-30 & Voucher phan loai don 42.000d chua du dieu kien");

        // TC_KM_03: WalletVoucherGroup gom the trung trong Vi Voucher thanh xep chong x2
        ViVoucherKhachHang v1 = ViVoucherKhachHang.builder()
                .idKhuyenMai(1)
                .nguonNhan("REDEEM_POINTS")
                .trangThai("UNUSED")
                .ngayHetHan(DateUtil.toDate("2026-12-31", "yyyy-MM-dd"))
                .build();
        ViVoucherKhachHang v2 = ViVoucherKhachHang.builder()
                .idKhuyenMai(1)
                .nguonNhan("REDEEM_POINTS")
                .trangThai("UNUSED")
                .ngayHetHan(DateUtil.toDate("2026-12-15", "yyyy-MM-dd"))
                .build();
        WalletVoucherGroup group = new WalletVoucherGroup(v1);
        group.add(v2);
        assertCheck("TC_KM_03", group.getQuantity() == 2
                        && "2026-12-15".equals(DateUtil.toString(group.getEarliestExpiry(), "yyyy-MM-dd")),
                "WalletVoucherGroup gop 2 ma trung thanh 1 the xep chong x2 va lay han som nhat");

        // Kiem thu DAO voi SQL Server neu san sang
        try (Connection conn = JdbcUtil.getConnection()) {
            if (conn != null && !conn.isClosed()) {
                KhuyenMaiDAO kmDAO = new KhuyenMaiDAO();
                List<KhuyenMai> list = kmDAO.findAll();
                assertCheck("TC_KM_01", list != null,
                        "KhuyenMaiDAO.findAll() tra ve " + list.size() + " chuong trinh");
            }
        } catch (Exception e) {
            System.out.println("[DB INFO] Bo qua buoc kiem thu CSDL do SQL Server chua mo ket noi: " + e.getMessage());
        }

        System.out.printf("TONG KET KHOA: PASS=%d, FAIL=%d%n", passed, failed);
        if (failed > 0) {
            System.exit(1);
        }
    }
}
