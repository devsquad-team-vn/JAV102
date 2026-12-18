package com.polycoffee.service.pos;

import com.polycoffee.dao.ChiTietDonHangDAO;
import com.polycoffee.dao.ChiTietToppingDAO;
import com.polycoffee.dao.DonHangDAO;
import com.polycoffee.dao.KhachHangDAO;
import com.polycoffee.dao.KichCoSanPhamDAO;
import com.polycoffee.dao.PhienCaLamViecDAO;
import com.polycoffee.dao.SanPhamDAO;
import com.polycoffee.dao.ToppingDAO;
import com.polycoffee.entity.ChiTietDonHang;
import com.polycoffee.entity.ChiTietTopping;
import com.polycoffee.entity.DonHang;
import com.polycoffee.entity.KhachHang;
import com.polycoffee.entity.KichCoSanPham;
import com.polycoffee.entity.NhanVien;
import com.polycoffee.entity.PhienCaLamViec;
import com.polycoffee.entity.SanPham;
import com.polycoffee.entity.Topping;
import com.polycoffee.util.AuthUtil;
import com.polycoffee.util.DateUtil;
import com.polycoffee.util.ParamUtil;
import com.polycoffee.websocket.OrderNotificationSocket;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.HashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

/**
 * Service xu ly luong Don dat Online Click & Collect tai quay POS (/employee/pos/online-orders).
 * @author Kiệt (Nhóm PolyCoffee - JAV102)
 */
public class PosOnlineOrderService {

    private static final int PAGE_SIZE = 10;

    private final DonHangDAO donHangDAO = new DonHangDAO();
    private final ChiTietDonHangDAO ctDAO = new ChiTietDonHangDAO();
    private final ChiTietToppingDAO ctToppingDAO = new ChiTietToppingDAO();
    private final KhachHangDAO khachHangDAO = new KhachHangDAO();
    private final KichCoSanPhamDAO kichCoDAO = new KichCoSanPhamDAO();
    private final SanPhamDAO sanPhamDAO = new SanPhamDAO();
    private final ToppingDAO toppingDAO = new ToppingDAO();
    private final PhienCaLamViecDAO shiftDAO = new PhienCaLamViecDAO();
    private final PosSupportHelper helper;

    public PosOnlineOrderService(PosSupportHelper helper) {
        this.helper = helper;
    }

