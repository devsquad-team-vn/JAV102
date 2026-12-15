package com.polycoffee.servlet;

import com.polycoffee.dao.DonHangDAO;
import com.polycoffee.dao.NhanVienDAO;
import com.polycoffee.dao.SanPhamDAO;
import com.polycoffee.dao.StatisticDAO;
import com.polycoffee.entity.BestSellingDrink;
import com.polycoffee.entity.DonHang;
import com.polycoffee.entity.NhanVien;
import com.polycoffee.entity.RevenueByDay;
import com.polycoffee.entity.SanPham;
import com.polycoffee.util.DateUtil;
import com.polycoffee.util.ParamUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Servlet Dashboard Thong ke doanh thu theo ngay & Top 5 mon ban chay (Lab 6 - Bai 3).
 *
 * @author Quý (Nhóm PolyCoffee - JAV102)
 */
@WebServlet("/manager/statistics")
public class StatisticServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final StatisticDAO statisticDAO = new StatisticDAO();
    private final DonHangDAO donHangDAO = new DonHangDAO();
    private final NhanVienDAO nhanVienDAO = new NhanVienDAO();
    private final SanPhamDAO sanPhamDAO = new SanPhamDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String rawFrom = ParamUtil.getString(req, "fromDate");
        String rawTo = ParamUtil.getString(req, "toDate");
        Date fromDate = ParamUtil.getDate(req, "fromDate", "yyyy-MM-dd");
        Date toDate = ParamUtil.getDate(req, "toDate", "yyyy-MM-dd");
        if ((rawFrom != null && !rawFrom.isBlank() && fromDate == null)
                || (rawTo != null && !rawTo.isBlank() && toDate == null)) {
            req.setAttribute("dateWarning", "Định dạng ngày không hợp lệ (cần yyyy-MM-dd), hệ thống đang hiển thị mặc định 7 ngày gần nhất.");
        }
        if (fromDate != null && toDate != null && fromDate.after(toDate)) {
            Date tmp = fromDate;
            fromDate = toDate;
            toDate = tmp;
        }
        boolean isDateFiltered = (fromDate != null || toDate != null);

        Date chartTo = toDate != null ? toDate : new Date();
        Date chartFrom = fromDate != null ? fromDate : DateUtil.addDays(chartTo, -6);

        List<RevenueByDay> revenues = statisticDAO.getRevenueByDay(chartFrom, chartTo);
        if (revenues != null && revenues.size() > 1) {
            revenues.sort(Comparator.comparing(RevenueByDay::getNgay, Comparator.nullsLast(Comparator.naturalOrder())));
        }
        List<BestSellingDrink> bestSellers = statisticDAO.getTop5BestSellingDrinks(chartFrom, chartTo);

        long totalRevenue = 0L;
        int totalCompletedOrders = 0;
        if (revenues != null) {
            for (RevenueByDay r : revenues) {
                totalRevenue += (r.getDoanhThu() != null ? r.getDoanhThu() : 0L);
                totalCompletedOrders += (r.getSoDonHoanTat() != null ? r.getSoDonHoanTat() : 0);
            }
        }

        int totalCupsSold = 0;
        if (bestSellers != null) {
            for (BestSellingDrink b : bestSellers) {
                totalCupsSold += (b.getTongLyBanRa() != null ? b.getTongLyBanRa() : 0);
            }
        }

        Map<String, Integer> statusCounts = donHangDAO.countByStatus();
        int pendingWebOrders = statusCounts.getOrDefault(DonHangDAO.STATUS_PENDING, 0);
        int preparingOrders = statusCounts.getOrDefault(DonHangDAO.STATUS_WAITING, 0);

        int readyOrders = statusCounts.getOrDefault(DonHangDAO.STATUS_READY, 0);
        List<NhanVien> staffMembers = new ArrayList<>();
        Map<Integer, String> drinkImgMap = new HashMap<>();
        List<DonHang> recentOrders = new ArrayList<>();
        try {
            List<NhanVien> allStaff = nhanVienDAO.findAll();
            if (allStaff != null) {
                for (NhanVien nv : allStaff) {
                    if (Boolean.TRUE.equals(nv.getDangHoatDong()) && staffMembers.size() < 6) {
                        staffMembers.add(nv);
                    }
                }
            }
            List<SanPham> allDrinks = sanPhamDAO.findAll();
            if (allDrinks != null) {
                for (SanPham sp : allDrinks) {
                    if (sp.getIdSanPham() != null && sp.getHinhAnh() != null) {
                        drinkImgMap.put(sp.getIdSanPham(), sp.getHinhAnh());
                    }
                }
            }
            List<DonHang> latest = donHangDAO.findAllPaginated(null, 1, 6);
            if (latest != null) {
                recentOrders = latest;
            }
        } catch (Exception ignored) {
            // Keep core revenue & best-seller stats resilient
        }

        req.setAttribute("revenues", revenues);
        req.setAttribute("bestSellers", bestSellers);
        req.setAttribute("totalRevenue", totalRevenue);
        req.setAttribute("totalCompletedOrders", totalCompletedOrders);
        req.setAttribute("totalCupsSold", totalCupsSold);
        req.setAttribute("pendingWebOrders", pendingWebOrders);
        req.setAttribute("preparingOrders", preparingOrders);
        req.setAttribute("readyOrders", readyOrders);
        req.setAttribute("staffMembers", staffMembers);
        req.setAttribute("drinkImgMap", drinkImgMap);
        req.setAttribute("recentOrders", recentOrders);
        req.setAttribute("fromDate", DateUtil.toString(chartFrom, "yyyy-MM-dd"));
        req.setAttribute("toDate", DateUtil.toString(chartTo, "yyyy-MM-dd"));
        req.setAttribute("isDateFiltered", isDateFiltered);
        req.getRequestDispatcher("/views/statistics/dashboard.jsp").forward(req, resp);
    }
}
