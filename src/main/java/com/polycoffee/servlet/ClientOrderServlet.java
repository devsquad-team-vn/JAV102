package com.polycoffee.servlet;

import com.polycoffee.dao.ChiTietDonHangDAO;
import com.polycoffee.dao.ChiTietToppingDAO;
import com.polycoffee.dao.DanhMucDAO;
import com.polycoffee.dao.DonHangDAO;
import com.polycoffee.dao.KhachHangDAO;
import com.polycoffee.dao.KhuyenMaiDAO;
import com.polycoffee.dao.KichCoSanPhamDAO;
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
import com.polycoffee.entity.SanPham;
import com.polycoffee.entity.Topping;
import com.polycoffee.entity.ViVoucherKhachHang;
import com.polycoffee.util.AppConfig;
import com.polycoffee.util.AuthUtil;
import com.polycoffee.util.CodeGeneratorUtil;
import com.polycoffee.util.DateUtil;
import com.polycoffee.util.FileUtil;
import com.polycoffee.util.MailUtil;
import com.polycoffee.util.ParamUtil;
import com.polycoffee.util.PasswordResetTokenUtil;
import com.polycoffee.util.SePayUtil;
import com.polycoffee.websocket.OrderNotificationSocket;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.io.IOException;
import java.io.Serializable;
import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import java.util.ArrayList;
import java.util.Base64;
import java.util.Calendar;
import java.util.Comparator;
import java.util.Date;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * Servlet kenh Khach hang dat mon Online (Click & Collect + VietQR khong COD + Topping + Danh gia sao),
 * Vi Voucher Shopee (COLLECT/REDEEM_POINTS/TIER_REWARD) & Kich hoat PIN Bill 80mm (Lab 6).
 *
 * @author Khoa (Nhóm PolyCoffee - JAV102)
 */
