package com.polycoffee.service.client;

import com.polycoffee.dao.ChiTietDonHangDAO;
import com.polycoffee.dao.ChiTietToppingDAO;
import com.polycoffee.dao.DonHangDAO;
import com.polycoffee.dao.KhachHangDAO;
import com.polycoffee.dao.KhuyenMaiDAO;
import com.polycoffee.dao.KichCoSanPhamDAO;
import com.polycoffee.dao.SanPhamDAO;
import com.polycoffee.dao.ToppingDAO;
import com.polycoffee.dao.ViVoucherKhachHangDAO;
import com.polycoffee.dto.PendingQrCheckout;
import com.polycoffee.dto.WebCartItem;
import com.polycoffee.entity.ChiTietDonHang;
import com.polycoffee.entity.ChiTietTopping;
import com.polycoffee.entity.DonHang;
import com.polycoffee.entity.KhachHang;
import com.polycoffee.entity.KhuyenMai;
import com.polycoffee.entity.KichCoSanPham;
import com.polycoffee.entity.SanPham;
import com.polycoffee.entity.Topping;
import com.polycoffee.entity.ViVoucherKhachHang;
import com.polycoffee.util.CodeGeneratorUtil;
import com.polycoffee.util.ParamUtil;
import com.polycoffee.util.SePayUtil;
import com.polycoffee.websocket.OrderNotificationSocket;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.security.SecureRandom;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * Service xu ly Trang Thanh toan Click & Collect, Ap dung Voucher/Diem & Thanh toan VietQR SePay (Lab 6).
 * @author Nam (Nhóm PolyCoffee - JAV102)
 */
public class ClientCheckoutService {

    private static final long QR_TIMEOUT_MS = 5L * 60 * 1000;
    private static final SecureRandom RANDOM = new SecureRandom();

    private final DonHangDAO donHangDAO = new DonHangDAO();
    private final ChiTietDonHangDAO ctDAO = new ChiTietDonHangDAO();
    private final ChiTietToppingDAO ctToppingDAO = new ChiTietToppingDAO();
    private final KhachHangDAO khachHangDAO = new KhachHangDAO();
    private final KhuyenMaiDAO khuyenMaiDAO = new KhuyenMaiDAO();
    private final ViVoucherKhachHangDAO viDAO = new ViVoucherKhachHangDAO();
    private final KichCoSanPhamDAO kichCoDAO = new KichCoSanPhamDAO();
    private final SanPhamDAO sanPhamDAO = new SanPhamDAO();
    private final ToppingDAO toppingDAO = new ToppingDAO();

    private final ClientCartService cartService;
    private final ClientMenuService menuService;
    private final ClientOrderHistoryService orderHistoryService;

    public ClientCheckoutService(ClientCartService cartService,
                                 ClientMenuService menuService,
                                 ClientOrderHistoryService orderHistoryService) {
        this.cartService = cartService;
        this.menuService = menuService;
        this.orderHistoryService = orderHistoryService;
    }

