package com.polycoffee.servlet;

import com.polycoffee.dao.ChiTietDonHangDAO;
import com.polycoffee.dao.ChiTietToppingDAO;
import com.polycoffee.dao.DonHangDAO;
import com.polycoffee.dao.KhachHangDAO;
import com.polycoffee.dao.KichCoSanPhamDAO;
import com.polycoffee.dao.NhanVienDAO;
import com.polycoffee.dao.NhatKyHeThongDAO;
import com.polycoffee.dao.PhienCaLamViecDAO;
import com.polycoffee.dao.SanPhamDAO;
import com.polycoffee.dao.ToppingDAO;
import com.polycoffee.entity.ChiTietDonHang;
import com.polycoffee.entity.ChiTietTopping;
import com.polycoffee.entity.DonHang;
import com.polycoffee.entity.KhachHang;
import com.polycoffee.entity.KichCoSanPham;
import com.polycoffee.entity.NhanVien;
import com.polycoffee.entity.NhatKyHeThong;
import com.polycoffee.entity.SanPham;
import com.polycoffee.entity.Topping;
import com.polycoffee.util.AuthUtil;
import com.polycoffee.util.ParamUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Servlet xem Nhat ky he thong (NHAT_KY_HE_THONG) va Hoa don ca nhan cua nhan vien (Lab 6).
 *
 * @author Nam (Nhóm PolyCoffee - JAV102)
 */