@MultipartConfig(maxFileSize = 5 * 1024 * 1024, maxRequestSize = 6 * 1024 * 1024)
@WebServlet({
        "/khach-hang/menu",
        "/khach-hang/san-pham",
        "/khach-hang/gio-hang",
        "/khach-hang/thanh-toan",
        "/khach-hang/thanh-toan-qr",
        "/khach-hang/don-hang",
        "/khach-hang/dat-mon",
        "/khach-hang/vi-voucher",
        "/khach-hang/ho-so",
        "/khach-hang/doi-voucher",
        "/khach-hang/kich-hoat",
        "/khach-hang/kich-hoat-tai-khoan",
        "/khach-hang/dang-nhap",
        "/khach-hang/dang-ky",
        "/khach-hang/quen-mat-khau",
        "/khach-hang/dat-lai-mat-khau",
        "/khach-hang/dang-xuat",
        "/khach-hang/huy-don",
        "/khach-hang/dat-lai",
        "/khach-hang/xac-nhan-qr",
        "/khach-hang/danh-gia"
})
public class ClientOrderServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final SecureRandom RANDOM = new SecureRandom();
    private static final String CART_COOKIE_NAME = "POLYCOFFEE_CART";
    private static final Map<String, String> ACCOUNT_CART_STORE = new java.util.concurrent.ConcurrentHashMap<>();
    private static final Map<Integer, Object> REDEEM_LOCKS = new java.util.concurrent.ConcurrentHashMap<>();
    private static final long QR_TIMEOUT_MS = 5L * 60 * 1000;
    private static final int MENU_PAGE_SIZE = 9;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class WebCartItem implements Serializable {
        private static final long serialVersionUID = 1L;
        private ChiTietDonHang detail;
        private List<Topping> toppings;
    }

    public static class WalletVoucherGroup implements Serializable {
        private static final long serialVersionUID = 1L;
        private final ViVoucherKhachHang sample;
        private int quantity;
        private Date earliestExpiry;

        public WalletVoucherGroup(ViVoucherKhachHang first) {
            this.sample = first;
            this.quantity = 1;
            this.earliestExpiry = first.getNgayHetHan();
        }

        public void add(ViVoucherKhachHang w) {
            this.quantity++;
            if (w != null && w.getNgayHetHan() != null
                    && (this.earliestExpiry == null || w.getNgayHetHan().before(this.earliestExpiry))) {
                this.earliestExpiry = w.getNgayHetHan();
            }
        }

        public ViVoucherKhachHang getSample() {
            return sample;
        }

        public int getQuantity() {
            return quantity;
        }

        public Date getEarliestExpiry() {
            return earliestExpiry;
        }

        public Integer getIdKhuyenMai() {
            return sample != null ? sample.getIdKhuyenMai() : null;
        }

        public String getTrangThai() {
            return sample != null ? sample.getTrangThai() : null;
        }

        public String getNguonNhan() {
            return sample != null ? sample.getNguonNhan() : null;
        }
    }

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class PendingQrCheckout implements Serializable {
        private static final long serialVersionUID = 1L;
        private String maGiaoDichTam;
        private String soDienThoai;
        private Integer idKhachHang;
        private Integer idKhuyenMai;
        private String voucherCode;
        private long tongTienMon;
        private long tienGiamVoucher;
        private int diemSuDung;
        private long tienGiamDiem;
        private long tongThanhToan;
        private Date gioHenLay;
        private String phuongThucTt;
        private long createdAtMs;
    }

    private final DanhMucDAO danhMucDAO = new DanhMucDAO();
    private final SanPhamDAO sanPhamDAO = new SanPhamDAO();
    private final KichCoSanPhamDAO kichCoDAO = new KichCoSanPhamDAO();
    private final ToppingDAO toppingDAO = new ToppingDAO();
    private final DonHangDAO donHangDAO = new DonHangDAO();
    private final ChiTietDonHangDAO ctDAO = new ChiTietDonHangDAO();
    private final ChiTietToppingDAO ctToppingDAO = new ChiTietToppingDAO();
    private final KhachHangDAO khachHangDAO = new KhachHangDAO();
    private final KhuyenMaiDAO khuyenMaiDAO = new KhuyenMaiDAO();
    private final ViVoucherKhachHangDAO viDAO = new ViVoucherKhachHangDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        ensureCartRestoredFromCookie(req);
        String uri = req.getRequestURI();
        if (uri.endsWith("/san-pham")) {
            showProductDetail(req, resp);
            return;
        }
        if (uri.endsWith("/gio-hang")) {
            showCartPage(req, resp);
            return;
        }
        if (uri.endsWith("/thanh-toan")) {
            showCheckoutPage(req, resp);
            return;
        }
        if (uri.endsWith("/thanh-toan-qr")) {
            showQrPaymentPage(req, resp);
            return;
        }
        if (uri.endsWith("/don-hang")) {
            showOrderStatusPage(req, resp);
            return;
        }
        if (uri.endsWith("/vi-voucher")) {
            showWallet(req, resp);
            return;
        }
        if (uri.endsWith("/ho-so")) {
            showCustomerProfile(req, resp);
            return;
        }
        if (uri.endsWith("/dang-nhap") || uri.endsWith("/dang-ky")) {
            if (uri.endsWith("/dang-ky")) {
                req.setAttribute("activeTab", "register");
            }
            req.getRequestDispatcher("/views/auth/customer_login.jsp").forward(req, resp);
            return;
        }
        if (uri.endsWith("/quen-mat-khau")) {
            req.getRequestDispatcher("/views/auth/customer_forgot_password.jsp").forward(req, resp);
            return;
        }
        if (uri.endsWith("/dat-lai-mat-khau")) {
            String email = ParamUtil.getString(req, "email");
            if (email != null && !email.isBlank()) {
                req.setAttribute("otpStep", true);
                req.setAttribute("prefillEmail", email.trim());
            }
            req.getRequestDispatcher("/views/auth/customer_forgot_password.jsp").forward(req, resp);
            return;
        }
        if (uri.endsWith("/kich-hoat-tai-khoan") || uri.endsWith("/kich-hoat")) {
            req.getRequestDispatcher("/views/auth/activate.jsp").forward(req, resp);
            return;
        }
        if (uri.endsWith("/dang-xuat")) {
            switchCartScopeOnAuthChange(req, resp, null);
            resp.sendRedirect(req.getContextPath() + "/trang-chu");
            return;
        }
        showMenu(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        ensureCartRestoredFromCookie(req);
        String uri = req.getRequestURI();
        if (uri.endsWith("/doi-voucher")) {
            redeemVoucher(req, resp);
        } else if (uri.endsWith("/kich-hoat")) {
            activateByPin(req, resp);
        } else if (uri.endsWith("/dang-nhap")) {
            customerLogin(req, resp);
        } else if (uri.endsWith("/dang-ky")) {
            customerRegister(req, resp);
        } else if (uri.endsWith("/ho-so")) {
            updateCustomerProfile(req, resp);
        } else if (uri.endsWith("/quen-mat-khau")) {
            handleCustomerForgotPassword(req, resp);
        } else if (uri.endsWith("/dat-lai-mat-khau")) {
            handleCustomerResetPassword(req, resp);
        } else if (uri.endsWith("/huy-don")) {
            cancelOwnOrder(req, resp);
        } else if (uri.endsWith("/dat-lai")) {
            reorderItems(req, resp);
        } else if (uri.endsWith("/thanh-toan")) {
            startQrPayment(req, resp);
        } else if (uri.endsWith("/thanh-toan-qr")) {
            cancelQrPayment(req, resp);
        } else if (uri.endsWith("/xac-nhan-qr")) {
            confirmQrPayment(req, resp);
        } else if (uri.endsWith("/danh-gia")) {
            submitRating(req, resp);
        } else if (uri.endsWith("/dat-mon")) {
            handleCartAction(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/menu");
        }
    }

    @SuppressWarnings("unchecked")
    private List<WebCartItem> getOrCreateCart(HttpSession session) {
        Object obj = session.getAttribute("clientCart");
        if (obj instanceof List) {
            return (List<WebCartItem>) obj;
        }
        List<WebCartItem> cart = new ArrayList<>();
        session.setAttribute("clientCart", cart);
        return cart;
    }

    private String normOpt(String s) {
        return s == null ? "" : s.trim();
    }

    private String buildCartSignature(ChiTietDonHang d, List<Topping> toppings) {
        List<Integer> tpIds = new ArrayList<>();
        if (toppings != null) {
            for (Topping tp : toppings) {
                if (tp != null && tp.getIdTopping() != null) {
                    tpIds.add(tp.getIdTopping());
                }
            }
        }
        java.util.Collections.sort(tpIds);
        StringBuilder tpSig = new StringBuilder();
        for (Integer id : tpIds) {
            if (tpSig.length() > 0) tpSig.append(',');
            tpSig.append(id);
        }
        return d.getIdKichCoSp()
                + "|" + normOpt(d.getMucDuong()).toLowerCase()
                + "|" + normOpt(d.getMucDa()).toLowerCase()
                + "|" + normOpt(d.getGhiChuPhaChe()).toLowerCase()
                + "|" + tpSig;
    }

    private void addOrMergeCartItem(List<WebCartItem> cart, ChiTietDonHang detail, List<Topping> toppings) {
        List<Topping> cleanToppings = new ArrayList<>();
        java.util.Set<Integer> seenTp = new java.util.TreeSet<>();
        if (toppings != null) {
            for (Topping tp : toppings) {
                if (tp != null && tp.getIdTopping() != null && seenTp.add(tp.getIdTopping())) {
                    cleanToppings.add(tp);
                }
            }
        }
        cleanToppings.sort(java.util.Comparator.comparingInt(Topping::getIdTopping));
        detail.setGhiChuPhaChe(detail.getGhiChuPhaChe() != null && !detail.getGhiChuPhaChe().isBlank()
                ? detail.getGhiChuPhaChe().trim() : null);

        String sig = buildCartSignature(detail, cleanToppings);
        for (WebCartItem existing : cart) {
            if (sig.equals(buildCartSignature(existing.getDetail(), existing.getToppings()))) {
                int oldQty = existing.getDetail().getSoLuong() != null ? existing.getDetail().getSoLuong() : 0;
                int addQty = detail.getSoLuong() != null ? detail.getSoLuong() : 1;
                existing.getDetail().setSoLuong(oldQty + addQty);
                return;
            }
        }
        cart.add(new WebCartItem(detail, cleanToppings));
    }

    private void consolidateCart(List<WebCartItem> cart) {
        if (cart == null || cart.size() <= 1) {
            return;
        }
        java.util.Map<String, WebCartItem> merged = new java.util.LinkedHashMap<>();
        for (WebCartItem item : cart) {
            if (item == null || item.getDetail() == null) continue;
            List<Topping> sortedTps = item.getToppings() != null ? new ArrayList<>(item.getToppings()) : new ArrayList<>();
            sortedTps.sort(java.util.Comparator.comparingInt(t -> t.getIdTopping() != null ? t.getIdTopping() : 0));
            String sig = buildCartSignature(item.getDetail(), sortedTps);
            WebCartItem prev = merged.get(sig);
            if (prev != null) {
                int q1 = prev.getDetail().getSoLuong() != null ? prev.getDetail().getSoLuong() : 0;
                int q2 = item.getDetail().getSoLuong() != null ? item.getDetail().getSoLuong() : 0;
                prev.getDetail().setSoLuong(q1 + q2);
            } else {
                merged.put(sig, new WebCartItem(item.getDetail(), sortedTps));
            }
        }
        cart.clear();
        cart.addAll(merged.values());
    }

    private long syncCartBadge(HttpSession session, List<WebCartItem> cart) {
        int totalQty = 0;
        long subtotal = 0L;
        if (cart != null) {
            for (WebCartItem item : cart) {
                ChiTietDonHang d = item.getDetail();
                if (d == null) continue;
                int q = d.getSoLuong() != null ? d.getSoLuong() : 0;
                long unit = (d.getDonGiaChot() != null ? d.getDonGiaChot() : 0L)
                        + (d.getTongTienTopping() != null ? d.getTongTienTopping() : 0L);
                totalQty += q;
                subtotal += (long) q * unit;
            }
        }
        session.setAttribute("cartTotalItems", totalQty);
        session.setAttribute("cartSubtotalSession", subtotal);
        session.setAttribute("clientCartSerialized", serializeCartPayload(cart));
        session.setAttribute("clientCartScopeKey", getCartScopeKey(session));
        return subtotal;
    }

    private String encodeB64(String s) {
        return Base64.getUrlEncoder().withoutPadding().encodeToString((s != null ? s : "").getBytes(StandardCharsets.UTF_8));
    }

    private String decodeB64(String s) {
        if (s == null || s.isEmpty()) return "";
        try {
            return new String(Base64.getUrlDecoder().decode(s), StandardCharsets.UTF_8);
        } catch (Exception e) {
            return "";
        }
    }

    private String getCartScopeKey(HttpSession session) {
        if (session != null && session.getAttribute("customer") instanceof KhachHang) {
            KhachHang kh = (KhachHang) session.getAttribute("customer");
            if (kh.getIdKhachHang() != null) {
                return "KH_" + kh.getIdKhachHang();
            }
        }
        return "GUEST";
    }

    private String getScopedCookieName(String scopeKey) {
        return CART_COOKIE_NAME + "_" + (scopeKey != null ? scopeKey : "GUEST");
    }

    private String serializeCartPayload(List<WebCartItem> cart) {
        StringBuilder sb = new StringBuilder();
        if (cart != null) {
            for (WebCartItem item : cart) {
                ChiTietDonHang d = item.getDetail();
                if (d == null || d.getIdKichCoSp() == null) continue;
                if (sb.length() > 0) sb.append(';');
                StringBuilder tpIds = new StringBuilder();
                if (item.getToppings() != null) {
                    for (Topping tp : item.getToppings()) {
                        if (tp != null && tp.getIdTopping() != null) {
                            if (tpIds.length() > 0) tpIds.append(',');
                            tpIds.append(tp.getIdTopping());
                        }
                    }
                }
                sb.append(d.getIdKichCoSp())
                        .append('~').append(d.getSoLuong() != null ? d.getSoLuong() : 1)
                        .append('~').append(encodeB64(normOpt(d.getMucDuong())))
                        .append('~').append(encodeB64(normOpt(d.getMucDa())))
                        .append('~').append(encodeB64(normOpt(d.getGhiChuPhaChe())))
                        .append('~').append(tpIds);
            }
        }
        return sb.toString();
    }

    private void populateCartFromPayload(String rawPayload, List<WebCartItem> targetCart) {
        if (rawPayload == null || rawPayload.isBlank()) {
            return;
        }
        for (String entry : rawPayload.split(";")) {
            if (entry.isBlank()) continue;
            String[] parts = entry.split("~", -1);
            if (parts.length < 6) continue;
            try {
                int sizeId = Integer.parseInt(parts[0]);
                int qty = Math.max(1, Integer.parseInt(parts[1]));
                String sugar = decodeB64(parts[2]);
                String ice = decodeB64(parts[3]);
                String note = decodeB64(parts[4]);
                KichCoSanPham kc = kichCoDAO.findById(sizeId);
                SanPham sp = kc != null ? sanPhamDAO.findById(kc.getIdSanPham()) : null;
                if (kc == null || sp == null || !"AVAILABLE".equals(kc.getTrangThai()) || !"AVAILABLE".equals(sp.getTrangThai())) {
                    continue;
                }
                List<Topping> tps = new ArrayList<>();
                long totalTp = 0L;
                if (!parts[5].isBlank()) {
                    for (String tidStr : parts[5].split(",")) {
                        if (tidStr.isBlank()) continue;
                        Topping tp = toppingDAO.findById(Integer.parseInt(tidStr.trim()));
                        if (tp != null && "AVAILABLE".equals(tp.getTrangThai())) {
                            tps.add(tp);
                            totalTp += tp.getGiaTopping();
                        }
                    }
                }
                ChiTietDonHang detail = ChiTietDonHang.builder()
                        .idKichCoSp(sizeId)
                        .soLuong(qty)
                        .donGiaChot(kc.getGiaBan())
                        .tongTienTopping(totalTp)
                        .mucDuong(sugar.isBlank() ? "100%" : sugar)
                        .mucDa(ice.isBlank() ? "100%" : ice)
                        .ghiChuPhaChe(note.isBlank() ? null : note)
                        .build();
                addOrMergeCartItem(targetCart, detail, tps);
            } catch (Exception ignored) {
            }
        }
    }

    private String readSavedPayloadForScope(HttpServletRequest req, String scopeKey) {
        String cookieName = getScopedCookieName(scopeKey);
        Cookie[] cookies = req.getCookies();
        if (cookies != null) {
            for (Cookie c : cookies) {
                if (cookieName.equals(c.getName())) {
                    String decoded = decodeB64(c.getValue());
                    if (decoded != null && !decoded.isBlank()) {
                        return decoded;
                    }
                }
            }
        }
        if (!"GUEST".equals(scopeKey)) {
            return ACCOUNT_CART_STORE.get(scopeKey);
        }
        return null;
    }

    private void writeCartCookieForScope(HttpServletRequest req, HttpServletResponse resp, String scopeKey, List<WebCartItem> cart) {
        String rawPayload = serializeCartPayload(cart);
        if (!"GUEST".equals(scopeKey)) {
            if (!rawPayload.isEmpty()) {
                ACCOUNT_CART_STORE.put(scopeKey, rawPayload);
            } else {
                ACCOUNT_CART_STORE.remove(scopeKey);
            }
        }
        String encoded = encodeB64(rawPayload);
        Cookie ck = new Cookie(getScopedCookieName(scopeKey), encoded);
        String ctxPath = req.getContextPath();
        ck.setPath(ctxPath != null && !ctxPath.isEmpty() ? ctxPath : "/");
        ck.setHttpOnly(true);
        ck.setMaxAge(encoded.isEmpty() ? 0 : 7 * 24 * 60 * 60);
        resp.addCookie(ck);
        if ("GUEST".equals(scopeKey) && encoded.isEmpty()) {
            Cookie legacy = new Cookie(CART_COOKIE_NAME, "");
            legacy.setPath(ctxPath != null && !ctxPath.isEmpty() ? ctxPath : "/");
            legacy.setHttpOnly(true);
            legacy.setMaxAge(0);
            resp.addCookie(legacy);
        }
    }

    private void writeCartCookie(HttpServletRequest req, HttpServletResponse resp, List<WebCartItem> cart) {
        HttpSession session = req.getSession(true);
        String scopeKey = getCartScopeKey(session);
        session.setAttribute("activeCartScope", scopeKey);
        writeCartCookieForScope(req, resp, scopeKey, cart);
    }

    private void ensureCartRestoredFromCookie(HttpServletRequest req) {
        HttpSession session = req.getSession(true);
        String currentScope = getCartScopeKey(session);
        String activeScope = (String) session.getAttribute("activeCartScope");
        List<WebCartItem> cart = getOrCreateCart(session);
        if (currentScope.equals(activeScope)
                && (!cart.isEmpty() || Boolean.TRUE.equals(session.getAttribute("cartCookieSynced")))) {
            return;
        }
        cart.clear();
        session.setAttribute("activeCartScope", currentScope);
        session.setAttribute("cartCookieSynced", Boolean.TRUE);
        String rawCookie = readSavedPayloadForScope(req, currentScope);
        if (rawCookie != null && !rawCookie.isBlank()) {
            populateCartFromPayload(rawCookie, cart);
            consolidateCart(cart);
        }
        syncCartBadge(session, cart);
    }

    private void switchCartScopeOnAuthChange(HttpServletRequest req, HttpServletResponse resp, KhachHang newCustomer) {
        HttpSession session = req.getSession(true);
        String prevScope = (String) session.getAttribute("activeCartScope");
        if (prevScope == null || prevScope.isBlank()) {
            prevScope = getCartScopeKey(session);
        }
        List<WebCartItem> currentCart = getOrCreateCart(session);
        writeCartCookieForScope(req, resp, prevScope, currentCart);

        session.removeAttribute("checkoutItems");
        session.removeAttribute("checkoutSelectedSignatures");
        session.removeAttribute("checkoutMode");
        session.removeAttribute("pendingQrCheckout");
        session.removeAttribute("lastWebOrder");

        if (newCustomer == null) {
            session.removeAttribute("customer");
            session.removeAttribute("clientPhone");
            List<WebCartItem> emptyGuest = new ArrayList<>();
            session.setAttribute("clientCart", emptyGuest);
            session.setAttribute("activeCartScope", "GUEST");
            session.setAttribute("cartCookieSynced", Boolean.TRUE);
            session.setAttribute("cartExplicitlyCleared", Boolean.TRUE);
            writeCartCookieForScope(req, resp, "GUEST", emptyGuest);
            syncCartBadge(session, emptyGuest);
            return;
        }

        List<WebCartItem> guestItemsToMerge = new ArrayList<>();
        if ("GUEST".equals(prevScope) && !currentCart.isEmpty()) {
            for (WebCartItem item : currentCart) {
                guestItemsToMerge.add(copyCartItem(item));
            }
        }

        session.setAttribute("customer", newCustomer);
        session.setAttribute("clientPhone", newCustomer.getSoDienThoai());
        String nextScope = newCustomer.getIdKhachHang() != null
                ? ("KH_" + newCustomer.getIdKhachHang()) : "GUEST";

        List<WebCartItem> accountCart = new ArrayList<>();
        String savedPayload = readSavedPayloadForScope(req, nextScope);
        populateCartFromPayload(savedPayload, accountCart);
        if (!guestItemsToMerge.isEmpty()) {
            for (WebCartItem gItem : guestItemsToMerge) {
                addOrMergeCartItem(accountCart, gItem.getDetail(), gItem.getToppings());
            }
            writeCartCookieForScope(req, resp, "GUEST", new ArrayList<>());
        }
        consolidateCart(accountCart);
        session.setAttribute("clientCart", accountCart);
        session.setAttribute("activeCartScope", nextScope);
        session.setAttribute("cartCookieSynced", Boolean.TRUE);
        syncCartBadge(session, accountCart);
        writeCartCookieForScope(req, resp, nextScope, accountCart);
    }

    private WebCartItem copyCartItem(WebCartItem src) {
        ChiTietDonHang sd = src.getDetail();
        ChiTietDonHang copyDetail = ChiTietDonHang.builder()
                .idKichCoSp(sd.getIdKichCoSp())
                .soLuong(sd.getSoLuong())
                .donGiaChot(sd.getDonGiaChot())
                .tongTienTopping(sd.getTongTienTopping())
                .mucDuong(sd.getMucDuong())
                .mucDa(sd.getMucDa())
                .ghiChuPhaChe(sd.getGhiChuPhaChe())
                .build();
        List<Topping> copyTps = src.getToppings() != null ? new ArrayList<>(src.getToppings()) : new ArrayList<>();
        return new WebCartItem(copyDetail, copyTps);
    }

    private void populateSharedProductMaps(HttpServletRequest req) {
        Map<Integer, String> drinkNameMap = new HashMap<>();
        Map<Integer, String> drinkImageMap = new HashMap<>();
        for (SanPham sp : sanPhamDAO.findAll()) {
            drinkNameMap.put(sp.getIdSanPham(), sp.getTenSanPham());
            drinkImageMap.put(sp.getIdSanPham(), sp.getHinhAnh());
        }
        Map<Integer, List<KichCoSanPham>> sizeMap = new HashMap<>();
        Map<Integer, KichCoSanPham> sizeDetailMap = new HashMap<>();
        for (KichCoSanPham kc : kichCoDAO.findAll()) {
            sizeDetailMap.put(kc.getIdKichCoSp(), kc);
            if ("AVAILABLE".equals(kc.getTrangThai())) {
                sizeMap.computeIfAbsent(kc.getIdSanPham(), k -> new ArrayList<>()).add(kc);
            }
        }
        List<Topping> availableToppings = new ArrayList<>();
        Map<Integer, String> toppingNameMap = new HashMap<>();
        for (Topping tp : toppingDAO.findAll()) {
            toppingNameMap.put(tp.getIdTopping(), tp.getTenTopping());
            if ("AVAILABLE".equals(tp.getTrangThai())) {
                availableToppings.add(tp);
            }
        }
        req.setAttribute("drinkNameMap", drinkNameMap);
        req.setAttribute("drinkImageMap", drinkImageMap);
        req.setAttribute("sizeMap", sizeMap);
        req.setAttribute("sizeDetailMap", sizeDetailMap);
        req.setAttribute("availableToppings", availableToppings);
        req.setAttribute("toppingNameMap", toppingNameMap);
    }

    private void showMenu(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int catFilter = ParamUtil.getInt(req, "categoryId");
        String keyword = ParamUtil.getString(req, "keyword");
        if (keyword == null || keyword.isBlank()) {
            keyword = ParamUtil.getString(req, "q");
        }
        String filter = ParamUtil.getString(req, "filter");
        String sort = ParamUtil.getString(req, "sort");
        int page = Math.max(1, ParamUtil.getInt(req, "page"));

        List<DanhMuc> categories = danhMucDAO.findBySql(
                "SELECT * FROM dbo.DANH_MUC WHERE trang_thai = 'ACTIVE' ORDER BY thu_tu_hien_thi ASC");
        populateSharedProductMaps(req);
        @SuppressWarnings("unchecked")
        Map<Integer, List<KichCoSanPham>> sMap = (Map<Integer, List<KichCoSanPham>>) req.getAttribute("sizeMap");

        String kwLower = keyword != null ? keyword.trim().toLowerCase() : "";
        List<SanPham> filteredDrinks = new ArrayList<>();
        for (SanPham sp : sanPhamDAO.findAll()) {
            if (!"AVAILABLE".equals(sp.getTrangThai())) {
                continue;
            }
            List<KichCoSanPham> availSizes = sMap != null ? sMap.get(sp.getIdSanPham()) : null;
            if (availSizes == null || availSizes.isEmpty()) {
                continue;
            }
            if (catFilter > 0 && !Integer.valueOf(catFilter).equals(sp.getIdDanhMuc())) {
                continue;
            }
            if ("hot".equalsIgnoreCase(filter) && !Boolean.TRUE.equals(sp.getLaMonBanChay())) {
                continue;
            }
            if ("new".equalsIgnoreCase(filter) && !Boolean.TRUE.equals(sp.getLaMonMoi())) {
                continue;
            }
            if (!kwLower.isEmpty()) {
                boolean matchName = sp.getTenSanPham() != null && sp.getTenSanPham().toLowerCase().contains(kwLower);
                boolean matchCode = sp.getMaSanPham() != null && sp.getMaSanPham().toLowerCase().contains(kwLower);
                if (!matchName && !matchCode) {
                    continue;
                }
            }
            filteredDrinks.add(sp);
        }

        if ("price_asc".equalsIgnoreCase(sort) || "price_desc".equalsIgnoreCase(sort)) {
            java.util.Comparator<SanPham> cmp = java.util.Comparator.comparingLong(sp -> {
                List<KichCoSanPham> list = sMap != null ? sMap.get(sp.getIdSanPham()) : null;
                return (list != null && !list.isEmpty() && list.get(0).getGiaBan() != null)
                        ? list.get(0).getGiaBan() : Long.MAX_VALUE;
            });
            if ("price_desc".equalsIgnoreCase(sort)) {
                cmp = cmp.reversed();
            }
            filteredDrinks.sort(cmp);
        } else if ("newest".equalsIgnoreCase(sort)) {
            filteredDrinks.sort(java.util.Comparator
                    .comparing((SanPham sp) -> Boolean.TRUE.equals(sp.getLaMonMoi())).reversed()
                    .thenComparing(SanPham::getIdSanPham, java.util.Comparator.reverseOrder()));
        } else if ("best_seller".equalsIgnoreCase(sort)) {
            filteredDrinks.sort(java.util.Comparator
                    .comparing((SanPham sp) -> Boolean.TRUE.equals(sp.getLaMonBanChay())).reversed()
                    .thenComparingInt(SanPham::getIdSanPham));
        } else {
            filteredDrinks.sort(java.util.Comparator
                    .comparing((SanPham sp) -> Boolean.TRUE.equals(sp.getLaMonBanChay())).reversed()
                    .thenComparing(java.util.Comparator.comparing((SanPham sp) -> Boolean.TRUE.equals(sp.getLaMonMoi())).reversed())
                    .thenComparingInt(SanPham::getIdSanPham));
        }

        int totalItems = filteredDrinks.size();
        int totalPages = Math.max(1, (int) Math.ceil((double) totalItems / MENU_PAGE_SIZE));
        if (page > totalPages) {
            page = totalPages;
        }
        int from = Math.min(totalItems, (page - 1) * MENU_PAGE_SIZE);
        int to = Math.min(totalItems, from + MENU_PAGE_SIZE);
        List<SanPham> menuDrinks = new ArrayList<>(filteredDrinks.subList(from, to));

        String selectedCategoryName = null;
        if (catFilter > 0) {
            for (DanhMuc dm : categories) {
                if (Integer.valueOf(catFilter).equals(dm.getIdDanhMuc())) {
                    selectedCategoryName = dm.getTenDanhMuc();
                    break;
                }
            }
        }

        HttpSession session = req.getSession();
        List<WebCartItem> cart = getOrCreateCart(session);
        consolidateCart(cart);
        long cartSubtotal = syncCartBadge(session, cart);

        Object lastObj = session.getAttribute("lastWebOrder");
        if (lastObj instanceof DonHang) {
            DonHang refreshed = donHangDAO.findById(((DonHang) lastObj).getIdDonHang());
            if (refreshed != null) {
                session.setAttribute("lastWebOrder", refreshed);
            }
        }

        req.setAttribute("categories", categories);
        req.setAttribute("menuDrinks", menuDrinks);
        req.setAttribute("cartSubtotal", cartSubtotal);
        req.setAttribute("categoryId", catFilter);
        req.setAttribute("selectedCategoryName", selectedCategoryName);
        req.setAttribute("keyword", keyword);
        req.setAttribute("currentFilter", filter);
        req.setAttribute("currentSort", sort);
        req.setAttribute("currentPage", page);
        req.setAttribute("totalPages", totalPages);
        req.setAttribute("totalItems", totalItems);
        req.setAttribute("displayFrom", totalItems == 0 ? 0 : from + 1);
        req.setAttribute("displayTo", to);
        req.getRequestDispatcher("/views/client/order-online.jsp").forward(req, resp);
    }

    private void showProductDetail(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int id = ParamUtil.getInt(req, "id");
        SanPham drink = id > 0 ? sanPhamDAO.findById(id) : null;
        if (drink == null || "DISCONTINUED".equals(drink.getTrangThai())) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/menu");
            return;
        }
        DanhMuc category = drink.getIdDanhMuc() != null ? danhMucDAO.findById(drink.getIdDanhMuc()) : null;
        List<KichCoSanPham> sizes = new ArrayList<>();
        for (KichCoSanPham kc : kichCoDAO.findBySanPham(drink.getIdSanPham())) {
            if ("AVAILABLE".equals(kc.getTrangThai())) {
                sizes.add(kc);
            }
        }
        List<SanPham> relatedDrinks = new ArrayList<>();
        for (SanPham sp : sanPhamDAO.findByDanhMuc(drink.getIdDanhMuc())) {
            if ("AVAILABLE".equals(sp.getTrangThai()) && !sp.getIdSanPham().equals(drink.getIdSanPham())) {
                relatedDrinks.add(sp);
                if (relatedDrinks.size() >= 4) break;
            }
        }

        populateSharedProductMaps(req);
        HttpSession session = req.getSession();
        List<WebCartItem> cart = getOrCreateCart(session);
        consolidateCart(cart);
        long cartSubtotal = syncCartBadge(session, cart);

        req.setAttribute("drink", drink);
        req.setAttribute("category", category);
        req.setAttribute("sizes", sizes);
        req.setAttribute("relatedDrinks", relatedDrinks);
        req.setAttribute("cartSubtotal", cartSubtotal);
        req.getRequestDispatcher("/views/client/product-detail.jsp").forward(req, resp);
    }

    private void showCartPage(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        List<WebCartItem> cart = getOrCreateCart(session);
        consolidateCart(cart);
        long cartSubtotal = syncCartBadge(session, cart);

        populateSharedProductMaps(req);

        KhachHang loggedCust = session.getAttribute("customer") instanceof KhachHang
                ? (KhachHang) session.getAttribute("customer") : null;
        if (loggedCust != null) {
            KhachHang freshCust = khachHangDAO.findById(loggedCust.getIdKhachHang());
            if (freshCust != null) {
                session.setAttribute("customer", freshCust);
                session.setAttribute("clientPhone", freshCust.getSoDienThoai());
                req.setAttribute("unusedWallet", viDAO.findBySql(
                        "SELECT * FROM dbo.VI_VOUCHER_KHACH_HANG WHERE id_khach_hang = ? AND trang_thai = 'UNUSED'",
                        freshCust.getIdKhachHang()));
            }
        }

        List<KhuyenMai> allKm = khuyenMaiDAO.findAll();
        Map<Integer, KhuyenMai> voucherMap = new HashMap<>();
        List<KhuyenMai> activeVouchers = new ArrayList<>();
        java.sql.Timestamp now = new java.sql.Timestamp(System.currentTimeMillis());
        for (KhuyenMai km : allKm) {
            voucherMap.put(km.getIdKhuyenMai(), km);
            boolean active = "ACTIVE".equals(km.getTrangThai());
            boolean webAllowed = !"POS".equalsIgnoreCase(km.getPhamViApDung());
            boolean inTime = (km.getNgayBatDau() == null || !now.before(km.getNgayBatDau()))
                    && (km.getNgayKetThuc() == null || !now.after(km.getNgayKetThuc()));
            int used = km.getSoLuotDaDung() != null ? km.getSoLuotDaDung() : 0;
            boolean hasQuota = km.getTongLuotPhatHanh() == null || used < km.getTongLuotPhatHanh();
            if (active && webAllowed && inTime && hasQuota) {
                activeVouchers.add(km);
            }
        }

        req.setAttribute("voucherMap", voucherMap);
        req.setAttribute("activeVouchers", activeVouchers);
        req.setAttribute("cartSubtotal", cartSubtotal);
        req.getRequestDispatcher("/views/client/cart.jsp").forward(req, resp);
    }

    private void showOrderStatusPage(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        List<WebCartItem> cart = getOrCreateCart(session);
        syncCartBadge(session, cart);
        populateSharedProductMaps(req);

        String statusFilter = ParamUtil.getString(req, "status");
        if (statusFilter == null || statusFilter.isBlank()) {
            statusFilter = "ALL";
        }

        java.util.LinkedHashMap<Long, DonHang> orderPool = new java.util.LinkedHashMap<>();
        Object lastObj = session.getAttribute("lastWebOrder");
        if (lastObj instanceof DonHang) {
            DonHang refreshed = donHangDAO.findById(((DonHang) lastObj).getIdDonHang());
            if (refreshed != null) {
                session.setAttribute("lastWebOrder", refreshed);
                orderPool.put(refreshed.getIdDonHang(), refreshed);
            }
        }
        if (session.getAttribute("customer") instanceof KhachHang) {
            KhachHang logged = (KhachHang) session.getAttribute("customer");
            KhachHang freshCust = khachHangDAO.findById(logged.getIdKhachHang());
            if (freshCust != null) {
                session.setAttribute("customer", freshCust);
                for (DonHang dh : donHangDAO.findByCustomerId(freshCust.getIdKhachHang())) {
                    orderPool.putIfAbsent(dh.getIdDonHang(), dh);
                }
            }
        }

        List<DonHang> allOrders = new ArrayList<>(orderPool.values());
        allOrders.sort((a, b) -> {
            long t1 = a.getNgayTao() != null ? a.getNgayTao().getTime() : 0L;
            long t2 = b.getNgayTao() != null ? b.getNgayTao().getTime() : 0L;
            int cmp = Long.compare(t2, t1);
            return cmp != 0 ? cmp : Long.compare(
                    b.getIdDonHang() != null ? b.getIdDonHang() : 0L,
                    a.getIdDonHang() != null ? a.getIdDonHang() : 0L);
        });

        int cntAll = allOrders.size(), cntPending = 0, cntPreparing = 0, cntReady = 0, cntCompleted = 0, cntCancelled = 0;
        List<DonHang> filteredOrders = new ArrayList<>();
        for (DonHang dh : allOrders) {
            String st = dh.getTrangThaiDon();
            if (DonHangDAO.STATUS_PENDING.equals(st)) cntPending++;
            else if (DonHangDAO.STATUS_WAITING.equals(st)) cntPreparing++;
            else if (DonHangDAO.STATUS_READY.equals(st)) cntReady++;
            else if (DonHangDAO.STATUS_FINISH.equals(st)) cntCompleted++;
            else if (DonHangDAO.STATUS_CANCEL.equals(st)) cntCancelled++;

            if ("ALL".equals(statusFilter) || statusFilter.equals(st)) {
                filteredOrders.add(dh);
            }
        }

        long selectedId = ParamUtil.getLong(req, "id");
        DonHang selectedOrder = null;
        if (selectedId > 0) {
            DonHang cand = donHangDAO.findById(selectedId);
            if (cand != null && isAuthorizedOrderOwner(req, cand)) {
                selectedOrder = cand;
            }
        }
        if (selectedOrder == null && !filteredOrders.isEmpty()) {
            selectedOrder = filteredOrders.get(0);
        } else if (selectedOrder == null && !allOrders.isEmpty()) {
            selectedOrder = allOrders.get(0);
        }

        if (selectedOrder != null) {
            List<ChiTietDonHang> lines = ctDAO.findByDonHang(selectedOrder.getIdDonHang());
            Map<Long, List<ChiTietTopping>> ctToppingMap = new HashMap<>();
            for (ChiTietDonHang line : lines) {
                ctToppingMap.put(line.getIdCtDonHang(), ctToppingDAO.findByCtDonHang(line.getIdCtDonHang()));
            }
            req.setAttribute("selectedOrder", selectedOrder);
            req.setAttribute("orderDetails", lines);
            req.setAttribute("ctToppingMap", ctToppingMap);
            if ("UNPAID".equals(selectedOrder.getTrangThaiTt()) && !"CANCELLED".equals(selectedOrder.getTrangThaiDon())) {
                long payAmt = selectedOrder.getTongThanhToan() != null ? selectedOrder.getTongThanhToan() : 0L;
                SePayUtil.BankAccountInfo bank = SePayUtil.resolveBankAccount();
                String qrUrl = SePayUtil.buildQrImageUrl(payAmt, selectedOrder.getMaDonHang());
                req.setAttribute("sepayBank", bank);
                req.setAttribute("qrImageUrl", qrUrl);
                req.setAttribute("sepayConfigured", !qrUrl.isEmpty());
            }
        }

        req.setAttribute("orders", filteredOrders);
        req.setAttribute("statusFilter", statusFilter);
        req.setAttribute("cntAll", cntAll);
        req.setAttribute("cntPending", cntPending);
        req.setAttribute("cntPreparing", cntPreparing);
        req.setAttribute("cntReady", cntReady);
        req.setAttribute("cntCompleted", cntCompleted);
        req.setAttribute("cntCancelled", cntCancelled);
        req.getRequestDispatcher("/views/client/order-status.jsp").forward(req, resp);
    }

    private void handleCartAction(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession();
        List<WebCartItem> cart = getOrCreateCart(session);
        String action = ParamUtil.getString(req, "action");

        if ("restore_local".equals(action)) {
            String payload = ParamUtil.getString(req, "payload");
            int restored = 0;
            if (cart.isEmpty() && payload != null && !payload.isBlank()
                    && !Boolean.TRUE.equals(session.getAttribute("cartExplicitlyCleared"))) {
                populateCartFromPayload(payload, cart);
                consolidateCart(cart);
                if (!cart.isEmpty()) {
                    session.removeAttribute("cartExplicitlyCleared");
                }
                syncCartBadge(session, cart);
                writeCartCookie(req, resp, cart);
                restored = cart.size();
            }
            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write("{\"restored\":" + restored + "}");
            return;
        }

        if ("add".equals(action)) {
            int sizeId = ParamUtil.getInt(req, "idKichCoSp");
            int qty = Math.max(1, ParamUtil.getInt(req, "soLuong"));
            String sugar = ParamUtil.getString(req, "mucDuong");
            String ice = ParamUtil.getString(req, "mucDa");
            String note = ParamUtil.getString(req, "ghiChuPhaChe");
            String[] toppingIds = req.getParameterValues("toppingIds");
            String returnTo = ParamUtil.getString(req, "returnTo");
            String buyNow = ParamUtil.getString(req, "buyNow");

            KichCoSanPham kc = sizeId > 0 ? kichCoDAO.findById(sizeId) : null;
            SanPham sp = kc != null ? sanPhamDAO.findById(kc.getIdSanPham()) : null;
            if (kc == null || sp == null || !"AVAILABLE".equals(kc.getTrangThai()) || !"AVAILABLE".equals(sp.getTrangThai())) {
                if ("detail".equals(returnTo) && sp != null) {
                    resp.sendRedirect(req.getContextPath() + "/khach-hang/san-pham?id=" + sp.getIdSanPham() + "&msg=out_of_stock");
                } else if ("cart".equals(returnTo)) {
                    resp.sendRedirect(req.getContextPath() + "/khach-hang/gio-hang?msg=out_of_stock");
                } else {
                    resp.sendRedirect(req.getContextPath() + "/khach-hang/menu?msg=out_of_stock");
                }
                return;
            }
            {
                boolean allowSugarIce = !Boolean.FALSE.equals(sp.getChoPhepDuongDa());
                boolean allowTopping = !Boolean.FALSE.equals(sp.getChoPhepTopping());
                String effectiveSugar = allowSugarIce ? (sugar != null && !sugar.isBlank() ? sugar.trim() : "100%") : "Không áp dụng";
                String effectiveIce = allowSugarIce ? (ice != null && !ice.isBlank() ? ice.trim() : "100%") : "Không áp dụng";

                List<Topping> selectedToppings = new ArrayList<>();
                java.util.Set<Integer> seenTp = new java.util.TreeSet<>();
                long totalTp = 0L;
                if (allowTopping && toppingIds != null) {
                    for (String tidStr : toppingIds) {
                        try {
                            int tid = Integer.parseInt(tidStr.trim());
                            if (!seenTp.add(tid)) continue;
                            Topping tp = toppingDAO.findById(tid);
                            if (tp != null && "AVAILABLE".equals(tp.getTrangThai())) {
                                selectedToppings.add(tp);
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
                        .ghiChuPhaChe(note != null && !note.isBlank() ? note.trim() : null)
                        .build();

                // Luong MUA NGAY doc lap: khong luu qua Gio hang, chuyen thang sang Trang Thanh toan (/khach-hang/thanh-toan)
                if ("1".equals(buyNow)) {
                    List<WebCartItem> buyNowItems = new ArrayList<>();
                    addOrMergeCartItem(buyNowItems, detail, selectedToppings);
                    session.setAttribute("checkoutItems", buyNowItems);
                    session.setAttribute("checkoutMode", "BUY_NOW");
                    session.removeAttribute("checkoutSelectedSignatures");
                    session.removeAttribute("pendingQrCheckout");
                    resp.sendRedirect(req.getContextPath() + "/khach-hang/thanh-toan");
                    return;
                }

                addOrMergeCartItem(cart, detail, selectedToppings);
                session.removeAttribute("cartExplicitlyCleared");
                syncCartBadge(session, cart);
                writeCartCookie(req, resp, cart);
            }
            if ("cart".equals(returnTo)) {
                resp.sendRedirect(req.getContextPath() + "/khach-hang/gio-hang?msg=added");
            } else if ("detail".equals(returnTo) && sp != null) {
                resp.sendRedirect(req.getContextPath() + "/khach-hang/san-pham?id=" + sp.getIdSanPham() + "&msg=added");
            } else {
                resp.sendRedirect(req.getContextPath() + "/khach-hang/menu?msg=added");
            }
            return;
        }

        if ("update-qty".equals(action)) {
            int index = ParamUtil.getInt(req, "index");
            int qty = ParamUtil.getInt(req, "soLuong");
            if (index >= 0 && index < cart.size()) {
                if (qty <= 0) {
                    cart.remove(index);
                } else {
                    cart.get(index).getDetail().setSoLuong(qty);
                }
                if (cart.isEmpty()) {
                    session.setAttribute("cartExplicitlyCleared", Boolean.TRUE);
                } else {
                    session.removeAttribute("cartExplicitlyCleared");
                }
                syncCartBadge(session, cart);
                writeCartCookie(req, resp, cart);
            }
            resp.sendRedirect(req.getContextPath() + "/khach-hang/gio-hang?msg=qty_updated");
            return;
        }

        if ("remove".equals(action)) {
            int index = ParamUtil.getInt(req, "index");
            if (index >= 0 && index < cart.size()) {
                cart.remove(index);
                if (cart.isEmpty()) {
                    session.setAttribute("cartExplicitlyCleared", Boolean.TRUE);
                }
                syncCartBadge(session, cart);
                writeCartCookie(req, resp, cart);
            }
            String dest = "menu".equals(ParamUtil.getString(req, "returnTo")) ? "/khach-hang/menu" : "/khach-hang/gio-hang";
            resp.sendRedirect(req.getContextPath() + dest);
            return;
        }

        if ("clear".equals(action)) {
            cart.clear();
            session.setAttribute("cartExplicitlyCleared", Boolean.TRUE);
            syncCartBadge(session, cart);
            writeCartCookie(req, resp, cart);
            String dest = "menu".equals(ParamUtil.getString(req, "returnTo")) ? "/khach-hang/menu" : "/khach-hang/gio-hang";
            resp.sendRedirect(req.getContextPath() + dest);
            return;
        }

        if ("prepare-checkout".equals(action)) {
            String[] selectedIndices = req.getParameterValues("selectedIndices");
            List<WebCartItem> selectedItems = new ArrayList<>();
            java.util.Set<String> selectedSigs = new java.util.HashSet<>();
            java.util.Set<Integer> seenIdx = new java.util.HashSet<>();
            if (selectedIndices != null) {
                for (String idxStr : selectedIndices) {
                    try {
                        int idx = Integer.parseInt(idxStr.trim());
                        if (idx >= 0 && idx < cart.size() && seenIdx.add(idx)) {
                            WebCartItem item = cart.get(idx);
                            selectedItems.add(copyCartItem(item));
                            selectedSigs.add(buildCartSignature(item.getDetail(), item.getToppings()));
                        }
                    } catch (Exception ignored) {
                    }
                }
            }
            if (selectedItems.isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/khach-hang/gio-hang?msg=no_selection");
                return;
            }
            session.setAttribute("checkoutItems", selectedItems);
            session.setAttribute("checkoutSelectedSignatures", selectedSigs);
            session.setAttribute("checkoutMode", "FROM_CART");
            session.removeAttribute("pendingQrCheckout");
            resp.sendRedirect(req.getContextPath() + "/khach-hang/thanh-toan");
            return;
        }

        if ("checkout".equals(action)) {
            if (cart.isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/khach-hang/gio-hang?msg=empty");
                return;
            }
            List<WebCartItem> allItems = new ArrayList<>();
            java.util.Set<String> allSigs = new java.util.HashSet<>();
            for (WebCartItem item : cart) {
                allItems.add(copyCartItem(item));
                allSigs.add(buildCartSignature(item.getDetail(), item.getToppings()));
            }
            session.setAttribute("checkoutItems", allItems);
            session.setAttribute("checkoutSelectedSignatures", allSigs);
            session.setAttribute("checkoutMode", "FROM_CART");
            startQrPayment(req, resp);
            return;
        }
    }

    @SuppressWarnings("unchecked")
    private List<WebCartItem> getCheckoutItems(HttpSession session) {
        Object obj = session != null ? session.getAttribute("checkoutItems") : null;
        return (obj instanceof List) ? (List<WebCartItem>) obj : new ArrayList<>();
    }

    private void showCheckoutPage(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        List<WebCartItem> checkoutItems = getCheckoutItems(session);
        if (checkoutItems.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/gio-hang?msg=no_selection");
            return;
        }
        populateSharedProductMaps(req);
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
        java.sql.Timestamp now = new java.sql.Timestamp(System.currentTimeMillis());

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
                    || (freshCust != null && tierRank(freshCust.getHangThanhVien()) >= tierRank(km.getHangToiThieu()));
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

    private void startQrPayment(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession();
        List<WebCartItem> checkoutItems = getCheckoutItems(session);
        if (checkoutItems.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/gio-hang?msg=empty");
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
        if (phone != null && !phone.isBlank() && !phone.trim().matches("^0\\d{9}$")) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/thanh-toan?msg=invalid_phone");
            return;
        }
        method = "QR_TRANSFER";

        KhachHang sessionCust = (session.getAttribute("customer") instanceof KhachHang)
                ? khachHangDAO.findById(((KhachHang) session.getAttribute("customer")).getIdKhachHang())
                : null;
        boolean allowPointRedeem = sessionCust != null;
        KhachHang kh = sessionCust;
        if (kh == null && phone != null && !phone.isBlank()) {
            kh = khachHangDAO.findBySoDienThoai(phone.trim());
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
                            || tierRank(sessionCust.getHangThanhVien()) >= tierRank(km.getHangToiThieu())));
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
            long remain = Math.max(0L, subtotal - voucherDiscount);
            usedPts = (int) Math.min(Math.min(reqPoints, avail), remain / 1000L);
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

    private void showQrPaymentPage(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        Object pObj = session.getAttribute("pendingQrCheckout");
        List<WebCartItem> checkoutItems = getCheckoutItems(session);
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
        populateSharedProductMaps(req);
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

    @SuppressWarnings("unchecked")
    private void cancelQrPayment(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession();
        List<WebCartItem> cart = getOrCreateCart(session);

        long existingOrderId = ParamUtil.getLong(req, "idDonHang");
        if (existingOrderId > 0) {
            DonHang oldOrder = donHangDAO.findById(existingOrderId);
            if (oldOrder != null && isAuthorizedOrderOwner(req, oldOrder) && "UNPAID".equals(oldOrder.getTrangThaiTt())) {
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
                        addOrMergeCartItem(cart, ChiTietDonHang.builder()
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
            List<WebCartItem> checkoutItems = getCheckoutItems(session);
            if ("BUY_NOW".equals(mode) && !checkoutItems.isEmpty()) {
                // Neu tu Mua ngay ma chua thanh toan duoc thi tra mon ve Gio hang
                for (WebCartItem item : checkoutItems) {
                    addOrMergeCartItem(cart, item.getDetail(), item.getToppings());
                }
            }
        }

        consolidateCart(cart);
        syncCartBadge(session, cart);
        writeCartCookie(req, resp, cart);

        session.removeAttribute("pendingQrCheckout");
        session.removeAttribute("checkoutItems");
        session.removeAttribute("checkoutSelectedSignatures");
        session.removeAttribute("checkoutMode");
        resp.sendRedirect(req.getContextPath() + "/khach-hang/gio-hang?msg=qr_cancelled");
    }

    private boolean isAuthorizedOrderOwner(HttpServletRequest req, DonHang order) {
        if (order == null) {
            return false;
        }
        HttpSession session = req.getSession(false);
        if (session == null) {
            return false;
        }
        Object lastObj = session.getAttribute("lastWebOrder");
        if (lastObj instanceof DonHang && order.getIdDonHang().equals(((DonHang) lastObj).getIdDonHang())) {
            return true;
        }
        Object custObj = session.getAttribute("customer");
        return custObj instanceof KhachHang
                && order.getIdKhachHang() != null
                && order.getIdKhachHang().equals(((KhachHang) custObj).getIdKhachHang());
    }

    @SuppressWarnings("unchecked")
    private void confirmQrPayment(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession();
        Object pObj = session.getAttribute("pendingQrCheckout");
        List<WebCartItem> checkoutItems = getCheckoutItems(session);

        if (pObj instanceof PendingQrCheckout && !checkoutItems.isEmpty()) {
            PendingQrCheckout p = (PendingQrCheckout) pObj;
            KhachHang kh = p.getIdKhachHang() != null ? khachHangDAO.findById(p.getIdKhachHang()) : null;
            int usedPts = 0;
            long pointDiscount = 0L;
            if (kh != null && p.getDiemSuDung() > 0 && session.getAttribute("customer") instanceof KhachHang) {
                int avail = kh.getDiemKhaDung() != null ? kh.getDiemKhaDung() : 0;
                usedPts = Math.min(p.getDiemSuDung(), avail);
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
            if (kh != null && usedPts > 0) {
                if (!khachHangDAO.deductAvailablePointsAtomic(kh.getIdKhachHang(), usedPts)) {
                    resp.sendRedirect(req.getContextPath() + "/khach-hang/thanh-toan?msg=low_points");
                    return;
                }
                kh = khachHangDAO.findById(kh.getIdKhachHang());
                if (kh != null) {
                    session.setAttribute("customer", kh);
                }
            }
            int earned = (kh != null) ? (int) (totalPay / 10000L) : 0;
            if (kh != null && earned > 0) {
                int newAvail = (kh.getDiemKhaDung() != null ? kh.getDiemKhaDung() : 0) + earned;
                int newTotal = (kh.getTongDiemTichLuy() != null ? kh.getTongDiemTichLuy() : 0) + earned;
                kh.setDiemKhaDung(newAvail);
                kh.setTongDiemTichLuy(newTotal);
                kh.setHangThanhVien(newTotal >= 1000 ? "Kim Cương" : (newTotal >= 400 ? "Vàng" : (newTotal >= 100 ? "Bạc" : "Đồng")));
                khachHangDAO.update(kh);
                if (session.getAttribute("customer") instanceof KhachHang) {
                    session.setAttribute("customer", kh);
                }
            }

            if (kh != null && session.getAttribute("customer") instanceof KhachHang && p.getIdKhuyenMai() != null) {
                List<ViVoucherKhachHang> walletMatches = viDAO.findBySql(
                        "SELECT * FROM dbo.VI_VOUCHER_KHACH_HANG WHERE id_khach_hang = ? AND id_khuyen_mai = ? AND trang_thai = 'UNUSED'",
                        kh.getIdKhachHang(), p.getIdKhuyenMai());
                if (!walletMatches.isEmpty()) {
                    ViVoucherKhachHang vv = walletMatches.get(0);
                    vv.setTrangThai("USED");
                    viDAO.update(vv);
                }
            }
            if (p.getIdKhuyenMai() != null) {
                KhuyenMai km = khuyenMaiDAO.findById(p.getIdKhuyenMai());
                if (km != null) {
                    km.setSoLuotDaDung((km.getSoLuotDaDung() != null ? km.getSoLuotDaDung() : 0) + 1);
                    khuyenMaiDAO.update(km);
                }
            }

            String pickupCode = CodeGeneratorUtil.nextPickupCode();
            String maDon = CodeGeneratorUtil.nextOrderCode();
            DonHang order = DonHang.builder()
                    .maDonHang(maDon)
                    .idKhachHang(p.getIdKhachHang())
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

            // Neu thanh toan tu Gio hang, chi xoa dung cac mon da tich chon thanh toan
            String mode = (String) session.getAttribute("checkoutMode");
            Object sigObj = session.getAttribute("checkoutSelectedSignatures");
            List<WebCartItem> cart = getOrCreateCart(session);
            if ("FROM_CART".equals(mode) && sigObj instanceof java.util.Set) {
                java.util.Set<String> paidSigs = (java.util.Set<String>) sigObj;
                cart.removeIf(ci -> paidSigs.contains(buildCartSignature(ci.getDetail(), ci.getToppings())));
                if (cart.isEmpty()) {
                    session.setAttribute("cartExplicitlyCleared", Boolean.TRUE);
                }
            }
            syncCartBadge(session, cart);
            writeCartCookie(req, resp, cart);

            session.removeAttribute("pendingQrCheckout");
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

        long billId = ParamUtil.getLong(req, "idDonHang");
        DonHang order = billId > 0 ? donHangDAO.findById(billId) : null;
        if (order != null && isAuthorizedOrderOwner(req, order) && !"PAID".equals(order.getTrangThaiTt())) {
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

    private void submitRating(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        long billId = ParamUtil.getLong(req, "idDonHang");
        int stars = ParamUtil.getInt(req, "soSaoDanhGia");
        String review = ParamUtil.getString(req, "noiDungDanhGia");
        DonHang order = billId > 0 ? donHangDAO.findById(billId) : null;
        if (order != null && isAuthorizedOrderOwner(req, order)
                && DonHangDAO.STATUS_FINISH.equals(order.getTrangThaiDon())
                && stars >= 1 && stars <= 5) {
            donHangDAO.updateRating(billId, stars, review);
            req.getSession().setAttribute("lastWebOrder", donHangDAO.findById(billId));
            resp.sendRedirect(req.getContextPath() + "/khach-hang/don-hang?id=" + billId + "&msg=rated");
            return;
        }
        resp.sendRedirect(req.getContextPath() + "/khach-hang/don-hang" + (billId > 0 ? "?id=" + billId + "&msg=cannot_rate" : ""));
    }

    private void showWallet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        Map<Integer, Integer> ownedTotalMap = new HashMap<>();
        Map<Integer, Integer> unusedCountMap = new HashMap<>();
        List<WalletVoucherGroup> walletGroups = new ArrayList<>();

        // Chi cho phep xem vi/lich su don cua khach hang da dang nhap trong session (chan IDOR theo SDT)
        if (session.getAttribute("customer") instanceof KhachHang) {
            KhachHang logged = (KhachHang) session.getAttribute("customer");
            KhachHang kh = khachHangDAO.findById(logged.getIdKhachHang());
            req.setAttribute("customer", kh);
            if (kh != null) {
                session.setAttribute("customer", kh);
                List<ViVoucherKhachHang> walletItems = viDAO.findByKhachHang(kh.getIdKhachHang());
                req.setAttribute("walletItems", walletItems);

                Map<String, WalletVoucherGroup> groupMap = new LinkedHashMap<>();
                for (ViVoucherKhachHang w : walletItems) {
                    if (w.getIdKhuyenMai() == null) continue;
                    ownedTotalMap.merge(w.getIdKhuyenMai(), 1, Integer::sum);
                    String status = w.getTrangThai() != null ? w.getTrangThai().trim().toUpperCase() : "UNUSED";
                    if ("UNUSED".equals(status)) {
                        unusedCountMap.merge(w.getIdKhuyenMai(), 1, Integer::sum);
                    }
                    String key = w.getIdKhuyenMai() + "|" + status;
                    WalletVoucherGroup grp = groupMap.get(key);
                    if (grp == null) {
                        groupMap.put(key, new WalletVoucherGroup(w));
                    } else {
                        grp.add(w);
                    }
                }
                walletGroups = new ArrayList<>(groupMap.values());
                walletGroups.sort(Comparator.comparingInt(g -> {
                    String st = g.getTrangThai() != null ? g.getTrangThai().trim().toUpperCase() : "";
                    if ("UNUSED".equals(st)) return 0;
                    if ("USED".equals(st)) return 1;
                    if ("EXPIRED".equals(st)) return 2;
                    return 3;
                }));
                req.setAttribute("walletGroups", walletGroups);

                req.setAttribute("orderHistory", donHangDAO.findByCustomerId(kh.getIdKhachHang()));
                int totalPts = kh.getTongDiemTichLuy() != null ? kh.getTongDiemTichLuy() : 0;
                int nextTarget = totalPts >= 1000 ? 1000 : (totalPts >= 400 ? 1000 : (totalPts >= 100 ? 400 : 100));
                String nextTier = totalPts >= 1000 ? "Tối đa (Kim Cương)" : (totalPts >= 400 ? "Kim Cương" : (totalPts >= 100 ? "Vàng" : "Bạc"));
                int pct = totalPts >= 1000 ? 100 : Math.min(100, (int) Math.round((totalPts * 100.0) / nextTarget));
                req.setAttribute("tierNextTarget", nextTarget);
                req.setAttribute("tierNextName", nextTier);
                req.setAttribute("tierProgressPct", pct);
            }
        } else {
            req.setAttribute("walletGroups", walletGroups);
        }

        List<KhuyenMai> allVouchers = khuyenMaiDAO.findAll();
        Map<Integer, KhuyenMai> voucherMap = new HashMap<>();
        List<KhuyenMai> activeVouchers = new ArrayList<>();
        Date nowWallet = new Date();
        for (KhuyenMai km : allVouchers) {
            voucherMap.put(km.getIdKhuyenMai(), km);
            String scope = km.getPhamViApDung() != null ? km.getPhamViApDung().trim().toUpperCase() : "ALL";
            boolean active = "ACTIVE".equals(km.getTrangThai());
            boolean webWalletEligible = !"POS".equals(scope) && !"PRIVATE".equals(scope);
            boolean inTime = (km.getNgayBatDau() == null || !nowWallet.before(km.getNgayBatDau()))
                    && (km.getNgayKetThuc() == null || !nowWallet.after(km.getNgayKetThuc()));
            int used = km.getSoLuotDaDung() != null ? km.getSoLuotDaDung() : 0;
            boolean hasQuota = km.getTongLuotPhatHanh() == null || used < km.getTongLuotPhatHanh();
            int owned = ownedTotalMap.getOrDefault(km.getIdKhuyenMai(), 0);
            int unusedOwned = unusedCountMap.getOrDefault(km.getIdKhuyenMai(), 0);
            int maxPerCust = km.getGioiHanMoiKhach() != null ? km.getGioiHanMoiKhach() : 1;
            boolean alreadySavedOrMaxed = (unusedOwned > 0) || (owned >= maxPerCust);
            if (active && webWalletEligible && inTime && hasQuota && !alreadySavedOrMaxed) {
                activeVouchers.add(km);
            }
        }
        req.setAttribute("voucherMap", voucherMap);
        req.setAttribute("activeVouchers", activeVouchers);
        req.getRequestDispatcher("/views/client/wallet.jsp").forward(req, resp);
    }

    private void redeemVoucher(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session == null || !(session.getAttribute("customer") instanceof KhachHang)) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/dang-nhap?msg=require_login");
            return;
        }
        int custId = ((KhachHang) session.getAttribute("customer")).getIdKhachHang();
        int voucherId = ParamUtil.getInt(req, "idKhuyenMai");
        KhuyenMai km = voucherId > 0 ? khuyenMaiDAO.findById(voucherId) : null;

        Date nowCheck = new Date();
        String scope = km != null && km.getPhamViApDung() != null ? km.getPhamViApDung().trim().toUpperCase() : "ALL";
        boolean inTime = km != null
                && (km.getNgayBatDau() == null || !nowCheck.before(km.getNgayBatDau()))
                && (km.getNgayKetThuc() == null || !nowCheck.after(km.getNgayKetThuc()));
        int used = km != null && km.getSoLuotDaDung() != null ? km.getSoLuotDaDung() : 0;
        boolean hasQuota = km != null && (km.getTongLuotPhatHanh() == null || used < km.getTongLuotPhatHanh());
        if (km == null || !"ACTIVE".equals(km.getTrangThai()) || "POS".equals(scope) || "PRIVATE".equals(scope)
                || !inTime || !hasQuota) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/vi-voucher?msg=invalid");
            return;
        }

        Object lock = REDEEM_LOCKS.computeIfAbsent(custId, k -> new Object());
        synchronized (lock) {
            KhachHang kh = khachHangDAO.findById(custId);
            if (kh == null) {
                resp.sendRedirect(req.getContextPath() + "/khach-hang/vi-voucher?msg=invalid");
                return;
            }
            if (km.getHangToiThieu() != null && !km.getHangToiThieu().isBlank()
                    && tierRank(kh.getHangThanhVien()) < tierRank(km.getHangToiThieu())) {
                resp.sendRedirect(req.getContextPath() + "/khach-hang/vi-voucher?msg=tier_low");
                return;
            }

            int owned = viDAO.findBySql(
                    "SELECT * FROM dbo.VI_VOUCHER_KHACH_HANG WHERE id_khach_hang = ? AND id_khuyen_mai = ?",
                    kh.getIdKhachHang(), km.getIdKhuyenMai()).size();
            int maxPerCust = km.getGioiHanMoiKhach() != null ? km.getGioiHanMoiKhach() : 1;
            if (owned >= maxPerCust) {
                resp.sendRedirect(req.getContextPath() + "/khach-hang/vi-voucher?msg=limit_reached");
                return;
            }

            int cost = km.getDiemCanDoi() != null ? km.getDiemCanDoi() : 0;
            String nguon = "COLLECT";
            if ("REDEEM_POINTS".equals(scope) || cost > 0) {
                nguon = "REDEEM_POINTS";
                if (cost > 0 && !khachHangDAO.deductAvailablePointsAtomic(kh.getIdKhachHang(), cost)) {
                    resp.sendRedirect(req.getContextPath() + "/khach-hang/vi-voucher?msg=low_points");
                    return;
                }
                KhachHang refreshed = khachHangDAO.findById(kh.getIdKhachHang());
                if (refreshed != null) {
                    session.setAttribute("customer", refreshed);
                }
            } else if ("TIER_REWARD".equals(scope)) {
                nguon = "TIER_REWARD";
            }

            Date now = new Date();
            Date exp = km.getNgayKetThuc() != null ? km.getNgayKetThuc() : DateUtil.addDays(now, 30);
            viDAO.create(ViVoucherKhachHang.builder()
                    .idKhachHang(kh.getIdKhachHang())
                    .idKhuyenMai(km.getIdKhuyenMai())
                    .nguonNhan(nguon)
                    .ngayNhan(now)
                    .ngayHetHan(exp)
                    .trangThai("UNUSED")
                    .build());
        }
        resp.sendRedirect(req.getContextPath() + "/khach-hang/vi-voucher?msg=redeemed");
    }

    private void activateByPin(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String phone = ParamUtil.getString(req, "soDienThoai");
        String pin = ParamUtil.getString(req, "maPinKichHoat");
        String email = ParamUtil.getString(req, "email");
        String newPass = ParamUtil.getString(req, "matKhau");

        KhachHang kh = (phone != null && !phone.isBlank()) ? khachHangDAO.findBySoDienThoai(phone) : null;
        if (kh == null) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/kich-hoat-tai-khoan?msg=pin_notfound");
            return;
        }
        if (Boolean.TRUE.equals(kh.getDaKichHoat()) || (kh.getEmail() != null && !kh.getEmail().isBlank())) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/kich-hoat-tai-khoan?soDienThoai=" + phone + "&msg=already_activated");
            return;
        }
        Date now = new Date();
        if (kh.getKhoaDenLuc() != null && kh.getKhoaDenLuc().after(now)) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/kich-hoat-tai-khoan?soDienThoai=" + phone + "&msg=pin_locked");
            return;
        }
        if (pin == null || kh.getMaPinKichHoat() == null || !kh.getMaPinKichHoat().equals(pin.trim())) {
            int fails = (kh.getSoLanSaiMk() != null ? kh.getSoLanSaiMk() : 0) + 1;
            kh.setSoLanSaiMk(fails);
            if (fails >= 5) {
                kh.setKhoaDenLuc(new Date(System.currentTimeMillis() + 15L * 60 * 1000));
            }
            khachHangDAO.update(kh);
            resp.sendRedirect(req.getContextPath() + "/khach-hang/kich-hoat-tai-khoan?soDienThoai=" + phone + "&msg=pin_wrong");
            return;
        }
        if (email == null || !email.matches("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$")
                || newPass == null || newPass.length() < 6) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/kich-hoat-tai-khoan?soDienThoai=" + phone + "&msg=pin_invalid_input");
            return;
        }
        List<KhachHang> emailDup = khachHangDAO.findBySql(
                "SELECT * FROM dbo.KHACH_HANG WHERE email = ? AND id_khach_hang <> ?", email, kh.getIdKhachHang());
        if (!emailDup.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/kich-hoat-tai-khoan?soDienThoai=" + phone + "&msg=pin_email_exists");
            return;
        }
        kh.setEmail(email);
        kh.setMatKhauBam(AuthUtil.hashSha256(newPass));
        kh.setDaKichHoat(true);
        kh.setSoLanSaiMk(0);
        kh.setKhoaDenLuc(null);
        khachHangDAO.update(kh);
        req.getSession(true);
        req.changeSessionId();
        switchCartScopeOnAuthChange(req, resp, kh);
        resp.sendRedirect(req.getContextPath() + "/khach-hang/kich-hoat-tai-khoan?soDienThoai=" + phone + "&msg=pin_activated");
    }

    private void customerLogin(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String identity = ParamUtil.getString(req, "identity");
        String password = ParamUtil.getString(req, "matKhau");
        if (identity == null || identity.isBlank() || password == null || password.isBlank()) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/dang-nhap?msg=login_failed");
            return;
        }
        List<KhachHang> found = khachHangDAO.findBySql(
                "SELECT * FROM dbo.KHACH_HANG WHERE so_dien_thoai = ? OR LOWER(email) = LOWER(?)",
                identity.trim(), identity.trim());
        if (found.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/dang-nhap?msg=login_failed");
            return;
        }
        KhachHang kh = found.get(0);
        Date now = new Date();
        if (kh.getKhoaDenLuc() != null && kh.getKhoaDenLuc().after(now)) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/dang-nhap?msg=locked");
            return;
        }
        if (Boolean.FALSE.equals(kh.getDaKichHoat()) || Boolean.FALSE.equals(kh.getDangHoatDong())
                || !AuthUtil.matchesPassword(password, kh.getMatKhauBam())) {
            int fails = (kh.getSoLanSaiMk() != null ? kh.getSoLanSaiMk() : 0) + 1;
            kh.setSoLanSaiMk(fails);
            if (fails >= 5) {
                kh.setKhoaDenLuc(new Date(System.currentTimeMillis() + 15L * 60 * 1000));
            }
            khachHangDAO.update(kh);
            resp.sendRedirect(req.getContextPath() + "/khach-hang/dang-nhap?msg=login_failed");
            return;
        }
        if (kh.getMatKhauBam() != null && kh.getMatKhauBam().startsWith("$2a$10$PolyCoffee")) {
            kh.setMatKhauBam(AuthUtil.hashSha256(password));
        }
        kh.setSoLanSaiMk(0);
        kh.setKhoaDenLuc(null);
        khachHangDAO.update(kh);
        req.getSession(true);
        req.changeSessionId();
        switchCartScopeOnAuthChange(req, resp, kh);
        resp.sendRedirect(req.getContextPath() + "/khach-hang/vi-voucher");
    }

    private void customerRegister(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String hoTen = ParamUtil.getString(req, "hoTen");
        String sdt = ParamUtil.getString(req, "soDienThoai");
        String email = ParamUtil.getString(req, "email");
        String matKhau = ParamUtil.getString(req, "matKhau");
        if (hoTen == null || hoTen.isBlank() || sdt == null || !sdt.matches("^0\\d{9}$")
                || email == null || !email.matches("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$")
                || matKhau == null || matKhau.length() < 6) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/dang-nhap?tab=register&msg=reg_invalid");
            return;
        }
        List<KhachHang> dups = khachHangDAO.findBySql(
                "SELECT * FROM dbo.KHACH_HANG WHERE so_dien_thoai = ? OR LOWER(email) = LOWER(?)",
                sdt.trim(), email.trim());
        if (!dups.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/dang-nhap?tab=register&msg=reg_exists");
            return;
        }
        String maKh = CodeGeneratorUtil.nextCustomerCode();
        khachHangDAO.create(KhachHang.builder()
                .maKhachHang(maKh)
                .soDienThoai(sdt.trim())
                .hoTen(hoTen.trim())
                .email(email.trim())
                .matKhauBam(AuthUtil.hashSha256(matKhau))
                .diemKhaDung(0)
                .tongDiemTichLuy(0)
                .hangThanhVien("Đồng")
                .daKichHoat(true)
                .soLanSaiMk(0)
                .dangHoatDong(true)
                .ngayTao(new Date())
                .build());
        KhachHang created = khachHangDAO.findBySoDienThoai(sdt.trim());
        if (created != null) {
            req.getSession(true);
            req.changeSessionId();
            switchCartScopeOnAuthChange(req, resp, created);
            resp.sendRedirect(req.getContextPath() + "/khach-hang/ho-so?msg=registered");
            return;
        }
        resp.sendRedirect(req.getContextPath() + "/khach-hang/dang-nhap?msg=registered");
    }

    private void cancelOwnOrder(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        long orderId = ParamUtil.getLong(req, "idDonHang");
        DonHang order = orderId > 0 ? donHangDAO.findById(orderId) : null;
        if (order != null && isAuthorizedOrderOwner(req, order) && DonHangDAO.STATUS_PENDING.equals(order.getTrangThaiDon())) {
            boolean hasPaidAmount = "PAID".equals(order.getTrangThaiTt())
                    && order.getTongThanhToan() != null && order.getTongThanhToan() > 0L;
            String refundNote = hasPaidAmount
                    ? "REFUND_PENDING: Khách tự hủy đơn trước khi quầy pha chế"
                    : null;
            donHangDAO.cancelOrRefund(orderId, "Khách hàng hủy trước khi quầy xác nhận", refundNote);
            if (req.getSession().getAttribute("customer") instanceof KhachHang) {
                KhachHang fresh = khachHangDAO.findById(((KhachHang) req.getSession().getAttribute("customer")).getIdKhachHang());
                if (fresh != null) {
                    req.getSession().setAttribute("customer", fresh);
                }
            }
            req.getSession().setAttribute("lastWebOrder", donHangDAO.findById(orderId));
            OrderNotificationSocket.broadcast("ORDER_CANCELLED", order.getMaDonHang(),
                    DonHangDAO.STATUS_CANCEL, "Khách tự hủy đơn Online #" + order.getMaDonHang());
            resp.sendRedirect(req.getContextPath() + "/khach-hang/don-hang?id=" + orderId + "&msg=cancelled_ok");
            return;
        }
        resp.sendRedirect(req.getContextPath() + "/khach-hang/don-hang?id=" + orderId + "&msg=cannot_cancel");
    }

    private void reorderItems(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        long orderId = ParamUtil.getLong(req, "idDonHang");
        DonHang oldOrder = orderId > 0 ? donHangDAO.findById(orderId) : null;
        if (!isAuthorizedOrderOwner(req, oldOrder)) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/don-hang?msg=unauthorized");
            return;
        }
        HttpSession session = req.getSession();
        List<WebCartItem> cart = getOrCreateCart(session);
        List<ChiTietDonHang> lines = ctDAO.findByDonHang(orderId);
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
                addOrMergeCartItem(cart, ChiTietDonHang.builder()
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
        syncCartBadge(session, cart);
        writeCartCookie(req, resp, cart);
        resp.sendRedirect(req.getContextPath() + "/khach-hang/gio-hang?msg=reordered");
    }

    private void showCustomerProfile(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        if (!(session.getAttribute("customer") instanceof KhachHang)) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/dang-nhap?msg=require_login");
            return;
        }
        KhachHang logged = (KhachHang) session.getAttribute("customer");
        KhachHang kh = khachHangDAO.findById(logged.getIdKhachHang());
        if (kh == null) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/dang-nhap?msg=require_login");
            return;
        }
        session.setAttribute("customer", kh);
        session.setAttribute("clientPhone", kh.getSoDienThoai());

        List<DonHang> orders = donHangDAO.findByCustomerId(kh.getIdKhachHang());
        int totalOrders = orders.size();
        int completedOrders = 0;
        long totalSpent = 0L;
        for (DonHang dh : orders) {
            boolean isPaid = "PAID".equals(dh.getTrangThaiTt());
            boolean isCancelled = DonHangDAO.STATUS_CANCEL.equals(dh.getTrangThaiDon());
            if (isPaid || DonHangDAO.STATUS_FINISH.equals(dh.getTrangThaiDon())) {
                completedOrders++;
            }
            if (isPaid && !isCancelled && dh.getTongThanhToan() != null) {
                totalSpent += dh.getTongThanhToan();
            }
        }
        int unusedVoucherCount = viDAO.findBySql(
                "SELECT * FROM dbo.VI_VOUCHER_KHACH_HANG WHERE id_khach_hang = ? AND trang_thai = 'UNUSED'",
                kh.getIdKhachHang()).size();

        int totalPts = kh.getTongDiemTichLuy() != null ? kh.getTongDiemTichLuy() : 0;
        String nextTierName = "Đã đạt hạng cao nhất";
        int nextTierTarget = 1000;
        int tierProgressPct = 100;
        if (totalPts < 100) {
            nextTierName = "Bạc (100đ)";
            nextTierTarget = 100;
            tierProgressPct = Math.min(100, totalPts);
        } else if (totalPts < 400) {
            nextTierName = "Vàng (400đ)";
            nextTierTarget = 400;
            tierProgressPct = Math.min(100, (int) Math.round(((double) (totalPts - 100) / 300.0) * 100));
        } else if (totalPts < 1000) {
            nextTierName = "Kim Cương (1.000đ)";
            nextTierTarget = 1000;
            tierProgressPct = Math.min(100, (int) Math.round(((double) (totalPts - 400) / 600.0) * 100));
        }

        req.setAttribute("profileCustomer", kh);
        req.setAttribute("totalOrders", totalOrders);
        req.setAttribute("completedOrders", completedOrders);
        req.setAttribute("totalSpent", totalSpent);
        req.setAttribute("unusedVoucherCount", unusedVoucherCount);
        req.setAttribute("nextTierName", nextTierName);
        req.setAttribute("nextTierTarget", nextTierTarget);
        req.setAttribute("tierProgressPct", tierProgressPct);
        req.getRequestDispatcher("/views/client/profile.jsp").forward(req, resp);
    }

    private void updateCustomerProfile(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, ServletException {
        HttpSession session = req.getSession();
        if (!(session.getAttribute("customer") instanceof KhachHang)) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/dang-nhap?msg=require_login");
            return;
        }
        KhachHang logged = (KhachHang) session.getAttribute("customer");
        KhachHang kh = khachHangDAO.findById(logged.getIdKhachHang());
        if (kh == null) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/dang-nhap?msg=require_login");
            return;
        }

        String action = ParamUtil.getString(req, "action");
        if ("change-password".equals(action)) {
            String oldPw = ParamUtil.getString(req, "matKhauCu");
            String newPw = ParamUtil.getString(req, "matKhauMoi");
            String confirmPw = ParamUtil.getString(req, "xacNhanMatKhau");
            if (oldPw == null || !AuthUtil.matchesPassword(oldPw, kh.getMatKhauBam())) {
                resp.sendRedirect(req.getContextPath() + "/khach-hang/ho-so?tab=password&msg=wrong_old_pw");
                return;
            }
            if (newPw == null || newPw.length() < 6 || !newPw.equals(confirmPw)) {
                resp.sendRedirect(req.getContextPath() + "/khach-hang/ho-so?tab=password&msg=invalid_new_pw");
                return;
            }
            kh.setMatKhauBam(AuthUtil.hashSha256(newPw));
            kh.setSoLanSaiMk(0);
            kh.setKhoaDenLuc(null);
            khachHangDAO.update(kh);
            session.setAttribute("customer", kh);
            resp.sendRedirect(req.getContextPath() + "/khach-hang/ho-so?tab=password&msg=pw_changed");
            return;
        }

        String hoTen = ParamUtil.getString(req, "hoTen");
        String sdt = ParamUtil.getString(req, "soDienThoai");
        String email = ParamUtil.getString(req, "email");
        String ngaySinhStr = ParamUtil.getString(req, "ngaySinh");
        String anhDaiDien = ParamUtil.getString(req, "anhDaiDien");

        if (hoTen == null || hoTen.isBlank()
                || sdt == null || !sdt.trim().matches("^0\\d{9}$")
                || email == null || !email.trim().matches("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$")) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/ho-so?msg=invalid_info");
            return;
        }

        List<KhachHang> dups = khachHangDAO.findBySql(
                "SELECT * FROM dbo.KHACH_HANG WHERE (so_dien_thoai = ? OR LOWER(email) = LOWER(?)) AND id_khach_hang <> ?",
                sdt.trim(), email.trim(), kh.getIdKhachHang());
        if (!dups.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/ho-so?msg=dup_info");
            return;
        }

        String oldAvatar = kh.getAnhDaiDien();
        String ct = req.getContentType();
        boolean isMultipart = ct != null && ct.toLowerCase().startsWith("multipart/");
        String newAvatar = null;
        if (isMultipart) {
            Part avatarPart = req.getPart("avatarFile");
            if (avatarPart != null && avatarPart.getSize() > 0) {
                String uploaded = FileUtil.upload(req, "avatarFile");
                if (uploaded == null || uploaded.isBlank()) {
                    resp.sendRedirect(req.getContextPath() + "/khach-hang/ho-so?msg=invalid_avatar");
                    return;
                }
                newAvatar = uploaded;
            }
        }
        if (newAvatar == null && anhDaiDien != null && !anhDaiDien.isBlank()) {
            String trimmedAv = anhDaiDien.trim();
            if ((trimmedAv.startsWith("/assets/avatar/") && !trimmedAv.contains(".."))
                    || trimmedAv.equals(oldAvatar)) {
                newAvatar = trimmedAv;
            }
        }

        Date dob = (ngaySinhStr != null && !ngaySinhStr.isBlank())
                ? DateUtil.toDate(ngaySinhStr.trim(), "yyyy-MM-dd") : kh.getNgaySinh();
        if (ngaySinhStr != null && !ngaySinhStr.isBlank() && (dob == null || dob.after(new Date()))) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/ho-so?msg=invalid_info");
            return;
        }
        kh.setHoTen(hoTen.trim());
        kh.setSoDienThoai(sdt.trim());
        kh.setEmail(email.trim());
        kh.setNgaySinh(dob != null ? dob : kh.getNgaySinh());
        if (newAvatar != null) {
            kh.setAnhDaiDien(newAvatar);
            if (oldAvatar != null && oldAvatar.startsWith("/uploads/") && !oldAvatar.equals(newAvatar)) {
                FileUtil.delete(req, oldAvatar);
            }
        }
        khachHangDAO.update(kh);
        session.setAttribute("customer", kh);
        session.setAttribute("clientPhone", kh.getSoDienThoai());
        resp.sendRedirect(req.getContextPath() + "/khach-hang/ho-so?msg=profile_updated");
    }

    private void handleCustomerForgotPassword(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String sdt = ParamUtil.getString(req, "soDienThoai");
        String email = ParamUtil.getString(req, "email");
        String cleanPhone = sdt != null ? sdt.trim() : "";
        String cleanEmail = email != null ? email.trim() : "";

        List<KhachHang> matched = new ArrayList<>();
        if (!cleanPhone.isEmpty() && !cleanEmail.isEmpty()) {
            matched = khachHangDAO.findBySql(
                    "SELECT * FROM dbo.KHACH_HANG WHERE so_dien_thoai = ? AND LOWER(email) = LOWER(?)",
                    cleanPhone, cleanEmail);
        } else if (!cleanPhone.isEmpty()) {
            matched = khachHangDAO.findBySql("SELECT * FROM dbo.KHACH_HANG WHERE so_dien_thoai = ?", cleanPhone);
        } else if (!cleanEmail.isEmpty()) {
            matched = khachHangDAO.findBySql("SELECT * FROM dbo.KHACH_HANG WHERE LOWER(email) = LOWER(?)", cleanEmail);
        }

        if (matched.isEmpty()) {
            req.setAttribute("error", "Không tìm thấy tài khoản khớp với Số điện thoại và Email đã nhập!");
            req.getRequestDispatcher("/views/auth/customer_forgot_password.jsp").forward(req, resp);
            return;
        }

        KhachHang kh = matched.get(0);
        String targetMail = (kh.getEmail() != null && !kh.getEmail().isBlank()) ? kh.getEmail().trim() : cleanEmail;
        if (targetMail.isBlank()) {
            req.setAttribute("error", "Tài khoản này chưa cập nhật Email nên không thể gửi mã OTP khôi phục. Vui lòng liên hệ quầy POS để xác minh!");
            req.getRequestDispatcher("/views/auth/customer_forgot_password.jsp").forward(req, resp);
            return;
        }

        String otp = PasswordResetTokenUtil.createOtp("CUSTOMER", kh.getIdKhachHang(), targetMail);
        boolean sent = MailUtil.sendPasswordResetOtpEmail(targetMail, kh.getHoTen(), otp);
        if (sent) {
            req.setAttribute("otpStep", true);
            req.setAttribute("prefillEmail", targetMail);
            req.setAttribute("message", "Đã gửi mã OTP 6 số (hiệu lực 15 phút) tới Email " + targetMail + ". Vui lòng kiểm tra hộp thư và nhập mã xác nhận!");
        } else {
            req.setAttribute("error", "Không thể gửi Email OTP khôi phục lúc này. Vui lòng kiểm tra cấu hình Gmail SMTP!");
        }
        req.getRequestDispatcher("/views/auth/customer_forgot_password.jsp").forward(req, resp);
    }

    private void handleCustomerResetPassword(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String email = ParamUtil.getString(req, "email");
        String otpCode = ParamUtil.getString(req, "otpCode");
        String newPw = ParamUtil.getString(req, "matKhauMoi");
        String confirmPw = ParamUtil.getString(req, "xacNhanMatKhau");
        String cleanEmail = email != null ? email.trim() : "";
        String cleanOtp = otpCode != null ? otpCode.trim() : "";

        if (cleanEmail.isEmpty()) {
            req.setAttribute("error", "Vui lòng yêu cầu mã OTP trước khi đặt lại mật khẩu!");
            req.getRequestDispatcher("/views/auth/customer_forgot_password.jsp").forward(req, resp);
            return;
        }
        if (newPw == null || newPw.length() < 6 || !newPw.equals(confirmPw)) {
            req.setAttribute("otpStep", true);
            req.setAttribute("prefillEmail", cleanEmail);
            req.setAttribute("prefillOtp", cleanOtp);
            req.setAttribute("error", "Mật khẩu mới phải từ 6 ký tự và khớp với phần xác nhận!");
            req.getRequestDispatcher("/views/auth/customer_forgot_password.jsp").forward(req, resp);
            return;
        }

        PasswordResetTokenUtil.OtpCheckResult otpResult = PasswordResetTokenUtil.consumeOtp("CUSTOMER", cleanEmail, cleanOtp);
        if (!otpResult.valid()) {
            if (!otpResult.exhausted()) {
                req.setAttribute("otpStep", true);
                req.setAttribute("prefillEmail", cleanEmail);
            }
            req.setAttribute("error", otpResult.errorMessage());
            req.getRequestDispatcher("/views/auth/customer_forgot_password.jsp").forward(req, resp);
            return;
        }

        KhachHang kh = khachHangDAO.findById(otpResult.token().accountId());
        if (kh == null) {
            req.setAttribute("error", "Không tìm thấy tài khoản khách hàng cho mã OTP này!");
            req.getRequestDispatcher("/views/auth/customer_forgot_password.jsp").forward(req, resp);
            return;
        }

        kh.setMatKhauBam(AuthUtil.hashSha256(newPw));
        kh.setDaKichHoat(true);
        kh.setSoLanSaiMk(0);
        kh.setKhoaDenLuc(null);
        khachHangDAO.update(kh);
        resp.sendRedirect(req.getContextPath() + "/khach-hang/dang-nhap?msg=reset_ok");
    }

    private int tierRank(String tier) {
        if ("Kim Cương".equalsIgnoreCase(tier)) return 4;
        if ("Vàng".equalsIgnoreCase(tier)) return 3;
        if ("Bạc".equalsIgnoreCase(tier)) return 2;
        return 1;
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
