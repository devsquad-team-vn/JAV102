package com.polycoffee.servlet;

import com.polycoffee.dao.ChiTietToppingDAO;
import com.polycoffee.dao.NhatKyHeThongDAO;
import com.polycoffee.dao.ToppingDAO;
import com.polycoffee.entity.NhanVien;
import com.polycoffee.entity.NhatKyHeThong;
import com.polycoffee.entity.Topping;
import com.polycoffee.util.AuthUtil;
import com.polycoffee.util.CodeGeneratorUtil;
import com.polycoffee.util.ParamUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Locale;

/**
 * Servlet quan ly CRUD danh muc Topping (tach danh sach & form + PRG).
 *
 * @author Quý (Nhóm PolyCoffee - JAV102)
 */
@WebServlet({"/manager/toppings", "/manager/toppings/add", "/manager/toppings/edit",
        "/manager/toppings/delete", "/manager/toppings/toggle-status"})
public class ToppingServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final String FLASH_MSG = "TOPPING_FLASH_MSG";
    private static final String FLASH_ERR = "TOPPING_FLASH_ERR";

    private final ToppingDAO toppingDAO = new ToppingDAO();
    private final ChiTietToppingDAO ctToppingDAO = new ChiTietToppingDAO();
    private final NhatKyHeThongDAO nhatKyDAO = new NhatKyHeThongDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String uri = request.getRequestURI();
        String ctx = request.getContextPath() != null ? request.getContextPath() : "";

        if (uri.endsWith("/add")) {
            request.getRequestDispatcher("/views/topping/form.jsp").forward(request, response);
            return;
        }

        int id = ParamUtil.getInt(request, "id");
        if (uri.endsWith("/edit") || id > 0) {
            Topping tp = id > 0 ? toppingDAO.findById(id) : null;
            if (tp == null) {
                request.getSession(true).setAttribute(FLASH_ERR, "Không tìm thấy Topping cần chỉnh sửa!");
                response.sendRedirect(ctx + "/manager/toppings");
                return;
            }
            request.setAttribute("topping", tp);
            request.getRequestDispatcher("/views/topping/form.jsp").forward(request, response);
            return;
        }

        consumeFlash(request);
        loadFilteredList(request);
        request.getRequestDispatcher("/views/topping/list.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String uri = request.getRequestURI();
        String ctx = request.getContextPath() != null ? request.getContextPath() : "";

        if (uri.contains("/add")) {
            if (!create(request)) {
                request.getRequestDispatcher("/views/topping/form.jsp").forward(request, response);
                return;
            }
        } else if (uri.contains("/edit")) {
            if (!update(request)) {
                request.getRequestDispatcher("/views/topping/form.jsp").forward(request, response);
                return;
            }
        } else if (uri.contains("/toggle-status")) {
            toggleStatus(request);
        } else if (uri.contains("/delete")) {
            delete(request);
        }

        response.sendRedirect(ctx + "/manager/toppings");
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

        List<Topping> all = toppingDAO.findAll();
        List<Topping> filtered = new ArrayList<>();
        for (Topping tp : all) {
            boolean matchKw = kwLower.isEmpty()
                    || (tp.getTenTopping() != null && tp.getTenTopping().toLowerCase(Locale.ROOT).contains(kwLower))
                    || (tp.getMaTopping() != null && tp.getMaTopping().toLowerCase(Locale.ROOT).contains(kwLower));
            boolean matchSt = statusTrim.isEmpty() || statusTrim.equalsIgnoreCase(tp.getTrangThai());
            if (matchKw && matchSt) {
                filtered.add(tp);
            }
        }
        request.setAttribute("list", filtered);
        request.setAttribute("keyword", keyword);
        request.setAttribute("status", statusTrim);
    }

    private boolean create(HttpServletRequest request) {
        String ma = ParamUtil.getString(request, "maTopping");
        String ten = ParamUtil.getString(request, "tenTopping");
        long gia = ParamUtil.getLong(request, "giaTopping");
        int thuTu = ParamUtil.getInt(request, "thuTuHienThi");
        String trangThai = ParamUtil.getString(request, "trangThai");
        String effectiveStatus = (trangThai != null && !trangThai.isBlank()) ? trangThai : "AVAILABLE";

        Topping draft = Topping.builder()
                .maTopping(ma)
                .tenTopping(ten)
                .giaTopping(Math.max(0L, gia))
                .thuTuHienThi(thuTu)
                .trangThai(effectiveStatus)
                .build();

        if (ten == null || ten.isBlank() || gia < 0) {
            request.setAttribute("error", "Tên Topping không được để trống và giá phải >= 0!");
            request.setAttribute("topping", draft);
            return false;
        }
        if (thuTu < 0) {
            request.setAttribute("error", "Thứ tự hiển thị phải >= 0!");
            request.setAttribute("topping", draft);
            return false;
        }
        if (ma == null || ma.isBlank()) {
            ma = CodeGeneratorUtil.nextToppingCode();
            draft.setMaTopping(ma);
        }
        if (toppingDAO.findByMaTopping(ma) != null) {
            request.setAttribute("error", "Mã Topping '" + ma + "' đã tồn tại!");
            request.setAttribute("topping", draft);
            return false;
        }
        if (!toppingDAO.findBySql("SELECT * FROM dbo.TOPPING WHERE LOWER(ten_topping) = LOWER(?)", ten.trim()).isEmpty()) {
            request.setAttribute("error", "Tên Topping '" + ten.trim() + "' đã tồn tại!");
            request.setAttribute("topping", draft);
            return false;
        }
        try {
            Topping tp = Topping.builder()
                    .maTopping(ma)
                    .tenTopping(ten.trim())
                    .giaTopping(gia)
                    .hinhAnh("/assets/img/no-image.svg")
                    .thuTuHienThi(thuTu)
                    .trangThai(effectiveStatus)
                    .build();
            int rs = toppingDAO.create(tp);
            if (rs > 0) {
                logAction(request, "CREATE_TOPPING", ma, null,
                        "{\"ten_topping\":\"" + esc(tp.getTenTopping()) + "\",\"gia_topping\":" + gia + ",\"trang_thai\":\"" + tp.getTrangThai() + "\"}");
                request.getSession(true).setAttribute(FLASH_MSG, "Thêm Topping mới thành công!");
                return true;
            }
            request.setAttribute("error", "Thêm Topping thất bại!");
            request.setAttribute("topping", draft);
            return false;
        } catch (Exception e) {
            request.setAttribute("error", "Không thể thêm Topping (mã hoặc tên Topping đã tồn tại)!");
            request.setAttribute("topping", draft);
            return false;
        }
    }

    private boolean update(HttpServletRequest request) {
        int id = ParamUtil.getInt(request, "idTopping");
        String ten = ParamUtil.getString(request, "tenTopping");
        long gia = ParamUtil.getLong(request, "giaTopping");
        int thuTu = ParamUtil.getInt(request, "thuTuHienThi");
        String trangThai = ParamUtil.getString(request, "trangThai");

        Topping tp = id > 0 ? toppingDAO.findById(id) : null;
        if (tp == null) {
            request.getSession(true).setAttribute(FLASH_ERR, "Không tìm thấy Topping!");
            return true;
        }
        Topping draft = Topping.builder()
                .idTopping(id)
                .maTopping(tp.getMaTopping())
                .tenTopping(ten)
                .giaTopping(Math.max(0L, gia))
                .thuTuHienThi(thuTu)
                .trangThai(trangThai != null && !trangThai.isBlank() ? trangThai : tp.getTrangThai())
                .build();

        if (ten == null || ten.isBlank() || gia < 0) {
            request.setAttribute("error", "Tên Topping không hợp lệ hoặc giá < 0!");
            request.setAttribute("topping", draft);
            return false;
        }
        if (thuTu < 0) {
            request.setAttribute("error", "Thứ tự hiển thị phải >= 0!");
            request.setAttribute("topping", draft);
            return false;
        }
        if (!toppingDAO.findBySql("SELECT * FROM dbo.TOPPING WHERE LOWER(ten_topping) = LOWER(?) AND id_topping <> ?", ten.trim(), id).isEmpty()) {
            request.setAttribute("error", "Tên Topping '" + ten.trim() + "' đã tồn tại!");
            request.setAttribute("topping", draft);
            return false;
        }
        String oldJson = "{\"ten_topping\":\"" + esc(tp.getTenTopping()) + "\",\"gia_topping\":" + tp.getGiaTopping() + ",\"trang_thai\":\"" + tp.getTrangThai() + "\"}";
        tp.setTenTopping(ten.trim());
        tp.setGiaTopping(gia);
        tp.setThuTuHienThi(thuTu);
        if (trangThai != null && !trangThai.isBlank()) {
            tp.setTrangThai(trangThai);
        }
        try {
            int rs = toppingDAO.update(tp);
            if (rs > 0) {
                logAction(request, "UPDATE_TOPPING", tp.getMaTopping(), oldJson,
                        "{\"ten_topping\":\"" + esc(tp.getTenTopping()) + "\",\"gia_topping\":" + gia + ",\"trang_thai\":\"" + tp.getTrangThai() + "\"}");
                request.getSession(true).setAttribute(FLASH_MSG, "Cập nhật Topping thành công!");
                return true;
            }
            request.setAttribute("error", "Cập nhật Topping thất bại!");
            request.setAttribute("topping", draft);
            return false;
        } catch (Exception e) {
            request.setAttribute("error", "Không thể cập nhật Topping (tên Topping có thể đã bị trùng)!");
            request.setAttribute("topping", draft);
            return false;
        }
    }

    private void toggleStatus(HttpServletRequest request) {
        int id = ParamUtil.getInt(request, "idTopping");
        String nextStatus = ParamUtil.getString(request, "trangThai");
        Topping tp = id > 0 ? toppingDAO.findById(id) : null;
        if (tp == null) {
            request.getSession(true).setAttribute(FLASH_ERR, "Không tìm thấy Topping cần đổi trạng thái!");
            return;
        }
        if (!"AVAILABLE".equals(nextStatus) && !"OUT_OF_STOCK".equals(nextStatus)) {
            nextStatus = "AVAILABLE".equals(tp.getTrangThai()) ? "OUT_OF_STOCK" : "AVAILABLE";
        }
        String oldStatus = tp.getTrangThai();
        tp.setTrangThai(nextStatus);
        int rs = toppingDAO.update(tp);
        if (rs > 0) {
            logAction(request, "TOGGLE_TOPPING_STATUS", tp.getMaTopping(),
                    "{\"trang_thai\":\"" + oldStatus + "\"}",
                    "{\"trang_thai\":\"" + nextStatus + "\"}");
            request.getSession(true).setAttribute(FLASH_MSG,
                    "Đã chuyển Topping '" + tp.getTenTopping() + "' sang " + ("AVAILABLE".equals(nextStatus) ? "Còn hàng" : "Tạm hết") + "!");
        } else {
            request.getSession(true).setAttribute(FLASH_ERR, "Cập nhật trạng thái Topping thất bại!");
        }
    }

    private void delete(HttpServletRequest request) {
        int id = ParamUtil.getInt(request, "idTopping");
        if (id <= 0) {
            id = ParamUtil.getInt(request, "id");
        }
        Topping tp = id > 0 ? toppingDAO.findById(id) : null;
        if (tp == null) {
            request.getSession(true).setAttribute(FLASH_ERR, "Không tìm thấy Topping cần xóa!");
            return;
        }
        boolean usedInOrders = !ctToppingDAO.findBySql("SELECT * FROM dbo.CHI_TIET_TOPPING WHERE id_topping = ?", id).isEmpty();
        if (usedInOrders) {
            String oldJson = "{\"trang_thai\":\"" + tp.getTrangThai() + "\"}";
            tp.setTrangThai("INACTIVE");
            toppingDAO.update(tp);
            logAction(request, "DEACTIVATE_TOPPING", tp.getMaTopping(), oldJson, "{\"trang_thai\":\"INACTIVE\"}");
            request.getSession(true).setAttribute(FLASH_MSG, "Topping đã phát sinh giao dịch, hệ thống đã chuyển sang INACTIVE!");
        } else {
            String oldJson = "{\"ten_topping\":\"" + esc(tp.getTenTopping()) + "\",\"gia_topping\":" + tp.getGiaTopping() + "}";
            toppingDAO.delete(id);
            logAction(request, "DELETE_TOPPING", tp.getMaTopping(), oldJson, null);
            request.getSession(true).setAttribute(FLASH_MSG, "Đã xóa Topping thành công!");
        }
    }

    private void logAction(HttpServletRequest req, String action, String maBanGhi, String cu, String moi) {
        try {
            NhanVien actor = AuthUtil.getUser(req);
            if (actor != null) {
                nhatKyDAO.create(NhatKyHeThong.builder()
                        .idNhanVien(actor.getIdNhanVien())
                        .loaiHanhDong(action)
                        .bangTacDong("TOPPING")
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

    private String esc(String s) {
        return s == null ? "" : s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
