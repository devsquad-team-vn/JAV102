package com.polycoffee.filter;

import com.polycoffee.dao.NhanVienDAO;
import com.polycoffee.entity.NhanVien;
import com.polycoffee.util.AuthUtil;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/**
 * Filter kiem tra dang nhap va phan quyen ADMIN/STAFF (Lab 4 - Bai 2).
 *
 * @author Nam (Nhóm PolyCoffee - JAV102)
 */
@WebFilter({"/manager/*", "/employee/*", "/pos/*"})
public class AuthFilter implements Filter {

    private final NhanVienDAO nhanVienDAO = new NhanVienDAO();

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;

        String uriString = req.getRequestURI();
        String query = req.getQueryString();
        String fullUri = query != null ? uriString + "?" + query : uriString;

        if (!AuthUtil.isAuthenticated(req)) {
            req.getSession(true).setAttribute("REDIRECT_URL", fullUri);
            res.sendRedirect(req.getContextPath() + "/dang-nhap");
            return;
        }

        // Kiem tra trang thai tai khoan thuc te trong DB o moi request de da vang ngay lap tuc khi bi khoa
        NhanVien sessionUser = AuthUtil.getUser(req);
        NhanVien fresh = (sessionUser != null && sessionUser.getIdNhanVien() != null)
                ? nhanVienDAO.findById(sessionUser.getIdNhanVien()) : null;
        if (fresh == null || !Boolean.TRUE.equals(fresh.getDangHoatDong())) {
            AuthUtil.clear(req);
            HttpSession existingSession = req.getSession(false);
            if (existingSession != null) {
                existingSession.invalidate();
            }
            boolean isApi = uriString.contains("/api/")
                    || "XMLHttpRequest".equalsIgnoreCase(req.getHeader("X-Requested-With"));
            if (isApi) {
                res.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                res.setContentType("application/json;charset=UTF-8");
                res.getWriter().write("{\"ok\":false,\"code\":\"ACCOUNT_LOCKED\",\"message\":\"Tài khoản của bạn đã bị khóa.\"}");
            } else {
                res.sendRedirect(req.getContextPath() + "/dang-nhap?msg=account_locked");
            }
            return;
        }
        AuthUtil.setUser(req, fresh);

        if (uriString.contains("/manager") && !AuthUtil.isManager(req)) {
            req.getSession(true).setAttribute("AUTH_ERROR", "Bạn không có quyền Quản lý (403) để truy cập chức năng này!");
            res.sendRedirect(req.getContextPath() + "/employee/pos?error=403");
            return;
        }

        chain.doFilter(req, res);
    }
}
