package com.polycoffee.servlet;

import com.polycoffee.dao.DanhMucDAO;
import com.polycoffee.dao.DonHangDAO;
import com.polycoffee.dao.KhuyenMaiDAO;
import com.polycoffee.dao.KichCoSanPhamDAO;
import com.polycoffee.dao.SanPhamDAO;
import com.polycoffee.dao.ToppingDAO;
import com.polycoffee.dao.ViVoucherKhachHangDAO;
import com.polycoffee.entity.DanhMuc;
import com.polycoffee.entity.KhachHang;
import com.polycoffee.entity.KhuyenMai;
import com.polycoffee.entity.KichCoSanPham;
import com.polycoffee.entity.SanPham;
import com.polycoffee.entity.ViVoucherKhachHang;
import com.polycoffee.util.AuthUtil;
import com.polycoffee.util.ParamUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Servlet trang chu he thong PolyCoffee (hien thi thuc don noi bat 6 mon, 3 mon moi & dieu huong nhanh).
 *
 * @author Kiệt (Nhóm PolyCoffee - JAV102)
 */
@WebServlet({"/trang-chu", "/home"})
public class HomeServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final int FEATURED_LIMIT = 6;
    private static final int NEW_LIMIT = 3;

    private final DanhMucDAO danhMucDAO = new DanhMucDAO();
    private final SanPhamDAO sanPhamDAO = new SanPhamDAO();
    private final KichCoSanPhamDAO kichCoDAO = new KichCoSanPhamDAO();
    private final ToppingDAO toppingDAO = new ToppingDAO();
    private final KhuyenMaiDAO khuyenMaiDAO = new KhuyenMaiDAO();
    private final ViVoucherKhachHangDAO viDAO = new ViVoucherKhachHangDAO();
    private final DonHangDAO donHangDAO = new DonHangDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("AUTH_ERROR") != null) {
            request.setAttribute("authError", session.getAttribute("AUTH_ERROR"));
            session.removeAttribute("AUTH_ERROR");
        }

        int categoryId = ParamUtil.getInt(request, "categoryId");
        List<DanhMuc> categories = danhMucDAO.findBySql(
                "SELECT * FROM dbo.DANH_MUC WHERE trang_thai = 'ACTIVE' ORDER BY thu_tu_hien_thi ASC, id_danh_muc ASC");
        List<SanPham> rawAvailable = sanPhamDAO.findBySql(
                "SELECT sp.* FROM dbo.SAN_PHAM sp "
                        + "JOIN dbo.DANH_MUC dm ON sp.id_danh_muc = dm.id_danh_muc "
                        + "WHERE dm.trang_thai = 'ACTIVE' AND sp.trang_thai = 'AVAILABLE' "
                        + "ORDER BY sp.la_mon_ban_chay DESC, sp.thu_tu_hien_thi ASC, sp.id_san_pham ASC");
        List<KhuyenMai> rawVouchers = khuyenMaiDAO.findBySql(
                "SELECT * FROM dbo.KHUYEN_MAI WHERE trang_thai = 'ACTIVE' ORDER BY thu_tu_hien_thi ASC, id_khuyen_mai DESC");

        Map<Integer, Integer> ownedTotalMap = new HashMap<>();
        Map<Integer, Integer> unusedCountMap = new HashMap<>();
        if (session != null && session.getAttribute("customer") instanceof KhachHang) {
            KhachHang loggedCust = (KhachHang) session.getAttribute("customer");
            for (ViVoucherKhachHang w : viDAO.findByKhachHang(loggedCust.getIdKhachHang())) {
                if (w.getIdKhuyenMai() == null) continue;
                ownedTotalMap.merge(w.getIdKhuyenMai(), 1, Integer::sum);
                String status = w.getTrangThai() != null ? w.getTrangThai().trim().toUpperCase() : "UNUSED";
                if ("UNUSED".equals(status)) {
                    unusedCountMap.merge(w.getIdKhuyenMai(), 1, Integer::sum);
                }
            }
        }

        List<KhuyenMai> activeVouchers = new ArrayList<>();
        Date nowHome = new Date();
        for (KhuyenMai km : rawVouchers) {
            String scope = km.getPhamViApDung() != null ? km.getPhamViApDung().trim().toUpperCase() : "ALL";
            boolean webWalletEligible = !"POS".equals(scope) && !"PRIVATE".equals(scope);
            boolean inTime = (km.getNgayBatDau() == null || !nowHome.before(km.getNgayBatDau()))
                    && (km.getNgayKetThuc() == null || !nowHome.after(km.getNgayKetThuc()));
            int used = km.getSoLuotDaDung() != null ? km.getSoLuotDaDung() : 0;
            boolean hasQuota = km.getTongLuotPhatHanh() == null || used < km.getTongLuotPhatHanh();
            int owned = ownedTotalMap.getOrDefault(km.getIdKhuyenMai(), 0);
            int unusedOwned = unusedCountMap.getOrDefault(km.getIdKhuyenMai(), 0);
            int maxPerCust = km.getGioiHanMoiKhach() != null ? km.getGioiHanMoiKhach() : 1;
            boolean alreadySavedOrMaxed = (unusedOwned > 0) || (owned >= maxPerCust);
            if (webWalletEligible && inTime && hasQuota && !alreadySavedOrMaxed) {
                activeVouchers.add(km);
            }
        }

        Map<Integer, List<KichCoSanPham>> allAvailableSizes = new HashMap<>();
        for (KichCoSanPham kc : kichCoDAO.findAll()) {
            if ("AVAILABLE".equals(kc.getTrangThai())) {
                allAvailableSizes.computeIfAbsent(kc.getIdSanPham(), k -> new ArrayList<>()).add(kc);
            }
        }
        Map<Integer, List<KichCoSanPham>> sizeMap = new HashMap<>();
        List<SanPham> allAvailable = new ArrayList<>();
        for (SanPham sp : rawAvailable) {
            List<KichCoSanPham> availSizes = allAvailableSizes.get(sp.getIdSanPham());
            if (availSizes != null && !availSizes.isEmpty()) {
                sizeMap.put(sp.getIdSanPham(), availSizes);
                allAvailable.add(sp);
            }
        }

        List<SanPham> categoryDrinks = new ArrayList<>();
        for (SanPham sp : allAvailable) {
            if (categoryId <= 0 || Integer.valueOf(categoryId).equals(sp.getIdDanhMuc())) {
                categoryDrinks.add(sp);
            }
        }
        List<SanPham> featuredDrinks = categoryDrinks.subList(0, Math.min(FEATURED_LIMIT, categoryDrinks.size()));

        List<SanPham> allBestSellers = new ArrayList<>();
        for (SanPham sp : allAvailable) {
            if (Boolean.TRUE.equals(sp.getLaMonBanChay())) {
                allBestSellers.add(sp);
            }
        }
        List<SanPham> bestSellerDrinks = allBestSellers.subList(0, Math.min(NEW_LIMIT, allBestSellers.size()));

        List<SanPham> allNewDrinks = new ArrayList<>();
        for (SanPham sp : allAvailable) {
            if (Boolean.TRUE.equals(sp.getLaMonMoi())) {
                allNewDrinks.add(sp);
            }
        }
        allNewDrinks.sort(Comparator
                .comparingInt((SanPham sp) -> sp.getThuTuHienThi() != null ? sp.getThuTuHienThi() : Integer.MAX_VALUE)
                .thenComparing(Comparator.comparingInt(SanPham::getIdSanPham).reversed()));
        List<SanPham> newDrinks = allNewDrinks.subList(0, Math.min(NEW_LIMIT, allNewDrinks.size()));

        request.setAttribute("categories", categories);
        request.setAttribute("drinks", featuredDrinks);
        request.setAttribute("bestSellerDrinks", bestSellerDrinks);
        request.setAttribute("newDrinks", newDrinks);
        request.setAttribute("activeVouchers", activeVouchers);
        request.setAttribute("sizeMap", sizeMap);
        request.setAttribute("ratingSummaryMap", donHangDAO.findProductRatingSummaryMap());
        request.setAttribute("toppingsCount", toppingDAO.findAll().size());
        request.setAttribute("selectedCategoryId", categoryId);
        request.setAttribute("totalAvailableDrinks", allAvailable.size());
        request.setAttribute("totalCategoryDrinks", categoryDrinks.size());
        request.setAttribute("isLoggedIn", AuthUtil.isAuthenticated(request));
        request.setAttribute("isManager", AuthUtil.isManager(request));
        request.getRequestDispatcher("/views/home/index.jsp").forward(request, response);
    }
}
