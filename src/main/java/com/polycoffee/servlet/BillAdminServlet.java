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
import com.polycoffee.entity.PhienCaLamViec;
import com.polycoffee.entity.SanPham;
import com.polycoffee.entity.Topping;
import com.polycoffee.util.AuthUtil;
import com.polycoffee.util.DateUtil;
import com.polycoffee.util.ParamUtil;
import com.polycoffee.websocket.OrderNotificationSocket;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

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
            NhanVien actor = AuthUtil.getUser(req);
            PhienCaLamViec openShift = shiftDAO.resolveOpenShiftForActor(actor != null ? actor.getIdNhanVien() : null);
            String oldJson = "{\"trang_thai_don\":\"" + cur + "\",\"trang_thai_tt\":\"" + before.getTrangThaiTt() + "\",\"id_ca_lam\":" + before.getIdCaLam() + "}";
            if (before.getIdNhanVien() == null && actor != null) {
                before.setIdNhanVien(actor.getIdNhanVien());
            }
            boolean newlyAttachedShift = false;
            if (before.getIdCaLam() == null && openShift != null) {
                before.setIdCaLam(openShift.getIdCaLam());
                newlyAttachedShift = true;
            }
            long total = before.getTongThanhToan() != null ? before.getTongThanhToan() : 0L;
            if (DonHangDAO.STATUS_FINISH.equals(nextStatus)) {
                boolean wasUnpaid = "UNPAID".equals(before.getTrangThaiTt());
                before.setTrangThaiDon(DonHangDAO.STATUS_FINISH);
                if (wasUnpaid) {
                    before.setTrangThaiTt("PAID");
                }
                if ((wasUnpaid || (newlyAttachedShift && "PAID".equals(before.getTrangThaiTt())))
                        && before.getIdCaLam() != null && total > 0L) {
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
                before.setTrangThaiDon(nextStatus);
                if (DonHangDAO.STATUS_WAITING.equals(nextStatus) && newlyAttachedShift
                        && "PAID".equals(before.getTrangThaiTt()) && before.getIdCaLam() != null && total > 0L) {
                    if ("CASH".equalsIgnoreCase(before.getPhuongThucTt())) {
                        shiftDAO.addCashTotal(before.getIdCaLam(), total);
                    } else {
                        shiftDAO.addQrTotal(before.getIdCaLam(), total);
                    }
                }
                donHangDAO.update(before);
            }
            DonHang b = donHangDAO.findById(billId);
            logAction(req, "UPDATE_ORDER_STATUS",
                    b != null ? b.getMaDonHang() : String.valueOf(billId),
                    oldJson, "{\"trang_thai_don\":\"" + esc(nextStatus) + "\",\"id_ca_lam\":" + (b != null ? b.getIdCaLam() : null) + "}");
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
            if (billId <= 0) {
                resp.sendRedirect(req.getContextPath() + "/manager/bills?msg=notfound");
                return;
            }
            DonHang before = donHangDAO.findById(billId);
            if (before == null) {
                resp.sendRedirect(req.getContextPath() + "/manager/bills?msg=notfound");
                return;
            }
            if (DonHangDAO.STATUS_CANCEL.equals(before.getTrangThaiDon())) {
                resp.sendRedirect(req.getContextPath() + "/manager/bills/detail?id=" + billId + "&msg=invalid_status");
                return;
            }
            NhanVien actor = AuthUtil.getUser(req);
            PhienCaLamViec openShift = shiftDAO.resolveOpenShiftForActor(actor != null ? actor.getIdNhanVien() : null);
            Integer actorId = actor != null ? actor.getIdNhanVien() : null;
            String actorLabel = actor != null ? (actor.getHoTen() + " (" + actor.getMaNhanVien() + ")") : "";
            Integer openShiftId = openShift != null ? openShift.getIdCaLam() : null;
            String openShiftCode = openShift != null ? openShift.getMaCaLam() : "";
            boolean neverAddedToShift = DonHangDAO.STATUS_PENDING.equals(before.getTrangThaiDon()) && before.getIdCaLam() == null;

            String oldJson = "{\"trang_thai_don\":\"" + before.getTrangThaiDon() + "\",\"trang_thai_tt\":\"" + before.getTrangThaiTt() + "\",\"id_ca_lam\":" + before.getIdCaLam() + "}";
            boolean hasPaidAmount = "PAID".equals(before.getTrangThaiTt())
                    && before.getTongThanhToan() != null && before.getTongThanhToan() > 0L;
            String effectiveRefundNote = null;
            if (hasPaidAmount) {
                String baseNote = (refundNote != null && !refundNote.isBlank())
                        ? refundNote.trim() : "REFUND_PENDING: Chờ hoàn tiền sau hủy đơn";
                if (neverAddedToShift && !baseNote.contains("Chưa vào ca")) {
                    baseNote = baseNote + " (Chưa vào ca)";
                }
                effectiveRefundNote = baseNote;
            }
            int updated = donHangDAO.cancelOrRefund(billId, reason.trim(), effectiveRefundNote, actorId, openShiftId);
            if (updated > 0) {
                DonHang b = donHangDAO.findById(billId);
                logAction(req, "ADMIN_CANCEL_BILL",
                        b != null ? b.getMaDonHang() : String.valueOf(billId),
                        oldJson,
                        "{\"trang_thai_don\":\"CANCELLED\",\"ly_do_huy\":\"" + esc(reason.trim())
                                + "\",\"ghi_chu_hoan_tien\":\"" + esc(effectiveRefundNote)
                                + "\",\"nhan_vien_huy\":\"" + esc(actorLabel)
                                + "\",\"id_ca_huy\":" + openShiftId
                                + ",\"ma_ca_huy\":\"" + esc(openShiftCode) + "\"}");
                if (b != null) {
                    OrderNotificationSocket.broadcast("ORDER_CANCELLED", b.getMaDonHang(), DonHangDAO.STATUS_CANCEL,
                            "Đơn " + b.getMaDonHang() + " đã bị hủy: " + reason.trim());
                }
            }
            resp.sendRedirect(req.getContextPath() + "/manager/bills/detail?id=" + billId + "&msg=cancelled");
        } else if (uri.endsWith("/confirm-refund")) {
            long billId = ParamUtil.getLong(req, "billId");
            DonHang b = billId > 0 ? donHangDAO.findById(billId) : null;
            if (b == null) {
                resp.sendRedirect(req.getContextPath() + "/manager/bills?msg=notfound");
                return;
            }
            if (!DonHangDAO.STATUS_CANCEL.equals(b.getTrangThaiDon())
                    || !"PAID".equals(b.getTrangThaiTt())
                    || b.getTongThanhToan() == null
                    || b.getTongThanhToan() <= 0L) {
                resp.sendRedirect(req.getContextPath() + "/manager/bills/detail?id=" + billId + "&msg=invalid_status");
                return;
            }
            String customRefundNote = ParamUtil.getString(req, "ghiChuHoanTien");
            NhanVien actor = AuthUtil.getUser(req);
            PhienCaLamViec openShift = shiftDAO.resolveOpenShiftForActor(actor != null ? actor.getIdNhanVien() : null);
            PhienCaLamViec billShift = b.getIdCaLam() != null ? shiftDAO.findById(b.getIdCaLam()) : null;
            boolean isCash = "CASH".equalsIgnoreCase(b.getPhuongThucTt());
            boolean neverAddedToShift = b.getGhiChuHoanTien() != null && b.getGhiChuHoanTien().contains("Chưa vào ca");

            Integer refundShiftId = openShift != null ? openShift.getIdCaLam() : (billShift != null ? billShift.getIdCaLam() : null);
            String refundShiftCode = openShift != null ? openShift.getMaCaLam() : (billShift != null ? billShift.getMaCaLam() : "");
            String shiftImpactNote;
            if (billShift != null && "OPEN".equals(billShift.getTrangThai()) && !neverAddedToShift) {
                if (isCash) {
                    shiftDAO.subtractCashTotal(billShift.getIdCaLam(), b.getTongThanhToan());
                } else {
                    shiftDAO.subtractQrTotal(billShift.getIdCaLam(), b.getTongThanhToan());
                }
                refundShiftId = billShift.getIdCaLam();
                refundShiftCode = billShift.getMaCaLam();
                shiftImpactNote = "Trừ ca " + billShift.getMaCaLam();
            } else if (isCash && openShift != null && !neverAddedToShift) {
                shiftDAO.subtractCashTotal(openShift.getIdCaLam(), b.getTongThanhToan());
                shiftImpactNote = "Chi tiền mặt từ ca " + openShift.getMaCaLam() + " (ca gốc đã chốt)";
            } else if (neverAddedToShift) {
                shiftImpactNote = "Đơn chưa cộng vào ca";
            } else {
                shiftImpactNote = "Không trừ ca cũ đã chốt";
            }

            String oldJson = "{\"trang_thai_tt\":\"PAID\",\"ghi_chu_hoan_tien\":\"" + esc(b.getGhiChuHoanTien()) + "\",\"id_ca_lam\":" + b.getIdCaLam() + "}";
            StringBuilder noteBuilder = new StringBuilder(
                    isCash ? "REFUNDED: Đã hoàn tiền mặt cho khách" : "REFUNDED: Đã hoàn tiền QR cho khách");
            if (customRefundNote != null && !customRefundNote.isBlank()) {
                noteBuilder.append(" - ").append(customRefundNote.trim());
            } else if (b.getGhiChuHoanTien() != null && !b.getGhiChuHoanTien().isBlank()) {
                String prev = b.getGhiChuHoanTien().replaceFirst("^REFUND_PENDING:\\s*", "").trim();
                if (!prev.isEmpty() && !"Chờ hoàn tiền sau hủy đơn".equals(prev) && !"Chờ hoàn tiền sau hủy đơn (Chưa vào ca)".equals(prev)) {
                    noteBuilder.append(" (").append(prev).append(")");
                }
            }
            noteBuilder.append(" | ").append(shiftImpactNote);
            String finalNote = noteBuilder.length() > 300 ? noteBuilder.substring(0, 300) : noteBuilder.toString();

            b.setTrangThaiTt("REFUNDED");
            b.setGhiChuHoanTien(finalNote);
            if (b.getIdCaLam() == null && openShift != null) {
                b.setIdCaLam(openShift.getIdCaLam());
            }
            donHangDAO.update(b);

            String actorLabel = actor != null ? (actor.getHoTen() + " (" + actor.getMaNhanVien() + ")") : "";
            logAction(req, "CONFIRM_REFUND", b.getMaDonHang(), oldJson,
                    "{\"trang_thai_tt\":\"REFUNDED\",\"phuong_thuc_tt\":\"" + esc(b.getPhuongThucTt())
                            + "\",\"so_tien_hoan\":" + b.getTongThanhToan()
                            + ",\"ghi_chu_hoan_tien\":\"" + esc(finalNote)
                            + "\",\"nguoi_hoan_tien\":\"" + esc(actorLabel)
                            + "\",\"id_ca_hoan_tien\":" + refundShiftId
                            + ",\"ma_ca_hoan_tien\":\"" + esc(refundShiftCode) + "\"}");
            OrderNotificationSocket.broadcast("ORDER_REFUNDED", b.getMaDonHang(), "REFUNDED",
                    "Quản lý đã xác nhận hoàn tiền đơn " + b.getMaDonHang());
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
        String payStatus = ParamUtil.getString(req, "payStatus");
        int staffIdFilter = ParamUtil.getInt(req, "staffId");
        int shiftIdFilter = ParamUtil.getInt(req, "shiftId");
        String rawFrom = ParamUtil.getString(req, "fromDate");
        String rawTo = ParamUtil.getString(req, "toDate");
        Date fromDate = ParamUtil.getDate(req, "fromDate", "yyyy-MM-dd");
        Date toDate = ParamUtil.getDate(req, "toDate", "yyyy-MM-dd");
        if (fromDate != null && toDate != null && fromDate.after(toDate)) {
            Date tmp = fromDate;
            fromDate = toDate;
            toDate = tmp;
        }
        Date fromStart = fromDate != null ? startOfDay(fromDate) : null;
        Date toEnd = toDate != null ? endOfDay(toDate) : null;

        String channelTrim = channel != null ? channel.trim().toUpperCase(Locale.ROOT) : "";
        String statusTrim = status != null ? status.trim().toUpperCase(Locale.ROOT) : "";
        String payTrim = payStatus != null ? payStatus.trim().toUpperCase(Locale.ROOT) : "";
        String kwLower = keyword != null ? keyword.trim().toLowerCase(Locale.ROOT) : "";
        int page = Math.max(1, ParamUtil.getInt(req, "page"));

        List<NhanVien> staffList = nhanVienDAO.findAll();
        Map<Integer, String> staffMap = new HashMap<>();
        for (NhanVien nv : staffList) {
            staffMap.put(nv.getIdNhanVien(), nv.getHoTen());
        }
        List<KhachHang> customerList = khachHangDAO.findAll();
        Map<Integer, String> customerMap = new HashMap<>();
        Map<Integer, String> customerSearchMap = new HashMap<>();
        for (KhachHang kh : customerList) {
            customerMap.put(kh.getIdKhachHang(), kh.getHoTen() + " (" + kh.getSoDienThoai() + ")");
            customerSearchMap.put(kh.getIdKhachHang(),
                    ((kh.getHoTen() != null ? kh.getHoTen() : "") + " " + (kh.getSoDienThoai() != null ? kh.getSoDienThoai() : "")).toLowerCase(Locale.ROOT));
        }
        List<PhienCaLamViec> shiftList = shiftDAO.findAll();
        Map<Integer, String> shiftMap = new HashMap<>();
        for (PhienCaLamViec ca : shiftList) {
            shiftMap.put(ca.getIdCaLam(), ca.getMaCaLam());
        }

        Map<String, Integer> cancelActorIdMap = new HashMap<>();
        Map<String, String> cancelActorMap = new HashMap<>();
        List<NhatKyHeThong> cancelLogs = nhatKyDAO.findBySql(
                "SELECT * FROM dbo.NHAT_KY_HE_THONG WHERE bang_tac_dong = 'DON_HANG' "
                        + "AND loai_hanh_dong IN ('ADMIN_CANCEL_BILL','CANCEL_POS_BILL','CANCEL_WEB_ORDER','NO_SHOW_WEB_ORDER') "
                        + "ORDER BY thoi_gian DESC, id_nhat_ky DESC");
        for (NhatKyHeThong log : cancelLogs) {
            if (log.getMaBanGhi() != null && !cancelActorIdMap.containsKey(log.getMaBanGhi())) {
                cancelActorIdMap.put(log.getMaBanGhi(), log.getIdNhanVien());
                String actorName = log.getIdNhanVien() != null ? staffMap.get(log.getIdNhanVien()) : null;
                if (actorName != null) {
                    cancelActorMap.put(log.getMaBanGhi(), actorName);
                }
            }
        }

        List<DonHang> allOrders = donHangDAO.findBySql("SELECT * FROM dbo.DON_HANG ORDER BY ngay_tao DESC, id_don_hang DESC");
        int totalAllOrders = allOrders.size();
        int pendingRefundCount = 0;
        List<DonHang> matched = new ArrayList<>();
        long filteredCompletedRevenue = 0L;
        int filteredCompletedCount = 0;

        for (DonHang dh : allOrders) {
            long totalPay = dh.getTongThanhToan() != null ? dh.getTongThanhToan() : 0L;
            boolean isRefundPending = DonHangDAO.STATUS_CANCEL.equals(dh.getTrangThaiDon())
                    && "PAID".equals(dh.getTrangThaiTt()) && totalPay > 0L;
            if (isRefundPending) {
                pendingRefundCount++;
            }

            if (!statusTrim.isEmpty() && !statusTrim.equals(dh.getTrangThaiDon())) {
                continue;
            }
            if (("POS".equals(channelTrim) || "WEB".equals(channelTrim)) && !channelTrim.equals(dh.getKenhBan())) {
                continue;
            }
            if (!payTrim.isEmpty()) {
                if ("REFUND_PENDING".equals(payTrim)) {
                    if (!isRefundPending) continue;
                } else if ("PAID".equals(payTrim)) {
                    if (!"PAID".equals(dh.getTrangThaiTt()) || isRefundPending) continue;
                } else if (!payTrim.equals(dh.getTrangThaiTt())) {
                    continue;
                }
            }
            if (staffIdFilter > 0) {
                Integer cancelActorId = dh.getMaDonHang() != null ? cancelActorIdMap.get(dh.getMaDonHang()) : null;
                boolean matchStaff = (dh.getIdNhanVien() != null && dh.getIdNhanVien() == staffIdFilter)
                        || (cancelActorId != null && cancelActorId == staffIdFilter);
                if (!matchStaff) continue;
            }
            if (shiftIdFilter > 0 && (dh.getIdCaLam() == null || dh.getIdCaLam() != shiftIdFilter)) {
                continue;
            }
            if (fromStart != null && (dh.getNgayTao() == null || dh.getNgayTao().before(fromStart))) {
                continue;
            }
            if (toEnd != null && (dh.getNgayTao() == null || dh.getNgayTao().after(toEnd))) {
                continue;
            }
            if (!kwLower.isEmpty()) {
                boolean matchCode = dh.getMaDonHang() != null && dh.getMaDonHang().toLowerCase(Locale.ROOT).contains(kwLower);
                boolean matchPin = dh.getMaNhanDo() != null && dh.getMaNhanDo().toLowerCase(Locale.ROOT).contains(kwLower);
                String custTxt = dh.getIdKhachHang() != null ? customerSearchMap.get(dh.getIdKhachHang()) : null;
                boolean matchCust = custTxt != null && custTxt.contains(kwLower);
                if (!matchCode && !matchPin && !matchCust) continue;
            }

            matched.add(dh);
            if (DonHangDAO.STATUS_FINISH.equals(dh.getTrangThaiDon()) && "PAID".equals(dh.getTrangThaiTt())) {
                filteredCompletedCount++;
                filteredCompletedRevenue += totalPay;
            }
        }

        int totalItems = matched.size();
        int totalPages = Math.max(1, (int) Math.ceil((double) totalItems / PAGE_SIZE));
        if (page > totalPages) {
            page = totalPages;
        }
        int from = Math.min(totalItems, (page - 1) * PAGE_SIZE);
        int to = Math.min(totalItems, from + PAGE_SIZE);
        List<DonHang> bills = matched.subList(from, to);

        req.setAttribute("bills", bills);
        req.setAttribute("staffMap", staffMap);
        req.setAttribute("customerMap", customerMap);
        req.setAttribute("shiftMap", shiftMap);
        req.setAttribute("cancelActorMap", cancelActorMap);
        req.setAttribute("staffList", staffList);
        req.setAttribute("shiftList", shiftList);
        req.setAttribute("totalAllOrders", totalAllOrders);
        req.setAttribute("pendingRefundCount", pendingRefundCount);
        req.setAttribute("filteredCompletedRevenue", filteredCompletedRevenue);
        req.setAttribute("filteredCompletedCount", filteredCompletedCount);
        req.setAttribute("status", statusTrim);
        req.setAttribute("channel", channelTrim);
        req.setAttribute("payStatus", payTrim);
        req.setAttribute("staffId", staffIdFilter);
        req.setAttribute("shiftId", shiftIdFilter);
        req.setAttribute("fromDate", fromDate != null ? DateUtil.toString(fromDate, "yyyy-MM-dd") : (rawFrom != null ? rawFrom : ""));
        req.setAttribute("toDate", toDate != null ? DateUtil.toString(toDate, "yyyy-MM-dd") : (rawTo != null ? rawTo : ""));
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
            KhachHang cust = khachHangDAO.findById(bill.getIdKhachHang());
            req.setAttribute("customer", cust);
            req.setAttribute("maskedCustomerPhone", cust != null ? ParamUtil.maskPhone(cust.getSoDienThoai()) : null);
        }
        populateBillAuditAttributes(req, bill, nhanVienDAO, shiftDAO, nhatKyDAO);
        req.getRequestDispatcher("/views/bills/bill-detail.jsp").forward(req, resp);
    }

    public static void populateBillAuditAttributes(HttpServletRequest req, DonHang bill,
            NhanVienDAO nhanVienDAO, PhienCaLamViecDAO shiftDAO, NhatKyHeThongDAO nhatKyDAO) {
        if (bill == null) {
            return;
        }
        PhienCaLamViec billShift = bill.getIdCaLam() != null ? shiftDAO.findById(bill.getIdCaLam()) : null;
        if (billShift != null) {
            req.setAttribute("shift", billShift);
        }
        String fallbackShiftCode = billShift != null ? billShift.getMaCaLam() : null;
        List<NhatKyHeThong> orderLogs = nhatKyDAO.findBySql(
                "SELECT * FROM dbo.NHAT_KY_HE_THONG WHERE bang_tac_dong = 'DON_HANG' AND ma_ban_ghi = ? "
                        + "ORDER BY thoi_gian DESC, id_nhat_ky DESC",
                bill.getMaDonHang());
        NhatKyHeThong cancelLog = null;
        NhatKyHeThong refundLog = null;
        for (NhatKyHeThong log : orderLogs) {
            String act = log.getLoaiHanhDong();
            if (cancelLog == null && ("ADMIN_CANCEL_BILL".equals(act) || "CANCEL_POS_BILL".equals(act)
                    || "CANCEL_WEB_ORDER".equals(act) || "NO_SHOW_WEB_ORDER".equals(act))) {
                cancelLog = log;
            }
            if (refundLog == null && "CONFIRM_REFUND".equals(act)) {
                refundLog = log;
            }
        }
        if (cancelLog != null) {
            NhanVien cancelActor = cancelLog.getIdNhanVien() != null ? nhanVienDAO.findById(cancelLog.getIdNhanVien()) : null;
            String cancelActorName = cancelActor != null
                    ? (cancelActor.getHoTen() + " (" + cancelActor.getMaNhanVien() + ")")
                    : extractJsonStr(cancelLog.getDuLieuMoi(), "nhan_vien_huy");
            String cancelShiftCode = extractJsonStr(cancelLog.getDuLieuMoi(), "ma_ca_huy");
            if (cancelShiftCode == null || cancelShiftCode.isBlank()) {
                cancelShiftCode = fallbackShiftCode;
            }
            req.setAttribute("cancelActorName", cancelActorName);
            req.setAttribute("cancelShiftCode", cancelShiftCode);
            req.setAttribute("cancelTime", cancelLog.getThoiGian());
        }
        if (refundLog != null) {
            NhanVien refundActor = refundLog.getIdNhanVien() != null ? nhanVienDAO.findById(refundLog.getIdNhanVien()) : null;
            String refundActorName = refundActor != null
                    ? (refundActor.getHoTen() + " (" + refundActor.getMaNhanVien() + ")")
                    : extractJsonStr(refundLog.getDuLieuMoi(), "nguoi_hoan_tien");
            String refundShiftCode = extractJsonStr(refundLog.getDuLieuMoi(), "ma_ca_hoan_tien");
            if (refundShiftCode == null || refundShiftCode.isBlank()) {
                refundShiftCode = fallbackShiftCode;
            }
            req.setAttribute("refundActorName", refundActorName);
            req.setAttribute("refundShiftCode", refundShiftCode);
            req.setAttribute("refundTime", refundLog.getThoiGian());
        }
    }

    private static String extractJsonStr(String json, String key) {
        if (json == null || json.isBlank()) {
            return null;
        }
        Matcher m = Pattern.compile("\"" + Pattern.quote(key) + "\"\\s*:\\s*\"([^\"]*)\"").matcher(json);
        return m.find() ? m.group(1) : null;
    }

    private static Date startOfDay(Date date) {
        Calendar cal = Calendar.getInstance();
        cal.setTime(date);
        cal.set(Calendar.HOUR_OF_DAY, 0);
        cal.set(Calendar.MINUTE, 0);
        cal.set(Calendar.SECOND, 0);
        cal.set(Calendar.MILLISECOND, 0);
        return cal.getTime();
    }

    private static Date endOfDay(Date date) {
        Calendar cal = Calendar.getInstance();
        cal.setTime(date);
        cal.set(Calendar.HOUR_OF_DAY, 23);
        cal.set(Calendar.MINUTE, 59);
        cal.set(Calendar.SECOND, 59);
        cal.set(Calendar.MILLISECOND, 999);
        return cal.getTime();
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
