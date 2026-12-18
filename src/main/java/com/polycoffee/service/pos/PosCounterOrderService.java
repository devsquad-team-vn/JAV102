package com.polycoffee.service.pos;

import com.polycoffee.dao.ChiTietDonHangDAO;
import com.polycoffee.dao.ChiTietToppingDAO;
import com.polycoffee.dao.DanhMucDAO;
import com.polycoffee.dao.DonHangDAO;
import com.polycoffee.dao.KhachHangDAO;
import com.polycoffee.dao.KhuyenMaiDAO;
import com.polycoffee.dao.KichCoSanPhamDAO;
import com.polycoffee.dao.PhienCaLamViecDAO;
import com.polycoffee.dao.SanPhamDAO;
import com.polycoffee.dao.ToppingDAO;
import com.polycoffee.entity.ChiTietDonHang;
import com.polycoffee.entity.ChiTietTopping;
import com.polycoffee.entity.DanhMuc;
import com.polycoffee.entity.DonHang;
import com.polycoffee.entity.KhachHang;
import com.polycoffee.entity.KhuyenMai;
import com.polycoffee.entity.KichCoSanPham;
import com.polycoffee.entity.NhanVien;
import com.polycoffee.entity.PhienCaLamViec;
import com.polycoffee.entity.SanPham;
import com.polycoffee.entity.Topping;
import com.polycoffee.util.AuthUtil;
import com.polycoffee.util.CodeGeneratorUtil;
import com.polycoffee.util.ParamUtil;
import com.polycoffee.util.SePayUtil;
import com.polycoffee.websocket.OrderNotificationSocket;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * Service xu ly man hinh ban hang POS tai quay, thao tac mon/gio, bat/tat het mon & huy hoa don.
 * @author Kiệt (Nhóm PolyCoffee - JAV102)
 */
public class PosCounterOrderService {

    private final DonHangDAO donHangDAO = new DonHangDAO();
    private final ChiTietDonHangDAO ctDAO = new ChiTietDonHangDAO();
    private final ChiTietToppingDAO ctToppingDAO = new ChiTietToppingDAO();
    private final DanhMucDAO danhMucDAO = new DanhMucDAO();
    private final SanPhamDAO sanPhamDAO = new SanPhamDAO();
    private final KichCoSanPhamDAO kichCoDAO = new KichCoSanPhamDAO();
    private final ToppingDAO toppingDAO = new ToppingDAO();
    private final KhuyenMaiDAO khuyenMaiDAO = new KhuyenMaiDAO();
    private final KhachHangDAO khachHangDAO = new KhachHangDAO();
    private final PhienCaLamViecDAO shiftDAO = new PhienCaLamViecDAO();
    private final PosSupportHelper helper;

    public PosCounterOrderService(PosSupportHelper helper) {
        this.helper = helper;
    }

