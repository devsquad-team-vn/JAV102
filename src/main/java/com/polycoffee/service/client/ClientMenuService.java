package com.polycoffee.service.client;

import com.polycoffee.dao.DanhMucDAO;
import com.polycoffee.dao.DonHangDAO;
import com.polycoffee.dao.KichCoSanPhamDAO;
import com.polycoffee.dao.SanPhamDAO;
import com.polycoffee.dao.ToppingDAO;
import com.polycoffee.dto.WebCartItem;
import com.polycoffee.entity.DanhMuc;
import com.polycoffee.entity.DonHang;
import com.polycoffee.entity.KichCoSanPham;
import com.polycoffee.entity.SanPham;
import com.polycoffee.entity.Topping;
import com.polycoffee.util.ParamUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

/**
 * Service xu ly Menu dat mon Online, Chi tiet san pham va map du lieu dung chung cho kenh Khach hang.
 * @author Nam (Nhóm PolyCoffee - JAV102)
 */
public class ClientMenuService {

    private static final int MENU_PAGE_SIZE = 9;
    private static final int REVIEW_PAGE_SIZE = 5;

    private final DanhMucDAO danhMucDAO = new DanhMucDAO();
    private final SanPhamDAO sanPhamDAO = new SanPhamDAO();
    private final KichCoSanPhamDAO kichCoDAO = new KichCoSanPhamDAO();
    private final ToppingDAO toppingDAO = new ToppingDAO();
    private final DonHangDAO donHangDAO = new DonHangDAO();
    private final ClientCartService cartService;

    public ClientMenuService(ClientCartService cartService) {
        this.cartService = cartService;
    }

    public void populateSharedProductMaps(HttpServletRequest req) {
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
        req.setAttribute("ratingSummaryMap", donHangDAO.findProductRatingSummaryMap());
    }

    public void showMenu(HttpServletRequest req, HttpServletResponse resp)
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
        Set<Integer> activeCatIds = new HashSet<>();
        for (DanhMuc dm : categories) {
            if (dm.getIdDanhMuc() != null) {
                activeCatIds.add(dm.getIdDanhMuc());
            }
        }
        populateSharedProductMaps(req);
        @SuppressWarnings("unchecked")
        Map<Integer, List<KichCoSanPham>> sMap = (Map<Integer, List<KichCoSanPham>>) req.getAttribute("sizeMap");

