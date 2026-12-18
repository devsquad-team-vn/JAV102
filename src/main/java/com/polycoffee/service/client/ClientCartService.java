package com.polycoffee.service.client;

import com.polycoffee.dao.DanhMucDAO;
import com.polycoffee.dao.KhachHangDAO;
import com.polycoffee.dao.KhuyenMaiDAO;
import com.polycoffee.dao.KichCoSanPhamDAO;
import com.polycoffee.dao.SanPhamDAO;
import com.polycoffee.dao.ToppingDAO;
import com.polycoffee.dao.ViVoucherKhachHangDAO;
import com.polycoffee.dto.WebCartItem;
import com.polycoffee.entity.ChiTietDonHang;
import com.polycoffee.entity.DanhMuc;
import com.polycoffee.entity.KhachHang;
import com.polycoffee.entity.KhuyenMai;
import com.polycoffee.entity.KichCoSanPham;
import com.polycoffee.entity.SanPham;
import com.polycoffee.entity.Topping;
import com.polycoffee.util.ParamUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.Base64;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Iterator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeSet;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Service quan ly Gio hang Server (tach theo KH_<id> + Cookie Base64 + gop mon trung tuy chon).
 * @author Nam (Nhóm PolyCoffee - JAV102)
 */
public class ClientCartService {

    private static final String CART_COOKIE_NAME = "POLYCOFFEE_CART";
    private static final Map<String, String> ACCOUNT_CART_STORE = new ConcurrentHashMap<>();

    private final DanhMucDAO danhMucDAO = new DanhMucDAO();
    private final SanPhamDAO sanPhamDAO = new SanPhamDAO();

    private boolean isCategoryActive(SanPham sp) {
        if (sp == null || sp.getIdDanhMuc() == null) {
            return false;
        }
        DanhMuc dm = danhMucDAO.findById(sp.getIdDanhMuc());
        return dm != null && "ACTIVE".equals(dm.getTrangThai());
    }
    private final KichCoSanPhamDAO kichCoDAO = new KichCoSanPhamDAO();
    private final ToppingDAO toppingDAO = new ToppingDAO();
    private final KhachHangDAO khachHangDAO = new KhachHangDAO();
    private final KhuyenMaiDAO khuyenMaiDAO = new KhuyenMaiDAO();
    private final ViVoucherKhachHangDAO viDAO = new ViVoucherKhachHangDAO();

    @SuppressWarnings("unchecked")
    public List<WebCartItem> getOrCreateCart(HttpSession session) {
        Object obj = session.getAttribute("clientCart");
        if (obj instanceof List) {
            return (List<WebCartItem>) obj;
        }
        List<WebCartItem> cart = new ArrayList<>();
        session.setAttribute("clientCart", cart);
        return cart;
    }

    public String normOpt(String s) {
        return s == null ? "" : s.trim();
    }

