package com.polycoffee.servlet;

import com.polycoffee.dao.ChiTietDonHangDAO;
import com.polycoffee.dao.ChiTietToppingDAO;
import com.polycoffee.dao.DanhMucDAO;
import com.polycoffee.dao.DonHangDAO;
import com.polycoffee.dao.KhachHangDAO;
import com.polycoffee.dao.KhuyenMaiDAO;
import com.polycoffee.dao.KichCoSanPhamDAO;
import com.polycoffee.dao.NhatKyHeThongDAO;
import com.polycoffee.dao.PhienCaLamViecDAO;
import com.polycoffee.dao.SanPhamDAO;
import com.polycoffee.dao.ToppingDAO;
import com.polycoffee.dao.ViVoucherKhachHangDAO;
import com.polycoffee.entity.ChiTietDonHang;
import com.polycoffee.entity.ChiTietTopping;
import com.polycoffee.entity.DanhMuc;
import com.polycoffee.entity.DonHang;
import com.polycoffee.entity.KhachHang;
import com.polycoffee.entity.KhuyenMai;
import com.polycoffee.entity.KichCoSanPham;
import com.polycoffee.entity.NhanVien;
import com.polycoffee.entity.NhatKyHeThong;
import com.polycoffee.entity.PhienCaLamViec;
import com.polycoffee.entity.SanPham;
import com.polycoffee.entity.Topping;
import com.polycoffee.entity.ViVoucherKhachHang;
import com.polycoffee.util.AuthUtil;
import com.polycoffee.util.CodeGeneratorUtil;
import com.polycoffee.util.JdbcUtil;
import com.polycoffee.util.ParamUtil;
import com.polycoffee.util.SePayUtil;
import com.polycoffee.websocket.OrderNotificationSocket;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.security.SecureRandom;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Servlet Ban hang tai quay POS (Point Of Sale) ho tro tuy bien Duong/Da/Topping,
 * bat/tat het mon nhanh, tao nhanh KH sinh PIN Bill 80mm, tru diem, Voucher & WebSocket (Lab 6).
 *
 * @author Kiệt (Nhóm PolyCoffee - JAV102)
 */