@WebServlet({"/manager/audit-logs", "/employee/my-bills", "/employee/my-bills/detail"})
public class AuditLogServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final NhatKyHeThongDAO nhatKyDAO = new NhatKyHeThongDAO();
    private final NhanVienDAO nhanVienDAO = new NhanVienDAO();
    private final DonHangDAO donHangDAO = new DonHangDAO();
    private final ChiTietDonHangDAO ctDAO = new ChiTietDonHangDAO();
    private final ChiTietToppingDAO ctToppingDAO = new ChiTietToppingDAO();
    private final KichCoSanPhamDAO kichCoDAO = new KichCoSanPhamDAO();
    private final SanPhamDAO sanPhamDAO = new SanPhamDAO();
    private final ToppingDAO toppingDAO = new ToppingDAO();
    private final KhachHangDAO khachHangDAO = new KhachHangDAO();
    private final PhienCaLamViecDAO shiftDAO = new PhienCaLamViecDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String uri = req.getRequestURI();
        if (uri.endsWith("/employee/my-bills/detail")) {
            handleMyBillDetail(req, resp);
            return;
        }
        if (uri.contains("/employee/my-bills")) {
            handleMyBills(req, resp);
            return;
        }
        handleAuditLogs(req, resp);
    }

    private void handleAuditLogs(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String bangTacDong = ParamUtil.getString(req, "bangTacDong");
        String loaiHanhDong = ParamUtil.getString(req, "loaiHanhDong");

        StringBuilder sb = new StringBuilder("SELECT TOP 100 * FROM dbo.NHAT_KY_HE_THONG WHERE 1=1");
        java.util.List<Object> params = new java.util.ArrayList<>();
        if (bangTacDong != null && !bangTacDong.isBlank()) {
            sb.append(" AND bang_tac_dong = ?");
            params.add(bangTacDong);
        }
        if (loaiHanhDong != null && !loaiHanhDong.isBlank()) {
            sb.append(" AND loai_hanh_dong LIKE ?");
            params.add("%" + loaiHanhDong + "%");
        }
        sb.append(" ORDER BY thoi_gian DESC, id_nhat_ky DESC");

        List<NhatKyHeThong> logs = nhatKyDAO.findBySql(sb.toString(), params.toArray());
        Map<Integer, String> staffMap = new HashMap<>();
        for (NhanVien nv : nhanVienDAO.findAll()) {
            staffMap.put(nv.getIdNhanVien(), nv.getHoTen() + " (" + nv.getMaNhanVien() + ")");
        }

        int pageSize = 15;
        int page = Math.max(1, ParamUtil.getInt(req, "page"));
        int totalItems = logs.size();
        int totalPages = Math.max(1, (int) Math.ceil((double) totalItems / pageSize));
        if (page > totalPages) {
            page = totalPages;
        }
        int from = Math.min(totalItems, (page - 1) * pageSize);
        int to = Math.min(totalItems, from + pageSize);

        req.setAttribute("logs", logs.subList(from, to));
        req.setAttribute("totalItems", totalItems);
        req.setAttribute("currentPage", page);
        req.setAttribute("totalPages", totalPages);
        req.setAttribute("staffMap", staffMap);
        req.setAttribute("bangTacDong", bangTacDong);
        req.setAttribute("loaiHanhDong", loaiHanhDong);
        req.getRequestDispatcher("/views/audit/log-list.jsp").forward(req, resp);
    }

    private void handleMyBills(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        NhanVien user = AuthUtil.getUser(req);
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/dang-nhap");
            return;
        }
        String keyword = ParamUtil.getString(req, "keyword");
        String status = ParamUtil.getString(req, "status");
        String kwLower = keyword != null ? keyword.trim().toLowerCase() : "";
        String statusTrim = status != null ? status.trim().toUpperCase() : "";

        List<DonHang> allMyBills = donHangDAO.findByUserId(user.getIdNhanVien());
        long myCompletedRevenue = 0L;
        int completedCount = 0;
        List<DonHang> filtered = new ArrayList<>();
        for (DonHang dh : allMyBills) {
            if (DonHangDAO.STATUS_FINISH.equals(dh.getTrangThaiDon())) {
                completedCount++;
                myCompletedRevenue += (dh.getTongThanhToan() != null ? dh.getTongThanhToan() : 0L);
            }
            boolean matchKw = kwLower.isEmpty()
                    || (dh.getMaDonHang() != null && dh.getMaDonHang().toLowerCase().contains(kwLower))
                    || (dh.getSoBanTheRung() != null && dh.getSoBanTheRung().toLowerCase().contains(kwLower));
            boolean matchStatus = statusTrim.isEmpty() || statusTrim.equalsIgnoreCase(dh.getTrangThaiDon());
            if (matchKw && matchStatus) {
                filtered.add(dh);
            }
        }
        int pageSize = 10;
        int page = Math.max(1, ParamUtil.getInt(req, "page"));
        int totalItems = filtered.size();
        int totalPages = Math.max(1, (int) Math.ceil((double) totalItems / pageSize));
        if (page > totalPages) {
            page = totalPages;
        }
        int from = Math.min(totalItems, (page - 1) * pageSize);
        int to = Math.min(totalItems, from + pageSize);

        req.setAttribute("myBills", filtered.subList(from, to));
        req.setAttribute("totalItems", totalItems);
        req.setAttribute("currentPage", page);
        req.setAttribute("totalPages", totalPages);
        req.setAttribute("keyword", keyword);
        req.setAttribute("status", statusTrim);
        req.setAttribute("completedCount", completedCount);
        req.setAttribute("myCompletedRevenue", myCompletedRevenue);
        req.getRequestDispatcher("/views/pos/my-bills.jsp").forward(req, resp);
    }

    private void handleMyBillDetail(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        NhanVien user = AuthUtil.getUser(req);
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/dang-nhap");
            return;
        }
        long id = ParamUtil.getLong(req, "id");
        DonHang bill = id > 0 ? donHangDAO.findById(id) : null;
        if (bill == null) {
            resp.sendRedirect(req.getContextPath() + "/employee/my-bills?msg=notfound");
            return;
        }
        boolean isOwner = bill.getIdNhanVien() != null && bill.getIdNhanVien().equals(user.getIdNhanVien());
        if (!isOwner && !AuthUtil.isManager(req)) {
            resp.sendRedirect(req.getContextPath() + "/employee/my-bills?msg=forbidden");
            return;
        }

        List<ChiTietDonHang> details = ctDAO.findByDonHang(id);
        Map<Integer, KichCoSanPham> sizeMap = new HashMap<>();
        for (KichCoSanPham kc : kichCoDAO.findAll()) {
            sizeMap.put(kc.getIdKichCoSp(), kc);
        }
        Map<Integer, String> drinkNameMap = new HashMap<>();
        for (SanPham sp : sanPhamDAO.findAll()) {
            drinkNameMap.put(sp.getIdSanPham(), sp.getTenSanPham());
        }
        Map<Integer, String> toppingNameMap = new HashMap<>();
        for (Topping tp : toppingDAO.findAll()) {
            toppingNameMap.put(tp.getIdTopping(), tp.getTenTopping());
        }
        Map<Long, List<ChiTietTopping>> ctToppingMap = new HashMap<>();
        for (ChiTietDonHang ct : details) {
            ctToppingMap.put(ct.getIdCtDonHang(), ctToppingDAO.findByCtDonHang(ct.getIdCtDonHang()));
        }

        req.setAttribute("bill", bill);
        req.setAttribute("details", details);
        req.setAttribute("sizeMap", sizeMap);
        req.setAttribute("drinkNameMap", drinkNameMap);
        req.setAttribute("toppingNameMap", toppingNameMap);
        req.setAttribute("ctToppingMap", ctToppingMap);
        if (bill.getIdNhanVien() != null) {
            req.setAttribute("staff", nhanVienDAO.findById(bill.getIdNhanVien()));
        }
        if (bill.getIdKhachHang() != null) {
            KhachHang cust = khachHangDAO.findById(bill.getIdKhachHang());
            req.setAttribute("customer", cust);
            req.setAttribute("maskedCustomerPhone", cust != null ? ParamUtil.maskPhone(cust.getSoDienThoai()) : null);
        }
        BillAdminServlet.populateBillAuditAttributes(req, bill, nhanVienDAO, shiftDAO, nhatKyDAO);
        req.setAttribute("backUrl", req.getContextPath() + "/employee/my-bills");
        req.setAttribute("readOnlyStaffView", !AuthUtil.isManager(req));
        req.getRequestDispatcher("/views/bills/bill-detail.jsp").forward(req, resp);
    }
}
