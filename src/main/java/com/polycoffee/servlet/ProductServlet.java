package com.polycoffee.servlet;

import com.polycoffee.dao.DanhMucDAO;
import com.polycoffee.dao.KichCoSanPhamDAO;
import com.polycoffee.dao.SanPhamDAO;
import com.polycoffee.dao.ToppingDAO;
import com.polycoffee.entity.DanhMuc;
import com.polycoffee.entity.KichCoSanPham;
import com.polycoffee.entity.SanPham;
import com.polycoffee.entity.Topping;
import com.polycoffee.util.ParamUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

/**
 * Servlet Trang San pham & Chi tiet San pham cho khach hang trong Lab 5.
 * Ho tro tim kiem theo tu khoa/danh muc, loc Mon ban chay/Mon moi, sap xep gia va xem Size S/M/L + Topping.
 *
 * @author Kiệt (Nhóm PolyCoffee - JAV102)
 */
@WebServlet({"/san-pham", "/san-pham/chi-tiet", "/menu"})
public class ProductServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final int PAGE_SIZE = 9;

    private final SanPhamDAO sanPhamDAO = new SanPhamDAO();
    private final DanhMucDAO danhMucDAO = new DanhMucDAO();
    private final KichCoSanPhamDAO kichCoDAO = new KichCoSanPhamDAO();
    private final ToppingDAO toppingDAO = new ToppingDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String uri = req.getRequestURI();
        if (uri.contains("/chi-tiet")) {
            showDetail(req, resp);
            return;
        }
        showCatalog(req, resp);
    }

    private void showCatalog(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String keyword = ParamUtil.getString(req, "keyword");
        int categoryId = ParamUtil.getInt(req, "categoryId");
        String filter = ParamUtil.getString(req, "filter");
        String sort = ParamUtil.getString(req, "sort");
        int page = Math.max(1, ParamUtil.getInt(req, "page"));

        if (filter == null || filter.isBlank()) {
            filter = "all";
        }
        if (sort == null || sort.isBlank()) {
            sort = "default";
        }

        List<DanhMuc> categories = danhMucDAO.findBySql(
                "SELECT * FROM dbo.DANH_MUC WHERE trang_thai = 'ACTIVE' ORDER BY thu_tu_hien_thi ASC");
        Map<Integer, String> catNameMap = new HashMap<>();
        for (DanhMuc dm : categories) {
            catNameMap.put(dm.getIdDanhMuc(), dm.getTenDanhMuc());
        }

        List<SanPham> availableDrinks = sanPhamDAO.findBySql(
                "SELECT * FROM dbo.SAN_PHAM WHERE trang_thai = 'AVAILABLE' ORDER BY la_mon_ban_chay DESC, id_san_pham ASC");

        String kwNorm = keyword != null ? keyword.trim().toLowerCase(Locale.ROOT) : "";
        List<SanPham> filtered = new ArrayList<>();
        for (SanPham sp : availableDrinks) {
            if (!kwNorm.isEmpty()) {
                String ten = sp.getTenSanPham() != null ? sp.getTenSanPham().toLowerCase(Locale.ROOT) : "";
                String ma = sp.getMaSanPham() != null ? sp.getMaSanPham().toLowerCase(Locale.ROOT) : "";
                if (!ten.contains(kwNorm) && !ma.contains(kwNorm)) {
                    continue;
                }
            }
            if (categoryId > 0 && (sp.getIdDanhMuc() == null || sp.getIdDanhMuc() != categoryId)) {
                continue;
            }
            if ("hot".equals(filter) && !Boolean.TRUE.equals(sp.getLaMonBanChay())) {
                continue;
            }
            if ("new".equals(filter) && !Boolean.TRUE.equals(sp.getLaMonMoi())) {
                continue;
            }
            filtered.add(sp);
        }

        Map<Integer, List<KichCoSanPham>> sizeMap = new HashMap<>();
        Map<Integer, Long> minPriceMap = new HashMap<>();
        for (SanPham sp : filtered) {
            List<KichCoSanPham> sizes = kichCoDAO.findBySanPham(sp.getIdSanPham());
            sizeMap.put(sp.getIdSanPham(), sizes);
            long minPrice = Long.MAX_VALUE;
            for (KichCoSanPham kc : sizes) {
                if (kc.getGiaBan() != null && kc.getGiaBan() < minPrice) {
                    minPrice = kc.getGiaBan();
                }
            }
            minPriceMap.put(sp.getIdSanPham(), minPrice == Long.MAX_VALUE ? 0L : minPrice);
        }

        if ("price_asc".equals(sort)) {
            filtered.sort(Comparator.comparingLong(sp -> minPriceMap.getOrDefault(sp.getIdSanPham(), 0L)));
        } else if ("price_desc".equals(sort)) {
            filtered.sort((a, b) -> Long.compare(
                    minPriceMap.getOrDefault(b.getIdSanPham(), 0L),
                    minPriceMap.getOrDefault(a.getIdSanPham(), 0L)));
        }

        int totalItems = filtered.size();
        int totalPages = Math.max(1, (int) Math.ceil((double) totalItems / PAGE_SIZE));
        if (page > totalPages) {
            page = totalPages;
        }
        int fromIdx = (page - 1) * PAGE_SIZE;
        int toIdx = Math.min(fromIdx + PAGE_SIZE, totalItems);
        List<SanPham> pageItems = fromIdx < toIdx ? filtered.subList(fromIdx, toIdx) : new ArrayList<>();

        req.setAttribute("categories", categories);
        req.setAttribute("catNameMap", catNameMap);
        req.setAttribute("drinks", pageItems);
        req.setAttribute("sizeMap", sizeMap);
        req.setAttribute("minPriceMap", minPriceMap);
        req.setAttribute("totalAvailableCount", availableDrinks.size());
        req.setAttribute("keyword", keyword);
        req.setAttribute("categoryId", categoryId);
        req.setAttribute("filter", filter);
        req.setAttribute("sort", sort);
        req.setAttribute("currentPage", page);
        req.setAttribute("totalPages", totalPages);
        req.setAttribute("totalItems", totalItems);
        req.getRequestDispatcher("/views/product/list.jsp").forward(req, resp);
    }

    private void showDetail(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int id = ParamUtil.getInt(req, "id");
        SanPham drink = id > 0 ? sanPhamDAO.findById(id) : null;
        if (drink == null || "DISCONTINUED".equalsIgnoreCase(drink.getTrangThai())) {
            resp.sendRedirect(req.getContextPath() + "/san-pham");
            return;
        }

        DanhMuc category = drink.getIdDanhMuc() != null ? danhMucDAO.findById(drink.getIdDanhMuc()) : null;
        List<KichCoSanPham> sizes = kichCoDAO.findBySanPham(drink.getIdSanPham());

        List<Topping> activeToppings = new ArrayList<>();
        if (Boolean.TRUE.equals(drink.getChoPhepTopping())) {
            for (Topping tp : toppingDAO.findAll()) {
                if ("AVAILABLE".equalsIgnoreCase(tp.getTrangThai())) {
                    activeToppings.add(tp);
                }
            }
        }

        List<SanPham> relatedDrinks = new ArrayList<>();
        Map<Integer, List<KichCoSanPham>> relatedSizeMap = new HashMap<>();
        if (drink.getIdDanhMuc() != null) {
            List<SanPham> sameCat = sanPhamDAO.findBySql(
                    "SELECT * FROM dbo.SAN_PHAM WHERE trang_thai = 'AVAILABLE' AND id_danh_muc = ? AND id_san_pham <> ? ORDER BY la_mon_ban_chay DESC, id_san_pham ASC",
                    drink.getIdDanhMuc(), drink.getIdSanPham());
            for (SanPham sp : sameCat) {
                if (relatedDrinks.size() >= 3) {
                    break;
                }
                relatedDrinks.add(sp);
                relatedSizeMap.put(sp.getIdSanPham(), kichCoDAO.findBySanPham(sp.getIdSanPham()));
            }
        }

        req.setAttribute("drink", drink);
        req.setAttribute("category", category);
        req.setAttribute("sizes", sizes);
        req.setAttribute("toppings", activeToppings);
        req.setAttribute("relatedDrinks", relatedDrinks);
        req.setAttribute("relatedSizeMap", relatedSizeMap);
        req.getRequestDispatcher("/views/product/detail.jsp").forward(req, resp);
    }
}