    public void showOnlineOrders(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String statusFilter = ParamUtil.getString(req, "status");
        if (statusFilter == null || statusFilter.isBlank()) {
            statusFilter = "ALL";
        }
        String keyword = ParamUtil.getString(req, "keyword");
        String kwLower = keyword != null ? keyword.trim().toLowerCase(Locale.ROOT) : "";

        String dateField = ParamUtil.getString(req, "dateField");
        if (!"gio_hen_lay".equals(dateField)) {
            dateField = "ngay_tao";
        }

        String rawFrom = ParamUtil.getString(req, "fromDate");
        String rawTo = ParamUtil.getString(req, "toDate");
        Date fromDate = ParamUtil.getDate(req, "fromDate", "yyyy-MM-dd");
        Date toDate = ParamUtil.getDate(req, "toDate", "yyyy-MM-dd");
        List<String> warnings = new ArrayList<>();
        if ((rawFrom != null && !rawFrom.isBlank() && fromDate == null)
                || (rawTo != null && !rawTo.isBlank() && toDate == null)) {
            warnings.add("Định dạng từ ngày / đến ngày không hợp lệ (cần yyyy-MM-dd).");
        }
        if (fromDate != null && toDate != null && fromDate.after(toDate)) {
            Date tmp = fromDate;
            fromDate = toDate;
            toDate = tmp;
        }

        String rawMonth = ParamUtil.getString(req, "month");
        Integer filterYear = null;
        Integer filterMonth = null;
        String validMonth = "";
        if (rawMonth != null && !rawMonth.isBlank()) {
            String trimmedMonth = rawMonth.trim();
            if (trimmedMonth.matches("^\\d{4}-\\d{2}$")) {
                int y = Integer.parseInt(trimmedMonth.substring(0, 4));
                int m = Integer.parseInt(trimmedMonth.substring(5, 7));
                if (m >= 1 && m <= 12) {
                    filterYear = y;
                    filterMonth = m;
                    validMonth = trimmedMonth;
                } else {
                    warnings.add("Tháng lọc không hợp lệ.");
                }
            } else {
                warnings.add("Định dạng tháng lọc không hợp lệ (cần yyyy-MM).");
            }
        }

        int dayOfWeek = ParamUtil.getInt(req, "dayOfWeek");
        if (dayOfWeek < Calendar.SUNDAY || dayOfWeek > Calendar.SATURDAY) {
            dayOfWeek = 0;
        }
        int page = Math.max(1, ParamUtil.getInt(req, "page"));

        List<DonHang> allOnline = donHangDAO.findBySql(
                "SELECT * FROM dbo.DON_HANG WHERE kenh_ban = 'WEB' AND trang_thai_tt <> 'UNPAID' ORDER BY ngay_tao DESC");

        int onlineBadgeCount = 0;
        for (DonHang dh : allOnline) {
            String st = dh.getTrangThaiDon();
            if (DonHangDAO.STATUS_PENDING.equals(st)
                    || DonHangDAO.STATUS_WAITING.equals(st)
                    || DonHangDAO.STATUS_READY.equals(st)) {
                onlineBadgeCount++;
            }
        }

        Map<Integer, KhachHang> customerLookup = null;
        if (!kwLower.isEmpty() && !allOnline.isEmpty()) {
            Set<Integer> allCustIds = new LinkedHashSet<>();
            for (DonHang dh : allOnline) {
                if (dh.getIdKhachHang() != null) {
                    allCustIds.add(dh.getIdKhachHang());
                }
            }
            customerLookup = new HashMap<>();
            for (KhachHang kh : khachHangDAO.findByIds(allCustIds)) {
                customerLookup.put(kh.getIdKhachHang(), kh);
            }
        }

        List<DonHang> filtered = new ArrayList<>();
        int cntPending = 0, cntPreparing = 0, cntReady = 0, cntCompleted = 0, cntCancelled = 0;
        for (DonHang dh : allOnline) {
            KhachHang cust = (customerLookup != null && dh.getIdKhachHang() != null)
                    ? customerLookup.get(dh.getIdKhachHang()) : null;
            if (!matchesOnlineFilter(dh, cust, kwLower, dateField, fromDate, toDate, filterYear, filterMonth, dayOfWeek)) {
                continue;
            }
            String st = dh.getTrangThaiDon();
            if (DonHangDAO.STATUS_PENDING.equals(st)) cntPending++;
            else if (DonHangDAO.STATUS_WAITING.equals(st)) cntPreparing++;
            else if (DonHangDAO.STATUS_READY.equals(st)) cntReady++;
            else if (DonHangDAO.STATUS_FINISH.equals(st)) cntCompleted++;
            else if (DonHangDAO.STATUS_CANCEL.equals(st)) cntCancelled++;

            if ("ALL".equals(statusFilter) || statusFilter.equals(st)) {
                filtered.add(dh);
            }
        }

        int totalItems = filtered.size();
        int totalPages = Math.max(1, (int) Math.ceil((double) totalItems / PAGE_SIZE));
        if (page > totalPages) {
            page = totalPages;
        }
        int from = Math.min(totalItems, (page - 1) * PAGE_SIZE);
        int to = Math.min(totalItems, from + PAGE_SIZE);
        List<DonHang> pageOrders = filtered.subList(from, to);

        Map<Long, List<ChiTietDonHang>> detailsMap = new HashMap<>();
        Map<Long, List<ChiTietTopping>> ctToppingMap = new HashMap<>();
        Map<Integer, KhachHang> customerMap = new HashMap<>();
        if (!pageOrders.isEmpty()) {
            Set<Long> orderIds = new LinkedHashSet<>();
            Set<Integer> pageCustIds = new LinkedHashSet<>();
            for (DonHang dh : pageOrders) {
                orderIds.add(dh.getIdDonHang());
                if (dh.getIdKhachHang() != null) {
                    pageCustIds.add(dh.getIdKhachHang());
                }
            }
            Set<Long> ctIds = new LinkedHashSet<>();
            for (ChiTietDonHang ct : ctDAO.findByDonHangIds(orderIds)) {
                detailsMap.computeIfAbsent(ct.getIdDonHang(), k -> new ArrayList<>()).add(ct);
                ctIds.add(ct.getIdCtDonHang());
            }
            if (!ctIds.isEmpty()) {
                for (ChiTietTopping ctp : ctToppingDAO.findByCtDonHangIds(ctIds)) {
                    ctToppingMap.computeIfAbsent(ctp.getIdCtDonHang(), k -> new ArrayList<>()).add(ctp);
                }
            }
            if (customerLookup != null) {
                for (Integer cid : pageCustIds) {
                    if (customerLookup.containsKey(cid)) {
                        customerMap.put(cid, customerLookup.get(cid));
                    }
                }
            } else if (!pageCustIds.isEmpty()) {
                for (KhachHang kh : khachHangDAO.findByIds(pageCustIds)) {
                    customerMap.put(kh.getIdKhachHang(), kh);
                }
            }
        }

        Map<Integer, String> drinkNameMap = new HashMap<>();
        Map<Integer, Boolean> drinkAllowSugarIceMap = new HashMap<>();
        for (SanPham sp : sanPhamDAO.findAll()) {
            drinkNameMap.put(sp.getIdSanPham(), sp.getTenSanPham());
            drinkAllowSugarIceMap.put(sp.getIdSanPham(), !Boolean.FALSE.equals(sp.getChoPhepDuongDa()));
        }
        Map<Integer, KichCoSanPham> sizeDetailMap = new HashMap<>();
        for (KichCoSanPham kc : kichCoDAO.findAll()) {
            sizeDetailMap.put(kc.getIdKichCoSp(), kc);
        }
        Map<Integer, String> toppingNameMap = new HashMap<>();
        for (Topping tp : toppingDAO.findAll()) {
            toppingNameMap.put(tp.getIdTopping(), tp.getTenTopping());
        }

        Map<Integer, String> customerMaskedPhoneMap = new HashMap<>();
        for (Map.Entry<Integer, KhachHang> entry : customerMap.entrySet()) {
            KhachHang c = entry.getValue();
            if (c != null) {
                customerMaskedPhoneMap.put(entry.getKey(), ParamUtil.maskPhone(c.getSoDienThoai()));
            }
        }

        NhanVien currentUser = AuthUtil.getUser(req);
        PhienCaLamViec myOpenShift = currentUser != null
                ? shiftDAO.findOpenShiftByStaff(currentUser.getIdNhanVien()) : null;
        req.setAttribute("openShift", myOpenShift);
        req.setAttribute("openShiftOverdue", PhienCaLamViecDAO.isOverdueShift(myOpenShift));

        if (!"completed".equals(ParamUtil.getString(req, "msg"))) {
            HttpSession session = req.getSession(false);
            if (session != null) {
                session.removeAttribute("lastReceiptBill");
                session.removeAttribute("lastReceiptDetails");
                session.removeAttribute("lastReceiptCustomer");
                session.removeAttribute("lastReceiptToppingMap");
                session.removeAttribute("lastReceiptCustomerMaskedPhone");
            }
        }

        req.setAttribute("onlineOrders", pageOrders);
        req.setAttribute("detailsMap", detailsMap);
        req.setAttribute("ctToppingMap", ctToppingMap);
        req.setAttribute("customerMap", customerMap);
        req.setAttribute("customerMaskedPhoneMap", customerMaskedPhoneMap);
        req.setAttribute("drinkNameMap", drinkNameMap);
        req.setAttribute("drinkAllowSugarIceMap", drinkAllowSugarIceMap);
        req.setAttribute("sizeDetailMap", sizeDetailMap);
        req.setAttribute("toppingNameMap", toppingNameMap);
        req.setAttribute("statusFilter", statusFilter);
        req.setAttribute("cntPending", cntPending);
        req.setAttribute("cntPreparing", cntPreparing);
        req.setAttribute("cntReady", cntReady);
        req.setAttribute("cntCompleted", cntCompleted);
        req.setAttribute("cntCancelled", cntCancelled);
        req.setAttribute("totalFilteredAllStatus", cntPending + cntPreparing + cntReady + cntCompleted + cntCancelled);
        req.setAttribute("onlineBadgeCount", onlineBadgeCount);
        req.setAttribute("keyword", keyword != null ? keyword.trim() : "");
        req.setAttribute("dateField", dateField);
        req.setAttribute("fromDate", fromDate != null ? DateUtil.toString(fromDate, "yyyy-MM-dd") : "");
        req.setAttribute("toDate", toDate != null ? DateUtil.toString(toDate, "yyyy-MM-dd") : "");
        req.setAttribute("month", validMonth);
        req.setAttribute("dayOfWeek", dayOfWeek);
        req.setAttribute("currentPage", page);
        req.setAttribute("totalPages", totalPages);
        req.setAttribute("totalItems", totalItems);
        if (!warnings.isEmpty()) {
            req.setAttribute("dateWarning", String.join(" ", warnings));
        }
        req.getRequestDispatcher("/views/pos/online_orders.jsp").forward(req, resp);
    }

