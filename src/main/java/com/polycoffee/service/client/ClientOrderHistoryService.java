package com.polycoffee.service.client;

import com.polycoffee.dao.ChiTietDonHangDAO;
import com.polycoffee.dao.ChiTietToppingDAO;
import com.polycoffee.dao.DanhMucDAO;
import com.polycoffee.dao.DonHangDAO;
import com.polycoffee.dao.KhachHangDAO;
import com.polycoffee.dao.KichCoSanPhamDAO;
import com.polycoffee.dao.SanPhamDAO;
import com.polycoffee.dao.ToppingDAO;
import com.polycoffee.dto.WebCartItem;
import com.polycoffee.entity.ChiTietDonHang;
import com.polycoffee.entity.ChiTietTopping;
import com.polycoffee.entity.DanhMuc;
import com.polycoffee.entity.DonHang;
import com.polycoffee.entity.KhachHang;
import com.polycoffee.entity.KichCoSanPham;
import com.polycoffee.entity.SanPham;
import com.polycoffee.entity.Topping;
import com.polycoffee.util.ParamUtil;
import com.polycoffee.util.SePayUtil;
import com.polycoffee.websocket.OrderNotificationSocket;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Service xu ly Tra cuu don hang Online, Huy don, Dat lai & Danh gia 1-5 sao.
 * @author Nam (Nhóm PolyCoffee - JAV102)
 */
public class ClientOrderHistoryService {

    private final DonHangDAO donHangDAO = new DonHangDAO();
    private final ChiTietDonHangDAO ctDAO = new ChiTietDonHangDAO();
    private final ChiTietToppingDAO ctToppingDAO = new ChiTietToppingDAO();
    private final DanhMucDAO danhMucDAO = new DanhMucDAO();
    private final KhachHangDAO khachHangDAO = new KhachHangDAO();
    private final KichCoSanPhamDAO kichCoDAO = new KichCoSanPhamDAO();
    private final SanPhamDAO sanPhamDAO = new SanPhamDAO();
    private final ToppingDAO toppingDAO = new ToppingDAO();
    private final ClientCartService cartService;
    private final ClientMenuService menuService;

    public ClientOrderHistoryService(ClientCartService cartService, ClientMenuService menuService) {
        this.cartService = cartService;
        this.menuService = menuService;
    }

    public boolean isAuthorizedOrderOwner(HttpServletRequest req, DonHang order) {
        if (order == null) {
            return false;
        }
        HttpSession session = req.getSession(false);
        if (session == null) {
            return false;
        }
        Object lastObj = session.getAttribute("lastWebOrder");
        if (lastObj instanceof DonHang && order.getIdDonHang().equals(((DonHang) lastObj).getIdDonHang())) {
            return true;
        }
        Object custObj = session.getAttribute("customer");
        return custObj instanceof KhachHang
                && order.getIdKhachHang() != null
                && order.getIdKhachHang().equals(((KhachHang) custObj).getIdKhachHang());
    }