    public void showPosView(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int catFilter = ParamUtil.getInt(req, "categoryId");
        String keyword = ParamUtil.getString(req, "keyword");
        long billId = ParamUtil.getLong(req, "billId");

        NhanVien currentUser = AuthUtil.getUser(req);
        PhienCaLamViec myOpenShift = currentUser != null
                ? shiftDAO.findOpenShiftByStaff(currentUser.getIdNhanVien()) : null;
        req.setAttribute("openShift", myOpenShift);
        req.setAttribute("openShiftOverdue", PhienCaLamViecDAO.isOverdueShift(myOpenShift));

        List<DonHang> pendingWebBills = donHangDAO.findBySql(
                "SELECT * FROM dbo.DON_HANG WHERE trang_thai_don = ? AND (kenh_ban <> 'WEB' OR trang_thai_tt <> 'UNPAID') ORDER BY ngay_tao ASC",
                DonHangDAO.STATUS_PENDING);
        req.setAttribute("pendingWebBills", pendingWebBills);

        req.setAttribute("onlineBadgeCount", donHangDAO.countActiveOnlineOrders());

        List<DonHang> waitingBills = donHangDAO.findByTrangThaiDon(DonHangDAO.STATUS_WAITING);
        req.setAttribute("waitingBills", waitingBills);

        if (billId <= 0 && !waitingBills.isEmpty()) {
            billId = waitingBills.get(0).getIdDonHang();
        }

        DonHang currentBill = billId > 0 ? donHangDAO.findById(billId) : null;
        req.setAttribute("currentBill", currentBill);
        SePayUtil.BankAccountInfo sepayBank = SePayUtil.resolveBankAccount();
        req.setAttribute("sepayBank", sepayBank);
        if (currentBill != null && currentBill.getTongThanhToan() != null && currentBill.getTongThanhToan() > 0) {
            String posQrUrl = SePayUtil.buildQrImageUrl(currentBill.getTongThanhToan(), currentBill.getMaDonHang());
            req.setAttribute("posQrImageUrl", posQrUrl);
        }

        Map<Integer, String> toppingNameMap = new HashMap<>();
        List<Topping> allToppings = toppingDAO.findAll();
        List<Topping> availableToppings = new ArrayList<>();
        for (Topping tp : allToppings) {
            toppingNameMap.put(tp.getIdTopping(), tp.getTenTopping());
            if ("AVAILABLE".equals(tp.getTrangThai())) {
                availableToppings.add(tp);
            }
        }
        req.setAttribute("allToppings", allToppings);
        req.setAttribute("availableToppings", availableToppings);
        req.setAttribute("toppingNameMap", toppingNameMap);

        Map<Long, List<ChiTietTopping>> ctToppingMap = new HashMap<>();
        if (currentBill != null) {
            List<ChiTietDonHang> details = ctDAO.findByDonHang(currentBill.getIdDonHang());
            if (!details.isEmpty()) {
                List<Long> ctIds = new ArrayList<>(details.size());
                for (ChiTietDonHang ct : details) {
                    ctIds.add(ct.getIdCtDonHang());
                }
                for (ChiTietTopping ctp : ctToppingDAO.findByCtDonHangIds(ctIds)) {
                    ctToppingMap.computeIfAbsent(ctp.getIdCtDonHang(), k -> new ArrayList<>()).add(ctp);
                }
            }
            req.setAttribute("billDetails", details);
            if (currentBill.getIdKhachHang() != null) {
                req.setAttribute("attachedCustomer", khachHangDAO.findById(currentBill.getIdKhachHang()));
                Object verifiedObj = req.getSession().getAttribute("posVerifiedCust_" + currentBill.getIdDonHang());
                req.setAttribute("customerVerified",
                        verifiedObj != null && verifiedObj.equals(currentBill.getIdKhachHang()));
            }
        }
        req.setAttribute("ctToppingMap", ctToppingMap);

        List<DanhMuc> categories = danhMucDAO.findBySql(
                "SELECT * FROM dbo.DANH_MUC WHERE trang_thai = 'ACTIVE' ORDER BY thu_tu_hien_thi ASC, id_danh_muc ASC");
        Set<Integer> activeCatIds = new HashSet<>();
        for (DanhMuc dm : categories) {
            if (dm.getIdDanhMuc() != null) {
                activeCatIds.add(dm.getIdDanhMuc());
            }
        }
        List<SanPham> allDrinks = sanPhamDAO.findAll();
        List<SanPham> menuDrinks = new ArrayList<>();
        List<SanPham> stockToggleDrinks = new ArrayList<>();
        Map<Integer, String> drinkNameMap = new HashMap<>();
        for (SanPham sp : allDrinks) {
            drinkNameMap.put(sp.getIdSanPham(), sp.getTenSanPham());
            if (sp.getIdDanhMuc() == null || !activeCatIds.contains(sp.getIdDanhMuc())) {
                continue;
            }
            if (!"DISCONTINUED".equals(sp.getTrangThai())) {
                stockToggleDrinks.add(sp);
            }
            if (!"AVAILABLE".equals(sp.getTrangThai())) {
                continue;
            }
            if (catFilter > 0 && !Integer.valueOf(catFilter).equals(sp.getIdDanhMuc())) {
                continue;
            }
            if (keyword != null && !keyword.isBlank()
                    && (sp.getTenSanPham() == null || !sp.getTenSanPham().toLowerCase().contains(keyword.toLowerCase()))) {
                continue;
            }
            menuDrinks.add(sp);
        }

        List<KichCoSanPham> allSizes = kichCoDAO.findAll();
        Map<Integer, List<KichCoSanPham>> sizeMap = new HashMap<>();
        Map<Integer, KichCoSanPham> sizeDetailMap = new HashMap<>();
        for (KichCoSanPham kc : allSizes) {
            sizeDetailMap.put(kc.getIdKichCoSp(), kc);
            if ("AVAILABLE".equals(kc.getTrangThai())) {
                sizeMap.computeIfAbsent(kc.getIdSanPham(), k -> new ArrayList<>()).add(kc);
            }
        }

        req.setAttribute("categories", categories);
        req.setAttribute("menuDrinks", menuDrinks);
        req.setAttribute("stockToggleDrinks", stockToggleDrinks);
        req.setAttribute("allSizes", allSizes);
        req.setAttribute("sizeMap", sizeMap);
        req.setAttribute("sizeDetailMap", sizeDetailMap);
        req.setAttribute("drinkNameMap", drinkNameMap);
        req.setAttribute("categoryId", catFilter);
        req.setAttribute("keyword", keyword);

        List<KhuyenMai> allPosKm = khuyenMaiDAO.findBySql(
                "SELECT * FROM dbo.KHUYEN_MAI WHERE trang_thai = 'ACTIVE' ORDER BY thu_tu_hien_thi ASC, id_khuyen_mai DESC");
        List<KhuyenMai> posVouchers = new ArrayList<>();
        Date nowPos = new Date();
        for (KhuyenMai km : allPosKm) {
            String scope = km.getPhamViApDung() != null ? km.getPhamViApDung().trim().toUpperCase() : "ALL";
            boolean scopeOk = scope.isEmpty() || "ALL".equals(scope) || "POS".equals(scope) || "PUBLIC".equals(scope);
            boolean inTime = (km.getNgayBatDau() == null || !nowPos.before(km.getNgayBatDau()))
                    && (km.getNgayKetThuc() == null || !nowPos.after(km.getNgayKetThuc()));
            int used = km.getSoLuotDaDung() != null ? km.getSoLuotDaDung() : 0;
            boolean hasQuota = km.getTongLuotPhatHanh() == null || used < km.getTongLuotPhatHanh();
            if (scopeOk && inTime && hasQuota) {
                posVouchers.add(km);
            }
        }
        req.setAttribute("activeVouchers", posVouchers);

        if (!"paid".equals(ParamUtil.getString(req, "msg"))) {
            req.getSession().removeAttribute("lastReceiptBill");
            req.getSession().removeAttribute("lastReceiptDetails");
            req.getSession().removeAttribute("lastReceiptCustomer");
            req.getSession().removeAttribute("lastReceiptToppingMap");
        }
        req.getRequestDispatcher("/views/pos/view.jsp").forward(req, resp);
    }