    static boolean matchesOnlineFilter(DonHang dh, KhachHang cust, String keywordLower,
            String dateField, Date fromDate, Date toDate, Integer filterYear, Integer filterMonth, int dayOfWeek) {
        if (dh == null) {
            return false;
        }
        if (keywordLower != null && !keywordLower.isEmpty()) {
            boolean matchCode = dh.getMaDonHang() != null && dh.getMaDonHang().toLowerCase(Locale.ROOT).contains(keywordLower);
            boolean matchPin = dh.getMaNhanDo() != null && dh.getMaNhanDo().toLowerCase(Locale.ROOT).contains(keywordLower);
            boolean matchName = cust != null && cust.getHoTen() != null && cust.getHoTen().toLowerCase(Locale.ROOT).contains(keywordLower);
            boolean matchPhone = cust != null && cust.getSoDienThoai() != null && cust.getSoDienThoai().toLowerCase(Locale.ROOT).contains(keywordLower);
            if (!matchCode && !matchPin && !matchName && !matchPhone) {
                return false;
            }
        }
        boolean hasTimeFilter = fromDate != null || toDate != null
                || (filterYear != null && filterMonth != null)
                || (dayOfWeek >= Calendar.SUNDAY && dayOfWeek <= Calendar.SATURDAY);
        if (!hasTimeFilter) {
            return true;
        }
        Date targetDate = "gio_hen_lay".equals(dateField) ? dh.getGioHenLay() : dh.getNgayTao();
        if (targetDate == null) {
            return false;
        }
        if (fromDate != null && targetDate.before(startOfDay(fromDate))) {
            return false;
        }
        if (toDate != null && targetDate.after(endOfDay(toDate))) {
            return false;
        }
        Calendar cal = Calendar.getInstance();
        cal.setTime(targetDate);
        if (filterYear != null && filterMonth != null) {
            if (cal.get(Calendar.YEAR) != filterYear || (cal.get(Calendar.MONTH) + 1) != filterMonth) {
                return false;
            }
        }
        if (dayOfWeek >= Calendar.SUNDAY && dayOfWeek <= Calendar.SATURDAY) {
            if (cal.get(Calendar.DAY_OF_WEEK) != dayOfWeek) {
                return false;
            }
        }
        return true;
    }