    public void showCheckoutPage(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        List<WebCartItem> checkoutItems = cartService.getCheckoutItems(session);
        if (checkoutItems.isEmpty()) {
            List<WebCartItem> cart = cartService.getOrCreateCart(session);
            if (!cart.isEmpty()) {
                List<WebCartItem> allItems = new ArrayList<>();
                Set<String> allSigs = new HashSet<>();
                for (WebCartItem item : cart) {
                    allItems.add(cartService.copyCartItem(item));
                    allSigs.add(cartService.buildCartSignature(item.getDetail(), item.getToppings()));
                }
                session.setAttribute("checkoutItems", allItems);
                session.setAttribute("checkoutSelectedSignatures", allSigs);
                session.setAttribute("checkoutMode", "FROM_CART");
                checkoutItems = allItems;
            }
        }
        if (checkoutItems.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/gio-hang?msg=no_selection");
            return;
        }
        boolean checkoutChanged = cartService.refreshCartPricesAndAvailability(checkoutItems);
        cartService.consolidateCart(checkoutItems);
        if (checkoutChanged) {
            Set<String> refreshedSigs = new HashSet<>();
            for (WebCartItem item : checkoutItems) {
                refreshedSigs.add(cartService.buildCartSignature(item.getDetail(), item.getToppings()));
            }
            session.setAttribute("checkoutSelectedSignatures", refreshedSigs);
            session.removeAttribute("pendingQrCheckout");
            req.setAttribute("priceUpdatedNotice", Boolean.TRUE);
        }
        List<WebCartItem> cart = cartService.getOrCreateCart(session);
        if (cartService.refreshCartPricesAndAvailability(cart)) {
            cartService.consolidateCart(cart);
            if (cart.isEmpty()) {
                session.setAttribute("cartExplicitlyCleared", Boolean.TRUE);
            }
            cartService.syncCartBadge(session, cart);
            cartService.writeCartCookie(req, resp, cart);
        }
        if (checkoutItems.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/gio-hang?msg=price_changed");
            return;
        }
        menuService.populateSharedProductMaps(req);
        long subtotal = 0L;
        int totalQty = 0;
        for (WebCartItem item : checkoutItems) {
            ChiTietDonHang d = item.getDetail();
            int q = d.getSoLuong() != null ? d.getSoLuong() : 1;
            long unit = (d.getDonGiaChot() != null ? d.getDonGiaChot() : 0L)
                    + (d.getTongTienTopping() != null ? d.getTongTienTopping() : 0L);
            totalQty += q;
            subtotal += (long) q * unit;
        }

        KhachHang loggedCust = session.getAttribute("customer") instanceof KhachHang
                ? (KhachHang) session.getAttribute("customer") : null;
        KhachHang freshCust = null;
        List<ViVoucherKhachHang> unusedWallet = new ArrayList<>();
        Set<Integer> walletKmIds = new HashSet<>();
        Map<Integer, Integer> walletQtyMap = new HashMap<>();
        if (loggedCust != null) {
            freshCust = khachHangDAO.findById(loggedCust.getIdKhachHang());
            if (freshCust != null) {
                session.setAttribute("customer", freshCust);
                session.setAttribute("clientPhone", freshCust.getSoDienThoai());
                unusedWallet = viDAO.findBySql(
                        "SELECT * FROM dbo.VI_VOUCHER_KHACH_HANG WHERE id_khach_hang = ? AND trang_thai = 'UNUSED'",
                        freshCust.getIdKhachHang());
                for (ViVoucherKhachHang w : unusedWallet) {
                    if (w.getIdKhuyenMai() != null) {
                        walletKmIds.add(w.getIdKhuyenMai());
                        walletQtyMap.merge(w.getIdKhuyenMai(), 1, Integer::sum);
                    }
                }
            }
        }

        List<KhuyenMai> allKm = khuyenMaiDAO.findAll();
        Map<Integer, KhuyenMai> voucherMap = new HashMap<>();
        List<KhuyenMai> manualVoucherCatalog = new ArrayList<>();
        List<KhuyenMai> checkoutVouchers = new ArrayList<>();
        Set<Integer> addedIds = new HashSet<>();
        Timestamp now = new Timestamp(System.currentTimeMillis());

        for (KhuyenMai km : allKm) {
            voucherMap.put(km.getIdKhuyenMai(), km);
            boolean active = "ACTIVE".equals(km.getTrangThai());
            boolean inTime = (km.getNgayBatDau() == null || !now.before(km.getNgayBatDau()))
                    && (km.getNgayKetThuc() == null || !now.after(km.getNgayKetThuc()));
            int used = km.getSoLuotDaDung() != null ? km.getSoLuotDaDung() : 0;
            boolean hasQuota = km.getTongLuotPhatHanh() == null || used < km.getTongLuotPhatHanh();
            if (active && inTime && hasQuota && !"PRIVATE".equalsIgnoreCase(km.getPhamViApDung())) {
                manualVoucherCatalog.add(km);
            }
        }

        // Uu tien voucher trong Vi cua khach hang (tru ma chi danh cho POS)
        for (ViVoucherKhachHang w : unusedWallet) {
            KhuyenMai km = voucherMap.get(w.getIdKhuyenMai());
            if (km == null) continue;
            boolean active = "ACTIVE".equals(km.getTrangThai());
            boolean webAllowed = !"POS".equalsIgnoreCase(km.getPhamViApDung());
            boolean inTime = (km.getNgayBatDau() == null || !now.before(km.getNgayBatDau()))
                    && (km.getNgayKetThuc() == null || !now.after(km.getNgayKetThuc()));
            int used = km.getSoLuotDaDung() != null ? km.getSoLuotDaDung() : 0;
            boolean hasQuota = km.getTongLuotPhatHanh() == null || used < km.getTongLuotPhatHanh();
            if (active && webAllowed && inTime && hasQuota && addedIds.add(km.getIdKhuyenMai())) {
                checkoutVouchers.add(km);
            }
        }

        // Cac voucher phu hop pham vi tren kenh Web (ALL, WEB, PUBLIC, TIER_REWARD dat hang)
        for (KhuyenMai km : manualVoucherCatalog) {
            if (addedIds.contains(km.getIdKhuyenMai())) continue;
            String scope = km.getPhamViApDung() == null ? "ALL" : km.getPhamViApDung().trim().toUpperCase();
            boolean tierMet = km.getHangToiThieu() == null || km.getHangToiThieu().isBlank()
                    || (freshCust != null && ClientVoucherService.tierRank(freshCust.getHangThanhVien()) >= ClientVoucherService.tierRank(km.getHangToiThieu()));
            boolean visibleInPicker = false;
            if (scope.isEmpty() || "ALL".equals(scope) || "WEB".equals(scope) || "PUBLIC".equals(scope)) {
                visibleInPicker = tierMet;
            } else if ("TIER_REWARD".equals(scope)) {
                visibleInPicker = freshCust != null && tierMet;
            }
            if (visibleInPicker && addedIds.add(km.getIdKhuyenMai())) {
                checkoutVouchers.add(km);
            }
        }

        req.setAttribute("unusedWallet", unusedWallet);
        req.setAttribute("walletKmIds", walletKmIds);
        req.setAttribute("walletQtyMap", walletQtyMap);
        req.setAttribute("checkoutItems", checkoutItems);
        req.setAttribute("checkoutSubtotal", subtotal);
        req.setAttribute("checkoutTotalQty", totalQty);
        req.setAttribute("voucherMap", voucherMap);
        req.setAttribute("checkoutVouchers", checkoutVouchers);
        req.setAttribute("manualVoucherCatalog", manualVoucherCatalog);
        req.setAttribute("activeVouchers", checkoutVouchers);
        req.getRequestDispatcher("/views/client/checkout.jsp").forward(req, resp);
    }