    public void showOrderStatusPage(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        List<WebCartItem> cart = cartService.getOrCreateCart(session);
        cartService.syncCartBadge(session, cart);
        menuService.populateSharedProductMaps(req);

        String statusFilter = ParamUtil.getString(req, "status");
        if (statusFilter == null || statusFilter.isBlank()) {
            statusFilter = "ALL";
        }

        LinkedHashMap<Long, DonHang> orderPool = new LinkedHashMap<>();
        Object lastObj = session.getAttribute("lastWebOrder");
        if (lastObj instanceof DonHang) {
            DonHang refreshed = donHangDAO.findById(((DonHang) lastObj).getIdDonHang());
            if (refreshed != null) {
                session.setAttribute("lastWebOrder", refreshed);
                orderPool.put(refreshed.getIdDonHang(), refreshed);
            }
        }
        if (session.getAttribute("customer") instanceof KhachHang) {
            KhachHang logged = (KhachHang) session.getAttribute("customer");
            KhachHang freshCust = khachHangDAO.findById(logged.getIdKhachHang());
            if (freshCust != null) {
                session.setAttribute("customer", freshCust);
                for (DonHang dh : donHangDAO.findByCustomerId(freshCust.getIdKhachHang())) {
                    orderPool.putIfAbsent(dh.getIdDonHang(), dh);
                }
            }
        }

        List<DonHang> allOrders = new ArrayList<>(orderPool.values());
        allOrders.sort((a, b) -> {
            long t1 = a.getNgayTao() != null ? a.getNgayTao().getTime() : 0L;
            long t2 = b.getNgayTao() != null ? b.getNgayTao().getTime() : 0L;
            int cmp = Long.compare(t2, t1);
            return cmp != 0 ? cmp : Long.compare(
                    b.getIdDonHang() != null ? b.getIdDonHang() : 0L,
                    a.getIdDonHang() != null ? a.getIdDonHang() : 0L);
        });

        int cntAll = allOrders.size(), cntPending = 0, cntPreparing = 0, cntReady = 0, cntCompleted = 0, cntCancelled = 0;
        List<DonHang> filteredOrders = new ArrayList<>();
        for (DonHang dh : allOrders) {
            String st = dh.getTrangThaiDon();
            if (DonHangDAO.STATUS_PENDING.equals(st)) cntPending++;
            else if (DonHangDAO.STATUS_WAITING.equals(st)) cntPreparing++;
            else if (DonHangDAO.STATUS_READY.equals(st)) cntReady++;
            else if (DonHangDAO.STATUS_FINISH.equals(st)) cntCompleted++;
            else if (DonHangDAO.STATUS_CANCEL.equals(st)) cntCancelled++;

            if ("ALL".equals(statusFilter) || statusFilter.equals(st)) {
                filteredOrders.add(dh);
            }
        }

        long selectedId = ParamUtil.getLong(req, "id");
        DonHang selectedOrder = null;
        if (selectedId > 0) {
            DonHang cand = donHangDAO.findById(selectedId);
            if (cand != null && isAuthorizedOrderOwner(req, cand)) {
                selectedOrder = cand;
            }
        }
        if (selectedOrder == null && !filteredOrders.isEmpty()) {
            selectedOrder = filteredOrders.get(0);
        } else if (selectedOrder == null && !allOrders.isEmpty()) {
            selectedOrder = allOrders.get(0);
        }

        if (selectedOrder != null) {
            List<ChiTietDonHang> lines = ctDAO.findByDonHang(selectedOrder.getIdDonHang());
            Map<Long, List<ChiTietTopping>> ctToppingMap = new HashMap<>();
            for (ChiTietDonHang line : lines) {
                ctToppingMap.put(line.getIdCtDonHang(), ctToppingDAO.findByCtDonHang(line.getIdCtDonHang()));
            }
            req.setAttribute("selectedOrder", selectedOrder);
            req.setAttribute("orderDetails", lines);
            req.setAttribute("ctToppingMap", ctToppingMap);
            if ("UNPAID".equals(selectedOrder.getTrangThaiTt()) && !"CANCELLED".equals(selectedOrder.getTrangThaiDon())) {
                long payAmt = selectedOrder.getTongThanhToan() != null ? selectedOrder.getTongThanhToan() : 0L;
                SePayUtil.BankAccountInfo bank = SePayUtil.resolveBankAccount();
                String qrUrl = SePayUtil.buildQrImageUrl(payAmt, selectedOrder.getMaDonHang());
                req.setAttribute("sepayBank", bank);
                req.setAttribute("qrImageUrl", qrUrl);
                req.setAttribute("sepayConfigured", !qrUrl.isEmpty());
            }
        }

        req.setAttribute("orders", filteredOrders);
        req.setAttribute("statusFilter", statusFilter);
        req.setAttribute("cntAll", cntAll);
        req.setAttribute("cntPending", cntPending);
        req.setAttribute("cntPreparing", cntPreparing);
        req.setAttribute("cntReady", cntReady);
        req.setAttribute("cntCompleted", cntCompleted);
        req.setAttribute("cntCancelled", cntCancelled);
        req.getRequestDispatcher("/views/client/order-status.jsp").forward(req, resp);
    }

    public void submitRating(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        long billId = ParamUtil.getLong(req, "idDonHang");
        int stars = ParamUtil.getInt(req, "soSaoDanhGia");
        String review = ParamUtil.getString(req, "noiDungDanhGia");
        DonHang order = billId > 0 ? donHangDAO.findById(billId) : null;
        if (order != null && isAuthorizedOrderOwner(req, order)
                && DonHangDAO.STATUS_FINISH.equals(order.getTrangThaiDon())
                && stars >= 1 && stars <= 5) {
            donHangDAO.updateRating(billId, stars, review);
            req.getSession().setAttribute("lastWebOrder", donHangDAO.findById(billId));
            resp.sendRedirect(req.getContextPath() + "/khach-hang/don-hang?id=" + billId + "&msg=rated");
            return;
        }
        resp.sendRedirect(req.getContextPath() + "/khach-hang/don-hang" + (billId > 0 ? "?id=" + billId + "&msg=cannot_rate" : ""));
    }