    private static Date startOfDay(Date date) {
        Calendar cal = Calendar.getInstance();
        cal.setTime(date);
        cal.set(Calendar.HOUR_OF_DAY, 0);
        cal.set(Calendar.MINUTE, 0);
        cal.set(Calendar.SECOND, 0);
        cal.set(Calendar.MILLISECOND, 0);
        return cal.getTime();
    }

    private static Date endOfDay(Date date) {
        Calendar cal = Calendar.getInstance();
        cal.setTime(date);
        cal.set(Calendar.HOUR_OF_DAY, 23);
        cal.set(Calendar.MINUTE, 59);
        cal.set(Calendar.SECOND, 59);
        cal.set(Calendar.MILLISECOND, 999);
        return cal.getTime();
    }

    public void confirmWebOrder(HttpServletRequest req, HttpServletResponse resp, NhanVien user) throws IOException {
        long billId = ParamUtil.getLong(req, "billId");
        String target = ParamUtil.getString(req, "fromOnline");
        PhienCaLamViec myOpenShift = user != null ? shiftDAO.findOpenShiftByStaff(user.getIdNhanVien()) : null;
        if (myOpenShift == null) {
            resp.sendRedirect(req.getContextPath() + ("1".equals(target) ? "/employee/pos/online-orders?msg=no_shift" : "/employee/pos?msg=no_shift"));
            return;
        }
        DonHang bill = billId > 0 ? donHangDAO.findById(billId) : null;
        if (bill == null) {
            resp.sendRedirect(req.getContextPath() + ("1".equals(target) ? "/employee/pos/online-orders?msg=notfound" : "/employee/pos?msg=notfound"));
            return;
        }
        if (!DonHangDAO.STATUS_PENDING.equals(bill.getTrangThaiDon())) {
            resp.sendRedirect(req.getContextPath() + ("1".equals(target) ? "/employee/pos/online-orders?msg=invalid_status" : "/employee/pos?msg=invalid_status"));
            return;
        }
        bill.setIdNhanVien(user.getIdNhanVien());
        boolean newlyAttachedShift = false;
        if (bill.getIdCaLam() == null) {
            bill.setIdCaLam(myOpenShift.getIdCaLam());
            newlyAttachedShift = true;
        }
        boolean wasUnpaid = "UNPAID".equals(bill.getTrangThaiTt());
        long total = bill.getTongThanhToan() != null ? bill.getTongThanhToan() : 0L;
        if (wasUnpaid) {
            bill.setTrangThaiTt("PAID");
            if ((bill.getDiemCongThem() == null || bill.getDiemCongThem() == 0)
                    && bill.getIdKhachHang() != null && total >= 10000L) {
                int earned = (int) (total / 10000L);
                bill.setDiemCongThem(earned);
                if (earned > 0) {
                    khachHangDAO.creditPointsAtomic(bill.getIdKhachHang(), earned);
                }
            }
        }
        if (bill.getIdCaLam() != null && total > 0L
                && (wasUnpaid || (newlyAttachedShift && "PAID".equals(bill.getTrangThaiTt())))) {
            shiftDAO.addQrTotal(bill.getIdCaLam(), total);
        }
        bill.setTrangThaiDon(DonHangDAO.STATUS_WAITING);
        donHangDAO.update(bill);
        helper.logAction(req, user, "CONFIRM_WEB_ORDER", bill.getMaDonHang(),
                "{\"trang_thai_don\":\"PENDING_CONFIRM\"}", "{\"trang_thai_don\":\"PREPARING\",\"trang_thai_tt\":\"PAID\"}");
        OrderNotificationSocket.broadcast("ORDER_STATUS_UPDATED", bill.getMaDonHang(),
                DonHangDAO.STATUS_WAITING, "Đơn Online " + bill.getMaDonHang() + " đang được pha chế");
        if ("1".equals(target)) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos/online-orders?status=PREPARING&msg=confirmed");
        } else {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId);
        }
    }

    public void markOnlineReady(HttpServletRequest req, HttpServletResponse resp, NhanVien user) throws IOException {
        if (user == null || shiftDAO.findOpenShiftByStaff(user.getIdNhanVien()) == null) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos/online-orders?msg=no_shift");
            return;
        }
        long billId = ParamUtil.getLong(req, "billId");
        DonHang bill = billId > 0 ? donHangDAO.findById(billId) : null;
        if (bill == null) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos/online-orders?msg=notfound");
            return;
        }
        if (!DonHangDAO.STATUS_WAITING.equals(bill.getTrangThaiDon())) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos/online-orders?msg=invalid_status");
            return;
        }
        donHangDAO.updateStatus(billId, DonHangDAO.STATUS_READY);
        helper.logAction(req, user, "READY_WEB_ORDER", bill.getMaDonHang(), "{\"trang_thai_don\":\"READY\"}");
        OrderNotificationSocket.broadcast("ORDER_STATUS_UPDATED", bill.getMaDonHang(),
                DonHangDAO.STATUS_READY, "Đơn " + bill.getMaDonHang() + " đã pha xong, mời khách ra quầy nhận đồ!");
        resp.sendRedirect(req.getContextPath() + "/employee/pos/online-orders?status=READY&msg=ready");
    }

    public void completeOnlineOrder(HttpServletRequest req, HttpServletResponse resp, NhanVien user) throws IOException {
        PhienCaLamViec openShift = user != null ? shiftDAO.findOpenShiftByStaff(user.getIdNhanVien()) : null;
        if (openShift == null) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos/online-orders?msg=no_shift");
            return;
        }
        long billId = ParamUtil.getLong(req, "billId");
        DonHang bill = billId > 0 ? donHangDAO.findById(billId) : null;
        if (bill == null) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos/online-orders?msg=notfound");
            return;
        }
        if (!DonHangDAO.STATUS_READY.equals(bill.getTrangThaiDon())) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos/online-orders?msg=invalid_status");
            return;
        }
        String inputPin = ParamUtil.getString(req, "maNhanDo");
        if (inputPin == null || inputPin.isBlank()) {
            inputPin = ParamUtil.getString(req, "ma_nhan_do");
        }
        if (bill.getMaNhanDo() != null && !bill.getMaNhanDo().isBlank()) {
            String expectedPin = bill.getMaNhanDo().trim();
            String cleanInput = inputPin != null ? inputPin.trim() : "";
            boolean matched = expectedPin.equalsIgnoreCase(cleanInput)
                    || (expectedPin.toUpperCase().startsWith("PC-")
                    && !cleanInput.toUpperCase().startsWith("PC-")
                    && expectedPin.equalsIgnoreCase("PC-" + cleanInput));
            if (!matched) {
                resp.sendRedirect(req.getContextPath() + "/employee/pos/online-orders?status=" + bill.getTrangThaiDon() + "&msg=wrong_pin");
                return;
            }
        }
        boolean newlyAttachedShift = false;
        if (bill.getIdCaLam() == null) {
            bill.setIdCaLam(openShift.getIdCaLam());
            newlyAttachedShift = true;
        }
        boolean wasUnpaid = "UNPAID".equals(bill.getTrangThaiTt());
        bill.setTrangThaiDon(DonHangDAO.STATUS_FINISH);
        bill.setIdNhanVien(user.getIdNhanVien());
        if (wasUnpaid) {
            bill.setTrangThaiTt("PAID");
        }
        long total = bill.getTongThanhToan() != null ? bill.getTongThanhToan() : 0L;
        if (bill.getIdCaLam() != null && total > 0L && (wasUnpaid || (newlyAttachedShift && "PAID".equals(bill.getTrangThaiTt())))) {
            if ("CASH".equalsIgnoreCase(bill.getPhuongThucTt())) {
                shiftDAO.addCashTotal(bill.getIdCaLam(), total);
            } else {
                shiftDAO.addQrTotal(bill.getIdCaLam(), total);
            }
        }
        if ((bill.getDiemCongThem() == null || bill.getDiemCongThem() == 0) && bill.getIdKhachHang() != null && total >= 10000L) {
            int earned = (int) (total / 10000L);
            bill.setDiemCongThem(earned);
            if (earned > 0) {
                khachHangDAO.creditPointsAtomic(bill.getIdKhachHang(), earned);
            }
        }
        donHangDAO.update(bill);

        List<ChiTietDonHang> details = ctDAO.findByDonHang(billId);
        Map<Long, List<ChiTietTopping>> receiptToppingMap = new HashMap<>();
        for (ChiTietDonHang d : details) {
            receiptToppingMap.put(d.getIdCtDonHang(), ctToppingDAO.findByCtDonHang(d.getIdCtDonHang()));
        }
        KhachHang receiptCust = bill.getIdKhachHang() != null ? khachHangDAO.findById(bill.getIdKhachHang()) : null;
        HttpSession session = req.getSession();
        session.setAttribute("lastReceiptBill", bill);
        session.setAttribute("lastReceiptDetails", details);
        session.setAttribute("lastReceiptToppingMap", receiptToppingMap);
        session.setAttribute("lastReceiptCustomer", receiptCust);
        if (receiptCust != null) {
            session.setAttribute("lastReceiptCustomerMaskedPhone", ParamUtil.maskPhone(receiptCust.getSoDienThoai()));
        } else {
            session.removeAttribute("lastReceiptCustomerMaskedPhone");
        }

        helper.logAction(req, user, "COMPLETE_WEB_ORDER", bill.getMaDonHang(), "{\"trang_thai_don\":\"COMPLETED\"}");
        OrderNotificationSocket.broadcast("ORDER_COMPLETED", bill.getMaDonHang(),
                DonHangDAO.STATUS_FINISH, "Đơn Online " + bill.getMaDonHang() + " đã giao khách thành công!");
        resp.sendRedirect(req.getContextPath() + "/employee/pos/online-orders?status=COMPLETED&msg=completed&autoPrint=1");
    }

    public void markOnlineNoShow(HttpServletRequest req, HttpServletResponse resp, NhanVien user) throws IOException {
        PhienCaLamViec openShift = user != null ? shiftDAO.findOpenShiftByStaff(user.getIdNhanVien()) : null;
        if (openShift == null) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos/online-orders?msg=no_shift");
            return;
        }
        long billId = ParamUtil.getLong(req, "billId");
        DonHang bill = billId > 0 ? donHangDAO.findById(billId) : null;
        if (bill == null) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos/online-orders?msg=notfound");
            return;
        }
        if (!DonHangDAO.STATUS_READY.equals(bill.getTrangThaiDon())) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos/online-orders?msg=invalid_status");
            return;
        }
        Integer openShiftId = openShift.getIdCaLam();
        String openShiftCode = openShift.getMaCaLam();
        boolean neverAddedToShift = bill.getIdCaLam() == null;

        boolean hasPaidAmount = "PAID".equals(bill.getTrangThaiTt())
                && bill.getTongThanhToan() != null && bill.getTongThanhToan() > 0L;
        String refund = hasPaidAmount
                ? ("REFUND_PENDING: Quá giờ hẹn lấy (NO_SHOW)" + (neverAddedToShift ? " (Chưa vào ca)" : ""))
                : null;
        String reason = "NO_SHOW: Khách không đến lấy đúng hẹn";
        int updated = donHangDAO.cancelOrRefund(billId, reason, refund, user.getIdNhanVien(), openShiftId);
        if (updated > 0) {
            String actorLabel = helper.esc(user.getHoTen() + " (" + user.getMaNhanVien() + ")");
            String oldJson = "{\"trang_thai_don\":\"READY\",\"trang_thai_tt\":\"" + bill.getTrangThaiTt() + "\",\"id_ca_lam\":" + bill.getIdCaLam() + "}";
            String newJson = "{\"trang_thai_don\":\"CANCELLED\",\"ly_do_huy\":\"" + helper.esc(reason) + "\",\"ghi_chu_hoan_tien\":\"" + helper.esc(refund) + "\",\"nhan_vien_huy\":\"" + actorLabel + "\",\"id_ca_huy\":" + openShiftId + ",\"ma_ca_huy\":\"" + helper.esc(openShiftCode) + "\"}";
            helper.logAction(req, user, "NO_SHOW_WEB_ORDER", bill.getMaDonHang(), oldJson, newJson);
            OrderNotificationSocket.broadcast("ORDER_CANCELLED", bill.getMaDonHang(),
                    DonHangDAO.STATUS_CANCEL, "Đơn " + bill.getMaDonHang() + " đánh dấu Khách không đến nhận (NO_SHOW)");
        }
        resp.sendRedirect(req.getContextPath() + "/employee/pos/online-orders?status=CANCELLED&msg=noshow");
    }
}