    public void startQrPayment(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession();
        List<WebCartItem> checkoutItems = cartService.getCheckoutItems(session);
        if (checkoutItems.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/gio-hang?msg=empty");
            return;
        }
        boolean checkoutChanged = cartService.refreshCartPricesAndAvailability(checkoutItems);
        cartService.consolidateCart(checkoutItems);
        List<WebCartItem> cart = cartService.getOrCreateCart(session);
        if (cartService.refreshCartPricesAndAvailability(cart)) {
            cartService.consolidateCart(cart);
            if (cart.isEmpty()) {
                session.setAttribute("cartExplicitlyCleared", Boolean.TRUE);
            }
            cartService.syncCartBadge(session, cart);
            cartService.writeCartCookie(req, resp, cart);
        }
        if (checkoutChanged) {
            Set<String> refreshedSigs = new HashSet<>();
            for (WebCartItem item : checkoutItems) {
                refreshedSigs.add(cartService.buildCartSignature(item.getDetail(), item.getToppings()));
            }
            session.setAttribute("checkoutSelectedSignatures", refreshedSigs);
            session.removeAttribute("pendingQrCheckout");
            if (checkoutItems.isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/khach-hang/gio-hang?msg=price_changed");
            } else {
                resp.sendRedirect(req.getContextPath() + "/khach-hang/thanh-toan?msg=price_changed");
            }
            return;
        }

        String phone = ParamUtil.getString(req, "soDienThoai");
        String voucherCode = ParamUtil.getString(req, "voucherCode");
        String method = ParamUtil.getString(req, "phuongThucTt");
        int reqPoints = Math.max(0, ParamUtil.getInt(req, "diemSuDung"));
        String hhmmStr = ParamUtil.getString(req, "gioHenLay");
        if (hhmmStr != null && !hhmmStr.isBlank()) {
            if (!hhmmStr.trim().matches("^\\d{2}:\\d{2}$")) {
                resp.sendRedirect(req.getContextPath() + "/khach-hang/thanh-toan?msg=outside_hours");
                return;
            }
            int hh = Integer.parseInt(hhmmStr.trim().substring(0, 2));
            int mm = Integer.parseInt(hhmmStr.trim().substring(3, 5));
            int mins = hh * 60 + mm;
            if (hh < 0 || hh > 23 || mm < 0 || mm > 59 || mins < 7 * 60 || mins > 22 * 60) {
                resp.sendRedirect(req.getContextPath() + "/khach-hang/thanh-toan?msg=outside_hours");
                return;
            }
        }
        Date pickupTime = parsePickupTime(hhmmStr);
        if (hhmmStr != null && !hhmmStr.isBlank() && pickupTime.getTime() < System.currentTimeMillis() - 60_000L) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/thanh-toan?msg=past_pickup_time");
            return;
        }
        method = "QR_TRANSFER";