    public void cancelOwnOrder(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        long orderId = ParamUtil.getLong(req, "idDonHang");
        DonHang order = orderId > 0 ? donHangDAO.findById(orderId) : null;
        if (order != null && isAuthorizedOrderOwner(req, order) && DonHangDAO.STATUS_PENDING.equals(order.getTrangThaiDon())) {
            boolean hasPaidAmount = "PAID".equals(order.getTrangThaiTt())
                    && order.getTongThanhToan() != null && order.getTongThanhToan() > 0L;
            String refundNote = hasPaidAmount
                    ? "REFUND_PENDING: Khách tự hủy đơn trước khi quầy pha chế"
                    : null;
            donHangDAO.cancelOrRefund(orderId, "Khách hàng hủy trước khi quầy xác nhận", refundNote);
            if (req.getSession().getAttribute("customer") instanceof KhachHang) {
                KhachHang fresh = khachHangDAO.findById(((KhachHang) req.getSession().getAttribute("customer")).getIdKhachHang());
                if (fresh != null) {
                    req.getSession().setAttribute("customer", fresh);
                }
            }
            req.getSession().setAttribute("lastWebOrder", donHangDAO.findById(orderId));
            OrderNotificationSocket.broadcast("ORDER_CANCELLED", order.getMaDonHang(),
                    DonHangDAO.STATUS_CANCEL, "Khách tự hủy đơn Online #" + order.getMaDonHang());
            resp.sendRedirect(req.getContextPath() + "/khach-hang/don-hang?id=" + orderId + "&msg=cancelled_ok");
            return;
        }
        resp.sendRedirect(req.getContextPath() + "/khach-hang/don-hang?id=" + orderId + "&msg=cannot_cancel");
    }

    public void reorderItems(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        long orderId = ParamUtil.getLong(req, "idDonHang");
        DonHang oldOrder = orderId > 0 ? donHangDAO.findById(orderId) : null;
        if (!isAuthorizedOrderOwner(req, oldOrder)) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/don-hang?msg=unauthorized");
            return;
        }
        HttpSession session = req.getSession();
        List<WebCartItem> cart = cartService.getOrCreateCart(session);
        List<ChiTietDonHang> lines = ctDAO.findByDonHang(orderId);
        for (ChiTietDonHang line : lines) {
            KichCoSanPham kc = kichCoDAO.findById(line.getIdKichCoSp());
            SanPham sp = kc != null ? sanPhamDAO.findById(kc.getIdSanPham()) : null;
            DanhMuc dm = (sp != null && sp.getIdDanhMuc() != null) ? danhMucDAO.findById(sp.getIdDanhMuc()) : null;
            if (kc != null && sp != null && dm != null
                    && "AVAILABLE".equals(kc.getTrangThai())
                    && "AVAILABLE".equals(sp.getTrangThai())
                    && "ACTIVE".equals(dm.getTrangThai())) {
                List<ChiTietTopping> oldTps = ctToppingDAO.findByCtDonHang(line.getIdCtDonHang());
                List<Topping> newTps = new ArrayList<>();
                long tpTotal = 0L;
                for (ChiTietTopping ctp : oldTps) {
                    Topping tp = toppingDAO.findById(ctp.getIdTopping());
                    if (tp != null && "AVAILABLE".equals(tp.getTrangThai())) {
                        newTps.add(tp);
                        tpTotal += tp.getGiaTopping();
                    }
                }
                cartService.addOrMergeCartItem(cart, ChiTietDonHang.builder()
                        .idKichCoSp(kc.getIdKichCoSp())
                        .soLuong(line.getSoLuong())
                        .donGiaChot(kc.getGiaBan())
                        .tongTienTopping(tpTotal)
                        .mucDuong(line.getMucDuong())
                        .mucDa(line.getMucDa())
                        .ghiChuPhaChe(line.getGhiChuPhaChe())
                        .build(), newTps);
            }
        }
        cartService.syncCartBadge(session, cart);
        cartService.writeCartCookie(req, resp, cart);
        resp.sendRedirect(req.getContextPath() + "/khach-hang/gio-hang?msg=reordered");
    }
}
