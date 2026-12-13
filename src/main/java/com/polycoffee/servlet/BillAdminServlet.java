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
import com.polycoffee.websocket.OrderNotificationSocket;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Servlet quan ly danh sach Hoa don toan quan (phan trang 10 don/trang), xem chi tiet & huy co ly do (Lab 6).
 *
 * @author Quang (Nhóm PolyCoffee - JAV102)
 */
@WebServlet({"/manager/bills", "/manager/bills/detail", "/manager/bills/update-status", "/manager/bills/cancel", "/manager/bills/confirm-refund"})
public class BillAdminServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final int PAGE_SIZE = 10;

    private final DonHangDAO donHangDAO = new DonHangDAO();
    private final ChiTietDonHangDAO ctDAO = new ChiTietDonHangDAO();
    private final ChiTietToppingDAO ctToppingDAO = new ChiTietToppingDAO();
    private final ToppingDAO toppingDAO = new ToppingDAO();
    private final NhanVienDAO nhanVienDAO = new NhanVienDAO();
    private final KhachHangDAO khachHangDAO = new KhachHangDAO();
    private final KichCoSanPhamDAO kichCoDAO = new KichCoSanPhamDAO();
    private final SanPhamDAO sanPhamDAO = new SanPhamDAO();
    private final NhatKyHeThongDAO nhatKyDAO = new NhatKyHeThongDAO();
    private final PhienCaLamViecDAO shiftDAO = new PhienCaLamViecDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String uri = req.getRequestURI();
        if (uri.endsWith("/detail")) {
            showDetail(req, resp);
            return;
        }
        listBills(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String uri = req.getRequestURI();
        if (uri.endsWith("/update-status")) {
            long billId = ParamUtil.getLong(req, "billId");
            String nextStatus = ParamUtil.getString(req, "trangThaiDon");
            DonHang before = billId > 0 ? donHangDAO.findById(billId) : null;
            if (before == null) {
                resp.sendRedirect(req.getContextPath() + "/manager/bills?msg=notfound");
                return;
            }
            String cur = before.getTrangThaiDon();
            boolean allowedTransition = (DonHangDAO.STATUS_PENDING.equals(cur) && DonHangDAO.STATUS_WAITING.equals(nextStatus))
                    || (DonHangDAO.STATUS_WAITING.equals(cur) && DonHangDAO.STATUS_READY.equals(nextStatus))
                    || (DonHangDAO.STATUS_READY.equals(cur) && DonHangDAO.STATUS_FINISH.equals(nextStatus));
            if (!allowedTransition) {
                resp.sendRedirect(req.getContextPath() + "/manager/bills/detail?id=" + billId + "&msg=invalid_status");
                return;
            }
            String oldJson = "{\"trang_thai_don\":\"" + cur + "\",\"trang_thai_tt\":\"" + before.getTrangThaiTt() + "\"}";
            if (DonHangDAO.STATUS_FINISH.equals(nextStatus)) {
                boolean wasUnpaid = "UNPAID".equals(before.getTrangThaiTt());
                before.setTrangThaiDon(DonHangDAO.STATUS_FINISH);
                if (wasUnpaid) {
                    before.setTrangThaiTt("PAID");
                }
                long total = before.getTongThanhToan() != null ? before.getTongThanhToan() : 0L;
                if (wasUnpaid && before.getIdCaLam() != null && total > 0L) {
                    if ("CASH".equalsIgnoreCase(before.getPhuongThucTt())) {
                        shiftDAO.addCashTotal(before.getIdCaLam(), total);
                    } else {
                        shiftDAO.addQrTotal(before.getIdCaLam(), total);
                    }
                }
                if ((before.getDiemCongThem() == null || before.getDiemCongThem() == 0)
                        && before.getIdKhachHang() != null && total >= 10000L) {
                    int earned = (int) (total / 10000L);
                    before.setDiemCongThem(earned);
                    if (earned > 0) {
                        khachHangDAO.creditPointsAtomic(before.getIdKhachHang(), earned);
                    }
                }
                donHangDAO.update(before);
            } else {
                donHangDAO.updateStatus(billId, nextStatus);
            }
            DonHang b = donHangDAO.findById(billId);
            logAction(req, "UPDATE_ORDER_STATUS",
                    b != null ? b.getMaDonHang() : String.valueOf(billId),
                    oldJson, "{\"trang_thai_don\":\"" + esc(nextStatus) + "\"}");
            if (b != null) {
                OrderNotificationSocket.broadcast("ORDER_STATUS_UPDATED", b.getMaDonHang(), nextStatus,
                        "Đơn " + b.getMaDonHang() + " chuyển sang " + nextStatus);
            }
            resp.sendRedirect(req.getContextPath() + "/manager/bills/detail?id=" + billId + "&msg=status_ok");
        } else if (uri.endsWith("/cancel")) {
            long billId = ParamUtil.getLong(req, "billId");
            String reason = ParamUtil.getString(req, "lyDoHuy");
            String refundNote = ParamUtil.getString(req, "ghiChuHoanTien");
            if (reason == null || reason.isBlank()) {
                resp.sendRedirect(req.getContextPath() + (billId > 0
                        ? "/manager/bills/detail?id=" + billId + "&msg=reason_required"
                        : "/manager/bills?msg=reason_required"));
                return;
            }
            if (billId > 0) {
                DonHang before = donHangDAO.findById(billId);
                if (before == null) {
                    resp.sendRedirect(req.getContextPath() + "/manager/bills?msg=notfound");
                    return;
                }
                String oldJson = "{\"trang_thai_don\":\"" + before.getTrangThaiDon() + "\",\"trang_thai_tt\":\"" + before.getTrangThaiTt() + "\"}";
                boolean hasPaidAmount = "PAID".equals(before.getTrangThaiTt())
                        && before.getTongThanhToan() != null && before.getTongThanhToan() > 0L;
                String effectiveRefundNote = (hasPaidAmount && refundNote != null && !refundNote.isBlank())
                        ? refundNote.trim() : null;
                if (hasPaidAmount) {
                    donHangDAO.cancelOrRefund(billId, reason.trim(), effectiveRefundNote);
                } else {
                    donHangDAO.cancelWithReason(billId, reason.trim());
                }
                DonHang b = donHangDAO.findById(billId);
                logAction(req, "ADMIN_CANCEL_BILL",
                        b != null ? b.getMaDonHang() : String.valueOf(billId),
                        oldJson,
                        "{\"trang_thai_don\":\"CANCELLED\",\"ly_do_huy\":\"" + esc(reason.trim()) + "\",\"ghi_chu_hoan_tien\":\"" + esc(effectiveRefundNote) + "\"}");
                if (b != null) {
                    OrderNotificationSocket.broadcast("ORDER_CANCELLED", b.getMaDonHang(), DonHangDAO.STATUS_CANCEL,
                            "Đơn " + b.getMaDonHang() + " đã bị hủy: " + reason.trim());
                }
            }
            resp.sendRedirect(req.getContextPath() + "/manager/bills?msg=cancelled");
        } else if (uri.endsWith("/confirm-refund")) {
            long billId = ParamUtil.getLong(req, "billId");
            DonHang b = billId > 0 ? donHangDAO.findById(billId) : null;
            if (b != null && DonHangDAO.STATUS_CANCEL.equals(b.getTrangThaiDon()) && "PAID".equals(b.getTrangThaiTt())) {
                String oldJson = "{\"trang_thai_tt\":\"PAID\",\"ghi_chu_hoan_tien\":\"" + esc(b.getGhiChuHoanTien()) + "\"}";
                String refundMethodNote = "CASH".equalsIgnoreCase(b.getPhuongThucTt())
                        ? "REFUNDED: Đã hoàn tiền mặt cho khách"
                        : "REFUNDED: Đã hoàn tiền QR cho khách";
                b.setTrangThaiTt("REFUNDED");
                b.setGhiChuHoanTien(refundMethodNote);
                donHangDAO.update(b);
                if (b.getIdCaLam() != null && b.getTongThanhToan() != null && b.getTongThanhToan() > 0L) {
                    if ("CASH".equalsIgnoreCase(b.getPhuongThucTt())) {
                        shiftDAO.subtractCashTotal(b.getIdCaLam(), b.getTongThanhToan());
                    } else {
                        shiftDAO.subtractQrTotal(b.getIdCaLam(), b.getTongThanhToan());
                    }
                }
                logAction(req, "CONFIRM_REFUND", b.getMaDonHang(), oldJson,
                        "{\"trang_thai_tt\":\"REFUNDED\",\"ghi_chu_hoan_tien\":\"" + esc(refundMethodNote) + "\"}");
                OrderNotificationSocket.broadcast("ORDER_REFUNDED", b.getMaDonHang(), "REFUNDED",
                        "Quản lý đã xác nhận hoàn tiền đơn " + b.getMaDonHang());
            }
            resp.sendRedirect(req.getContextPath() + "/manager/bills/detail?id=" + billId + "&msg=refund_ok");
        } else {
            resp.sendRedirect(req.getContextPath() + "/manager/bills");
        }
    }

    private void listBills(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String status = ParamUtil.getString(req, "status");
        String channel = ParamUtil.getString(req, "channel");
        String keyword = ParamUtil.getString(req, "keyword");
        String channelTrim = channel != null ? channel.trim().toUpperCase() : "";
        int page = Math.max(1, ParamUtil.getInt(req, "page"));

        int totalItems;
        int totalPages;
        List<DonHang> bills;
        boolean hasCustomFilter = (keyword != null && !keyword.isBlank()) || !channelTrim.isEmpty();
        if (hasCustomFilter) {
            StringBuilder sb = new StringBuilder("SELECT * FROM dbo.DON_HANG WHERE 1=1");
            List<Object> params = new ArrayList<>();
            if (keyword != null && !keyword.isBlank()) {
                sb.append(" AND ma_don_hang LIKE ?");
                params.add("%" + keyword.trim() + "%");
            }
            if (status != null && !status.isBlank()) {
                sb.append(" AND trang_thai_don = ?");
                params.add(status.trim());
            }
            if ("POS".equals(channelTrim) || "WEB".equals(channelTrim)) {
                sb.append(" AND kenh_ban = ?");
                params.add(channelTrim);
            }
            sb.append(" ORDER BY ngay_tao DESC, id_don_hang DESC");
            List<DonHang> matched = donHangDAO.findBySql(sb.toString(), params.toArray());
            totalItems = matched.size();
            totalPages = Math.max(1, (int) Math.ceil((double) totalItems / PAGE_SIZE));
            if (page > totalPages) {
                page = totalPages;
            }
            int from = Math.min(totalItems, (page - 1) * PAGE_SIZE);
            int to = Math.min(totalItems, from + PAGE_SIZE);
            bills = matched.subList(from, to);
        } else {
            totalItems = donHangDAO.countAllFiltered(status);
            totalPages = Math.max(1, (int) Math.ceil((double) totalItems / PAGE_SIZE));
            if (page > totalPages) {
                page = totalPages;
            }
            bills = donHangDAO.findAllPaginated(status, page, PAGE_SIZE);
        }

        Map<Integer, String> staffMap = new HashMap<>();
        for (NhanVien nv : nhanVienDAO.findAll()) {
            staffMap.put(nv.getIdNhanVien(), nv.getHoTen());
        }
        Map<Integer, String> customerMap = new HashMap<>();
        for (KhachHang kh : khachHangDAO.findAll()) {
            customerMap.put(kh.getIdKhachHang(), kh.getHoTen() + " (" + kh.getSoDienThoai() + ")");
        }

        req.setAttribute("bills", bills);
        req.setAttribute("staffMap", staffMap);
        req.setAttribute("customerMap", customerMap);
        req.setAttribute("status", status);
        req.setAttribute("channel", channelTrim);
        req.setAttribute("keyword", keyword);
        req.setAttribute("currentPage", page);
        req.setAttribute("totalPages", totalPages);
        req.setAttribute("totalItems", totalItems);
        req.getRequestDispatcher("/views/bills/bill-list.jsp").forward(req, resp);
    }

    private void showDetail(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        long id = ParamUtil.getLong(req, "id");
        DonHang bill = id > 0 ? donHangDAO.findById(id) : null;
        if (bill == null) {
            resp.sendRedirect(req.getContextPath() + "/manager/bills?msg=notfound");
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
            req.setAttribute("customer", khachHangDAO.findById(bill.getIdKhachHang()));
        }
        req.getRequestDispatcher("/views/bills/bill-detail.jsp").forward(req, resp);
    }

    private void logAction(HttpServletRequest req, String action, String maBanGhi, String cu, String moi) {
        try {
            NhanVien actor = AuthUtil.getUser(req);
            if (actor != null) {
                nhatKyDAO.create(NhatKyHeThong.builder()
                        .idNhanVien(actor.getIdNhanVien())
                        .loaiHanhDong(action)
                        .bangTacDong("DON_HANG")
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