        String kwLower = keyword != null ? keyword.trim().toLowerCase() : "";
        List<SanPham> filteredDrinks = new ArrayList<>();
        for (SanPham sp : sanPhamDAO.findAll()) {
            if (sp.getIdDanhMuc() == null || !activeCatIds.contains(sp.getIdDanhMuc())) {
                continue;
            }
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
            Comparator<SanPham> cmp = Comparator.comparingLong(sp -> {
                List<KichCoSanPham> list = sMap != null ? sMap.get(sp.getIdSanPham()) : null;
                return (list != null && !list.isEmpty() && list.get(0).getGiaBan() != null)
                        ? list.get(0).getGiaBan() : Long.MAX_VALUE;
            });
            if ("price_desc".equalsIgnoreCase(sort)) {
                cmp = cmp.reversed();
            }
            filteredDrinks.sort(cmp);
        } else if ("newest".equalsIgnoreCase(sort)) {
            filteredDrinks.sort(Comparator
                    .comparing((SanPham sp) -> Boolean.TRUE.equals(sp.getLaMonMoi())).reversed()
                    .thenComparing(SanPham::getIdSanPham, Comparator.reverseOrder()));
        } else if ("best_seller".equalsIgnoreCase(sort)) {
            filteredDrinks.sort(Comparator
                    .comparing((SanPham sp) -> Boolean.TRUE.equals(sp.getLaMonBanChay())).reversed()
                    .thenComparingInt(SanPham::getIdSanPham));
        } else {
            filteredDrinks.sort(Comparator
                    .comparing((SanPham sp) -> Boolean.TRUE.equals(sp.getLaMonBanChay())).reversed()
                    .thenComparing(Comparator.comparing((SanPham sp) -> Boolean.TRUE.equals(sp.getLaMonMoi())).reversed())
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
        List<WebCartItem> cart = cartService.getOrCreateCart(session);
        boolean priceChanged = cartService.refreshCartPricesAndAvailability(cart);
        cartService.consolidateCart(cart);
        long cartSubtotal = cartService.syncCartBadge(session, cart);
        if (priceChanged) {
            if (cart.isEmpty()) {
                session.setAttribute("cartExplicitlyCleared", Boolean.TRUE);
            }
            cartService.writeCartCookie(req, resp, cart);
        }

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

    public void showProductDetail(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int id = ParamUtil.getInt(req, "id");
        SanPham drink = id > 0 ? sanPhamDAO.findById(id) : null;
        if (drink == null || "DISCONTINUED".equals(drink.getTrangThai())) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/menu");
            return;
        }
        DanhMuc category = drink.getIdDanhMuc() != null ? danhMucDAO.findById(drink.getIdDanhMuc()) : null;
        if (category == null || !"ACTIVE".equals(category.getTrangThai())) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/menu");
            return;
        }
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

        int rawStar = ParamUtil.getInt(req, "star");
        int selectedStar = (rawStar >= 1 && rawStar <= 5) ? rawStar : 0;
        int reviewPage = Math.max(1, ParamUtil.getInt(req, "reviewPage"));

        List<Map<String, Object>> allReviews = donHangDAO.findProductReviews(drink.getIdSanPham(), 500);
        int ratingCount = allReviews.size();
        int[] starBucket = new int[6];
        int starSum = 0;
        List<Map<String, Object>> filteredReviews = new ArrayList<>();
        for (Map<String, Object> rev : allReviews) {
            Object starObj = rev.get("stars");
            int s = starObj instanceof Number ? ((Number) starObj).intValue() : 0;
            if (s >= 1 && s <= 5) {
                starBucket[s]++;
                starSum += s;
            }
            if (selectedStar == 0 || s == selectedStar) {
                filteredReviews.add(rev);
            }
        }
        double ratingAvg = ratingCount > 0 ? Math.round(((double) starSum / ratingCount) * 10.0) / 10.0 : 0.0;
        String ratingAvgText = String.format(Locale.US, "%.1f", ratingAvg);
        int ratingRoundedStars = (int) Math.round(ratingAvg);
        List<Map<String, Object>> starBreakdown = new ArrayList<>();
        for (int s = 5; s >= 1; s--) {
            Map<String, Object> row = new HashMap<>();
            row.put("star", s);
            row.put("count", starBucket[s]);
            row.put("percent", ratingCount > 0 ? Math.round(starBucket[s] * 100.0 / ratingCount) : 0L);
            starBreakdown.add(row);
        }

        int filteredReviewCount = filteredReviews.size();
        int reviewTotalPages = Math.max(1, (int) Math.ceil((double) filteredReviewCount / REVIEW_PAGE_SIZE));
        if (reviewPage > reviewTotalPages) {
            reviewPage = reviewTotalPages;
        }
        int rFrom = Math.min(filteredReviewCount, (reviewPage - 1) * REVIEW_PAGE_SIZE);
        int rTo = Math.min(filteredReviewCount, rFrom + REVIEW_PAGE_SIZE);
        List<Map<String, Object>> displayReviews = new ArrayList<>(filteredReviews.subList(rFrom, rTo));

        HttpSession session = req.getSession();
        List<WebCartItem> cart = cartService.getOrCreateCart(session);
        boolean priceChanged = cartService.refreshCartPricesAndAvailability(cart);
        cartService.consolidateCart(cart);
        long cartSubtotal = cartService.syncCartBadge(session, cart);
        if (priceChanged) {
            if (cart.isEmpty()) {
                session.setAttribute("cartExplicitlyCleared", Boolean.TRUE);
            }
            cartService.writeCartCookie(req, resp, cart);
        }

        req.setAttribute("drink", drink);
        req.setAttribute("category", category);
        req.setAttribute("sizes", sizes);
        req.setAttribute("relatedDrinks", relatedDrinks);
        req.setAttribute("productReviews", displayReviews);
        req.setAttribute("ratingCount", ratingCount);
        req.setAttribute("ratingAvgText", ratingAvgText);
        req.setAttribute("ratingRoundedStars", ratingRoundedStars);
        req.setAttribute("starBreakdown", starBreakdown);
        req.setAttribute("selectedStar", selectedStar);
        req.setAttribute("filteredReviewCount", filteredReviewCount);
        req.setAttribute("reviewPage", reviewPage);
        req.setAttribute("reviewTotalPages", reviewTotalPages);
        req.setAttribute("reviewDisplayFrom", filteredReviewCount == 0 ? 0 : rFrom + 1);
        req.setAttribute("reviewDisplayTo", rTo);
        req.setAttribute("cartSubtotal", cartSubtotal);
        req.getRequestDispatcher("/views/client/product-detail.jsp").forward(req, resp);
    }
}
