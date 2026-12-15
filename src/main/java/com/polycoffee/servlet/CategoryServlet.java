package com.polycoffee.servlet;

import com.polycoffee.dao.DanhMucDAO;
import com.polycoffee.dao.NhatKyHeThongDAO;
import com.polycoffee.entity.DanhMuc;
import com.polycoffee.entity.NhanVien;
import com.polycoffee.entity.NhatKyHeThong;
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
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

/**
 * Servlet quan ly CRUD loai do uong DANH_MUC (tach danh sach & form + PRG).
 *
 * @author Kiệt (Nhóm PolyCoffee - JAV102)
 */
@MultipartConfig(maxFileSize = 5 * 1024 * 1024)
@WebServlet({"/manager/categories", "/manager/categories/add", "/manager/categories/edit", "/manager/categories/delete"})
public class CategoryServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final String FLASH_MSG = "CATEGORY_FLASH_MSG";
    private static final String FLASH_ERR = "CATEGORY_FLASH_ERR";

    private final DanhMucDAO danhMucDAO = new DanhMucDAO();
    private final NhatKyHeThongDAO nhatKyDAO = new NhatKyHeThongDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String uri = request.getRequestURI();
        String ctx = request.getContextPath() != null ? request.getContextPath() : "";

        if (uri.endsWith("/add")) {
            request.getRequestDispatcher("/views/categories/form.jsp").forward(request, response);
            return;
        }

        int id = ParamUtil.getInt(request, "id");
        if (uri.endsWith("/edit") || id > 0) {
            DanhMuc category = id > 0 ? danhMucDAO.findById(id) : null;
            if (category == null) {
                request.getSession(true).setAttribute(FLASH_ERR, "Không tìm thấy loại đồ uống cần chỉnh sửa!");
                response.sendRedirect(ctx + "/manager/categories");
                return;
            }
            request.setAttribute("category", category);
            request.getRequestDispatcher("/views/categories/form.jsp").forward(request, response);
            return;
        }

        consumeFlash(request);
        loadFilteredList(request);
        request.getRequestDispatcher("/views/categories/list.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String uri = request.getRequestURI();
        String ctx = request.getContextPath() != null ? request.getContextPath() : "";

        if (uri.contains("/add")) {
            if (!create(request)) {
                request.getRequestDispatcher("/views/categories/form.jsp").forward(request, response);
                return;
            }
        } else if (uri.contains("/edit")) {
            if (!update(request)) {
                request.getRequestDispatcher("/views/categories/form.jsp").forward(request, response);
                return;
            }
        } else if (uri.contains("/delete")) {
            delete(request);
        }

        response.sendRedirect(ctx + "/manager/categories");
    }

    private void consumeFlash(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null) {
            return;
        }
        Object msg = session.getAttribute(FLASH_MSG);
        if (msg != null) {
            request.setAttribute("message", msg);
            session.removeAttribute(FLASH_MSG);
        }
        Object err = session.getAttribute(FLASH_ERR);
        if (err != null) {
            request.setAttribute("error", err);
            session.removeAttribute(FLASH_ERR);
        }
    }

    private void loadFilteredList(HttpServletRequest request) {
        String keyword = ParamUtil.getString(request, "keyword");
        String status = ParamUtil.getString(request, "status");
        String kwLower = keyword != null ? keyword.trim().toLowerCase(Locale.ROOT) : "";
        String statusTrim = status != null ? status.trim().toUpperCase(Locale.ROOT) : "";

        List<DanhMuc> all = danhMucDAO.findAll();
        List<DanhMuc> filtered = new ArrayList<>();
        for (DanhMuc dm : all) {
            boolean matchKw = kwLower.isEmpty()
                    || (dm.getTenDanhMuc() != null && dm.getTenDanhMuc().toLowerCase(Locale.ROOT).contains(kwLower))
                    || (dm.getMaDanhMuc() != null && dm.getMaDanhMuc().toLowerCase(Locale.ROOT).contains(kwLower));
            boolean matchSt = statusTrim.isEmpty() || statusTrim.equalsIgnoreCase(dm.getTrangThai());
            if (matchKw && matchSt) {
                filtered.add(dm);
            }
        }

        Map<Integer, Integer> rawCounts = danhMucDAO.countDrinksByCategory();
        Map<Integer, Integer> drinkCounts = new HashMap<>();
        for (DanhMuc dm : filtered) {
            drinkCounts.put(dm.getIdDanhMuc(), rawCounts.getOrDefault(dm.getIdDanhMuc(), 0));
        }
        request.setAttribute("list", filtered);
        request.setAttribute("drinkCounts", drinkCounts);
        request.setAttribute("keyword", keyword);
        request.setAttribute("status", statusTrim);
    }

    private String resolveCategoryImage(HttpServletRequest request, String fallbackPath) {
        String existing = ParamUtil.getString(request, "existingImage");
        String imagePath = (existing != null && !existing.isBlank()) ? existing.trim() : fallbackPath;
        try {
            Part part = request.getPart("image");
            if (part != null && part.getSize() > 0) {
                String uploaded = FileUtil.upload(request, "image");
                if (uploaded != null && !uploaded.isBlank()) {
                    imagePath = uploaded;
                }
            }
        } catch (Exception ignored) {
        }
        return (imagePath == null || imagePath.isBlank()) ? "/assets/img/no-image.svg" : imagePath;
    }

    private boolean create(HttpServletRequest request) {
        String ma = ParamUtil.getString(request, "maDanhMuc");
        String name = ParamUtil.getString(request, "tenDanhMuc");
        String moTa = ParamUtil.getString(request, "moTa");
        int thuTu = ParamUtil.getInt(request, "thuTuHienThi");
        String trangThai = ParamUtil.getString(request, "trangThai");
        if (trangThai == null || (!"ACTIVE".equals(trangThai) && !"INACTIVE".equals(trangThai))) {
            trangThai = "ACTIVE";
        }
        String hinhAnh = resolveCategoryImage(request, "/assets/img/no-image.svg");

        DanhMuc draft = DanhMuc.builder()
                .maDanhMuc(ma)
                .tenDanhMuc(name)
                .hinhAnh(hinhAnh)
                .moTa(moTa)
                .thuTuHienThi(thuTu)
                .trangThai(trangThai)
                .build();

        if (name == null || name.isBlank()) {
            request.setAttribute("error", "Tên danh mục không được để trống!");
            request.setAttribute("category", draft);
            return false;
        }
        if (thuTu < 0) {
            request.setAttribute("error", "Thứ tự hiển thị phải lớn hơn hoặc bằng 0!");
            request.setAttribute("category", draft);
            return false;
        }
        if (ma == null || ma.isBlank()) {
            ma = CodeGeneratorUtil.nextCategoryCode();
            draft.setMaDanhMuc(ma);
        }
        if (danhMucDAO.findByMaDanhMuc(ma) != null) {
            request.setAttribute("error", "Mã danh mục '" + ma + "' đã tồn tại!");
            request.setAttribute("category", draft);
            return false;
        }
        if (!danhMucDAO.findBySql("SELECT * FROM dbo.DANH_MUC WHERE LOWER(ten_danh_muc) = LOWER(?)", name.trim()).isEmpty()) {
            request.setAttribute("error", "Tên danh mục '" + name.trim() + "' đã tồn tại!");
            request.setAttribute("category", draft);
            return false;
        }

        try {
            DanhMuc dm = DanhMuc.builder()
                    .maDanhMuc(ma)
                    .tenDanhMuc(name.trim())
                    .hinhAnh(hinhAnh)
                    .moTa(moTa)
                    .thuTuHienThi(thuTu)
                    .trangThai(trangThai)
                    .build();
            int rs = danhMucDAO.create(dm);
            if (rs > 0) {
                logAction(request, "CREATE_CATEGORY", ma, null, "{\"ten_danh_muc\":\"" + esc(name) + "\"}");
                request.getSession(true).setAttribute(FLASH_MSG, "Thêm mới danh mục thành công!");
                return true;
            }
            request.setAttribute("error", "Thêm mới danh mục thất bại!");
            request.setAttribute("category", draft);
            return false;
        } catch (Exception e) {
            request.setAttribute("error", "Không thể thêm danh mục (mã hoặc tên danh mục đã tồn tại)!");
            request.setAttribute("category", draft);
            return false;
        }
    }

    private boolean update(HttpServletRequest request) {
        int id = ParamUtil.getInt(request, "idDanhMuc");
        String ma = ParamUtil.getString(request, "maDanhMuc");
        String name = ParamUtil.getString(request, "tenDanhMuc");
        String moTa = ParamUtil.getString(request, "moTa");
        int thuTu = ParamUtil.getInt(request, "thuTuHienThi");
        String trangThai = ParamUtil.getString(request, "trangThai");

        DanhMuc category = id > 0 ? danhMucDAO.findById(id) : null;
        if (category == null) {
            request.getSession(true).setAttribute(FLASH_ERR, "Loại đồ uống không tồn tại!");
            return true;
        }

        String hinhAnh = resolveCategoryImage(request, category.getHinhAnh());
        DanhMuc draft = DanhMuc.builder()
                .idDanhMuc(id)
                .maDanhMuc(ma != null && !ma.isBlank() ? ma : category.getMaDanhMuc())
                .tenDanhMuc(name)
                .hinhAnh(hinhAnh)
                .moTa(moTa)
                .thuTuHienThi(thuTu)
                .trangThai(("ACTIVE".equals(trangThai) || "INACTIVE".equals(trangThai)) ? trangThai : category.getTrangThai())
                .build();

        if (name == null || name.isBlank()) {
            request.setAttribute("error", "Tên danh mục không được để trống!");
            request.setAttribute("category", draft);
            return false;
        }
        if (thuTu < 0) {
            request.setAttribute("error", "Thứ tự hiển thị phải lớn hơn hoặc bằng 0!");
            request.setAttribute("category", draft);
            return false;
        }
        if (!danhMucDAO.findBySql("SELECT * FROM dbo.DANH_MUC WHERE LOWER(ten_danh_muc) = LOWER(?) AND id_danh_muc <> ?", name.trim(), id).isEmpty()) {
            request.setAttribute("error", "Tên danh mục '" + name.trim() + "' đã tồn tại!");
            request.setAttribute("category", draft);
            return false;
        }

        String oldJson = "{\"ten_danh_muc\":\"" + esc(category.getTenDanhMuc()) + "\",\"trang_thai\":\"" + category.getTrangThai() + "\"}";
        if (ma != null && !ma.isBlank()) {
            category.setMaDanhMuc(ma);
        }
        category.setTenDanhMuc(name.trim());
        category.setHinhAnh(hinhAnh);
        category.setMoTa(moTa);
        category.setThuTuHienThi(thuTu);
        if ("ACTIVE".equals(trangThai) || "INACTIVE".equals(trangThai)) {
            category.setTrangThai(trangThai);
        }

        try {
            int rs = danhMucDAO.update(category);
            if (rs > 0) {
                logAction(request, "UPDATE_CATEGORY", category.getMaDanhMuc(), oldJson,
                        "{\"ten_danh_muc\":\"" + esc(category.getTenDanhMuc()) + "\",\"trang_thai\":\"" + category.getTrangThai() + "\"}");
                request.getSession(true).setAttribute(FLASH_MSG, "Cập nhật danh mục thành công!");
                return true;
            }
            request.setAttribute("error", "Cập nhật danh mục thất bại!");
            request.setAttribute("category", draft);
            return false;
        } catch (Exception e) {
            request.setAttribute("error", "Không thể cập nhật danh mục (mã hoặc tên danh mục có thể đã bị trùng)!");
            request.setAttribute("category", draft);
            return false;
        }
    }

    private void delete(HttpServletRequest request) {
        int id = ParamUtil.getInt(request, "idDanhMuc");
        if (id <= 0) {
            id = ParamUtil.getInt(request, "id");
        }
        DanhMuc category = id > 0 ? danhMucDAO.findById(id) : null;
        if (category == null) {
            request.getSession(true).setAttribute(FLASH_ERR, "Không tìm thấy loại đồ uống cần xóa!");
            return;
        }

        int countDrink = danhMucDAO.countDrinkInCategory(id);
        if (countDrink > 0) {
            category.setTrangThai("INACTIVE");
            danhMucDAO.update(category);
            logAction(request, "DEACTIVATE_CATEGORY", category.getMaDanhMuc(), "{\"trang_thai\":\"ACTIVE\"}", "{\"trang_thai\":\"INACTIVE\"}");
            request.getSession(true).setAttribute(FLASH_MSG,
                    "Danh mục đang có " + countDrink + " đồ uống, hệ thống đã ẩn (INACTIVE) để bảo toàn dữ liệu!");
        } else {
            danhMucDAO.delete(id);
            logAction(request, "DELETE_CATEGORY", category.getMaDanhMuc(),
                    "{\"ten_danh_muc\":\"" + esc(category.getTenDanhMuc()) + "\"}", null);
            request.getSession(true).setAttribute(FLASH_MSG, "Đã xóa vĩnh viễn danh mục rỗng thành công!");
        }
    }

    private void logAction(HttpServletRequest request, String action, String maBanGhi, String cu, String moi) {
        try {
            NhanVien actor = AuthUtil.getUser(request);
            if (actor != null) {
                nhatKyDAO.create(NhatKyHeThong.builder()
                        .idNhanVien(actor.getIdNhanVien())
                        .loaiHanhDong(action)
                        .bangTacDong("DANH_MUC")
                        .maBanGhi(maBanGhi)
                        .duLieuCu(cu)
                        .duLieuMoi(moi)
                        .diaChiIp(request.getRemoteAddr())
                        .thoiGian(new Date())
                        .build());
            }
        } catch (Exception ignored) {
        }
    }

    private String esc(String s) {
        return s == null ? "" : s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