    public String buildCartSignature(ChiTietDonHang d, List<Topping> toppings) {
        List<Integer> tpIds = new ArrayList<>();
        if (toppings != null) {
            for (Topping tp : toppings) {
                if (tp != null && tp.getIdTopping() != null) {
                    tpIds.add(tp.getIdTopping());
                }
            }
        }
        Collections.sort(tpIds);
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

    public void addOrMergeCartItem(List<WebCartItem> cart, ChiTietDonHang detail, List<Topping> toppings) {
        List<Topping> cleanToppings = new ArrayList<>();
        Set<Integer> seenTp = new TreeSet<>();
        if (toppings != null) {
            for (Topping tp : toppings) {
                if (tp != null && tp.getIdTopping() != null && seenTp.add(tp.getIdTopping())) {
                    cleanToppings.add(tp);
                }
            }
        }
        cleanToppings.sort(Comparator.comparingInt(Topping::getIdTopping));
        detail.setGhiChuPhaChe(detail.getGhiChuPhaChe() != null && !detail.getGhiChuPhaChe().isBlank()
                ? detail.getGhiChuPhaChe().trim() : null);

        String sig = buildCartSignature(detail, cleanToppings);
        for (WebCartItem existing : cart) {
            if (sig.equals(buildCartSignature(existing.getDetail(), existing.getToppings()))) {
                int oldQty = existing.getDetail().getSoLuong() != null ? existing.getDetail().getSoLuong() : 0;
                int addQty = detail.getSoLuong() != null ? detail.getSoLuong() : 1;
                existing.getDetail().setSoLuong(oldQty + addQty);
                existing.getDetail().setDonGiaChot(detail.getDonGiaChot());
                existing.getDetail().setTongTienTopping(detail.getTongTienTopping());
                return;
            }
        }
        cart.add(new WebCartItem(detail, cleanToppings));
    }

    /**
     * Đồng bộ đơn giá size, giá topping và trạng thái bán mới nhất từ CSDL cho từng món.
     * Tự động loại bỏ món/kích cỡ đã ngừng bán và gỡ topping ngừng phục vụ.
     *
     * @return true nếu có bất kỳ giá, topping hoặc trạng thái món nào thay đổi so với snapshot trong session.
     */
    public boolean refreshCartPricesAndAvailability(List<WebCartItem> items) {
        if (items == null || items.isEmpty()) {
            return false;
        }
        boolean changed = false;
        Iterator<WebCartItem> it = items.iterator();
        while (it.hasNext()) {
            WebCartItem item = it.next();
            ChiTietDonHang detail = item != null ? item.getDetail() : null;
            if (detail == null || detail.getIdKichCoSp() == null) {
                it.remove();
                changed = true;
                continue;
            }
            KichCoSanPham kc = kichCoDAO.findById(detail.getIdKichCoSp());
            SanPham sp = (kc != null && kc.getIdSanPham() != null) ? sanPhamDAO.findById(kc.getIdSanPham()) : null;
            if (kc == null || sp == null
                    || !"AVAILABLE".equals(kc.getTrangThai())
                    || !"AVAILABLE".equals(sp.getTrangThai())
                    || !isCategoryActive(sp)) {
                it.remove();
                changed = true;
                continue;
            }

            long latestUnitPrice = kc.getGiaBan() != null ? kc.getGiaBan() : 0L;
            if (detail.getDonGiaChot() == null || detail.getDonGiaChot() != latestUnitPrice) {
                detail.setDonGiaChot(latestUnitPrice);
                changed = true;
            }

            long toppingSum = 0L;
            List<Topping> currentToppings = item.getToppings();
            if (currentToppings != null && !currentToppings.isEmpty()) {
                Iterator<Topping> topIt = currentToppings.iterator();
                while (topIt.hasNext()) {
                    Topping t = topIt.next();
                    Topping latestTopping = (t != null && t.getIdTopping() != null)
                            ? toppingDAO.findById(t.getIdTopping()) : null;
                    if (latestTopping == null || !"AVAILABLE".equals(latestTopping.getTrangThai())) {
                        topIt.remove();
                        changed = true;
                        continue;
                    }
                    long latestTopPrice = latestTopping.getGiaTopping() != null ? latestTopping.getGiaTopping() : 0L;
                    if (t.getGiaTopping() == null || t.getGiaTopping() != latestTopPrice
                            || !String.valueOf(latestTopping.getTenTopping()).equals(t.getTenTopping())) {
                        t.setGiaTopping(latestTopPrice);
                        t.setTenTopping(latestTopping.getTenTopping());
                        changed = true;
                    }
                    toppingSum += latestTopPrice;
                }
            }
            long oldToppingSum = detail.getTongTienTopping() != null ? detail.getTongTienTopping() : 0L;
            if (oldToppingSum != toppingSum) {
                detail.setTongTienTopping(toppingSum);
                changed = true;
            }
        }
        return changed;
    }

    public void consolidateCart(List<WebCartItem> cart) {
        if (cart == null || cart.size() <= 1) {
            return;
        }
        Map<String, WebCartItem> merged = new LinkedHashMap<>();
        for (WebCartItem item : cart) {
            if (item == null || item.getDetail() == null) continue;
            List<Topping> sortedTps = item.getToppings() != null ? new ArrayList<>(item.getToppings()) : new ArrayList<>();
            sortedTps.sort(Comparator.comparingInt(t -> t.getIdTopping() != null ? t.getIdTopping() : 0));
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

    public long syncCartBadge(HttpSession session, List<WebCartItem> cart) {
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
                if (kc == null || sp == null
                        || !"AVAILABLE".equals(kc.getTrangThai())
                        || !"AVAILABLE".equals(sp.getTrangThai())
                        || !isCategoryActive(sp)) {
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

    public void writeCartCookie(HttpServletRequest req, HttpServletResponse resp, List<WebCartItem> cart) {
        HttpSession session = req.getSession(true);
        String scopeKey = getCartScopeKey(session);
        session.setAttribute("activeCartScope", scopeKey);
        writeCartCookieForScope(req, resp, scopeKey, cart);
    }

    public void ensureCartRestoredFromCookie(HttpServletRequest req) {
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

    public void switchCartScopeOnAuthChange(HttpServletRequest req, HttpServletResponse resp, KhachHang newCustomer) {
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

    public WebCartItem copyCartItem(WebCartItem src) {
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

    @SuppressWarnings("unchecked")
    public List<WebCartItem> getCheckoutItems(HttpSession session) {
        Object obj = session != null ? session.getAttribute("checkoutItems") : null;
        return (obj instanceof List) ? (List<WebCartItem>) obj : new ArrayList<>();
    }

    public void showCartPage(HttpServletRequest req, HttpServletResponse resp, ClientMenuService menuService)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        List<WebCartItem> cart = getOrCreateCart(session);
        boolean priceOrAvailabilityChanged = refreshCartPricesAndAvailability(cart);
        consolidateCart(cart);
        long cartSubtotal = syncCartBadge(session, cart);
        if (priceOrAvailabilityChanged) {
            if (cart.isEmpty()) {
                session.setAttribute("cartExplicitlyCleared", Boolean.TRUE);
            }
            writeCartCookie(req, resp, cart);
            req.setAttribute("priceUpdatedNotice", Boolean.TRUE);
        }

        menuService.populateSharedProductMaps(req);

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
        Timestamp now = new Timestamp(System.currentTimeMillis());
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

    /**
     * Xu ly thao tac gio hang. Tra ve true neu can chuyen tiep sang ClientCheckoutService.startQrPayment.
     */
    public boolean handleCartAction(HttpServletRequest req, HttpServletResponse resp) throws IOException {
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
            return false;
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
            boolean catActive = isCategoryActive(sp);
            if (kc == null || sp == null
                    || !"AVAILABLE".equals(kc.getTrangThai())
                    || !"AVAILABLE".equals(sp.getTrangThai())
                    || !catActive) {
                if ("detail".equals(returnTo) && sp != null && catActive) {
                    resp.sendRedirect(req.getContextPath() + "/khach-hang/san-pham?id=" + sp.getIdSanPham() + "&msg=out_of_stock");
                } else if ("cart".equals(returnTo)) {
                    resp.sendRedirect(req.getContextPath() + "/khach-hang/gio-hang?msg=out_of_stock");
                } else {
                    resp.sendRedirect(req.getContextPath() + "/khach-hang/menu?msg=out_of_stock");
                }
                return false;
            }
            {
                boolean allowSugarIce = !Boolean.FALSE.equals(sp.getChoPhepDuongDa());
                boolean allowTopping = !Boolean.FALSE.equals(sp.getChoPhepTopping());
                String effectiveSugar = allowSugarIce ? (sugar != null && !sugar.isBlank() ? sugar.trim() : "100%") : "Không áp dụng";
                String effectiveIce = allowSugarIce ? (ice != null && !ice.isBlank() ? ice.trim() : "100%") : "Không áp dụng";

                List<Topping> selectedToppings = new ArrayList<>();
                Set<Integer> seenTp = new TreeSet<>();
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
                    return false;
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
            return false;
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
                boolean priceChanged = refreshCartPricesAndAvailability(cart);
                consolidateCart(cart);
                if (cart.isEmpty()) {
                    session.setAttribute("cartExplicitlyCleared", Boolean.TRUE);
                } else {
                    session.removeAttribute("cartExplicitlyCleared");
                }
                syncCartBadge(session, cart);
                writeCartCookie(req, resp, cart);
                String targetMsg = priceChanged ? "price_changed" : "qty_updated";
                resp.sendRedirect(req.getContextPath() + "/khach-hang/gio-hang?msg=" + targetMsg);
                return false;
            }
            resp.sendRedirect(req.getContextPath() + "/khach-hang/gio-hang?msg=qty_updated");
            return false;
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
            return false;
        }

        if ("clear".equals(action)) {
            cart.clear();
            session.setAttribute("cartExplicitlyCleared", Boolean.TRUE);
            syncCartBadge(session, cart);
            writeCartCookie(req, resp, cart);
            String dest = "menu".equals(ParamUtil.getString(req, "returnTo")) ? "/khach-hang/menu" : "/khach-hang/gio-hang";
            resp.sendRedirect(req.getContextPath() + dest);
            return false;
        }

        if ("prepare-checkout".equals(action)) {
            String[] selectedIndices = req.getParameterValues("selectedIndices");
            List<WebCartItem> selectedItems = new ArrayList<>();
            Set<Integer> seenIdx = new HashSet<>();
            if (selectedIndices != null) {
                for (String idxStr : selectedIndices) {
                    try {
                        int idx = Integer.parseInt(idxStr.trim());
                        if (idx >= 0 && idx < cart.size() && seenIdx.add(idx)) {
                            selectedItems.add(copyCartItem(cart.get(idx)));
                        }
                    } catch (Exception ignored) {
                    }
                }
            }
            if (selectedItems.isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/khach-hang/gio-hang?msg=no_selection");
                return false;
            }
            boolean selectedChanged = refreshCartPricesAndAvailability(selectedItems);
            consolidateCart(selectedItems);
            Set<String> selectedSigs = new HashSet<>();
            for (WebCartItem item : selectedItems) {
                selectedSigs.add(buildCartSignature(item.getDetail(), item.getToppings()));
            }
            boolean cartChanged = refreshCartPricesAndAvailability(cart);
            consolidateCart(cart);
            if (cartChanged) {
                if (cart.isEmpty()) {
                    session.setAttribute("cartExplicitlyCleared", Boolean.TRUE);
                }
                syncCartBadge(session, cart);
                writeCartCookie(req, resp, cart);
            }
            if (selectedItems.isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/khach-hang/gio-hang?msg=price_changed");
                return false;
            }
            session.setAttribute("checkoutItems", selectedItems);
            session.setAttribute("checkoutSelectedSignatures", selectedSigs);
            session.setAttribute("checkoutMode", "FROM_CART");
            session.removeAttribute("pendingQrCheckout");
            resp.sendRedirect(req.getContextPath() + "/khach-hang/thanh-toan" + (selectedChanged ? "?msg=price_changed" : ""));
            return false;
        }

        if ("checkout".equals(action)) {
            boolean cartChanged = refreshCartPricesAndAvailability(cart);
            consolidateCart(cart);
            if (cartChanged) {
                if (cart.isEmpty()) {
                    session.setAttribute("cartExplicitlyCleared", Boolean.TRUE);
                }
                syncCartBadge(session, cart);
                writeCartCookie(req, resp, cart);
            }
            if (cart.isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/khach-hang/gio-hang" + (cartChanged ? "?msg=price_changed" : "?msg=empty"));
                return false;
            }
            List<WebCartItem> allItems = new ArrayList<>();
            Set<String> allSigs = new HashSet<>();
            for (WebCartItem item : cart) {
                allItems.add(copyCartItem(item));
                allSigs.add(buildCartSignature(item.getDetail(), item.getToppings()));
            }
            session.setAttribute("checkoutItems", allItems);
            session.setAttribute("checkoutSelectedSignatures", allSigs);
            session.setAttribute("checkoutMode", "FROM_CART");
            if (cartChanged) {
                resp.sendRedirect(req.getContextPath() + "/khach-hang/thanh-toan?msg=price_changed");
                return false;
            }
            return true;
        }
        return false;
    }
}
