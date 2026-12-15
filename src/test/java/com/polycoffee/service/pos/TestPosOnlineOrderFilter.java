package com.polycoffee.service.pos;

import com.polycoffee.entity.DonHang;
import com.polycoffee.entity.KhachHang;

import java.util.Calendar;
import java.util.Date;

/**
 * Kiem thu nhanh logic loc don Online theo tu khoa, khoang ngay, thang, thu trong tuan & moc thoi gian.
 * @author Kiệt (Nhóm PolyCoffee - JAV102)
 */
public class TestPosOnlineOrderFilter {

    private static Date makeDate(int year, int month1Based, int day, int hour, int minute) {
        Calendar cal = Calendar.getInstance();
        cal.set(year, month1Based - 1, day, hour, minute, 0);
        cal.set(Calendar.MILLISECOND, 0);
        return cal.getTime();
    }

    private static void check(boolean cond, String msg) {
        if (!cond) {
            throw new AssertionError("FAIL: " + msg);
        }
    }

    public static void main(String[] args) {
        // 2026-12-10 la Thu 5 (Calendar.THURSDAY = 5)
        Date createdDec10Morning = makeDate(2026, 12, 10, 8, 30);
        // 2026-12-13 la Chu nhat (Calendar.SUNDAY = 1)
        Date pickupDec13Night = makeDate(2026, 12, 13, 21, 45);

        DonHang order = DonHang.builder()
                .idDonHang(101L)
                .maDonHang("DH20261210-0002")
                .maNhanDo("PC-009")
                .ngayTao(createdDec10Morning)
                .gioHenLay(pickupDec13Night)
                .build();

        KhachHang cust = KhachHang.builder()
                .idKhachHang(5)
                .hoTen("Nguyen Van Minh")
                .soDienThoai("0987654321")
                .build();

        // 1. Keyword matching (order code, pickup PIN, customer name, phone, non-match)
        check(PosOnlineOrderService.matchesOnlineFilter(order, cust, "dh20261210", "ngay_tao", null, null, null, null, 0),
                "Should match maDonHang case-insensitively");
        check(PosOnlineOrderService.matchesOnlineFilter(order, cust, "pc-009", "ngay_tao", null, null, null, null, 0),
                "Should match maNhanDo case-insensitively");
        check(PosOnlineOrderService.matchesOnlineFilter(order, cust, "minh", "ngay_tao", null, null, null, null, 0),
                "Should match customer name");
        check(PosOnlineOrderService.matchesOnlineFilter(order, cust, "0987654", "ngay_tao", null, null, null, null, 0),
                "Should match customer phone");
        check(!PosOnlineOrderService.matchesOnlineFilter(order, cust, "khongkhop", "ngay_tao", null, null, null, null, 0),
                "Should reject non-matching keyword");

        // 2. Date range inclusive boundaries (00:00:00 .. 23:59:59)
        Date dec10Day = makeDate(2026, 12, 10, 0, 0);
        Date dec09Day = makeDate(2026, 12, 9, 0, 0);
        check(PosOnlineOrderService.matchesOnlineFilter(order, cust, "", "ngay_tao", dec10Day, dec10Day, null, null, 0),
                "Should include same-day order between 00:00 and 23:59");
        check(!PosOnlineOrderService.matchesOnlineFilter(order, cust, "", "ngay_tao", dec09Day, dec09Day, null, null, 0),
                "Should exclude order outside date range");

        // 3. Month filter (yyyy-MM)
        check(PosOnlineOrderService.matchesOnlineFilter(order, cust, "", "ngay_tao", null, null, 2026, 12, 0),
                "Should match month 2026-12");
        check(!PosOnlineOrderService.matchesOnlineFilter(order, cust, "", "ngay_tao", null, null, 2026, 11, 0),
                "Should reject month 2026-11");

        // 4. Day of week filter (Calendar.THURSDAY = 5 for 2026-12-10, Calendar.SUNDAY = 1 for 2026-12-13)
        check(PosOnlineOrderService.matchesOnlineFilter(order, cust, "", "ngay_tao", null, null, null, null, Calendar.THURSDAY),
                "Should match Thursday on ngay_tao");
        check(!PosOnlineOrderService.matchesOnlineFilter(order, cust, "", "ngay_tao", null, null, null, null, Calendar.MONDAY),
                "Should reject Monday on ngay_tao");

        // 5. dateField = gio_hen_lay vs null gioHenLay
        check(PosOnlineOrderService.matchesOnlineFilter(order, cust, "", "gio_hen_lay", null, null, null, null, Calendar.SUNDAY),
                "Should match Sunday on gio_hen_lay (2026-12-13)");
        DonHang noPickupOrder = DonHang.builder().idDonHang(102L).maDonHang("DH-NOPICKUP").ngayTao(createdDec10Morning).build();
        check(!PosOnlineOrderService.matchesOnlineFilter(noPickupOrder, cust, "", "gio_hen_lay", dec10Day, dec10Day, null, null, 0),
                "Should return false when filtering gio_hen_lay and gioHenLay is null");
        check(PosOnlineOrderService.matchesOnlineFilter(noPickupOrder, cust, "", "gio_hen_lay", null, null, null, null, 0),
                "Should return true when no time filter is active even if gioHenLay is null");

        System.out.println("PASS: TestPosOnlineOrderFilter all assertions succeeded.");
    }
}