    private long createNewEmptyPosBill(NhanVien user, String hinhThuc, String banTheRung, Integer idKh) {
        PhienCaLamViec myOpenShift = user != null ? shiftDAO.findOpenShiftByStaff(user.getIdNhanVien()) : null;
        Integer idCa = myOpenShift != null ? myOpenShift.getIdCaLam() : null;

        DonHang bill = DonHang.builder()
                .maDonHang(CodeGeneratorUtil.nextOrderCode())
                .idKhachHang(idKh)
                .idNhanVien(user.getIdNhanVien())
                .idCaLam(idCa)
                .kenhBan("POS")
                .hinhThucPhucVu(hinhThuc != null && !hinhThuc.isBlank() ? hinhThuc : "DINE_IN")
                .soBanTheRung(banTheRung)
                .tongTienMon(0L)
                .tienGiamVoucher(0L)
                .diemSuDung(0)
                .tienGiamDiem(0L)
                .tongThanhToan(0L)
                .diemCongThem(0)
                .phuongThucTt("CASH")
                .tienKhachDua(0L)
                .tienThoiLai(0L)
                .trangThaiTt("UNPAID")
                .trangThaiDon(DonHangDAO.STATUS_WAITING)
                .ngayTao(new Date())
                .build();
        return donHangDAO.createWithBillDetails(bill, new ArrayList<>());
    }

