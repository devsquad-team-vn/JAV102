package com.polycoffee.servlet;

import com.polycoffee.dao.ChiTietDonHangDAO;
import com.polycoffee.dao.DanhMucDAO;
import com.polycoffee.dao.KichCoSanPhamDAO;
import com.polycoffee.dao.NhatKyHeThongDAO;
import com.polycoffee.dao.SanPhamDAO;
import com.polycoffee.entity.DanhMuc;
import com.polycoffee.entity.KichCoSanPham;
import com.polycoffee.entity.NhanVien;
import com.polycoffee.entity.NhatKyHeThong;
import com.polycoffee.entity.SanPham;
import com.polycoffee.util.AuthUtil;
import com.polycoffee.util.CodeGeneratorUtil;
import com.polycoffee.util.FileUtil;
import com.polycoffee.util.ParamUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;

import java.io.IOException;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Servlet quan ly CRUD do uong va tim kiem ket hop phan trang 10 mon/trang (Slide 5 & Lab 5 - Bai 1).
 *
 * @author Khoa (Nhóm PolyCoffee - JAV102)
 */
@MultipartConfig(maxFileSize = 5 * 1024 * 1024)
@WebServlet({"/manager/drinks", "/manager/drinks/add", "/manager/drinks/edit", "/manager/drinks/delete"})
public class DrinkServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final int PAGE_SIZE = 10;

    private final SanPhamDAO sanPhamDAO = new SanPhamDAO();
    private final DanhMucDAO danhMucDAO = new DanhMucDAO();
    private final KichCoSanPhamDAO kichCoDAO = new KichCoSanPhamDAO();
    private final ChiTietDonHangDAO ctDonHangDAO = new ChiTietDonHangDAO();
    private final NhatKyHeThongDAO nhatKyDAO = new NhatKyHeThongDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String uri = req.getRequestURI();
        List<DanhMuc> categories = danhMucDAO.findAll();
        req.setAttribute("categories", categories);

        if (uri.contains("/add") || uri.contains("/edit")) {
            int id = ParamUtil.getInt(req, "id");
            if (uri.contains("/edit")) {
                SanPham drink = id > 0 ? sanPhamDAO.findById(id) : null;
                if (drink == null) {
                    resp.sendRedirect(req.getContextPath() + "/manager/drinks?msg=notfound");
                    return;
                }
                req.setAttribute("drink", drink);
                populateSizeAttributes(req, id);
            }
            req.getRequestDispatcher("/views/drink/drink-form.jsp").forward(req, resp);
            return;
        }

        getDrinksManager(req, categories);
        req.getRequestDispatcher("/views/drink/manager-list.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String uri = req.getRequestURI();
        if (uri.contains("/add")) {
            create(req, resp);
        } else if (uri.contains("/edit")) {
            edit(req, resp);
        } else if (uri.contains("/delete")) {
            delete(req, resp);
        } else {
            resp.sendRedirect(req.getContextPath() + "/manager/drinks");
        }
    }

    private void getDrinksManager(HttpServletRequest req, List<DanhMuc> categories) {
        String keyword = ParamUtil.getString(req, "keyword");
        int categoryId = ParamUtil.getInt(req, "categoryId");
        String status = ParamUtil.getString(req, "status");
        int page = Math.max(1, ParamUtil.getInt(req, "page"));

        int totalItems = sanPhamDAO.countFiltered(keyword, categoryId > 0 ? categoryId : null, status);
        int totalPages = Math.max(1, (int) Math.ceil((double) totalItems / PAGE_SIZE));
        if (page > totalPages) {
            page = totalPages;
        }

        List<SanPham> drinks = sanPhamDAO.searchAndPaginate(
                keyword, categoryId > 0 ? categoryId : null, status, page, PAGE_SIZE);

        Map<Integer, String> catNameMap = new HashMap<>();
        Map<Integer, String> catStatusMap = new HashMap<>();
        for (DanhMuc dm : categories) {
            catNameMap.put(dm.getIdDanhMuc(), dm.getTenDanhMuc());
            catStatusMap.put(dm.getIdDanhMuc(), dm.getTrangThai());
        }
        Map<Integer, Long> firstPriceByDrink = new HashMap<>();
        for (KichCoSanPham kc : kichCoDAO.findAll()) {
            firstPriceByDrink.putIfAbsent(kc.getIdSanPham(), kc.getGiaBan());
        }
        Map<Integer, Long> priceMap = new HashMap<>();
        for (SanPham sp : drinks) {
            priceMap.put(sp.getIdSanPham(), firstPriceByDrink.getOrDefault(sp.getIdSanPham(), 0L));
        }

        req.setAttribute("drinks", drinks);
        req.setAttribute("catNameMap", catNameMap);
        req.setAttribute("catStatusMap", catStatusMap);
        req.setAttribute("priceMap", priceMap);
        req.setAttribute("keyword", keyword);
        req.setAttribute("categoryId", categoryId);
        req.setAttribute("status", status);
        req.setAttribute("currentPage", page);
        req.setAttribute("totalPages", totalPages);
        req.setAttribute("totalItems", totalItems);
    }

    private SanPham getDrinkFromRequestAndValidate(HttpServletRequest req, HttpServletResponse resp, boolean isEdit)
            throws ServletException, IOException {
        int id = ParamUtil.getInt(req, "idSanPham");
        String ma = ParamUtil.getString(req, "maSanPham");
        int categoryId = ParamUtil.getInt(req, "idDanhMuc");
        String ten = ParamUtil.getString(req, "tenSanPham");
        String moTa = ParamUtil.getString(req, "moTa");
        long price = ParamUtil.getLong(req, "giaBan");
        boolean duongDa = ParamUtil.getBoolean(req, "choPhepDuongDa");
        boolean topping = ParamUtil.getBoolean(req, "choPhepTopping");
        boolean banChay = ParamUtil.getBoolean(req, "laMonBanChay");
        boolean monMoi = ParamUtil.getBoolean(req, "laMonMoi");
        int thuTu = ParamUtil.getInt(req, "thuTuHienThi");
        String trangThai = ParamUtil.getString(req, "trangThai");
        String rawS = ParamUtil.getString(req, "giaSizeS");
        String rawL = ParamUtil.getString(req, "giaSizeL");

        boolean hasError = false;
        if (categoryId <= 0) {
            req.setAttribute("errorCategory", "Vui lòng chọn danh mục!");
            hasError = true;
        }
        if (ten == null || ten.isBlank()) {
            req.setAttribute("errorName", "Tên đồ uống không được để trống!");
            hasError = true;
        }
        if (price <= 0) {
            req.setAttribute("errorPrice", "Giá bán mặc định phải lớn hơn 0!");
            hasError = true;
        }
        if ((rawS != null && !rawS.isBlank() && ParamUtil.getLong(req, "giaSizeS") < 0L)
                || (rawL != null && !rawL.isBlank() && ParamUtil.getLong(req, "giaSizeL") < 0L)) {
            req.setAttribute("error", "Giá các kích cỡ (Size S / Size L) không được âm!");
            req.setAttribute("errorPrice", "Giá kích cỡ không được âm!");
            hasError = true;
        }
        if (thuTu < 0) {
            req.setAttribute("error", "Thứ tự hiển thị phải lớn hơn hoặc bằng 0!");
            hasError = true;
        }

        String imagePath = ParamUtil.getString(req, "existingImage");
        Part imagePart = null;
        try {
            imagePart = req.getPart("image");
        } catch (ServletException | IllegalStateException ignored) {
        }
        if (imagePart != null && imagePart.getSize() > 0) {
            String uploaded = FileUtil.upload(req, "image");
            if (uploaded != null && !uploaded.isBlank()) {
                imagePath = uploaded;
            }
        }
        if (imagePath == null || imagePath.isBlank()) {
            imagePath = "/assets/img/no-image.svg";
        }
        if (ma == null || ma.isBlank()) {
            if (isEdit && id > 0) {
                SanPham existing = sanPhamDAO.findById(id);
                ma = existing != null ? existing.getMaSanPham() : CodeGeneratorUtil.nextProductCode();
            } else {
                ma = CodeGeneratorUtil.nextProductCode();
            }
        }
        if (trangThai == null || trangThai.isBlank()) {
            trangThai = "AVAILABLE";
        }

        SanPham sp = SanPham.builder()
                .idSanPham(id > 0 ? id : null)
                .maSanPham(ma)
                .idDanhMuc(categoryId)
                .tenSanPham(ten)
                .hinhAnh(imagePath)
                .moTa(moTa)
                .choPhepDuongDa(duongDa)
                .choPhepTopping(topping)
                .laMonBanChay(banChay)
                .laMonMoi(monMoi)
                .thuTuHienThi(thuTu)
                .trangThai(trangThai)
                .ngayTao(new Date())
                .build();

        if (hasError) {
            req.setAttribute("categories", danhMucDAO.findAll());
            req.setAttribute("drink", sp);
            req.setAttribute("defaultPrice", price);
            req.getRequestDispatcher("/views/drink/drink-form.jsp").forward(req, resp);
            return null;
        }
        return sp;
    }

    private void create(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        SanPham sp = getDrinkFromRequestAndValidate(req, resp, false);
        if (sp == null) {
            return;
        }
        if (sanPhamDAO.findByMaSanPham(sp.getMaSanPham()) != null) {
            req.setAttribute("error", "Mã sản phẩm '" + sp.getMaSanPham() + "' đã tồn tại!");
            req.setAttribute("categories", danhMucDAO.findAll());
            req.setAttribute("drink", sp);
            req.getRequestDispatcher("/views/drink/drink-form.jsp").forward(req, resp);
            return;
        }
        if (!sanPhamDAO.findBySql("SELECT * FROM dbo.SAN_PHAM WHERE LOWER(ten_san_pham) = LOWER(?)", sp.getTenSanPham().trim()).isEmpty()) {
            req.setAttribute("error", "Tên đồ uống '" + sp.getTenSanPham().trim() + "' đã tồn tại!");
            req.setAttribute("categories", danhMucDAO.findAll());
            req.setAttribute("drink", sp);
            req.getRequestDispatcher("/views/drink/drink-form.jsp").forward(req, resp);
            return;
        }
        try {
            int rs = sanPhamDAO.create(sp);
            if (rs > 0) {
                SanPham saved = sanPhamDAO.findByMaSanPham(sp.getMaSanPham());
                if (saved != null) {
                    saveOrUpdateDrinkSizes(req, saved.getIdSanPham());
                }
                logAction(req, "CREATE_PRODUCT", sp.getMaSanPham(), null, "{\"ten_san_pham\":\"" + sp.getTenSanPham() + "\"}");
                resp.sendRedirect(req.getContextPath() + "/manager/drinks?msg=created");
            } else {
                resp.sendRedirect(req.getContextPath() + "/manager/drinks?msg=error");
            }
        } catch (Exception e) {
            req.setAttribute("error", "Không thể thêm đồ uống (mã hoặc tên đồ uống đã tồn tại)!");
            req.setAttribute("categories", danhMucDAO.findAll());
            req.setAttribute("drink", sp);
            req.getRequestDispatcher("/views/drink/drink-form.jsp").forward(req, resp);
        }
    }

    private void edit(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        SanPham sp = getDrinkFromRequestAndValidate(req, resp, true);
        if (sp == null) {
            return;
        }
        int editId = sp.getIdSanPham() != null ? sp.getIdSanPham() : 0;
        if (editId > 0 && !sanPhamDAO.findBySql(
                "SELECT * FROM dbo.SAN_PHAM WHERE LOWER(ten_san_pham) = LOWER(?) AND id_san_pham <> ?",
                sp.getTenSanPham().trim(), editId).isEmpty()) {
            req.setAttribute("error", "Tên đồ uống '" + sp.getTenSanPham().trim() + "' đã tồn tại!");
            req.setAttribute("categories", danhMucDAO.findAll());
            req.setAttribute("drink", sp);
            populateSizeAttributes(req, editId);
            req.getRequestDispatcher("/views/drink/drink-form.jsp").forward(req, resp);
            return;
        }
        try {
            SanPham oldDrink = sp.getIdSanPham() != null ? sanPhamDAO.findById(sp.getIdSanPham()) : null;
            String oldJson = oldDrink != null
                    ? "{\"ten_san_pham\":\"" + esc(oldDrink.getTenSanPham()) + "\",\"trang_thai\":\"" + oldDrink.getTrangThai() + "\"}"
                    : null;
            int rs = sanPhamDAO.update(sp);
            if (rs > 0) {
                saveOrUpdateDrinkSizes(req, sp.getIdSanPham());
                long price = ParamUtil.getLong(req, "giaBan");
                logAction(req, "UPDATE_PRODUCT", sp.getMaSanPham(), oldJson,
                        "{\"ten_san_pham\":\"" + esc(sp.getTenSanPham()) + "\",\"trang_thai\":\"" + sp.getTrangThai() + "\",\"gia_ban\":" + price + "}");
                resp.sendRedirect(req.getContextPath() + "/manager/drinks?msg=updated");
            } else {
                resp.sendRedirect(req.getContextPath() + "/manager/drinks?msg=error");
            }
        } catch (Exception e) {
            req.setAttribute("error", "Không thể cập nhật đồ uống (tên đồ uống có thể đã bị trùng)!");
            req.setAttribute("categories", danhMucDAO.findAll());
            req.setAttribute("drink", sp);
            populateSizeAttributes(req, editId);
            req.getRequestDispatcher("/views/drink/drink-form.jsp").forward(req, resp);
        }
    }

    private void populateSizeAttributes(HttpServletRequest req, int drinkId) {
        if (drinkId <= 0) {
            return;
        }
        List<KichCoSanPham> sizes = kichCoDAO.findBySanPham(drinkId);
        req.setAttribute("sizes", sizes);
        if (!sizes.isEmpty()) {
            req.setAttribute("defaultPrice", sizes.get(0).getGiaBan());
        }
        for (KichCoSanPham kc : sizes) {
            String n = kc.getTenKichCo() != null ? kc.getTenKichCo().trim().toUpperCase() : "";
            if (n.endsWith(" S") || "S".equals(n)) {
                req.setAttribute("sizeS", kc);
            } else if (n.endsWith(" M") || "M".equals(n) || n.contains("TIÊU CHUẨN") || n.contains("TIEU CHUAN")) {
                req.setAttribute("sizeM", kc);
                req.setAttribute("defaultPrice", kc.getGiaBan());
            } else if (n.endsWith(" L") || "L".equals(n)) {
                req.setAttribute("sizeL", kc);
            }
        }
    }

    private void saveOrUpdateDrinkSizes(HttpServletRequest req, int drinkId) {
        List<KichCoSanPham> existing = kichCoDAO.findBySanPham(drinkId);
        upsertSize(existing, drinkId, "Size M", ParamUtil.getLong(req, "giaBan"), ParamUtil.getString(req, "statusSizeM"));
        long priceS = ParamUtil.getLong(req, "giaSizeS");
        if (priceS > 0) {
            upsertSize(existing, drinkId, "Size S", priceS, ParamUtil.getString(req, "statusSizeS"));
        }
        long priceL = ParamUtil.getLong(req, "giaSizeL");
        if (priceL > 0) {
            upsertSize(existing, drinkId, "Size L", priceL, ParamUtil.getString(req, "statusSizeL"));
        }
    }

    private void upsertSize(List<KichCoSanPham> existing, int drinkId, String targetName, long price, String status) {
        String effectiveStatus = ("OUT_OF_STOCK".equals(status)) ? "OUT_OF_STOCK" : "AVAILABLE";
        String suffix = targetName.substring(targetName.length() - 1).toUpperCase();
        for (KichCoSanPham kc : existing) {
            String n = kc.getTenKichCo() != null ? kc.getTenKichCo().trim().toUpperCase() : "";
            boolean match = n.equalsIgnoreCase(targetName) || n.equals(suffix) || n.endsWith(" " + suffix)
                    || ("M".equals(suffix) && (n.contains("TIÊU CHUẨN") || n.contains("TIEU CHUAN")));
            if (match) {
                kc.setGiaBan(price);
                kc.setTrangThai(effectiveStatus);
                kichCoDAO.update(kc);
                return;
            }
        }
        kichCoDAO.create(KichCoSanPham.builder()
                .idSanPham(drinkId)
                .tenKichCo(targetName)
                .giaBan(price)
                .trangThai(effectiveStatus)
                .build());
    }

    private void delete(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int id = ParamUtil.getInt(req, "drinkId");
        SanPham sp = id > 0 ? sanPhamDAO.findById(id) : null;
        if (sp == null) {
            resp.sendRedirect(req.getContextPath() + "/manager/drinks?msg=notfound");
            return;
        }
        List<KichCoSanPham> sizes = kichCoDAO.findBySanPham(id);
        boolean usedInOrders = false;
        for (KichCoSanPham kc : sizes) {
            if (!ctDonHangDAO.findBySql("SELECT * FROM dbo.CHI_TIET_DON_HANG WHERE id_kich_co_sp = ?", kc.getIdKichCoSp()).isEmpty()) {
                usedInOrders = true;
                break;
            }
        }
        if (usedInOrders) {
            String oldSt = "{\"trang_thai\":\"" + sp.getTrangThai() + "\"}";
            sp.setTrangThai("DISCONTINUED");
            sanPhamDAO.update(sp);
            logAction(req, "DISCONTINUE_PRODUCT", sp.getMaSanPham(), oldSt, "{\"trang_thai\":\"DISCONTINUED\"}");
            resp.sendRedirect(req.getContextPath() + "/manager/drinks?msg=discontinued");
        } else {
            String oldData = "{\"ten_san_pham\":\"" + esc(sp.getTenSanPham()) + "\",\"trang_thai\":\"" + sp.getTrangThai() + "\"}";
            for (KichCoSanPham kc : sizes) {
                kichCoDAO.delete(kc.getIdKichCoSp());
            }
            sanPhamDAO.delete(id);
            logAction(req, "DELETE_PRODUCT", sp.getMaSanPham(), oldData, null);
            resp.sendRedirect(req.getContextPath() + "/manager/drinks?msg=deleted");
        }
    }

    private String esc(String s) {
        return s == null ? "" : s.replace("\\", "\\\\").replace("\"", "\\\"");
    }

    private void logAction(HttpServletRequest req, String action, String maBanGhi, String cu, String moi) {
        try {
            NhanVien actor = AuthUtil.getUser(req);
            if (actor != null) {
                nhatKyDAO.create(NhatKyHeThong.builder()
                        .idNhanVien(actor.getIdNhanVien())
                        .loaiHanhDong(action)
                        .bangTacDong("SAN_PHAM")
                        .maBanGhi(maBanGhi)
                        .duLieuCu(cu)
                        .duLieuMoi(moi)
                        .diaChiIp(req.getRemoteAddr())
                        .thoiGian(new Date())
                        .build());
            }
        } catch (Exception ignored) {
        }
    }
}