@WebServlet({
        "/employee/pos",
        "/employee/pos/create",
        "/employee/pos/update-info",
        "/employee/pos/confirm-web",
        "/employee/pos/online-orders",
        "/employee/pos/mark-ready",
        "/employee/pos/complete-online",
        "/employee/pos/no-show",
        "/employee/pos/add-item",
        "/employee/pos/update-qty",
        "/employee/pos/clear-items",
        "/employee/pos/stock-toggle",
        "/employee/pos/quick-customer",
        "/employee/pos/attach-customer",
        "/employee/pos/verify-customer",
        "/employee/pos/detach-customer",
        "/employee/pos/apply-voucher",
        "/employee/pos/redeem-points",
        "/employee/pos/checkout",
        "/employee/pos/checkout-draft",
        "/employee/pos/cancel",
        "/employee/pos/api/customer",
        "/employee/pos/api/quick-customer",
        "/employee/pos/api/verify-customer",
        "/employee/pos/api/check-voucher",
        "/employee/pos/api/prepare-qr",
        "/pos",
        "/pos/online-orders"
})
public class PosServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final SecureRandom RANDOM = new SecureRandom();

    private final DonHangDAO donHangDAO = new DonHangDAO();
    private final ChiTietDonHangDAO ctDAO = new ChiTietDonHangDAO();
    private final ChiTietToppingDAO ctToppingDAO = new ChiTietToppingDAO();
    private final DanhMucDAO danhMucDAO = new DanhMucDAO();
    private final SanPhamDAO sanPhamDAO = new SanPhamDAO();
    private final KichCoSanPhamDAO kichCoDAO = new KichCoSanPhamDAO();
    private final ToppingDAO toppingDAO = new ToppingDAO();
    private final KhuyenMaiDAO khuyenMaiDAO = new KhuyenMaiDAO();
    private final ViVoucherKhachHangDAO viDAO = new ViVoucherKhachHangDAO();
    private final KhachHangDAO khachHangDAO = new KhachHangDAO();
    private final PhienCaLamViecDAO shiftDAO = new PhienCaLamViecDAO();
    private final NhatKyHeThongDAO nhatKyDAO = new NhatKyHeThongDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String uri = req.getRequestURI();
        if (uri.endsWith("/api/customer")) {
            apiCustomerLookup(req, resp);
            return;
        }
        if (uri.endsWith("/online-orders")) {
            showOnlineOrders(req, resp);
            return;
        }
        int catFilter = ParamUtil.getInt(req, "categoryId");
        String keyword = ParamUtil.getString(req, "keyword");
        long billId = ParamUtil.getLong(req, "billId");

        List<PhienCaLamViec> openShifts = shiftDAO.findBySql(
                "SELECT * FROM dbo.PHIEN_CA_LAM_VIEC WHERE trang_thai = 'OPEN' ORDER BY thoi_gian_mo_ca DESC");
        req.setAttribute("openShift", openShifts.isEmpty() ? null : openShifts.get(0));

        List<DonHang> pendingWebBills = donHangDAO.findBySql(
                "SELECT * FROM dbo.DON_HANG WHERE trang_thai_don = ? AND (kenh_ban <> 'WEB' OR trang_thai_tt <> 'UNPAID') ORDER BY ngay_tao ASC",
                DonHangDAO.STATUS_PENDING);
        req.setAttribute("pendingWebBills", pendingWebBills);

        List<DonHang> readyOnlineBills = donHangDAO.findBySql(
                "SELECT * FROM dbo.DON_HANG WHERE kenh_ban = 'WEB' AND trang_thai_tt <> 'UNPAID' AND trang_thai_don IN ('PENDING_CONFIRM', 'PREPARING', 'READY')");
        req.setAttribute("onlineBadgeCount", readyOnlineBills.size());

        List<DonHang> waitingBills = donHangDAO.findByTrangThaiDon(DonHangDAO.STATUS_WAITING);
        req.setAttribute("waitingBills", waitingBills);

        if (billId <= 0 && !waitingBills.isEmpty()) {
            billId = waitingBills.get(0).getIdDonHang();
        }

        DonHang currentBill = billId > 0 ? donHangDAO.findById(billId) : null;
        req.setAttribute("currentBill", currentBill);
        SePayUtil.BankAccountInfo sepayBank = SePayUtil.resolveBankAccount();
        req.setAttribute("sepayBank", sepayBank);
        if (currentBill != null && currentBill.getTongThanhToan() != null && currentBill.getTongThanhToan() > 0) {
            String posQrUrl = SePayUtil.buildQrImageUrl(currentBill.getTongThanhToan(), currentBill.getMaDonHang());
            req.setAttribute("posQrImageUrl", posQrUrl);
        }

        Map<Integer, String> toppingNameMap = new HashMap<>();
        List<Topping> allToppings = toppingDAO.findAll();
        List<Topping> availableToppings = new ArrayList<>();
        for (Topping tp : allToppings) {
            toppingNameMap.put(tp.getIdTopping(), tp.getTenTopping());
            if ("AVAILABLE".equals(tp.getTrangThai())) {
                availableToppings.add(tp);
            }
        }
        req.setAttribute("allToppings", allToppings);
        req.setAttribute("availableToppings", availableToppings);
        req.setAttribute("toppingNameMap", toppingNameMap);

        Map<Long, List<ChiTietTopping>> ctToppingMap = new HashMap<>();
        if (currentBill != null) {
            List<ChiTietDonHang> details = ctDAO.findByDonHang(currentBill.getIdDonHang());
            for (ChiTietDonHang ct : details) {
                ctToppingMap.put(ct.getIdCtDonHang(), ctToppingDAO.findByCtDonHang(ct.getIdCtDonHang()));
            }
            req.setAttribute("billDetails", details);
            if (currentBill.getIdKhachHang() != null) {
                req.setAttribute("attachedCustomer", khachHangDAO.findById(currentBill.getIdKhachHang()));
                Object verifiedObj = req.getSession().getAttribute("posVerifiedCust_" + currentBill.getIdDonHang());
                req.setAttribute("customerVerified",
                        verifiedObj != null && verifiedObj.equals(currentBill.getIdKhachHang()));
            }
        }
        req.setAttribute("ctToppingMap", ctToppingMap);

        List<DanhMuc> categories = danhMucDAO.findAll();
        List<SanPham> allDrinks = sanPhamDAO.findAll();
        List<SanPham> menuDrinks = new ArrayList<>();
        List<SanPham> stockToggleDrinks = new ArrayList<>();
        Map<Integer, String> drinkNameMap = new HashMap<>();
        for (SanPham sp : allDrinks) {
            drinkNameMap.put(sp.getIdSanPham(), sp.getTenSanPham());
            if (!"DISCONTINUED".equals(sp.getTrangThai())) {
                stockToggleDrinks.add(sp);
            }
            if (!"AVAILABLE".equals(sp.getTrangThai())) {
                continue;
            }
            if (catFilter > 0 && !Integer.valueOf(catFilter).equals(sp.getIdDanhMuc())) {
                continue;
            }
            if (keyword != null && !keyword.isBlank()
                    && (sp.getTenSanPham() == null || !sp.getTenSanPham().toLowerCase().contains(keyword.toLowerCase()))) {
                continue;
            }
            menuDrinks.add(sp);
        }

        List<KichCoSanPham> allSizes = kichCoDAO.findAll();
        Map<Integer, List<KichCoSanPham>> sizeMap = new HashMap<>();
        Map<Integer, KichCoSanPham> sizeDetailMap = new HashMap<>();
        for (KichCoSanPham kc : allSizes) {
            sizeDetailMap.put(kc.getIdKichCoSp(), kc);
            if ("AVAILABLE".equals(kc.getTrangThai())) {
                sizeMap.computeIfAbsent(kc.getIdSanPham(), k -> new ArrayList<>()).add(kc);
            }
        }

        req.setAttribute("categories", categories);
        req.setAttribute("menuDrinks", menuDrinks);
        req.setAttribute("stockToggleDrinks", stockToggleDrinks);
        req.setAttribute("allSizes", allSizes);
        req.setAttribute("sizeMap", sizeMap);
        req.setAttribute("sizeDetailMap", sizeDetailMap);
        req.setAttribute("drinkNameMap", drinkNameMap);
        req.setAttribute("categoryId", catFilter);
        req.setAttribute("keyword", keyword);

        List<KhuyenMai> allPosKm = khuyenMaiDAO.findBySql(
                "SELECT * FROM dbo.KHUYEN_MAI WHERE trang_thai = 'ACTIVE' ORDER BY thu_tu_hien_thi ASC, id_khuyen_mai DESC");
        List<KhuyenMai> posVouchers = new ArrayList<>();
        Date nowPos = new Date();
        for (KhuyenMai km : allPosKm) {
            String scope = km.getPhamViApDung() != null ? km.getPhamViApDung().trim().toUpperCase() : "ALL";
            boolean scopeOk = scope.isEmpty() || "ALL".equals(scope) || "POS".equals(scope) || "PUBLIC".equals(scope);
            boolean inTime = (km.getNgayBatDau() == null || !nowPos.before(km.getNgayBatDau()))
                    && (km.getNgayKetThuc() == null || !nowPos.after(km.getNgayKetThuc()));
            int used = km.getSoLuotDaDung() != null ? km.getSoLuotDaDung() : 0;
            boolean hasQuota = km.getTongLuotPhatHanh() == null || used < km.getTongLuotPhatHanh();
            if (scopeOk && inTime && hasQuota) {
                posVouchers.add(km);
            }
        }
        req.setAttribute("activeVouchers", posVouchers);

        if (!"paid".equals(ParamUtil.getString(req, "msg"))) {
            req.getSession().removeAttribute("lastReceiptBill");
            req.getSession().removeAttribute("lastReceiptDetails");
            req.getSession().removeAttribute("lastReceiptCustomer");
            req.getSession().removeAttribute("lastReceiptToppingMap");
        }
        req.getRequestDispatcher("/views/pos/view.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        NhanVien user = AuthUtil.getUser(req);
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/dang-nhap");
            return;
        }
        String uri = req.getRequestURI();
        if (uri.endsWith("/create")) {
            createBill(req, resp, user);
        } else if (uri.endsWith("/update-info")) {
            updateOrderInfo(req, resp);
        } else if (uri.endsWith("/confirm-web")) {
            confirmWebOrder(req, resp, user);
        } else if (uri.endsWith("/mark-ready")) {
            markOnlineReady(req, resp, user);
        } else if (uri.endsWith("/complete-online")) {
            completeOnlineOrder(req, resp, user);
        } else if (uri.endsWith("/no-show")) {
            markOnlineNoShow(req, resp, user);
        } else if (uri.endsWith("/add-item")) {
            addItem(req, resp, user);
        } else if (uri.endsWith("/update-qty")) {
            updateQty(req, resp);
        } else if (uri.endsWith("/clear-items")) {
            clearItems(req, resp, user);
        } else if (uri.endsWith("/stock-toggle")) {
            toggleStock(req, resp, user);
        } else if (uri.endsWith("/api/quick-customer")) {
            apiQuickCustomer(req, resp, user);
        } else if (uri.endsWith("/api/verify-customer")) {
            apiVerifyCustomer(req, resp);
        } else if (uri.endsWith("/api/check-voucher")) {
            apiCheckVoucher(req, resp);
        } else if (uri.endsWith("/api/prepare-qr")) {
            apiPrepareQr(req, resp);
        } else if (uri.endsWith("/quick-customer")) {
            quickCustomer(req, resp, user);
        } else if (uri.endsWith("/attach-customer")) {
            attachCustomer(req, resp);
        } else if (uri.endsWith("/verify-customer")) {
            verifyCustomer(req, resp);
        } else if (uri.endsWith("/detach-customer")) {
            detachCustomer(req, resp);
        } else if (uri.endsWith("/apply-voucher")) {
            applyVoucher(req, resp);
        } else if (uri.endsWith("/redeem-points")) {
            redeemPointsOnBill(req, resp);
        } else if (uri.endsWith("/checkout-draft")) {
            checkoutDraft(req, resp, user);
        } else if (uri.endsWith("/checkout")) {
            checkout(req, resp, user);
        } else if (uri.endsWith("/cancel")) {
            cancelBill(req, resp, user);
        } else {
            resp.sendRedirect(req.getContextPath() + "/employee/pos");
        }
    }

    private long createNewEmptyPosBill(NhanVien user, String hinhThuc, String banTheRung, Integer idKh) {
        List<PhienCaLamViec> openShifts = shiftDAO.findBySql(
                "SELECT * FROM dbo.PHIEN_CA_LAM_VIEC WHERE trang_thai = 'OPEN' ORDER BY thoi_gian_mo_ca DESC");
        Integer idCa = openShifts.isEmpty() ? null : openShifts.get(0).getIdCaLam();

        DonHang bill = DonHang.builder()
                .maDonHang(CodeGeneratorUtil.nextOrderCode())
                .idKhachHang(idKh)
                .idNhanVien(user.getIdNhanVien())
                .idCaLam(idCa)
                .kenhBan("POS")
                .hinhThucPhucVu(hinhThuc != null && !hinhThuc.isBlank() ? hinhThuc : "DINE_IN")
                .soBanTheRung(banTheRung)
                .tongTienMon(0L)
                .tienGiamVoucher(0L)
                .diemSuDung(0)
                .tienGiamDiem(0L)
                .tongThanhToan(0L)
                .diemCongThem(0)
                .phuongThucTt("CASH")
                .tienKhachDua(0L)
                .tienThoiLai(0L)
                .trangThaiTt("UNPAID")
                .trangThaiDon(DonHangDAO.STATUS_WAITING)
                .ngayTao(new Date())
                .build();
        return donHangDAO.createWithBillDetails(bill, new ArrayList<>());
    }

    private void createBill(HttpServletRequest req, HttpServletResponse resp, NhanVien user) throws IOException {
        String hinhThuc = ParamUtil.getString(req, "hinhThucPhucVu");
        String banThe = ParamUtil.getString(req, "soBanTheRung");
        String phone = ParamUtil.getString(req, "customerPhone");
        Integer idKh = null;
        if (phone != null && !phone.isBlank()) {
            KhachHang kh = khachHangDAO.findBySoDienThoai(phone);
            if (kh != null) {
                idKh = kh.getIdKhachHang();
            }
        }
        long id = createNewEmptyPosBill(user, hinhThuc, banThe, idKh);
        logAction(req, user, "CREATE_POS_BILL", String.valueOf(id), "{\"kenh\":\"POS\"}");
        resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + id);
    }

    private void showOnlineOrders(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String statusFilter = ParamUtil.getString(req, "status");
        List<DonHang> allOnline = donHangDAO.findBySql(
                "SELECT * FROM dbo.DON_HANG WHERE kenh_ban = 'WEB' AND trang_thai_tt <> 'UNPAID' ORDER BY ngay_tao DESC");
        List<DonHang> filtered = new ArrayList<>();
        int cntPending = 0, cntPreparing = 0, cntReady = 0, cntCompleted = 0, cntCancelled = 0;
        for (DonHang dh : allOnline) {
            String st = dh.getTrangThaiDon();
            if (DonHangDAO.STATUS_PENDING.equals(st)) cntPending++;
            else if (DonHangDAO.STATUS_WAITING.equals(st)) cntPreparing++;
            else if (DonHangDAO.STATUS_READY.equals(st)) cntReady++;
            else if (DonHangDAO.STATUS_FINISH.equals(st)) cntCompleted++;
            else if (DonHangDAO.STATUS_CANCEL.equals(st)) cntCancelled++;

            if (statusFilter == null || statusFilter.isBlank() || "ALL".equals(statusFilter) || statusFilter.equals(st)) {
                filtered.add(dh);
            }
        }

        Map<Long, List<ChiTietDonHang>> detailsMap = new HashMap<>();
        Map<Long, List<ChiTietTopping>> ctToppingMap = new HashMap<>();
        Map<Integer, KhachHang> customerMap = new HashMap<>();
        for (DonHang dh : filtered) {
            List<ChiTietDonHang> lines = ctDAO.findByDonHang(dh.getIdDonHang());
            detailsMap.put(dh.getIdDonHang(), lines);
            for (ChiTietDonHang ct : lines) {
                ctToppingMap.put(ct.getIdCtDonHang(), ctToppingDAO.findByCtDonHang(ct.getIdCtDonHang()));
            }
            if (dh.getIdKhachHang() != null && !customerMap.containsKey(dh.getIdKhachHang())) {
                customerMap.put(dh.getIdKhachHang(), khachHangDAO.findById(dh.getIdKhachHang()));
            }
        }

        Map<Integer, String> drinkNameMap = new HashMap<>();
        for (SanPham sp : sanPhamDAO.findAll()) {
            drinkNameMap.put(sp.getIdSanPham(), sp.getTenSanPham());
        }
        Map<Integer, KichCoSanPham> sizeDetailMap = new HashMap<>();
        for (KichCoSanPham kc : kichCoDAO.findAll()) {
            sizeDetailMap.put(kc.getIdKichCoSp(), kc);
        }
        Map<Integer, String> toppingNameMap = new HashMap<>();
        for (Topping tp : toppingDAO.findAll()) {
            toppingNameMap.put(tp.getIdTopping(), tp.getTenTopping());
        }

        req.setAttribute("onlineOrders", filtered);
        req.setAttribute("detailsMap", detailsMap);
        req.setAttribute("ctToppingMap", ctToppingMap);
        req.setAttribute("customerMap", customerMap);
        req.setAttribute("drinkNameMap", drinkNameMap);
        req.setAttribute("sizeDetailMap", sizeDetailMap);
        req.setAttribute("toppingNameMap", toppingNameMap);
        req.setAttribute("statusFilter", statusFilter == null || statusFilter.isBlank() ? "ALL" : statusFilter);
        req.setAttribute("cntPending", cntPending);
        req.setAttribute("cntPreparing", cntPreparing);
        req.setAttribute("cntReady", cntReady);
        req.setAttribute("cntCompleted", cntCompleted);
        req.setAttribute("cntCancelled", cntCancelled);
        req.setAttribute("onlineBadgeCount", cntPending + cntPreparing + cntReady);
        req.getRequestDispatcher("/views/pos/online_orders.jsp").forward(req, resp);
    }

    private void updateOrderInfo(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        long billId = ParamUtil.getLong(req, "billId");
        String hinhThuc = ParamUtil.getString(req, "hinhThucPhucVu");
        String banThe = ParamUtil.getString(req, "soBanTheRung");
        DonHang bill = billId > 0 ? donHangDAO.findById(billId) : null;
        if (bill != null && DonHangDAO.STATUS_WAITING.equals(bill.getTrangThaiDon())) {
            if ("TAKE_AWAY".equals(hinhThuc) || "DINE_IN".equals(hinhThuc)) {
                bill.setHinhThucPhucVu(hinhThuc);
            }
            bill.setSoBanTheRung(banThe != null ? banThe.trim() : null);
            donHangDAO.update(bill);
        }
        resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=info_ok");
    }

    private void confirmWebOrder(HttpServletRequest req, HttpServletResponse resp, NhanVien user) throws IOException {
        long billId = ParamUtil.getLong(req, "billId");
        String target = ParamUtil.getString(req, "fromOnline");
        DonHang bill = billId > 0 ? donHangDAO.findById(billId) : null;
        if (bill == null) {
            resp.sendRedirect(req.getContextPath() + ("1".equals(target) ? "/employee/pos/online-orders?msg=notfound" : "/employee/pos?msg=notfound"));
            return;
        }
        if (!DonHangDAO.STATUS_PENDING.equals(bill.getTrangThaiDon())) {
            resp.sendRedirect(req.getContextPath() + ("1".equals(target) ? "/employee/pos/online-orders?msg=invalid_status" : "/employee/pos?msg=invalid_status"));
            return;
        }
        List<PhienCaLamViec> openShifts = shiftDAO.findBySql(
                "SELECT * FROM dbo.PHIEN_CA_LAM_VIEC WHERE trang_thai = 'OPEN' ORDER BY thoi_gian_mo_ca DESC");
        bill.setIdNhanVien(user.getIdNhanVien());
        if (bill.getIdCaLam() == null && !openShifts.isEmpty()) {
            bill.setIdCaLam(openShifts.get(0).getIdCaLam());
        }
        if ("UNPAID".equals(bill.getTrangThaiTt())) {
            bill.setTrangThaiTt("PAID");
            long total = bill.getTongThanhToan() != null ? bill.getTongThanhToan() : 0L;
            if (bill.getIdCaLam() != null && total > 0L) {
                addShiftRevenue(bill.getIdCaLam(), "tong_tien_qr_ht", total);
            }
            if ((bill.getDiemCongThem() == null || bill.getDiemCongThem() == 0)
                    && bill.getIdKhachHang() != null && total >= 10000L) {
                int earned = (int) (total / 10000L);
                bill.setDiemCongThem(earned);
                KhachHang kh = khachHangDAO.findById(bill.getIdKhachHang());
                if (kh != null && earned > 0) {
                    int newAvail = (kh.getDiemKhaDung() != null ? kh.getDiemKhaDung() : 0) + earned;
                    int newTotal = (kh.getTongDiemTichLuy() != null ? kh.getTongDiemTichLuy() : 0) + earned;
                    kh.setDiemKhaDung(newAvail);
                    kh.setTongDiemTichLuy(newTotal);
                    kh.setHangThanhVien(newTotal >= 1000 ? "Kim Cương"
                            : (newTotal >= 400 ? "Vàng" : (newTotal >= 100 ? "Bạc" : "Đồng")));
                    khachHangDAO.update(kh);
                }
            }
        }
        bill.setTrangThaiDon(DonHangDAO.STATUS_WAITING);
        donHangDAO.update(bill);
        logAction(req, user, "CONFIRM_WEB_ORDER", bill.getMaDonHang(),
                "{\"trang_thai_don\":\"PENDING_CONFIRM\"}", "{\"trang_thai_don\":\"PREPARING\",\"trang_thai_tt\":\"PAID\"}");
        OrderNotificationSocket.broadcast("ORDER_STATUS_UPDATED", bill.getMaDonHang(),
                DonHangDAO.STATUS_WAITING, "Đơn Online " + bill.getMaDonHang() + " đang được pha chế");
        if ("1".equals(target)) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos/online-orders?status=PREPARING&msg=confirmed");
        } else {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId);
        }
    }

    private void markOnlineReady(HttpServletRequest req, HttpServletResponse resp, NhanVien user) throws IOException {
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
        logAction(req, user, "READY_WEB_ORDER", bill.getMaDonHang(), "{\"trang_thai_don\":\"READY\"}");
        OrderNotificationSocket.broadcast("ORDER_STATUS_UPDATED", bill.getMaDonHang(),
                DonHangDAO.STATUS_READY, "Đơn " + bill.getMaDonHang() + " đã pha xong, mời khách ra quầy nhận đồ!");
        resp.sendRedirect(req.getContextPath() + "/employee/pos/online-orders?status=READY&msg=ready");
    }

    private void completeOnlineOrder(HttpServletRequest req, HttpServletResponse resp, NhanVien user) throws IOException {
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
            if (inputPin == null || !bill.getMaNhanDo().trim().equalsIgnoreCase(inputPin.trim())) {
                resp.sendRedirect(req.getContextPath() + "/employee/pos/online-orders?status=" + bill.getTrangThaiDon() + "&msg=wrong_pin");
                return;
            }
        }
        bill.setTrangThaiDon(DonHangDAO.STATUS_FINISH);
        bill.setIdNhanVien(user.getIdNhanVien());
        if ("UNPAID".equals(bill.getTrangThaiTt())) {
            bill.setTrangThaiTt("PAID");
        }
        long total = bill.getTongThanhToan() != null ? bill.getTongThanhToan() : 0L;
        if ((bill.getDiemCongThem() == null || bill.getDiemCongThem() == 0) && bill.getIdKhachHang() != null && total >= 10000L) {
            int earned = (int) (total / 10000L);
            bill.setDiemCongThem(earned);
            KhachHang kh = khachHangDAO.findById(bill.getIdKhachHang());
            if (kh != null && earned > 0) {
                int newAvail = (kh.getDiemKhaDung() != null ? kh.getDiemKhaDung() : 0) + earned;
                int newTotal = (kh.getTongDiemTichLuy() != null ? kh.getTongDiemTichLuy() : 0) + earned;
                kh.setDiemKhaDung(newAvail);
                kh.setTongDiemTichLuy(newTotal);
                kh.setHangThanhVien(newTotal >= 1000 ? "Kim Cương" : (newTotal >= 400 ? "Vàng" : (newTotal >= 100 ? "Bạc" : "Đồng")));
                khachHangDAO.update(kh);
            }
        }
        donHangDAO.update(bill);
        logAction(req, user, "COMPLETE_WEB_ORDER", bill.getMaDonHang(), "{\"trang_thai_don\":\"COMPLETED\"}");
        OrderNotificationSocket.broadcast("ORDER_COMPLETED", bill.getMaDonHang(),
                DonHangDAO.STATUS_FINISH, "Đơn Online " + bill.getMaDonHang() + " đã giao khách thành công!");
        resp.sendRedirect(req.getContextPath() + "/employee/pos/online-orders?status=COMPLETED&msg=completed");
    }

    private void markOnlineNoShow(HttpServletRequest req, HttpServletResponse resp, NhanVien user) throws IOException {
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
        boolean hasPaidAmount = "PAID".equals(bill.getTrangThaiTt())
                && bill.getTongThanhToan() != null && bill.getTongThanhToan() > 0L;
        String refund = hasPaidAmount ? "REFUND_PENDING: Quá giờ hẹn lấy (NO_SHOW)" : null;
        donHangDAO.cancelOrRefund(billId, "NO_SHOW: Khách không đến lấy đúng hẹn", refund);
        logAction(req, user, "NO_SHOW_WEB_ORDER", bill.getMaDonHang(), "{\"ly_do\":\"NO_SHOW\"}");
        OrderNotificationSocket.broadcast("ORDER_CANCELLED", bill.getMaDonHang(),
                DonHangDAO.STATUS_CANCEL, "Đơn " + bill.getMaDonHang() + " đánh dấu Khách không đến nhận (NO_SHOW)");
        resp.sendRedirect(req.getContextPath() + "/employee/pos/online-orders?status=CANCELLED&msg=noshow");
    }

    private void detachCustomer(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        long billId = ParamUtil.getLong(req, "billId");
        DonHang bill = donHangDAO.findById(billId);
        if (bill != null && DonHangDAO.STATUS_WAITING.equals(bill.getTrangThaiDon())) {
            bill.setIdKhachHang(null);
            bill.setDiemSuDung(0);
            bill.setTienGiamDiem(0L);
            donHangDAO.update(bill);
            donHangDAO.updateTotal(billId);
        }
        resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=detached");
    }

    private void addItem(HttpServletRequest req, HttpServletResponse resp, NhanVien user) throws IOException {
        long billId = ParamUtil.getLong(req, "billId");
        int sizeId = ParamUtil.getInt(req, "idKichCoSp");
        int qty = Math.max(1, ParamUtil.getInt(req, "quantity"));
        String mucDuong = ParamUtil.getString(req, "mucDuong");
        String mucDa = ParamUtil.getString(req, "mucDa");
        String ghiChu = ParamUtil.getString(req, "ghiChuPhaChe");
        String[] toppingIds = req.getParameterValues("toppingIds");

        if (billId <= 0) {
            billId = createNewEmptyPosBill(user, "DINE_IN", null, null);
        }
        boolean hasCustom = (toppingIds != null && toppingIds.length > 0)
                || (ghiChu != null && !ghiChu.isBlank())
                || (mucDuong != null && !"100%".equals(mucDuong))
                || (mucDa != null && !"100%".equals(mucDa))
                || qty > 1;
        boolean ok = hasCustom
                ? ctDAO.addDrinkWithOptions(billId, sizeId, qty, mucDuong, mucDa, ghiChu, toppingIds)
                : ctDAO.addDrinkToBill(billId, sizeId);
        resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + (ok ? "" : "&msg=add_error"));
    }

    private void updateQty(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        long billId = ParamUtil.getLong(req, "billId");
        long detailId = ParamUtil.getLong(req, "idCtDonHang");
        int sizeId = ParamUtil.getInt(req, "idKichCoSp");
        int qty = ParamUtil.getInt(req, "quantity");
        if (detailId > 0) {
            ctDAO.updateQuantityByDetailId(detailId, qty);
        } else {
            ctDAO.updateQuantity(billId, sizeId, qty);
        }
        resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId);
    }

    private void clearItems(HttpServletRequest req, HttpServletResponse resp, NhanVien user) throws IOException {
        long billId = ParamUtil.getLong(req, "billId");
        boolean ok = billId > 0 && ctDAO.clearBillItems(billId);
        if (ok) {
            logAction(req, user, "CLEAR_POS_ITEMS", String.valueOf(billId), "{\"action\":\"clear_all_items\"}");
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=cleared");
        } else {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId);
        }
    }

    private void toggleStock(HttpServletRequest req, HttpServletResponse resp, NhanVien user) throws IOException {
        long billId = ParamUtil.getLong(req, "billId");
        String type = ParamUtil.getString(req, "targetType");
        int id = ParamUtil.getInt(req, "targetId");
        String nextStatus = "OUT_OF_STOCK";

        if ("DRINK".equals(type) && id > 0) {
            SanPham sp = sanPhamDAO.findById(id);
            if (sp != null && !"DISCONTINUED".equals(sp.getTrangThai())) {
                nextStatus = "AVAILABLE".equals(sp.getTrangThai()) ? "OUT_OF_STOCK" : "AVAILABLE";
                sp.setTrangThai(nextStatus);
                sanPhamDAO.update(sp);
            }
        } else if ("SIZE".equals(type) && id > 0) {
            KichCoSanPham kc = kichCoDAO.findById(id);
            if (kc != null) {
                nextStatus = "AVAILABLE".equals(kc.getTrangThai()) ? "OUT_OF_STOCK" : "AVAILABLE";
                kc.setTrangThai(nextStatus);
                kichCoDAO.update(kc);
            }
        } else if ("TOPPING".equals(type) && id > 0) {
            Topping tp = toppingDAO.findById(id);
            if (tp != null) {
                nextStatus = "AVAILABLE".equals(tp.getTrangThai()) ? "OUT_OF_STOCK" : "AVAILABLE";
                tp.setTrangThai(nextStatus);
                toppingDAO.update(tp);
            }
        }

        logAction(req, user, "TOGGLE_STOCK", type + "#" + id, "{\"trang_thai\":\"" + nextStatus + "\"}");
        resp.sendRedirect(req.getContextPath() + "/employee/pos" + (billId > 0 ? "?billId=" + billId + "&msg=stock_ok" : "?msg=stock_ok"));
    }

    private void quickCustomer(HttpServletRequest req, HttpServletResponse resp, NhanVien user) throws IOException {
        long billId = ParamUtil.getLong(req, "billId");
        String sdt = ParamUtil.getString(req, "soDienThoai");
        String hoTen = ParamUtil.getString(req, "hoTen");
        if (sdt == null || !sdt.matches("^0\\d{9}$") || hoTen == null || hoTen.isBlank()) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=quick_cust_invalid");
            return;
        }
        KhachHang kh = khachHangDAO.findBySoDienThoai(sdt);
        if (kh == null) {
            String pin = String.format("%06d", RANDOM.nextInt(1_000_000));
            String ma = CodeGeneratorUtil.nextCustomerCode();
            khachHangDAO.create(KhachHang.builder()
                    .maKhachHang(ma)
                    .soDienThoai(sdt)
                    .hoTen(hoTen)
                    .email(null)
                    .diemKhaDung(0)
                    .tongDiemTichLuy(0)
                    .hangThanhVien("Đồng")
                    .maPinKichHoat(pin)
                    .daKichHoat(false)
                    .soLanSaiMk(0)
                    .dangHoatDong(true)
                    .ngayTao(new Date())
                    .build());
            kh = khachHangDAO.findBySoDienThoai(sdt);
            logAction(req, user, "KHACH_HANG", "QUICK_CREATE_CUSTOMER", ma, null, "{\"sdt\":\"" + sdt + "\"}");
        }
        DonHang bill = donHangDAO.findById(billId);
        if (bill != null && kh != null && DonHangDAO.STATUS_WAITING.equals(bill.getTrangThaiDon())) {
            bill.setIdKhachHang(kh.getIdKhachHang());
            donHangDAO.update(bill);
            req.getSession().setAttribute("posVerifiedCust_" + billId, kh.getIdKhachHang());
        }
        resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=customer_ok");
    }

    private void attachCustomer(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        long billId = ParamUtil.getLong(req, "billId");
        String phone = ParamUtil.getString(req, "customerPhone");
        DonHang bill = donHangDAO.findById(billId);
        KhachHang kh = (phone != null && !phone.isBlank()) ? khachHangDAO.findBySoDienThoai(phone) : null;
        if (bill != null && kh != null && DonHangDAO.STATUS_WAITING.equals(bill.getTrangThaiDon())) {
            bill.setIdKhachHang(kh.getIdKhachHang());
            bill.setDiemSuDung(0);
            bill.setTienGiamDiem(0L);
            donHangDAO.update(bill);
            donHangDAO.updateTotal(billId);
            req.getSession().removeAttribute("posVerifiedCust_" + billId);
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=customer_ok");
        } else {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=customer_notfound");
        }
    }

    private void verifyCustomer(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        long billId = ParamUtil.getLong(req, "billId");
        String verifyCode = ParamUtil.getString(req, "verifyCode");
        DonHang bill = donHangDAO.findById(billId);
        KhachHang kh = (bill != null && bill.getIdKhachHang() != null)
                ? khachHangDAO.findById(bill.getIdKhachHang()) : null;
        if (bill == null || kh == null) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=customer_notfound");
            return;
        }
        String code = verifyCode != null ? verifyCode.trim() : "";
        boolean pinMatch = kh.getMaPinKichHoat() != null && kh.getMaPinKichHoat().equalsIgnoreCase(code);
        boolean tailPhoneMatch = code.length() >= 4 && kh.getSoDienThoai() != null && kh.getSoDienThoai().endsWith(code);
        if (pinMatch || tailPhoneMatch) {
            req.getSession().setAttribute("posVerifiedCust_" + billId, kh.getIdKhachHang());
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=verified_ok");
        } else {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=verify_failed");
        }
    }

    private void applyVoucher(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        long billId = ParamUtil.getLong(req, "billId");
        String code = ParamUtil.getString(req, "voucherCode");
        DonHang bill = donHangDAO.findById(billId);
        if (bill == null || code == null || code.isBlank() || !DonHangDAO.STATUS_WAITING.equals(bill.getTrangThaiDon())) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=voucher_invalid");
            return;
        }
        List<KhuyenMai> list = khuyenMaiDAO.findBySql(
                "SELECT * FROM dbo.KHUYEN_MAI WHERE UPPER(ma_code_km) = UPPER(?) AND trang_thai = 'ACTIVE'", code.trim());
        if (list.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=voucher_invalid");
            return;
        }
        KhuyenMai km = list.get(0);
        Date now = new Date();
        if ((km.getNgayBatDau() != null && now.before(km.getNgayBatDau()))
                || (km.getNgayKetThuc() != null && now.after(km.getNgayKetThuc()))) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=voucher_expired");
            return;
        }
        if (km.getTongLuotPhatHanh() != null
                && (km.getSoLuotDaDung() != null ? km.getSoLuotDaDung() : 0) >= km.getTongLuotPhatHanh()) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=voucher_quota");
            return;
        }
        if ("WEB".equalsIgnoreCase(km.getPhamViApDung())) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=voucher_scope");
            return;
        }
        if (km.getHangToiThieu() != null && !km.getHangToiThieu().isBlank()) {
            KhachHang kh = bill.getIdKhachHang() != null ? khachHangDAO.findById(bill.getIdKhachHang()) : null;
            if (kh == null || tierRank(kh.getHangThanhVien()) < tierRank(km.getHangToiThieu())) {
                resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=voucher_tier");
                return;
            }
        }
        long subtotal = bill.getTongTienMon() != null ? bill.getTongTienMon() : 0L;
        if (km.getDonToiThieu() != null && subtotal < km.getDonToiThieu()) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=voucher_min");
            return;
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
        bill.setIdKhuyenMai(km.getIdKhuyenMai());
        bill.setTienGiamVoucher(Math.min(discount, subtotal));
        donHangDAO.update(bill);
        donHangDAO.updateTotal(billId);
        resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=voucher_ok");
    }

    private void redeemPointsOnBill(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        long billId = ParamUtil.getLong(req, "billId");
        int pts = Math.max(0, ParamUtil.getInt(req, "diemSuDung"));
        DonHang bill = donHangDAO.findById(billId);
        if (bill == null || bill.getIdKhachHang() == null || !DonHangDAO.STATUS_WAITING.equals(bill.getTrangThaiDon())) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=customer_notfound");
            return;
        }
        Object verifiedObj = req.getSession().getAttribute("posVerifiedCust_" + billId);
        if (verifiedObj == null || !verifiedObj.equals(bill.getIdKhachHang())) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=verify_required");
            return;
        }
        KhachHang kh = khachHangDAO.findById(bill.getIdKhachHang());
        int avail = (kh != null && kh.getDiemKhaDung() != null) ? kh.getDiemKhaDung() : 0;
        if (pts > avail) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=points_insufficient");
            return;
        }
        long afterVoucher = Math.max(0L, (bill.getTongTienMon() != null ? bill.getTongTienMon() : 0L)
                - (bill.getTienGiamVoucher() != null ? bill.getTienGiamVoucher() : 0L));
        long maxPtsByBill = afterVoucher / 1000L;
        int usedPts = (int) Math.min(pts, maxPtsByBill);

        bill.setDiemSuDung(usedPts);
        bill.setTienGiamDiem(usedPts * 1000L);
        donHangDAO.update(bill);
        donHangDAO.updateTotal(billId);
        resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=points_ok");
    }

    private static final String SESSION_VERIFIED_CUST_PREFIX = "POS_VERIFIED_CUST_";

    private record DraftItemResolved(ChiTietDonHang detail, List<Topping> toppings) {
    }

    private record DraftPricingResult(
            List<DraftItemResolved> items,
            long subtotal,
            KhachHang customer,
            boolean customerVerified,
            KhuyenMai voucher,
            long voucherDiscount,
            int pointsUsed,
            long pointDiscount,
            long total
    ) {
    }

    private void writeJson(HttpServletResponse resp, String json) throws IOException {
        resp.setContentType("application/json; charset=UTF-8");
        resp.setCharacterEncoding("UTF-8");
        resp.getWriter().write(json);
    }

    private String customerToJson(KhachHang kh, boolean verified) {
        return "{\"idKhachHang\":" + kh.getIdKhachHang()
                + ",\"hoTen\":\"" + esc(kh.getHoTen()) + "\""
                + ",\"soDienThoai\":\"" + esc(kh.getSoDienThoai()) + "\""
                + ",\"hangThanhVien\":\"" + esc(kh.getHangThanhVien()) + "\""
                + ",\"diemKhaDung\":" + (kh.getDiemKhaDung() != null ? kh.getDiemKhaDung() : 0)
                + ",\"verified\":" + verified + "}";
    }

    private void apiCustomerLookup(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        if (AuthUtil.getUser(req) == null) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            writeJson(resp, "{\"ok\":false,\"message\":\"Phiên đăng nhập đã hết hạn.\"}");
            return;
        }
        String phone = ParamUtil.getString(req, "phone");
        KhachHang kh = (phone != null && !phone.isBlank()) ? khachHangDAO.findBySoDienThoai(phone.trim()) : null;
        if (kh == null) {
            writeJson(resp, "{\"ok\":false,\"message\":\"Không tìm thấy SĐT thành viên\"}");
            return;
        }
        HttpSession session = req.getSession(false);
        boolean verified = session != null && Boolean.TRUE.equals(session.getAttribute(SESSION_VERIFIED_CUST_PREFIX + kh.getIdKhachHang()));
        writeJson(resp, "{\"ok\":true,\"customer\":" + customerToJson(kh, verified) + "}");
    }

    private void apiQuickCustomer(HttpServletRequest req, HttpServletResponse resp, NhanVien user) throws IOException {
        String sdt = ParamUtil.getString(req, "soDienThoai");
        String hoTen = ParamUtil.getString(req, "hoTen");
        if (sdt == null || !sdt.matches("^0\\d{9}$") || hoTen == null || hoTen.isBlank()) {
            writeJson(resp, "{\"ok\":false,\"message\":\"SĐT phải gồm 10 số bắt đầu bằng 0 và họ tên không trống.\"}");
            return;
        }
        KhachHang kh = khachHangDAO.findBySoDienThoai(sdt);
        if (kh == null) {
            String pin = String.format("%06d", RANDOM.nextInt(1_000_000));
            String ma = CodeGeneratorUtil.nextCustomerCode();
            khachHangDAO.create(KhachHang.builder()
                    .maKhachHang(ma)
                    .soDienThoai(sdt)
                    .hoTen(hoTen.trim())
                    .email(null)
                    .diemKhaDung(0)
                    .tongDiemTichLuy(0)
                    .hangThanhVien("Đồng")
                    .maPinKichHoat(pin)
                    .daKichHoat(false)
                    .soLanSaiMk(0)
                    .dangHoatDong(true)
                    .ngayTao(new Date())
                    .build());
            kh = khachHangDAO.findBySoDienThoai(sdt);
            logAction(req, user, "KHACH_HANG", "QUICK_CREATE_CUSTOMER", ma, null, "{\"sdt\":\"" + sdt + "\"}");
        }
        if (kh == null) {
            writeJson(resp, "{\"ok\":false,\"message\":\"Không thể tạo khách hàng mới.\"}");
            return;
        }
        req.getSession(true).setAttribute(SESSION_VERIFIED_CUST_PREFIX + kh.getIdKhachHang(), Boolean.TRUE);
        writeJson(resp, "{\"ok\":true,\"customer\":" + customerToJson(kh, true) + "}");
    }

    private void apiVerifyCustomer(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int customerId = ParamUtil.getInt(req, "customerId");
        String verifyCode = ParamUtil.getString(req, "verifyCode");
        KhachHang kh = customerId > 0 ? khachHangDAO.findById(customerId) : null;
        if (kh == null) {
            writeJson(resp, "{\"ok\":false,\"message\":\"Không tìm thấy thành viên.\"}");
            return;
        }
        String code = verifyCode != null ? verifyCode.trim() : "";
        boolean pinMatch = kh.getMaPinKichHoat() != null && kh.getMaPinKichHoat().equalsIgnoreCase(code);
        boolean tailPhoneMatch = code.length() >= 4 && kh.getSoDienThoai() != null && kh.getSoDienThoai().endsWith(code);
        if (pinMatch || tailPhoneMatch) {
            req.getSession(true).setAttribute(SESSION_VERIFIED_CUST_PREFIX + kh.getIdKhachHang(), Boolean.TRUE);
            writeJson(resp, "{\"ok\":true,\"customer\":" + customerToJson(kh, true) + "}");
        } else {
            writeJson(resp, "{\"ok\":false,\"message\":\"Sai mã PIN 6 số hoặc 4 số cuối SĐT.\"}");
        }
    }

    private String validatePosVoucher(String code, long subtotal, KhachHang kh, KhuyenMai[] outKm, long[] outDiscount) {
        if (code == null || code.isBlank()) {
            return "Vui lòng nhập mã khuyến mãi.";
        }
        List<KhuyenMai> list = khuyenMaiDAO.findBySql(
                "SELECT * FROM dbo.KHUYEN_MAI WHERE UPPER(ma_code_km) = UPPER(?) AND trang_thai = 'ACTIVE'", code.trim());
        if (list.isEmpty()) {
            return "Mã khuyến mãi không tồn tại hoặc đã ngừng áp dụng.";
        }
        KhuyenMai km = list.get(0);
        Date now = new Date();
        if ((km.getNgayBatDau() != null && now.before(km.getNgayBatDau()))
                || (km.getNgayKetThuc() != null && now.after(km.getNgayKetThuc()))) {
            return "Voucher đã hết hạn áp dụng.";
        }
        if (km.getTongLuotPhatHanh() != null
                && (km.getSoLuotDaDung() != null ? km.getSoLuotDaDung() : 0) >= km.getTongLuotPhatHanh()) {
            return "Voucher đã hết lượt phát hành.";
        }
        String scope = km.getPhamViApDung() != null ? km.getPhamViApDung().trim().toUpperCase() : "ALL";
        if ("WEB".equals(scope)) {
            return "Voucher này chỉ áp dụng kênh Online (WEB).";
        }
        if ("REDEEM_POINTS".equals(scope)) {
            if (kh == null) {
                return "Voucher đổi điểm yêu cầu gắn thành viên sở hữu mã trong Ví.";
            }
            boolean inWallet = !viDAO.findBySql(
                    "SELECT * FROM dbo.VI_VOUCHER_KHACH_HANG WHERE id_khach_hang = ? AND id_khuyen_mai = ? AND trang_thai = 'UNUSED'",
                    kh.getIdKhachHang(), km.getIdKhuyenMai()).isEmpty();
            if (!inWallet) {
                return "Khách hàng chưa đổi mã này vào Ví Voucher.";
            }
        }
        if (("TIER_REWARD".equals(scope) || "PRIVATE".equals(scope)) && kh == null) {
            return "Vui lòng gắn khách hàng thành viên để áp dụng ưu đãi này.";
        }
        if (kh != null) {
            boolean hasUnusedWallet = !viDAO.findBySql(
                    "SELECT * FROM dbo.VI_VOUCHER_KHACH_HANG WHERE id_khach_hang = ? AND id_khuyen_mai = ? AND trang_thai = 'UNUSED'",
                    kh.getIdKhachHang(), km.getIdKhuyenMai()).isEmpty();
            int maxPerCust = km.getGioiHanMoiKhach() != null ? km.getGioiHanMoiKhach() : 1;
            if (!hasUnusedWallet) {
                int usedByCust = donHangDAO.findBySql(
                        "SELECT * FROM dbo.DON_HANG WHERE id_khach_hang = ? AND id_khuyen_mai = ? AND trang_thai_don <> 'CANCELLED'",
                        kh.getIdKhachHang(), km.getIdKhuyenMai()).size();
                if (usedByCust >= maxPerCust) {
                    return "Khách đã sử dụng tối đa số lượt cho phép của mã này.";
                }
            }
        }
        if (km.getHangToiThieu() != null && !km.getHangToiThieu().isBlank()) {
            if (kh == null || tierRank(kh.getHangThanhVien()) < tierRank(km.getHangToiThieu())) {
                return "Khách chưa đạt hạng thành viên tối thiểu (" + km.getHangToiThieu() + ").";
            }
        }
        if (km.getDonToiThieu() != null && subtotal < km.getDonToiThieu()) {
            return "Đơn chưa đạt tối thiểu " + km.getDonToiThieu() + "đ.";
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
        outKm[0] = km;
        outDiscount[0] = Math.min(discount, subtotal);
        return null;
    }

    private void apiCheckVoucher(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String code = ParamUtil.getString(req, "voucherCode");
        long subtotal = Math.max(0L, ParamUtil.getLong(req, "subtotal"));
        int customerId = ParamUtil.getInt(req, "customerId");
        KhachHang kh = customerId > 0 ? khachHangDAO.findById(customerId) : null;
        KhuyenMai[] outKm = new KhuyenMai[1];
        long[] outDiscount = new long[1];
        String err = validatePosVoucher(code, subtotal, kh, outKm, outDiscount);
        if (err != null) {
            writeJson(resp, "{\"ok\":false,\"message\":\"" + esc(err) + "\"}");
            return;
        }
        KhuyenMai km = outKm[0];
        String json = "{\"ok\":true,\"discount\":" + outDiscount[0]
                + ",\"voucher\":{\"idKhuyenMai\":" + km.getIdKhuyenMai()
                + ",\"maCodeKm\":\"" + esc(km.getMaCodeKm()) + "\""
                + ",\"tenKhuyenMai\":\"" + esc(km.getTenKhuyenMai()) + "\""
                + ",\"loaiGiamGia\":\"" + esc(km.getLoaiGiamGia()) + "\""
                + ",\"giaTriGiam\":" + km.getGiaTriGiam()
                + ",\"giamToiDa\":" + (km.getGiamToiDa() != null ? km.getGiamToiDa() : 0L)
                + ",\"donToiThieu\":" + (km.getDonToiThieu() != null ? km.getDonToiThieu() : 0L)
                + "}}";
        writeJson(resp, json);
    }

    private DraftPricingResult resolveDraftItemsAndTotals(HttpServletRequest req) {
        int count = Math.min(100, Math.max(0, ParamUtil.getInt(req, "itemCount")));
        List<DraftItemResolved> resolved = new ArrayList<>();
        long subtotal = 0L;

        for (int i = 0; i < count; i++) {
            int sizeId = ParamUtil.getInt(req, "itemSizeId_" + i);
            int qty = ParamUtil.getInt(req, "itemQty_" + i);
            if (sizeId <= 0 || qty <= 0) {
                continue;
            }
            KichCoSanPham kc = kichCoDAO.findById(sizeId);
            if (kc == null || !"AVAILABLE".equals(kc.getTrangThai())) {
                continue;
            }
            SanPham sp = sanPhamDAO.findById(kc.getIdSanPham());
            if (sp == null || !"AVAILABLE".equals(sp.getTrangThai())) {
                continue;
            }
            boolean allowSugarIce = !Boolean.FALSE.equals(sp.getChoPhepDuongDa());
            boolean allowTopping = !Boolean.FALSE.equals(sp.getChoPhepTopping());
            String sugar = ParamUtil.getString(req, "itemSugar_" + i);
            String ice = ParamUtil.getString(req, "itemIce_" + i);
            String note = ParamUtil.getString(req, "itemNote_" + i);
            String effectiveSugar = allowSugarIce ? (sugar != null && !sugar.isBlank() ? sugar.trim() : "100%") : "Không áp dụng";
            String effectiveIce = allowSugarIce ? (ice != null && !ice.isBlank() ? ice.trim() : "100%") : "Không áp dụng";
            String cleanNote = (note != null && !note.isBlank()) ? note.trim() : null;

            List<Topping> selectedTps = new ArrayList<>();
            long totalTp = 0L;
            String tpRaw = ParamUtil.getString(req, "itemToppings_" + i);
            if (allowTopping && tpRaw != null && !tpRaw.isBlank()) {
                java.util.Set<Integer> seenTp = new java.util.TreeSet<>();
                for (String tidStr : tpRaw.split(",")) {
                    try {
                        int tid = Integer.parseInt(tidStr.trim());
                        if (!seenTp.add(tid)) continue;
                        Topping tp = toppingDAO.findById(tid);
                        if (tp != null && "AVAILABLE".equals(tp.getTrangThai())) {
                            selectedTps.add(tp);
                            totalTp += tp.getGiaTopping();
                        }
                    } catch (Exception ignored) {
                    }
                }
            }

            ChiTietDonHang detail = ChiTietDonHang.builder()
                    .idKichCoSp(sizeId)
                    .soLuong(qty)
                    .donGiaChot(kc.getGiaBan())
                    .tongTienTopping(totalTp)
                    .mucDuong(effectiveSugar)
                    .mucDa(effectiveIce)
                    .ghiChuPhaChe(cleanNote)
                    .build();
            resolved.add(new DraftItemResolved(detail, selectedTps));
            subtotal += (long) qty * (kc.getGiaBan() + totalTp);
        }

        int customerId = ParamUtil.getInt(req, "customerId");
        KhachHang kh = customerId > 0 ? khachHangDAO.findById(customerId) : null;
        HttpSession session = req.getSession(false);
        boolean verified = kh != null && session != null
                && Boolean.TRUE.equals(session.getAttribute(SESSION_VERIFIED_CUST_PREFIX + kh.getIdKhachHang()));

        String voucherCode = ParamUtil.getString(req, "voucherCode");
        KhuyenMai[] outKm = new KhuyenMai[1];
        long[] outDisc = new long[1];
        if (voucherCode != null && !voucherCode.isBlank() && subtotal > 0) {
            validatePosVoucher(voucherCode, subtotal, kh, outKm, outDisc);
        }
        KhuyenMai validKm = outKm[0];
        long voucherDiscount = outDisc[0];

        int reqPts = Math.max(0, ParamUtil.getInt(req, "diemSuDung"));
        int usedPts = 0;
        long pointDiscount = 0L;
        if (verified && reqPts > 0) {
            int avail = kh.getDiemKhaDung() != null ? kh.getDiemKhaDung() : 0;
            long afterVoucher = Math.max(0L, subtotal - voucherDiscount);
            usedPts = (int) Math.min(Math.min(reqPts, avail), afterVoucher / 1000L);
            pointDiscount = usedPts * 1000L;
        }

        long total = Math.max(0L, subtotal - voucherDiscount - pointDiscount);
        return new DraftPricingResult(resolved, subtotal, kh, verified, validKm, voucherDiscount, usedPts, pointDiscount, total);
    }

    private void apiPrepareQr(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        DraftPricingResult pr = resolveDraftItemsAndTotals(req);
        if (pr.items().isEmpty()) {
            writeJson(resp, "{\"ok\":false,\"message\":\"Đơn hàng chưa có món hợp lệ.\"}");
            return;
        }
        if (pr.total() <= 0) {
            writeJson(resp, "{\"ok\":false,\"message\":\"Tổng thanh toán 0đ — vui lòng xác nhận trực tiếp.\"}");
            return;
        }
        String ref = CodeGeneratorUtil.nextPendingPaymentRef();
        SePayUtil.BankAccountInfo bank = SePayUtil.resolveBankAccount();
        String qrUrl = SePayUtil.buildQrImageUrl(pr.total(), ref);
        if (qrUrl.isBlank()) {
            writeJson(resp, "{\"ok\":false,\"message\":\"Chưa cấu hình tài khoản ngân hàng SePay (sepay.bank.code / sepay.account.number).\"}");
            return;
        }
        req.getSession(true).setAttribute("POS_PENDING_QR_REF", ref);
        String bankInfo = (bank.bankCode() + " • " + bank.accountNumber()).trim();
        writeJson(resp, "{\"ok\":true,\"ref\":\"" + esc(ref) + "\",\"amount\":" + pr.total()
                + ",\"qrUrl\":\"" + esc(qrUrl) + "\",\"bankCode\":\"" + esc(bank.bankCode())
                + "\",\"bankAcc\":\"" + esc(bank.accountNumber()) + "\",\"bankInfo\":\"" + esc(bankInfo) + "\"}");
    }

    private void checkoutDraft(HttpServletRequest req, HttpServletResponse resp, NhanVien user) throws IOException {
        DraftPricingResult pr = resolveDraftItemsAndTotals(req);
        if (pr.items().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?msg=empty_bill");
            return;
        }

        String draftId = ParamUtil.getString(req, "draftId");
        String hinhThuc = ParamUtil.getString(req, "hinhThucPhucVu");
        if (!"TAKE_AWAY".equals(hinhThuc)) {
            hinhThuc = "DINE_IN";
        }
        String banTheRung = ParamUtil.getString(req, "soBanTheRung");
        String method = ParamUtil.getString(req, "phuongThucTt");
        if (!"QR_TRANSFER".equals(method)) {
            method = "CASH";
        }
        long total = pr.total();
        String paymentRef = ParamUtil.getString(req, "paymentRef");

        if ("QR_TRANSFER".equals(method) && total > 0) {
            HttpSession curSession = req.getSession(false);
            Object expectedRef = curSession != null ? curSession.getAttribute("POS_PENDING_QR_REF") : null;
            if (paymentRef == null || paymentRef.isBlank()
                    || (expectedRef != null && !expectedRef.toString().equalsIgnoreCase(paymentRef.trim()))) {
                resp.sendRedirect(req.getContextPath() + "/employee/pos?msg=qr_not_paid");
                return;
            }
            SePayUtil.VerificationResult verify = SePayUtil.verifyPayment(paymentRef, total);
            if (!verify.paid() || !SePayUtil.consumePaymentRef(paymentRef)) {
                resp.sendRedirect(req.getContextPath() + "/employee/pos?msg=qr_not_paid");
                return;
            }
        }

        long rawCash = ParamUtil.getLong(req, "tienKhachDua");
        if ("CASH".equals(method) && rawCash < total) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?msg=cash_insufficient");
            return;
        }
        long cashGiven = "CASH".equals(method) ? rawCash : total;
        long change = "CASH".equals(method) ? Math.max(0L, cashGiven - total) : 0L;
        int earnedPoints = (int) (total / 10000L);

        List<PhienCaLamViec> openShifts = shiftDAO.findBySql(
                "SELECT * FROM dbo.PHIEN_CA_LAM_VIEC WHERE trang_thai = 'OPEN' ORDER BY thoi_gian_mo_ca DESC");
        Integer idCa = openShifts.isEmpty() ? null : openShifts.get(0).getIdCaLam();

        String maDon = CodeGeneratorUtil.nextOrderCode();
        DonHang bill = DonHang.builder()
                .maDonHang(maDon)
                .idKhachHang(pr.customer() != null ? pr.customer().getIdKhachHang() : null)
                .idNhanVien(user.getIdNhanVien())
                .idCaLam(idCa)
                .idKhuyenMai(pr.voucher() != null ? pr.voucher().getIdKhuyenMai() : null)
                .kenhBan("POS")
                .hinhThucPhucVu(hinhThuc)
                .soBanTheRung(banTheRung != null && !banTheRung.isBlank() ? banTheRung.trim() : null)
                .tongTienMon(pr.subtotal())
                .tienGiamVoucher(pr.voucherDiscount())
                .diemSuDung(pr.pointsUsed())
                .tienGiamDiem(pr.pointDiscount())
                .tongThanhToan(total)
                .diemCongThem(earnedPoints)
                .phuongThucTt(method)
                .tienKhachDua(cashGiven)
                .tienThoiLai(change)
                .trangThaiTt("PAID")
                .trangThaiDon(DonHangDAO.STATUS_FINISH)
                .ngayTao(new Date())
                .build();

        long newBillId = donHangDAO.createWithBillDetails(bill, new ArrayList<>());
        List<ChiTietDonHang> savedDetails = new ArrayList<>();
        for (DraftItemResolved item : pr.items()) {
            ChiTietDonHang ct = item.detail();
            ct.setIdDonHang(newBillId);
            long ctId = ctDAO.createReturningId(ct);
            if (ctId > 0) {
                ct.setIdCtDonHang(ctId);
                savedDetails.add(ct);
                if (item.toppings() != null) {
                    for (Topping tp : item.toppings()) {
                        ctToppingDAO.create(ChiTietTopping.builder()
                                .idCtDonHang(ctId)
                                .idTopping(tp.getIdTopping())
                                .soLuong(1)
                                .donGiaChot(tp.getGiaTopping())
                                .build());
                    }
                }
            }
        }
        donHangDAO.updateTotal(newBillId);
        DonHang savedBill = donHangDAO.findById(newBillId);

        KhachHang receiptCust = pr.customer();
        if (receiptCust != null) {
            int avail = Math.max(0, (receiptCust.getDiemKhaDung() != null ? receiptCust.getDiemKhaDung() : 0) - pr.pointsUsed());
            int lifetime = (receiptCust.getTongDiemTichLuy() != null ? receiptCust.getTongDiemTichLuy() : 0);
            avail += earnedPoints;
            lifetime += earnedPoints;
            receiptCust.setDiemKhaDung(avail);
            receiptCust.setTongDiemTichLuy(lifetime);
            receiptCust.setHangThanhVien(lifetime >= 1000 ? "Kim Cương" : (lifetime >= 400 ? "Vàng" : (lifetime >= 100 ? "Bạc" : "Đồng")));
            khachHangDAO.update(receiptCust);

            if (pr.voucher() != null) {
                List<ViVoucherKhachHang> walletList = viDAO.findBySql(
                        "SELECT * FROM dbo.VI_VOUCHER_KHACH_HANG WHERE id_khach_hang = ? AND id_khuyen_mai = ? AND trang_thai = 'UNUSED'",
                        receiptCust.getIdKhachHang(), pr.voucher().getIdKhuyenMai());
                if (!walletList.isEmpty()) {
                    ViVoucherKhachHang vv = walletList.get(0);
                    vv.setTrangThai("USED");
                    viDAO.update(vv);
                }
            }
        }
        if (pr.voucher() != null) {
            KhuyenMai km = pr.voucher();
            km.setSoLuotDaDung((km.getSoLuotDaDung() != null ? km.getSoLuotDaDung() : 0) + 1);
            khuyenMaiDAO.update(km);
        }

        if (idCa != null && total > 0L) {
            if ("CASH".equals(method)) {
                addShiftRevenue(idCa, "tong_tien_mat_ht", total);
            } else {
                addShiftRevenue(idCa, "tong_tien_qr_ht", total);
            }
        }

        Map<Long, List<ChiTietTopping>> receiptToppingMap = new HashMap<>();
        for (ChiTietDonHang sd : savedDetails) {
            receiptToppingMap.put(sd.getIdCtDonHang(), ctToppingDAO.findByCtDonHang(sd.getIdCtDonHang()));
        }

        HttpSession session = req.getSession();
        session.setAttribute("lastReceiptBill", savedBill);
        session.setAttribute("lastReceiptDetails", savedDetails);
        session.setAttribute("lastReceiptToppingMap", receiptToppingMap);
        session.setAttribute("lastReceiptCustomer", receiptCust);
        session.removeAttribute("POS_PENDING_QR_REF");
        if (receiptCust != null) {
            session.removeAttribute(SESSION_VERIFIED_CUST_PREFIX + receiptCust.getIdKhachHang());
        }

        logAction(req, user, "CHECKOUT_POS_BILL", maDon,
                "{\"tong_thanh_toan\":" + total + ",\"phuong_thuc\":\"" + method + "\"}");
        OrderNotificationSocket.broadcast("ORDER_COMPLETED", maDon, DonHangDAO.STATUS_FINISH,
                "Đơn " + maDon + " đã hoàn tất thanh toán " + total + "đ");

        boolean autoPrint = "1".equals(ParamUtil.getString(req, "autoPrint")) || "QR_TRANSFER".equals(method);
        String encodedDraft = draftId != null ? java.net.URLEncoder.encode(draftId, java.nio.charset.StandardCharsets.UTF_8) : "";
        resp.sendRedirect(req.getContextPath() + "/employee/pos?msg=paid&paidBill=" + maDon
                + (!encodedDraft.isEmpty() ? "&clearedDraft=" + encodedDraft : "")
                + (autoPrint ? "&autoPrint=1" : ""));
    }

    private void checkout(HttpServletRequest req, HttpServletResponse resp, NhanVien user) throws IOException {
        long billId = ParamUtil.getLong(req, "billId");
        String method = ParamUtil.getString(req, "phuongThucTt");
        long rawCash = ParamUtil.getLong(req, "tienKhachDua");
        DonHang bill = donHangDAO.findById(billId);
        if (bill == null || !DonHangDAO.STATUS_WAITING.equals(bill.getTrangThaiDon())) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?msg=notfound");
            return;
        }
        List<ChiTietDonHang> details = ctDAO.findByDonHang(billId);
        if (details.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=empty_bill");
            return;
        }
        donHangDAO.updateTotal(billId);
        bill = donHangDAO.findById(billId);
        long total = bill.getTongThanhToan() != null ? bill.getTongThanhToan() : 0L;
        if (method == null || (!"CASH".equals(method) && !"QR_TRANSFER".equals(method))) {
            method = "CASH";
        }
        if ("QR_TRANSFER".equals(method) && total > 0) {
            SePayUtil.VerificationResult verify = SePayUtil.verifyPayment(bill.getMaDonHang(), total);
            if (!verify.paid()) {
                resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=qr_not_paid");
                return;
            }
        }
        if ("CASH".equals(method) && rawCash < total) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=cash_insufficient");
            return;
        }
        long cashGiven = "CASH".equals(method) ? rawCash : total;
        long change = "CASH".equals(method) ? Math.max(0L, cashGiven - total) : 0L;
        int earnedPoints = (int) (total / 10000L);

        bill.setPhuongThucTt(method);
        bill.setTienKhachDua(cashGiven);
        bill.setTienThoiLai(change);
        bill.setTrangThaiTt("PAID");
        bill.setTrangThaiDon(DonHangDAO.STATUS_FINISH);

        KhachHang receiptCust = null;
        if (bill.getIdKhachHang() != null) {
            receiptCust = khachHangDAO.findById(bill.getIdKhachHang());
            if (receiptCust != null) {
                int usedPts = bill.getDiemSuDung() != null ? bill.getDiemSuDung() : 0;
                int avail = Math.max(0, (receiptCust.getDiemKhaDung() != null ? receiptCust.getDiemKhaDung() : 0) - usedPts);
                int lifetime = (receiptCust.getTongDiemTichLuy() != null ? receiptCust.getTongDiemTichLuy() : 0);
                avail += earnedPoints;
                lifetime += earnedPoints;
                bill.setDiemCongThem(earnedPoints);
                receiptCust.setDiemKhaDung(avail);
                receiptCust.setTongDiemTichLuy(lifetime);
                receiptCust.setHangThanhVien(lifetime >= 1000 ? "Kim Cương" : (lifetime >= 400 ? "Vàng" : (lifetime >= 100 ? "Bạc" : "Đồng")));
                khachHangDAO.update(receiptCust);

                if (bill.getIdKhuyenMai() != null) {
                    List<ViVoucherKhachHang> walletList = viDAO.findBySql(
                            "SELECT * FROM dbo.VI_VOUCHER_KHACH_HANG WHERE id_khach_hang = ? AND id_khuyen_mai = ? AND trang_thai = 'UNUSED'",
                            receiptCust.getIdKhachHang(), bill.getIdKhuyenMai());
                    if (!walletList.isEmpty()) {
                        ViVoucherKhachHang vv = walletList.get(0);
                        vv.setTrangThai("USED");
                        viDAO.update(vv);
                    }
                }
            }
        }
        if (bill.getIdKhuyenMai() != null) {
            KhuyenMai km = khuyenMaiDAO.findById(bill.getIdKhuyenMai());
            if (km != null) {
                km.setSoLuotDaDung((km.getSoLuotDaDung() != null ? km.getSoLuotDaDung() : 0) + 1);
                khuyenMaiDAO.update(km);
            }
        }
        donHangDAO.update(bill);

        if (bill.getIdCaLam() != null && total > 0L) {
            if ("CASH".equals(method)) {
                addShiftRevenue(bill.getIdCaLam(), "tong_tien_mat_ht", total);
            } else {
                addShiftRevenue(bill.getIdCaLam(), "tong_tien_qr_ht", total);
            }
        }

        Map<Long, List<ChiTietTopping>> receiptToppingMap = new HashMap<>();
        for (ChiTietDonHang d : details) {
            receiptToppingMap.put(d.getIdCtDonHang(), ctToppingDAO.findByCtDonHang(d.getIdCtDonHang()));
        }

        HttpSession session = req.getSession();
        session.setAttribute("lastReceiptBill", bill);
        session.setAttribute("lastReceiptDetails", details);
        session.setAttribute("lastReceiptToppingMap", receiptToppingMap);
        session.setAttribute("lastReceiptCustomer", receiptCust);

        logAction(req, user, "CHECKOUT_POS_BILL", bill.getMaDonHang(),
                "{\"tong_thanh_toan\":" + total + ",\"phuong_thuc\":\"" + method + "\"}");
        OrderNotificationSocket.broadcast("ORDER_COMPLETED", bill.getMaDonHang(), DonHangDAO.STATUS_FINISH,
                "Đơn " + bill.getMaDonHang() + " đã hoàn tất thanh toán " + total + "đ");
        boolean autoPrint = "1".equals(ParamUtil.getString(req, "autoPrint")) || "QR_TRANSFER".equals(method);
        resp.sendRedirect(req.getContextPath() + "/employee/pos?msg=paid&paidBill=" + bill.getMaDonHang()
                + (autoPrint ? "&autoPrint=1" : ""));
    }

    private void cancelBill(HttpServletRequest req, HttpServletResponse resp, NhanVien user) throws IOException {
        long billId = ParamUtil.getLong(req, "billId");
        String reason = ParamUtil.getString(req, "lyDoHuy");
        String refundNote = ParamUtil.getString(req, "ghiChuHoanTien");
        String fromOnline = ParamUtil.getString(req, "fromOnline");
        String redirectBase = "1".equals(fromOnline)
                ? (req.getContextPath() + "/employee/pos/online-orders")
                : (req.getContextPath() + "/employee/pos");

        if (reason == null || reason.isBlank()) {
            resp.sendRedirect(redirectBase + "?msg=reason_required");
            return;
        }
        DonHang existing = billId > 0 ? donHangDAO.findById(billId) : null;
        if (existing == null) {
            resp.sendRedirect(redirectBase + "?msg=notfound");
            return;
        }
        if (DonHangDAO.STATUS_CANCEL.equals(existing.getTrangThaiDon())
                || (DonHangDAO.STATUS_FINISH.equals(existing.getTrangThaiDon()) && !AuthUtil.isManager(req))) {
            resp.sendRedirect(redirectBase + "?msg=cannot_cancel");
            return;
        }
        boolean hasPaidAmount = "PAID".equals(existing.getTrangThaiTt())
                && existing.getTongThanhToan() != null && existing.getTongThanhToan() > 0L;
        if (hasPaidAmount && (refundNote == null || refundNote.isBlank())) {
            refundNote = "REFUND_PENDING: Hủy đơn đã thanh toán - " + reason.trim();
        } else if (!hasPaidAmount) {
            refundNote = null;
        }
        if (refundNote != null && !refundNote.isBlank()) {
            donHangDAO.cancelOrRefund(billId, reason.trim(), refundNote);
        } else {
            donHangDAO.cancelWithReason(billId, reason.trim());
        }
        logAction(req, user, "CANCEL_POS_BILL",
                existing.getMaDonHang(),
                "{\"trang_thai_don\":\"" + existing.getTrangThaiDon() + "\"}",
                "{\"trang_thai_don\":\"CANCELLED\",\"ly_do\":\"" + esc(reason.trim()) + "\"}");
        OrderNotificationSocket.broadcast("ORDER_CANCELLED", existing.getMaDonHang(), DonHangDAO.STATUS_CANCEL,
                "Hóa đơn " + existing.getMaDonHang() + " đã hủy");
        if ("1".equals(fromOnline)) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos/online-orders?status=CANCELLED&msg=cancelled");
        } else {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?msg=cancelled");
        }
    }

    private int tierRank(String tier) {
        if ("Kim Cương".equalsIgnoreCase(tier)) return 4;
        if ("Vàng".equalsIgnoreCase(tier)) return 3;
        if ("Bạc".equalsIgnoreCase(tier)) return 2;
        return 1;
    }

    private void logAction(HttpServletRequest req, NhanVien user, String action, String maBanGhi, String moi) {
        logAction(req, user, action, maBanGhi, null, moi);
    }

    private void logAction(HttpServletRequest req, NhanVien user, String action, String maBanGhi, String cu, String moi) {
        logAction(req, user, "DON_HANG", action, maBanGhi, cu, moi);
    }

    private void logAction(HttpServletRequest req, NhanVien user, String tableName, String action, String maBanGhi, String cu, String moi) {
        try {
            nhatKyDAO.create(NhatKyHeThong.builder()
                    .idNhanVien(user.getIdNhanVien())
                    .loaiHanhDong(action)
                    .bangTacDong(tableName)
                    .maBanGhi(maBanGhi)
                    .duLieuCu(cu)
                    .duLieuMoi(moi)
                    .diaChiIp(req.getRemoteAddr())
                    .thoiGian(new Date())
                    .build());
        } catch (Exception ignored) {
        }
    }

    private void addShiftRevenue(Integer idCaLam, String col, long amount) {
        if (idCaLam == null || idCaLam <= 0 || amount <= 0L) {
            return;
        }
        String sql = "UPDATE dbo.PHIEN_CA_LAM_VIEC SET " + col + " = ISNULL(" + col + ", 0) + ? "
                + "WHERE id_ca_lam = ? AND trang_thai = 'OPEN'";
        try {
            JdbcUtil.executeUpdate(sql, amount, idCaLam);
        } catch (SQLException e) {
            throw new RuntimeException("Loi cap nhat doanh thu ca lam: " + e.getMessage(), e);
        }
    }

    private String esc(String s) {
        return s == null ? "" : s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
