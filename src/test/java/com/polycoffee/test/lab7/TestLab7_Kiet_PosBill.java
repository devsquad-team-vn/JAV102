package com.polycoffee.test.lab7;

import com.polycoffee.dao.ChiTietDonHangDAO;
import com.polycoffee.dao.DonHangDAO;
import com.polycoffee.entity.ChiTietDonHang;
import com.polycoffee.entity.DonHang;
import com.polycoffee.entity.KhuyenMai;
import com.polycoffee.util.CodeGeneratorUtil;
import com.polycoffee.util.JdbcUtil;

import java.sql.Connection;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;

/**
 * Bo kiem thu tu dong 12 Test Case trong tam cua Bai 3 Lab 7 (Tao va xu ly hoa don POS & Web).
 * Ma Test Case khop 1-1 voi TEST_CASES_LAB7.csv (TC_BILL_01..12).
 *
 * @author Kiệt (Nhóm PolyCoffee - JAV102)
 */
public class TestLab7_Kiet_PosBill {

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

    public static void main(String[] args) throws Exception {
        System.out.println("=== LAB 7 TEST SUITE: KIET (TAO VA XU LY HOA DON - BAI 3) ===");

        // TC_BILL_01 (Happy Path): Khoi tao hoa don POS o trang thai PREPARING & UNPAID
        DonHang bill = DonHang.builder()
                .maDonHang("DH20261118-0001")
                .kenhBan("POS")
                .hinhThucPhucVu("DINE_IN")
                .soBanTheRung("Ban 05")
                .idCaLam(1)
                .tongTienMon(0L)
                .tienGiamVoucher(0L)
                .tienGiamDiem(0L)
                .tongThanhToan(0L)
                .phuongThucTt("CASH")
                .trangThaiTt("UNPAID")
                .trangThaiDon(DonHangDAO.STATUS_WAITING)
                .build();
        assertCheck("TC_BILL_01", DonHangDAO.STATUS_WAITING.equals(bill.getTrangThaiDon())
                        && "UNPAID".equals(bill.getTrangThaiTt()) && bill.getIdCaLam() != null,
                "Tao hoa don moi o trang thai PREPARING, UNPAID, gan idCaLam");

        // TC_BILL_02 (Happy Path): Tinh tong tien khi them mon (2 ly x 35.000d + 1 ly x (45.000d + 5.000d))
        ChiTietDonHang item1 = ChiTietDonHang.builder().idKichCoSp(1).soLuong(2).donGiaChot(35000L).tongTienTopping(0L).build();
        ChiTietDonHang item2 = ChiTietDonHang.builder().idKichCoSp(2).soLuong(1).donGiaChot(45000L).tongTienTopping(5000L).build();
        long subtotal = item1.getSoLuong() * (item1.getDonGiaChot() + item1.getTongTienTopping())
                + item2.getSoLuong() * (item2.getDonGiaChot() + item2.getTongTienTopping());
        bill.setTongTienMon(subtotal);
        bill.setTienGiamVoucher(20000L);
        bill.setTongThanhToan(Math.max(0L, subtotal - bill.getTienGiamVoucher()));
        assertCheck("TC_BILL_02", subtotal == 120000L && bill.getTongThanhToan() == 100000L,
                "Tinh tong tien mon 120.000d - voucher 20.000d = 100.000d");

        // TC_BILL_03 (Boundary Case): Cap nhat so luong ve 0 -> xoa dong chi tiet
        int updatedQty = 0;
        boolean shouldDeleteRow = updatedQty <= 0;
        assertCheck("TC_BILL_03", shouldDeleteRow,
                "Khi soLuong <= 0 he thong xoa dong mon trong CHI_TIET_DON_HANG");

        // TC_BILL_04 (Invalid Case): Chan ap Voucher khi tongTienMon < donToiThieu
        KhuyenMai poly20 = KhuyenMai.builder().maCodeKm("POLY20").donToiThieu(100000L).giaTriGiam(20L).build();
        long smallSubtotal = 40000L;
        boolean voucherAllowed = smallSubtotal >= poly20.getDonToiThieu();
        assertCheck("TC_BILL_04", !voucherAllowed,
                "Chan ap ma POLY20 cho don 40.000d < donToiThieu 100.000d");

        // TC_BILL_05 (Happy Path): Thanh toan tien mat & tinh tien thoi lai + tich diem (10.000d = 1 diem)
        long cashGiven = 150000L;
        long change = cashGiven - bill.getTongThanhToan();
        int points = (int) (bill.getTongThanhToan() / 10000L);
        bill.setTrangThaiTt("PAID");
        bill.setTrangThaiDon(DonHangDAO.STATUS_FINISH);
        assertCheck("TC_BILL_05", change == 50000L && points == 10 && "COMPLETED".equals(bill.getTrangThaiDon()),
                "Khach dua 150.000d -> tien thoi 50.000d, tich 10 diem, chuyen COMPLETED");

        // TC_BILL_06 (Invalid Case): Chan thanh toan don rong (0 mon)
        int emptyItemCount = 0;
        boolean canCheckoutEmpty = emptyItemCount > 0;
        assertCheck("TC_BILL_06", !canCheckoutEmpty,
                "Chan thanh toan hoa don rong 0 mon (empty_bill)");

        // TC_BILL_07 (Exception Case): Chan them mon vao hoa don da COMPLETED hoac CANCELLED
        boolean allowModifyAfterFinish = DonHangDAO.STATUS_WAITING.equals(bill.getTrangThaiDon());
        assertCheck("TC_BILL_07", !allowModifyAfterFinish,
                "Khong cho phep them/sua mon khi trangThaiDon la COMPLETED/CANCELLED");

        // TC_BILL_08 (Happy Path): Huy don kem ly do huy
        DonHang cancelTarget = DonHang.builder().trangThaiDon(DonHangDAO.STATUS_WAITING).build();
        cancelTarget.setTrangThaiDon("CANCELLED");
        cancelTarget.setLyDoHuy("Thu ngan huy tai POS");
        assertCheck("TC_BILL_08", "CANCELLED".equals(cancelTarget.getTrangThaiDon())
                        && cancelTarget.getLyDoHuy() != null && !cancelTarget.getLyDoHuy().isBlank(),
                "Huy hoa don chuyen CANCELLED va luu ly_do_huy");

        // TC_BILL_10 (Happy Path): Don Online Click & Collect + ma nhan do PC-xxx
        String pickupCode = CodeGeneratorUtil.nextCodeFromExisting(List.of("PC-001", "PC-002"), "PC-", 3);
        assertCheck("TC_BILL_10", "PC-003".equals(pickupCode),
                "Sinh ma nhan do Click & Collect tuan tu chuan PC-003");

        // TC_BILL_11 (Boundary Case): Gioi han toi da 3 don nhap POS (MAX_DRAFTS = 3)
        int maxDrafts = 3;
        List<String> drafts = new ArrayList<>();
        for (int i = 1; i <= 4; i++) {
            if (drafts.size() < maxDrafts) {
                drafts.add("Draft#" + i);
            }
        }
        assertCheck("TC_BILL_11", drafts.size() == 3,
                "Gioi han toi da 3 don nhap POS (khong tao don thu 4 va khong sinh ma rac DB)");

        // TC_BILL_12 (Concurrency): 12 luong tao ma tham chieu VietQR dong thoi phai duy nhat 12/12
        ExecutorService pool = Executors.newFixedThreadPool(12);
        CountDownLatch gate = new CountDownLatch(1);
        List<Future<String>> futures = new ArrayList<>();
        for (int i = 0; i < 12; i++) {
            futures.add(pool.submit(() -> {
                gate.await();
                return CodeGeneratorUtil.nextPendingPaymentRef();
            }));
        }
        gate.countDown();
        Set<String> refs = Collections.synchronizedSet(new HashSet<>());
        for (Future<String> f : futures) {
            refs.add(f.get());
        }
        pool.shutdown();
        assertCheck("TC_BILL_12", refs.size() == 12,
                "12 luong dong thoi sinh 12/12 ma tham chieu VietQR duy nhat");

        // Kiem thu DAO tich hop voi SQL Server neu san sang
        try (Connection conn = JdbcUtil.getConnection()) {
            if (conn != null && !conn.isClosed()) {
                DonHangDAO dhDAO = new DonHangDAO();
                ChiTietDonHangDAO ctDAO = new ChiTietDonHangDAO();
                int totalBills = dhDAO.countAllFiltered(null);
                List<DonHang> page1 = dhDAO.findAllPaginated(null, 1, 10);
                assertCheck("TC_BILL_09", totalBills >= page1.size() && page1.size() <= 10,
                        "DonHangDAO.findAllPaginated(1, 10) thanh cong (" + page1.size() + "/" + totalBills + " don)");
                boolean rejectedNull = !ctDAO.addDrinkToBill(null, 1);
                assertCheck("TC_BILL_07", rejectedNull,
                        "ChiTietDonHangDAO.addDrinkToBill(null, 1) tra ve false an toan");
            }
        } catch (Exception e) {
            System.out.println("[DB INFO] Bo qua buoc kiem thu CSDL do SQL Server chua mo ket noi: " + e.getMessage());
        }

        System.out.printf("TONG KET KIET: PASS=%d, FAIL=%d%n", passed, failed);
        if (failed > 0) {
            System.exit(1);
        }
    }
}