    public void createBill(HttpServletRequest req, HttpServletResponse resp, NhanVien user) throws IOException {
        if (user == null || shiftDAO.findOpenShiftByStaff(user.getIdNhanVien()) == null) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?msg=no_shift");
            return;
        }
        String hinhThuc = ParamUtil.getString(req, "hinhThucPhucVu");
        String banThe = ParamUtil.getString(req, "soBanTheRung");
        String phone = ParamUtil.getString(req, "customerPhone");
        Integer idKh = null;
        if (phone != null && !phone.isBlank()) {
            KhachHang kh = khachHangDAO.findBySoDienThoai(phone);
            if (kh != null) {
                idKh = kh.getIdKhachHang();
            }
        }
        long id = createNewEmptyPosBill(user, hinhThuc, banThe, idKh);
        helper.logAction(req, user, "CREATE_POS_BILL", String.valueOf(id), "{\"kenh\":\"POS\"}");
        resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + id);
    }

    public void updateOrderInfo(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        long billId = ParamUtil.getLong(req, "billId");
        String hinhThuc = ParamUtil.getString(req, "hinhThucPhucVu");
        String banThe = ParamUtil.getString(req, "soBanTheRung");
        DonHang bill = billId > 0 ? donHangDAO.findById(billId) : null;
        if (bill != null && DonHangDAO.STATUS_WAITING.equals(bill.getTrangThaiDon())) {
            if ("TAKE_AWAY".equals(hinhThuc) || "DINE_IN".equals(hinhThuc)) {
                bill.setHinhThucPhucVu(hinhThuc);
            }
            bill.setSoBanTheRung(banThe != null ? banThe.trim() : null);
            donHangDAO.update(bill);
        }
        resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=info_ok");
    }

    public void addItem(HttpServletRequest req, HttpServletResponse resp, NhanVien user) throws IOException {
        if (user == null || shiftDAO.findOpenShiftByStaff(user.getIdNhanVien()) == null) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?msg=no_shift");
            return;
        }
        long billId = ParamUtil.getLong(req, "billId");
        int sizeId = ParamUtil.getInt(req, "idKichCoSp");
        int qty = Math.max(1, ParamUtil.getInt(req, "quantity"));
        String mucDuong = ParamUtil.getString(req, "mucDuong");
        String mucDa = ParamUtil.getString(req, "mucDa");
        String ghiChu = ParamUtil.getString(req, "ghiChuPhaChe");
        String[] toppingIds = req.getParameterValues("toppingIds");

        if (billId <= 0) {
            billId = createNewEmptyPosBill(user, "DINE_IN", null, null);
        }
        boolean hasCustom = (toppingIds != null && toppingIds.length > 0)
                || (ghiChu != null && !ghiChu.isBlank())
                || (mucDuong != null && !"100%".equals(mucDuong))
                || (mucDa != null && !"100%".equals(mucDa))
                || qty > 1;
        boolean ok = hasCustom
                ? ctDAO.addDrinkWithOptions(billId, sizeId, qty, mucDuong, mucDa, ghiChu, toppingIds)
                : ctDAO.addDrinkToBill(billId, sizeId);
        resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + (ok ? "" : "&msg=add_error"));
    }

    public void updateQty(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        long billId = ParamUtil.getLong(req, "billId");
        long detailId = ParamUtil.getLong(req, "idCtDonHang");
        int sizeId = ParamUtil.getInt(req, "idKichCoSp");
        int qty = ParamUtil.getInt(req, "quantity");
        if (detailId > 0) {
            ctDAO.updateQuantityByDetailId(detailId, qty);
        } else {
            ctDAO.updateQuantity(billId, sizeId, qty);
        }
        resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId);
    }

    public void clearItems(HttpServletRequest req, HttpServletResponse resp, NhanVien user) throws IOException {
        long billId = ParamUtil.getLong(req, "billId");
        boolean ok = billId > 0 && ctDAO.clearBillItems(billId);
        if (ok) {
            helper.logAction(req, user, "CLEAR_POS_ITEMS", String.valueOf(billId), "{\"action\":\"clear_all_items\"}");
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=cleared");
        } else {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId);
        }
    }

    public void toggleStock(HttpServletRequest req, HttpServletResponse resp, NhanVien user) throws IOException {
        long billId = ParamUtil.getLong(req, "billId");
        String type = ParamUtil.getString(req, "targetType");
        int id = ParamUtil.getInt(req, "targetId");
        String nextStatus = "OUT_OF_STOCK";

        if ("DRINK".equals(type) && id > 0) {
            SanPham sp = sanPhamDAO.findById(id);
            if (sp != null && !"DISCONTINUED".equals(sp.getTrangThai())) {
                nextStatus = "AVAILABLE".equals(sp.getTrangThai()) ? "OUT_OF_STOCK" : "AVAILABLE";
                sp.setTrangThai(nextStatus);
                sanPhamDAO.update(sp);
            }
        } else if ("SIZE".equals(type) && id > 0) {
            KichCoSanPham kc = kichCoDAO.findById(id);
            if (kc != null) {
                nextStatus = "AVAILABLE".equals(kc.getTrangThai()) ? "OUT_OF_STOCK" : "AVAILABLE";
                kc.setTrangThai(nextStatus);
                kichCoDAO.update(kc);
            }
        } else if ("TOPPING".equals(type) && id > 0) {
            Topping tp = toppingDAO.findById(id);
            if (tp != null) {
                nextStatus = "AVAILABLE".equals(tp.getTrangThai()) ? "OUT_OF_STOCK" : "AVAILABLE";
                tp.setTrangThai(nextStatus);
                toppingDAO.update(tp);
            }
        }

        String tableName = "DRINK".equals(type) ? "SAN_PHAM" : ("TOPPING".equals(type) ? "TOPPING" : "KICH_CO_SAN_PHAM");
        helper.logAction(req, user, tableName, "TOGGLE_STOCK", type + "#" + id, null, "{\"trang_thai\":\"" + nextStatus + "\"}");
        resp.sendRedirect(req.getContextPath() + "/employee/pos" + (billId > 0 ? "?billId=" + billId + "&msg=stock_ok" : "?msg=stock_ok"));
    }

    public void cancelBill(HttpServletRequest req, HttpServletResponse resp, NhanVien user) throws IOException {
        long billId = ParamUtil.getLong(req, "billId");
        String reason = ParamUtil.getString(req, "lyDoHuy");
        String refundNote = ParamUtil.getString(req, "ghiChuHoanTien");
        String fromOnline = ParamUtil.getString(req, "fromOnline");
        String redirectBase = "1".equals(fromOnline)
                ? (req.getContextPath() + "/employee/pos/online-orders")
                : (req.getContextPath() + "/employee/pos");

        PhienCaLamViec openShift = user != null ? shiftDAO.findOpenShiftByStaff(user.getIdNhanVien()) : null;
        if (openShift == null) {
            resp.sendRedirect(redirectBase + "?msg=no_shift");
            return;
        }
        if (reason == null || reason.isBlank()) {
            resp.sendRedirect(redirectBase + "?msg=reason_required");
            return;
        }
        DonHang existing = billId > 0 ? donHangDAO.findById(billId) : null;
        if (existing == null) {
            resp.sendRedirect(redirectBase + "?msg=notfound");
            return;
        }
        if (DonHangDAO.STATUS_CANCEL.equals(existing.getTrangThaiDon())
                || (DonHangDAO.STATUS_FINISH.equals(existing.getTrangThaiDon()) && !AuthUtil.isManager(req))) {
            resp.sendRedirect(redirectBase + "?msg=cannot_cancel");
            return;
        }
        Integer openShiftId = openShift.getIdCaLam();
        String openShiftCode = openShift.getMaCaLam();
        boolean neverAddedToShift = DonHangDAO.STATUS_PENDING.equals(existing.getTrangThaiDon()) && existing.getIdCaLam() == null;

        boolean hasPaidAmount = "PAID".equals(existing.getTrangThaiTt())
                && existing.getTongThanhToan() != null && existing.getTongThanhToan() > 0L;
        if (hasPaidAmount) {
            if (refundNote == null || refundNote.isBlank()) {
                refundNote = "REFUND_PENDING: Hủy đơn đã thanh toán" + (neverAddedToShift ? " (Chưa vào ca)" : "") + " - " + reason.trim();
            } else {
                refundNote = refundNote.trim();
                if (neverAddedToShift && !refundNote.contains("Chưa vào ca")) {
                    refundNote = refundNote + " (Chưa vào ca)";
                }
            }
        } else {
            refundNote = null;
        }

        int updated = donHangDAO.cancelOrRefund(billId, reason.trim(), refundNote, user.getIdNhanVien(), openShiftId);
        if (updated > 0) {
            String actionName = "WEB".equalsIgnoreCase(existing.getKenhBan()) ? "CANCEL_WEB_ORDER" : "CANCEL_POS_BILL";
            String actorLabel = helper.esc(user.getHoTen() + " (" + user.getMaNhanVien() + ")");
            String oldJson = "{\"trang_thai_don\":\"" + existing.getTrangThaiDon() + "\",\"trang_thai_tt\":\"" + existing.getTrangThaiTt() + "\",\"id_ca_lam\":" + existing.getIdCaLam() + "}";
            String newJson = "{\"trang_thai_don\":\"CANCELLED\",\"ly_do_huy\":\"" + helper.esc(reason.trim()) + "\",\"ghi_chu_hoan_tien\":\"" + helper.esc(refundNote) + "\",\"nhan_vien_huy\":\"" + actorLabel + "\",\"id_ca_huy\":" + openShiftId + ",\"ma_ca_huy\":\"" + helper.esc(openShiftCode) + "\"}";
            helper.logAction(req, user, actionName, existing.getMaDonHang(), oldJson, newJson);
            OrderNotificationSocket.broadcast("ORDER_CANCELLED", existing.getMaDonHang(), DonHangDAO.STATUS_CANCEL,
                    "Hóa đơn " + existing.getMaDonHang() + " đã hủy");
        }
        if ("1".equals(fromOnline)) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos/online-orders?status=CANCELLED&msg=cancelled");
        } else {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?msg=cancelled");
        }
    }
}