        KhachHang sessionCust = (session.getAttribute("customer") instanceof KhachHang)
                ? khachHangDAO.findById(((KhachHang) session.getAttribute("customer")).getIdKhachHang())
                : null;
        if ((phone == null || phone.isBlank()) && sessionCust != null && sessionCust.getSoDienThoai() != null) {
            phone = sessionCust.getSoDienThoai();
        }
        phone = phone != null ? phone.trim() : "";
        if (phone.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/thanh-toan?msg=phone_required");
            return;
        }
        if (!phone.matches("^0\\d{9}$")) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/thanh-toan?msg=invalid_phone");
            return;
        }
        boolean allowPointRedeem = sessionCust != null;
        KhachHang kh = sessionCust;
        if (kh == null) {
            kh = khachHangDAO.findBySoDienThoai(phone);
            reqPoints = 0;
        }
        if (!allowPointRedeem) {
            reqPoints = 0;
        }
        Integer idKh = kh != null ? kh.getIdKhachHang() : null;

        long subtotal = 0L;
        for (WebCartItem item : checkoutItems) {
            ChiTietDonHang d = item.getDetail();
            subtotal += d.getSoLuong() * (d.getDonGiaChot() + (d.getTongTienTopping() != null ? d.getTongTienTopping() : 0L));
        }

        Integer idKm = null;
        String validCode = null;
        long voucherDiscount = 0L;
        if (voucherCode != null && !voucherCode.isBlank()) {
            List<KhuyenMai> kmList = khuyenMaiDAO.findBySql(
                    "SELECT * FROM dbo.KHUYEN_MAI WHERE UPPER(ma_code_km) = UPPER(?) AND trang_thai = 'ACTIVE'", voucherCode.trim());
            if (!kmList.isEmpty()) {
                KhuyenMai km = kmList.get(0);
                Date now = new Date();
                boolean inTime = (km.getNgayBatDau() == null || !now.before(km.getNgayBatDau()))
                        && (km.getNgayKetThuc() == null || !now.after(km.getNgayKetThuc()));
                boolean hasQuota = km.getTongLuotPhatHanh() == null
                        || (km.getSoLuotDaDung() != null ? km.getSoLuotDaDung() : 0) < km.getTongLuotPhatHanh();
                boolean webAllowed = !"POS".equalsIgnoreCase(km.getPhamViApDung());
                boolean minOrderOk = km.getDonToiThieu() == null || subtotal >= km.getDonToiThieu();
                boolean isTierRestricted = (km.getHangToiThieu() != null && !km.getHangToiThieu().isBlank())
                        || "TIER_REWARD".equalsIgnoreCase(km.getPhamViApDung());
                boolean tierOk = !isTierRestricted || (sessionCust != null
                        && (km.getHangToiThieu() == null || km.getHangToiThieu().isBlank()
                            || ClientVoucherService.tierRank(sessionCust.getHangThanhVien()) >= ClientVoucherService.tierRank(km.getHangToiThieu())));
                boolean isRedeemPoints = "REDEEM_POINTS".equalsIgnoreCase(km.getPhamViApDung());
                boolean hasUnusedWallet = sessionCust != null && !viDAO.findBySql(
                        "SELECT * FROM dbo.VI_VOUCHER_KHACH_HANG WHERE id_khach_hang = ? AND id_khuyen_mai = ? AND trang_thai = 'UNUSED'",
                        sessionCust.getIdKhachHang(), km.getIdKhuyenMai()).isEmpty();
                boolean redeemOk = !isRedeemPoints || hasUnusedWallet;
                int maxPerCust = km.getGioiHanMoiKhach() != null ? km.getGioiHanMoiKhach() : 1;
                boolean custLimitOk = true;
                if (sessionCust != null && !hasUnusedWallet) {
                    int usedByCust = donHangDAO.findBySql(
                            "SELECT * FROM dbo.DON_HANG WHERE id_khach_hang = ? AND id_khuyen_mai = ? AND trang_thai_don <> 'CANCELLED'",
                            sessionCust.getIdKhachHang(), km.getIdKhuyenMai()).size();
                    custLimitOk = usedByCust < maxPerCust;
                }

                if (inTime && hasQuota && webAllowed && minOrderOk && tierOk && redeemOk && custLimitOk) {
                    idKm = km.getIdKhuyenMai();
                    validCode = km.getMaCodeKm();
                    if ("PERCENT".equals(km.getLoaiGiamGia())) {
                        voucherDiscount = (subtotal * km.getGiaTriGiam()) / 100L;
                        if (km.getGiamToiDa() != null && km.getGiamToiDa() > 0 && voucherDiscount > km.getGiamToiDa()) {
                            voucherDiscount = km.getGiamToiDa();
                        }
                    } else {
                        voucherDiscount = km.getGiaTriGiam();
                    }
                    voucherDiscount = Math.min(voucherDiscount, subtotal);
                }
            }
        }

        int usedPts = 0;
        long pointDiscount = 0L;
        if (allowPointRedeem && kh != null && reqPoints > 0) {
            int avail = kh.getDiemKhaDung() != null ? kh.getDiemKhaDung() : 0;
            long afterVoucher = Math.max(0L, subtotal - voucherDiscount);
            long maxPtsByRule = (afterVoucher / 2L) / 1000L;
            usedPts = (int) Math.max(0L, Math.min(Math.min(reqPoints, avail), maxPtsByRule));
            pointDiscount = usedPts * 1000L;
        }

        long totalPay = Math.max(0L, subtotal - voucherDiscount - pointDiscount);
        PendingQrCheckout pending = new PendingQrCheckout(
                CodeGeneratorUtil.nextPendingPaymentRef(),
                phone != null ? phone.trim() : null,
                idKh,
                idKm,
                validCode,
                subtotal,
                voucherDiscount,
                usedPts,
                pointDiscount,
                totalPay,
                pickupTime,
                method,
                System.currentTimeMillis()
        );
        // CHUA tao DON_HANG va CHUA day len POS truoc khi thanh toan QR thanh cong
        session.setAttribute("pendingQrCheckout", pending);
        resp.sendRedirect(req.getContextPath() + "/khach-hang/thanh-toan-qr");
    }

    public void showQrPaymentPage(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        Object pObj = session.getAttribute("pendingQrCheckout");
        List<WebCartItem> checkoutItems = cartService.getCheckoutItems(session);
        if (!(pObj instanceof PendingQrCheckout) || checkoutItems.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/gio-hang");
            return;
        }
        PendingQrCheckout pending = (PendingQrCheckout) pObj;
        long elapsed = System.currentTimeMillis() - pending.getCreatedAtMs();
        if (elapsed >= QR_TIMEOUT_MS) {
            cancelQrPayment(req, resp);
            return;
        }
        long remainSeconds = Math.max(1L, (QR_TIMEOUT_MS - elapsed) / 1000L);
        menuService.populateSharedProductMaps(req);
        SePayUtil.BankAccountInfo bank = SePayUtil.resolveBankAccount();
        String qrUrl = SePayUtil.buildQrImageUrl(pending.getTongThanhToan(), pending.getMaGiaoDichTam());
        req.setAttribute("sepayBank", bank);
        req.setAttribute("qrImageUrl", qrUrl);
        req.setAttribute("sepayConfigured", !qrUrl.isEmpty());
        req.setAttribute("pendingQr", pending);
        req.setAttribute("remainSeconds", remainSeconds);
        req.setAttribute("checkoutItems", checkoutItems);
        req.getRequestDispatcher("/views/client/payment-qr.jsp").forward(req, resp);
    }

    public void cancelQrPayment(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession();
        List<WebCartItem> cart = cartService.getOrCreateCart(session);

        long existingOrderId = ParamUtil.getLong(req, "idDonHang");
        if (existingOrderId > 0) {
            DonHang oldOrder = donHangDAO.findById(existingOrderId);
            if (oldOrder != null && orderHistoryService.isAuthorizedOrderOwner(req, oldOrder) && "UNPAID".equals(oldOrder.getTrangThaiTt())) {
                List<ChiTietDonHang> lines = ctDAO.findByDonHang(existingOrderId);
                for (ChiTietDonHang line : lines) {
                    KichCoSanPham kc = kichCoDAO.findById(line.getIdKichCoSp());
                    SanPham sp = kc != null ? sanPhamDAO.findById(kc.getIdSanPham()) : null;
                    if (kc != null && sp != null && "AVAILABLE".equals(kc.getTrangThai()) && "AVAILABLE".equals(sp.getTrangThai())) {
                        List<ChiTietTopping> oldTps = ctToppingDAO.findByCtDonHang(line.getIdCtDonHang());
                        List<Topping> newTps = new ArrayList<>();
                        long tpTotal = 0L;
                        for (ChiTietTopping ctp : oldTps) {
                            Topping tp = toppingDAO.findById(ctp.getIdTopping());
                            if (tp != null && "AVAILABLE".equals(tp.getTrangThai())) {
                                newTps.add(tp);
                                tpTotal += tp.getGiaTopping();
                            }
                        }
                        cartService.addOrMergeCartItem(cart, ChiTietDonHang.builder()
                                .idKichCoSp(kc.getIdKichCoSp())
                                .soLuong(line.getSoLuong())
                                .donGiaChot(kc.getGiaBan())
                                .tongTienTopping(tpTotal)
                                .mucDuong(line.getMucDuong())
                                .mucDa(line.getMucDa())
                                .ghiChuPhaChe(line.getGhiChuPhaChe())
                                .build(), newTps);
                    }
                }
                donHangDAO.cancelOrRefund(existingOrderId, "Chưa nhận được thanh toán QR — Trả đơn về giỏ hàng", null);
            }
        } else {
            String mode = (String) session.getAttribute("checkoutMode");
            List<WebCartItem> checkoutItems = cartService.getCheckoutItems(session);
            if ("BUY_NOW".equals(mode) && !checkoutItems.isEmpty()) {
                // Neu tu Mua ngay ma chua thanh toan duoc thi tra mon ve Gio hang
                for (WebCartItem item : checkoutItems) {
                    cartService.addOrMergeCartItem(cart, item.getDetail(), item.getToppings());
                }
            }
        }

        cartService.consolidateCart(cart);
        cartService.syncCartBadge(session, cart);
        cartService.writeCartCookie(req, resp, cart);

        session.removeAttribute("pendingQrCheckout");
        session.removeAttribute("checkoutItems");
        session.removeAttribute("checkoutSelectedSignatures");
        session.removeAttribute("checkoutMode");
        resp.sendRedirect(req.getContextPath() + "/khach-hang/gio-hang?msg=qr_cancelled");
    }

    @SuppressWarnings("unchecked")
    public void confirmQrPayment(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession();
        synchronized (session) {
            Object pObj = session.getAttribute("pendingQrCheckout");
            List<WebCartItem> checkoutItems = cartService.getCheckoutItems(session);

            if (pObj instanceof PendingQrCheckout && !checkoutItems.isEmpty()) {
                PendingQrCheckout p = (PendingQrCheckout) pObj;
                KhachHang kh = p.getIdKhachHang() != null ? khachHangDAO.findById(p.getIdKhachHang()) : null;
                int usedPts = 0;
                long pointDiscount = 0L;
                if (kh != null && p.getDiemSuDung() > 0 && session.getAttribute("customer") instanceof KhachHang) {
                    int avail = kh.getDiemKhaDung() != null ? kh.getDiemKhaDung() : 0;
                    long afterVoucher = Math.max(0L, p.getTongTienMon() - p.getTienGiamVoucher());
                    int maxPtsByRule = (int) ((afterVoucher / 2L) / 1000L);
                    usedPts = Math.max(0, Math.min(Math.min(p.getDiemSuDung(), avail), maxPtsByRule));
                    pointDiscount = usedPts * 1000L;
                }

                long totalPay = Math.max(0L, p.getTongTienMon() - p.getTienGiamVoucher() - pointDiscount);
                if (totalPay > 0) {
                    SePayUtil.VerificationResult verify = SePayUtil.verifyPayment(p.getMaGiaoDichTam(), totalPay);
                    if (!verify.paid() || !SePayUtil.consumePaymentRef(p.getMaGiaoDichTam())) {
                        resp.sendRedirect(req.getContextPath() + "/khach-hang/thanh-toan-qr?msg=not_paid");
                        return;
                    }
                }
                // Xoa pendingQrCheckout ngay sau khi xac minh thanh toan de chong double-submit / 2 tab dong thoi
                session.removeAttribute("pendingQrCheckout");

                if (kh != null && usedPts > 0) {
                    if (!khachHangDAO.deductAvailablePointsAtomic(kh.getIdKhachHang(), usedPts)) {
                        resp.sendRedirect(req.getContextPath() + "/khach-hang/thanh-toan?msg=low_points");
                        return;
                    }
                }

                if (p.getIdKhuyenMai() != null) {
                    KhuyenMai km = khuyenMaiDAO.findById(p.getIdKhuyenMai());
                    if (km == null) {
                        if (kh != null && usedPts > 0) {
                            khachHangDAO.creditPointsAtomic(kh.getIdKhachHang(), usedPts);
                        }
                        resp.sendRedirect(req.getContextPath() + "/khach-hang/thanh-toan?msg=voucher_invalid");
                        return;
                    }
                    if (kh != null && session.getAttribute("customer") instanceof KhachHang) {
                        if ("REDEEM_POINTS".equalsIgnoreCase(km.getPhamViApDung())) {
                            if (!viDAO.consumeOneUnusedAtomic(kh.getIdKhachHang(), p.getIdKhuyenMai())) {
                                if (usedPts > 0) {
                                    khachHangDAO.creditPointsAtomic(kh.getIdKhachHang(), usedPts);
                                }
                                resp.sendRedirect(req.getContextPath() + "/khach-hang/thanh-toan?msg=voucher_wallet");
                                return;
                            }
                        } else {
                            viDAO.consumeOneUnusedAtomic(kh.getIdKhachHang(), p.getIdKhuyenMai());
                        }
                    }
                    if (!khuyenMaiDAO.incrementUsageAtomic(p.getIdKhuyenMai())) {
                        if (kh != null && usedPts > 0) {
                            khachHangDAO.creditPointsAtomic(kh.getIdKhachHang(), usedPts);
                        }
                        resp.sendRedirect(req.getContextPath() + "/khach-hang/thanh-toan?msg=voucher_quota");
                        return;
                    }
                }

                if (kh == null && p.getSoDienThoai() != null && p.getSoDienThoai().matches("^0\\d{9}$")) {
                    kh = khachHangDAO.findBySoDienThoai(p.getSoDienThoai());
                    if (kh == null) {
                        String pin = String.format("%06d", RANDOM.nextInt(1_000_000));
                        String maKh = CodeGeneratorUtil.nextCustomerCode();
                        khachHangDAO.create(KhachHang.builder()
                                .maKhachHang(maKh)
                                .soDienThoai(p.getSoDienThoai())
                                .hoTen("Khách vãng lai")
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
                        kh = khachHangDAO.findBySoDienThoai(p.getSoDienThoai());
                    }
                }
                Integer resolvedCustId = kh != null ? kh.getIdKhachHang() : p.getIdKhachHang();

                int earned = (kh != null) ? (int) (totalPay / 10000L) : 0;
                String pickupCode = CodeGeneratorUtil.nextPickupCode();
                String maDon = CodeGeneratorUtil.nextOrderCode();
                DonHang order = DonHang.builder()
                        .maDonHang(maDon)
                        .idKhachHang(resolvedCustId)
                        .idKhuyenMai(p.getIdKhuyenMai())
                        .kenhBan("WEB")
                        .hinhThucPhucVu("PICKUP_AT_COUNTER")
                        .gioHenLay(p.getGioHenLay())
                        .maNhanDo(pickupCode)
                        .tongTienMon(p.getTongTienMon())
                        .tienGiamVoucher(p.getTienGiamVoucher())
                        .diemSuDung(usedPts)
                        .tienGiamDiem(pointDiscount)
                        .tongThanhToan(totalPay)
                        .diemCongThem(earned)
                        .phuongThucTt(p.getPhuongThucTt())
                        .tienKhachDua(totalPay)
                        .tienThoiLai(0L)
                        .trangThaiTt("PAID")
                        .trangThaiDon(DonHangDAO.STATUS_PENDING)
                        .ngayTao(new Date())
                        .build();

                long newId = donHangDAO.createWithBillDetails(order, new ArrayList<>());
                for (WebCartItem item : checkoutItems) {
                    ChiTietDonHang ct = item.getDetail();
                    ct.setIdDonHang(newId);
                    long ctId = ctDAO.createReturningId(ct);
                    if (ctId > 0 && item.getToppings() != null) {
                        for (Topping tp : item.getToppings()) {
                            if (toppingDAO.findById(tp.getIdTopping()) == null) {
                                continue;
                            }
                            ctToppingDAO.create(ChiTietTopping.builder()
                                    .idCtDonHang(ctId)
                                    .idTopping(tp.getIdTopping())
                                    .soLuong(1)
                                    .donGiaChot(tp.getGiaTopping())
                                    .build());
                        }
                    }
                }
                donHangDAO.updateTotal(newId);

                if (kh != null && earned > 0) {
                    khachHangDAO.creditPointsAtomic(kh.getIdKhachHang(), earned);
                }
                if (kh != null && session.getAttribute("customer") instanceof KhachHang) {
                    KhachHang refreshed = khachHangDAO.findById(kh.getIdKhachHang());
                    if (refreshed != null) {
                        session.setAttribute("customer", refreshed);
                    }
                }

                // Neu thanh toan tu Gio hang, chi xoa dung cac mon da tich chon thanh toan
                String mode = (String) session.getAttribute("checkoutMode");
                Object sigObj = session.getAttribute("checkoutSelectedSignatures");
                List<WebCartItem> cart = cartService.getOrCreateCart(session);
                if ("FROM_CART".equals(mode) && sigObj instanceof Set) {
                    Set<String> paidSigs = (Set<String>) sigObj;
                    cart.removeIf(ci -> paidSigs.contains(cartService.buildCartSignature(ci.getDetail(), ci.getToppings())));
                    if (cart.isEmpty()) {
                        session.setAttribute("cartExplicitlyCleared", Boolean.TRUE);
                    }
                }
                cartService.syncCartBadge(session, cart);
                cartService.writeCartCookie(req, resp, cart);

                session.removeAttribute("checkoutItems");
                session.removeAttribute("checkoutSelectedSignatures");
                session.removeAttribute("checkoutMode");

                DonHang savedOrder = donHangDAO.findById(newId);
                session.setAttribute("lastWebOrder", savedOrder);
                OrderNotificationSocket.broadcast("NEW_WEB_ORDER", maDon, DonHangDAO.STATUS_PENDING,
                        "Đơn Online ĐÃ THANH TOÁN #" + maDon + " (" + totalPay + "đ) hẹn lấy quầy");
                resp.sendRedirect(req.getContextPath() + "/khach-hang/don-hang?id=" + newId + "&msg=ordered");
                return;
            }
        }

        long billId = ParamUtil.getLong(req, "idDonHang");
        DonHang order = billId > 0 ? donHangDAO.findById(billId) : null;
        if (order != null && orderHistoryService.isAuthorizedOrderOwner(req, order) && !"PAID".equals(order.getTrangThaiTt())) {
            long total = order.getTongThanhToan() != null ? order.getTongThanhToan() : 0L;
            if (total > 0) {
                SePayUtil.VerificationResult verify = SePayUtil.verifyPayment(order.getMaDonHang(), total);
                if (!verify.paid()) {
                    resp.sendRedirect(req.getContextPath() + "/khach-hang/don-hang?id=" + billId + "&msg=not_paid");
                    return;
                }
            }
            int earned = (int) (total / 10000L);
            order.setTrangThaiTt("PAID");
            order.setDiemCongThem(earned);
            donHangDAO.update(order);

            if (order.getIdKhachHang() != null && earned > 0) {
                KhachHang kh = khachHangDAO.findById(order.getIdKhachHang());
                if (kh != null) {
                    int newAvail = (kh.getDiemKhaDung() != null ? kh.getDiemKhaDung() : 0) + earned;
                    int newTotal = (kh.getTongDiemTichLuy() != null ? kh.getTongDiemTichLuy() : 0) + earned;
                    kh.setDiemKhaDung(newAvail);
                    kh.setTongDiemTichLuy(newTotal);
                    kh.setHangThanhVien(newTotal >= 1000 ? "Kim Cương" : (newTotal >= 400 ? "Vàng" : (newTotal >= 100 ? "Bạc" : "Đồng")));
                    khachHangDAO.update(kh);
                    if (req.getSession().getAttribute("customer") instanceof KhachHang
                            && ((KhachHang) req.getSession().getAttribute("customer")).getIdKhachHang().equals(kh.getIdKhachHang())) {
                        req.getSession().setAttribute("customer", kh);
                    }
                }
            }
            req.getSession().setAttribute("lastWebOrder", order);
            OrderNotificationSocket.broadcast("QR_PAID", order.getMaDonHang(), order.getTrangThaiDon(),
                    "Khách đã thanh toán VietQR đơn " + order.getMaDonHang() + " — Quầy POS hãy xác nhận!");
        }
        resp.sendRedirect(req.getContextPath() + "/khach-hang/don-hang?id=" + billId + "&msg=qr_confirmed");
    }

    private Date parsePickupTime(String hhmm) {
        if (hhmm != null && hhmm.matches("^\\d{2}:\\d{2}$")) {
            try {
                String[] parts = hhmm.split(":");
                Calendar cal = Calendar.getInstance();
                cal.set(Calendar.HOUR_OF_DAY, Integer.parseInt(parts[0]));
                cal.set(Calendar.MINUTE, Integer.parseInt(parts[1]));
                cal.set(Calendar.SECOND, 0);
                return cal.getTime();
            } catch (Exception ignored) {
            }
        }
        return new Date(System.currentTimeMillis() + 20L * 60 * 1000);
    }
}
