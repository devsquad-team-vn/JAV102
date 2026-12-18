package com.polycoffee.service.pos;

import com.polycoffee.dao.ChiTietDonHangDAO;
import com.polycoffee.dao.ChiTietToppingDAO;
import com.polycoffee.dao.DonHangDAO;
import com.polycoffee.dao.KhachHangDAO;
import com.polycoffee.dao.KhuyenMaiDAO;
import com.polycoffee.dao.KichCoSanPhamDAO;
import com.polycoffee.dao.PhienCaLamViecDAO;
import com.polycoffee.dao.SanPhamDAO;
import com.polycoffee.dao.ToppingDAO;
import com.polycoffee.dao.ViVoucherKhachHangDAO;
import com.polycoffee.entity.ChiTietDonHang;
import com.polycoffee.entity.ChiTietTopping;
import com.polycoffee.entity.DonHang;
import com.polycoffee.entity.KhachHang;
import com.polycoffee.entity.KhuyenMai;
import com.polycoffee.entity.KichCoSanPham;
import com.polycoffee.entity.NhanVien;
import com.polycoffee.entity.PhienCaLamViec;
import com.polycoffee.entity.SanPham;
import com.polycoffee.entity.Topping;
import com.polycoffee.entity.ViVoucherKhachHang;
import com.polycoffee.util.AuthUtil;
import com.polycoffee.util.CodeGeneratorUtil;
import com.polycoffee.util.ParamUtil;
import com.polycoffee.util.SePayUtil;
import com.polycoffee.websocket.OrderNotificationSocket;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeSet;

/**
 * Service xu ly tinh toan don nhap POS, tao VietQR tai quay va thanh toan (checkout / checkoutDraft).
 * @author Kiệt (Nhóm PolyCoffee - JAV102)
 */
public class PosCheckoutService {

    private final DonHangDAO donHangDAO = new DonHangDAO();
    private final ChiTietDonHangDAO ctDAO = new ChiTietDonHangDAO();
    private final ChiTietToppingDAO ctToppingDAO = new ChiTietToppingDAO();
    private final SanPhamDAO sanPhamDAO = new SanPhamDAO();
    private final KichCoSanPhamDAO kichCoDAO = new KichCoSanPhamDAO();
    private final ToppingDAO toppingDAO = new ToppingDAO();
    private final KhuyenMaiDAO khuyenMaiDAO = new KhuyenMaiDAO();
    private final ViVoucherKhachHangDAO viDAO = new ViVoucherKhachHangDAO();
    private final KhachHangDAO khachHangDAO = new KhachHangDAO();
    private final PhienCaLamViecDAO shiftDAO = new PhienCaLamViecDAO();

    private final PosCustomerVoucherService customerVoucherService;
    private final PosSupportHelper helper;

    public PosCheckoutService(PosCustomerVoucherService customerVoucherService, PosSupportHelper helper) {
        this.customerVoucherService = customerVoucherService;
        this.helper = helper;
    }

    private record DraftItemResolved(ChiTietDonHang detail, List<Topping> toppings) {
    }

    private record DraftPricingResult(
            List<DraftItemResolved> items,
            long subtotal,
            KhachHang customer,
            boolean customerVerified,
            KhuyenMai voucher,
            long voucherDiscount,
            int pointsUsed,
            long pointDiscount,
            long total
    ) {
    }

    private DraftPricingResult resolveDraftItemsAndTotals(HttpServletRequest req) {
        int count = Math.min(100, Math.max(0, ParamUtil.getInt(req, "itemCount")));
        List<DraftItemResolved> resolved = new ArrayList<>();
        long subtotal = 0L;

        for (int i = 0; i < count; i++) {
            int sizeId = ParamUtil.getInt(req, "itemSizeId_" + i);
            int qty = ParamUtil.getInt(req, "itemQty_" + i);
            if (sizeId <= 0 || qty <= 0) {
                continue;
            }
            KichCoSanPham kc = kichCoDAO.findById(sizeId);
            if (kc == null || !"AVAILABLE".equals(kc.getTrangThai())) {
                continue;
            }
            SanPham sp = sanPhamDAO.findById(kc.getIdSanPham());
            if (sp == null || !"AVAILABLE".equals(sp.getTrangThai())) {
                continue;
            }
            boolean allowSugarIce = !Boolean.FALSE.equals(sp.getChoPhepDuongDa());
            boolean allowTopping = !Boolean.FALSE.equals(sp.getChoPhepTopping());
            String sugar = ParamUtil.getString(req, "itemSugar_" + i);
            String ice = ParamUtil.getString(req, "itemIce_" + i);
            String note = ParamUtil.getString(req, "itemNote_" + i);
            String effectiveSugar = allowSugarIce ? (sugar != null && !sugar.isBlank() ? sugar.trim() : "100%") : "Không áp dụng";
            String effectiveIce = allowSugarIce ? (ice != null && !ice.isBlank() ? ice.trim() : "100%") : "Không áp dụng";
            String cleanNote = (note != null && !note.isBlank()) ? note.trim() : null;

            List<Topping> selectedTps = new ArrayList<>();
            long totalTp = 0L;
            String tpRaw = ParamUtil.getString(req, "itemToppings_" + i);
            if (allowTopping && tpRaw != null && !tpRaw.isBlank()) {
                Set<Integer> seenTp = new TreeSet<>();
                for (String tidStr : tpRaw.split(",")) {
                    try {
                        int tid = Integer.parseInt(tidStr.trim());
                        if (!seenTp.add(tid)) continue;
                        Topping tp = toppingDAO.findById(tid);
                        if (tp != null && "AVAILABLE".equals(tp.getTrangThai())) {
                            selectedTps.add(tp);
                            totalTp += tp.getGiaTopping();
                        }
                    } catch (Exception ignored) {
                    }
                }
            }

            ChiTietDonHang detail = ChiTietDonHang.builder()
                    .idKichCoSp(sizeId)
                    .soLuong(qty)
                    .donGiaChot(kc.getGiaBan())
                    .tongTienTopping(totalTp)
                    .mucDuong(effectiveSugar)
                    .mucDa(effectiveIce)
                    .ghiChuPhaChe(cleanNote)
                    .build();
            resolved.add(new DraftItemResolved(detail, selectedTps));
            subtotal += (long) qty * (kc.getGiaBan() + totalTp);
        }

        int customerId = ParamUtil.getInt(req, "customerId");
        KhachHang kh = customerId > 0 ? khachHangDAO.findById(customerId) : null;
        HttpSession session = req.getSession(false);
        boolean verified = kh != null && session != null
                && Boolean.TRUE.equals(session.getAttribute(PosCustomerVoucherService.SESSION_VERIFIED_CUST_PREFIX + kh.getIdKhachHang()));

        String voucherCode = ParamUtil.getString(req, "voucherCode");
        KhuyenMai[] outKm = new KhuyenMai[1];
        long[] outDisc = new long[1];
        if (voucherCode != null && !voucherCode.isBlank() && subtotal > 0) {
            customerVoucherService.validatePosVoucher(voucherCode, subtotal, kh, outKm, outDisc);
        }
        KhuyenMai validKm = outKm[0];
        long voucherDiscount = outDisc[0];

        int reqPts = Math.max(0, ParamUtil.getInt(req, "diemSuDung"));
        int usedPts = 0;
        long pointDiscount = 0L;
        if (verified && reqPts > 0) {
            int avail = kh.getDiemKhaDung() != null ? kh.getDiemKhaDung() : 0;
            long afterVoucher = Math.max(0L, subtotal - voucherDiscount);
            long maxPtsByRule = (afterVoucher / 2L) / 1000L;
            usedPts = (int) Math.max(0L, Math.min(Math.min(reqPts, avail), maxPtsByRule));
            pointDiscount = usedPts * 1000L;
        }

        long total = Math.max(0L, subtotal - voucherDiscount - pointDiscount);
        return new DraftPricingResult(resolved, subtotal, kh, verified, validKm, voucherDiscount, usedPts, pointDiscount, total);
    }

    public void apiPrepareQr(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        NhanVien user = AuthUtil.getUser(req);
        PhienCaLamViec openShift = user != null ? shiftDAO.findOpenShiftByStaff(user.getIdNhanVien()) : null;
        if (openShift == null) {
            helper.writeJson(resp, "{\"ok\":false,\"message\":\"Bạn chưa mở ca làm việc! Vui lòng mở ca trước khi tạo mã QR thanh toán.\"}");
            return;
        }
        DraftPricingResult pr = resolveDraftItemsAndTotals(req);
        if (pr.items().isEmpty()) {
            helper.writeJson(resp, "{\"ok\":false,\"message\":\"Đơn hàng chưa có món hợp lệ.\"}");
            return;
        }
        if (pr.total() <= 0) {
            helper.writeJson(resp, "{\"ok\":false,\"message\":\"Tổng thanh toán 0đ — vui lòng xác nhận trực tiếp.\"}");
            return;
        }
        String ref = CodeGeneratorUtil.nextPendingPaymentRef();
        SePayUtil.BankAccountInfo bank = SePayUtil.resolveBankAccount();
        String qrUrl = SePayUtil.buildQrImageUrl(pr.total(), ref);
        if (qrUrl.isBlank()) {
            helper.writeJson(resp, "{\"ok\":false,\"message\":\"Chưa cấu hình tài khoản ngân hàng SePay (sepay.bank.code / sepay.account.number).\"}");
            return;
        }
        req.getSession(true).setAttribute("POS_PENDING_QR_REF", ref);
        String bankInfo = (bank.bankCode() + " • " + bank.accountNumber()).trim();
        helper.writeJson(resp, "{\"ok\":true,\"ref\":\"" + helper.esc(ref) + "\",\"amount\":" + pr.total()
                + ",\"qrUrl\":\"" + helper.esc(qrUrl) + "\",\"bankCode\":\"" + helper.esc(bank.bankCode())
                + "\",\"bankAcc\":\"" + helper.esc(bank.accountNumber()) + "\",\"bankInfo\":\"" + helper.esc(bankInfo) + "\"}");
    }

    public void checkoutDraft(HttpServletRequest req, HttpServletResponse resp, NhanVien user) throws IOException {
        PhienCaLamViec openShift = user != null ? shiftDAO.findOpenShiftByStaff(user.getIdNhanVien()) : null;
        if (openShift == null) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?msg=no_shift");
            return;
        }
        DraftPricingResult pr = resolveDraftItemsAndTotals(req);
        if (pr.items().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?msg=empty_bill");
            return;
        }

        String draftId = ParamUtil.getString(req, "draftId");
        String hinhThuc = ParamUtil.getString(req, "hinhThucPhucVu");
        if (!"TAKE_AWAY".equals(hinhThuc)) {
            hinhThuc = "DINE_IN";
        }
        String banTheRung = ParamUtil.getString(req, "soBanTheRung");
        String method = ParamUtil.getString(req, "phuongThucTt");
        if (!"QR_TRANSFER".equals(method)) {
            method = "CASH";
        }
        long total = pr.total();
        String paymentRef = ParamUtil.getString(req, "paymentRef");

        if ("QR_TRANSFER".equals(method) && total > 0) {
            HttpSession curSession = req.getSession(false);
            Object expectedRef = curSession != null ? curSession.getAttribute("POS_PENDING_QR_REF") : null;
            if (paymentRef == null || paymentRef.isBlank()
                    || (expectedRef != null && !expectedRef.toString().equalsIgnoreCase(paymentRef.trim()))) {
                resp.sendRedirect(req.getContextPath() + "/employee/pos?msg=qr_not_paid");
                return;
            }
            SePayUtil.VerificationResult verify = SePayUtil.verifyPayment(paymentRef, total);
            if (!verify.paid() || !SePayUtil.consumePaymentRef(paymentRef)) {
                resp.sendRedirect(req.getContextPath() + "/employee/pos?msg=qr_not_paid");
                return;
            }
        }

        long rawCash = ParamUtil.getLong(req, "tienKhachDua");
        if ("CASH".equals(method) && rawCash < total) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?msg=cash_insufficient");
            return;
        }
        long cashGiven = "CASH".equals(method) ? rawCash : total;
        long change = "CASH".equals(method) ? Math.max(0L, cashGiven - total) : 0L;
        int earnedPoints = (int) (total / 10000L);

        if (pr.customer() != null && pr.pointsUsed() > 0) {
            if (!khachHangDAO.deductAvailablePointsAtomic(pr.customer().getIdKhachHang(), pr.pointsUsed())) {
                resp.sendRedirect(req.getContextPath() + "/employee/pos?msg=low_points");
                return;
            }
        }
        if (pr.voucher() != null) {
            if ("REDEEM_POINTS".equalsIgnoreCase(pr.voucher().getPhamViApDung()) && pr.customer() != null) {
                if (!viDAO.consumeOneUnusedAtomic(pr.customer().getIdKhachHang(), pr.voucher().getIdKhuyenMai())) {
                    if (pr.customer() != null && pr.pointsUsed() > 0) {
                        khachHangDAO.creditPointsAtomic(pr.customer().getIdKhachHang(), pr.pointsUsed());
                    }
                    resp.sendRedirect(req.getContextPath() + "/employee/pos?msg=voucher_wallet");
                    return;
                }
            } else if (pr.customer() != null) {
                viDAO.consumeOneUnusedAtomic(pr.customer().getIdKhachHang(), pr.voucher().getIdKhuyenMai());
            }
            if (!khuyenMaiDAO.incrementUsageAtomic(pr.voucher().getIdKhuyenMai())) {
                if (pr.customer() != null && pr.pointsUsed() > 0) {
                    khachHangDAO.creditPointsAtomic(pr.customer().getIdKhachHang(), pr.pointsUsed());
                }
                resp.sendRedirect(req.getContextPath() + "/employee/pos?msg=voucher_quota");
                return;
            }
        }

        Integer idCa = openShift.getIdCaLam();

        String maDon = CodeGeneratorUtil.nextOrderCode();
        DonHang bill = DonHang.builder()
                .maDonHang(maDon)
                .idKhachHang(pr.customer() != null ? pr.customer().getIdKhachHang() : null)
                .idNhanVien(user.getIdNhanVien())
                .idCaLam(idCa)
                .idKhuyenMai(pr.voucher() != null ? pr.voucher().getIdKhuyenMai() : null)
                .kenhBan("POS")
                .hinhThucPhucVu(hinhThuc)
                .soBanTheRung(banTheRung != null && !banTheRung.isBlank() ? banTheRung.trim() : null)
                .tongTienMon(pr.subtotal())
                .tienGiamVoucher(pr.voucherDiscount())
                .diemSuDung(pr.pointsUsed())
                .tienGiamDiem(pr.pointDiscount())
                .tongThanhToan(total)
                .diemCongThem(earnedPoints)
                .phuongThucTt(method)
                .tienKhachDua(cashGiven)
                .tienThoiLai(change)
                .trangThaiTt("PAID")
                .trangThaiDon(DonHangDAO.STATUS_FINISH)
                .ngayTao(new Date())
                .build();

        long newBillId = donHangDAO.createWithBillDetails(bill, new ArrayList<>());
        List<ChiTietDonHang> savedDetails = new ArrayList<>();
        for (DraftItemResolved item : pr.items()) {
            ChiTietDonHang ct = item.detail();
            ct.setIdDonHang(newBillId);
            long ctId = ctDAO.createReturningId(ct);
            if (ctId > 0) {
                ct.setIdCtDonHang(ctId);
                savedDetails.add(ct);
                if (item.toppings() != null) {
                    for (Topping tp : item.toppings()) {
                        ctToppingDAO.create(ChiTietTopping.builder()
                                .idCtDonHang(ctId)
                                .idTopping(tp.getIdTopping())
                                .soLuong(1)
                                .donGiaChot(tp.getGiaTopping())
                                .build());
                    }
                }
            }
        }
        donHangDAO.updateTotal(newBillId);
        DonHang savedBill = donHangDAO.findById(newBillId);

        KhachHang receiptCust = pr.customer();
        if (receiptCust != null) {
            if (earnedPoints > 0) {
                khachHangDAO.creditPointsAtomic(receiptCust.getIdKhachHang(), earnedPoints);
            }
            receiptCust = khachHangDAO.findById(receiptCust.getIdKhachHang());
        }

        if (idCa != null && total > 0L) {
            if ("CASH".equals(method)) {
                shiftDAO.addCashTotal(idCa, total);
            } else {
                shiftDAO.addQrTotal(idCa, total);
            }
        }

        Map<Long, List<ChiTietTopping>> receiptToppingMap = new HashMap<>();
        for (ChiTietDonHang sd : savedDetails) {
            receiptToppingMap.put(sd.getIdCtDonHang(), ctToppingDAO.findByCtDonHang(sd.getIdCtDonHang()));
        }

        HttpSession session = req.getSession();
        session.setAttribute("lastReceiptBill", savedBill);
        session.setAttribute("lastReceiptDetails", savedDetails);
        session.setAttribute("lastReceiptToppingMap", receiptToppingMap);
        session.setAttribute("lastReceiptCustomer", receiptCust);
        if (receiptCust != null) {
            session.setAttribute("lastReceiptCustomerMaskedPhone", ParamUtil.maskPhone(receiptCust.getSoDienThoai()));
        } else {
            session.removeAttribute("lastReceiptCustomerMaskedPhone");
        }
        session.removeAttribute("POS_PENDING_QR_REF");
        if (receiptCust != null) {
            session.removeAttribute(PosCustomerVoucherService.SESSION_VERIFIED_CUST_PREFIX + receiptCust.getIdKhachHang());
        }

        helper.logAction(req, user, "CHECKOUT_POS_BILL", maDon,
                "{\"tong_thanh_toan\":" + total + ",\"phuong_thuc\":\"" + method + "\"}");
        OrderNotificationSocket.broadcast("ORDER_COMPLETED", maDon, DonHangDAO.STATUS_FINISH,
                "Đơn " + maDon + " đã hoàn tất thanh toán " + total + "đ");

        boolean autoPrint = "1".equals(ParamUtil.getString(req, "autoPrint")) || "QR_TRANSFER".equals(method);
        String encodedDraft = draftId != null ? URLEncoder.encode(draftId, StandardCharsets.UTF_8) : "";
        resp.sendRedirect(req.getContextPath() + "/employee/pos?msg=paid&paidBill=" + maDon
                + (!encodedDraft.isEmpty() ? "&clearedDraft=" + encodedDraft : "")
                + (autoPrint ? "&autoPrint=1" : ""));
    }

    public void checkout(HttpServletRequest req, HttpServletResponse resp, NhanVien user) throws IOException {
        PhienCaLamViec activeOpenShift = user != null ? shiftDAO.findOpenShiftByStaff(user.getIdNhanVien()) : null;
        if (activeOpenShift == null) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?msg=no_shift");
            return;
        }
        long billId = ParamUtil.getLong(req, "billId");
        String method = ParamUtil.getString(req, "phuongThucTt");
        long rawCash = ParamUtil.getLong(req, "tienKhachDua");
        DonHang bill = donHangDAO.findById(billId);
        if (bill == null || !DonHangDAO.STATUS_WAITING.equals(bill.getTrangThaiDon())) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?msg=notfound");
            return;
        }
        List<ChiTietDonHang> details = ctDAO.findByDonHang(billId);
        if (details.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=empty_bill");
            return;
        }
        donHangDAO.updateTotal(billId);
        bill = donHangDAO.findById(billId);
        long total = bill.getTongThanhToan() != null ? bill.getTongThanhToan() : 0L;
        if (method == null || (!"CASH".equals(method) && !"QR_TRANSFER".equals(method))) {
            method = "CASH";
        }
        if ("QR_TRANSFER".equals(method) && total > 0) {
            SePayUtil.VerificationResult verify = SePayUtil.verifyPayment(bill.getMaDonHang(), total);
            if (!verify.paid()) {
                resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=qr_not_paid");
                return;
            }
        }
        if ("CASH".equals(method) && rawCash < total) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=cash_insufficient");
            return;
        }
        long cashGiven = "CASH".equals(method) ? rawCash : total;
        long change = "CASH".equals(method) ? Math.max(0L, cashGiven - total) : 0L;
        int earnedPoints = (int) (total / 10000L);

        Integer currentBillShiftId = bill.getIdCaLam();
        PhienCaLamViec billShift = currentBillShiftId != null ? shiftDAO.findById(currentBillShiftId) : null;
        if (billShift == null || !"OPEN".equals(billShift.getTrangThai())) {
            bill.setIdCaLam(activeOpenShift.getIdCaLam());
        }

        bill.setPhuongThucTt(method);
        bill.setTienKhachDua(cashGiven);
        bill.setTienThoiLai(change);
        bill.setDiemCongThem(earnedPoints);

        if (!donHangDAO.markPosBillPaidAtomic(bill)) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?msg=notfound");
            return;
        }

        KhachHang receiptCust = null;
        if (bill.getIdKhachHang() != null) {
            receiptCust = khachHangDAO.findById(bill.getIdKhachHang());
            if (receiptCust != null) {
                int usedPts = bill.getDiemSuDung() != null ? bill.getDiemSuDung() : 0;
                if (usedPts > 0) {
                    khachHangDAO.deductAvailablePointsAtomic(receiptCust.getIdKhachHang(), usedPts);
                }
                if (earnedPoints > 0) {
                    khachHangDAO.creditPointsAtomic(receiptCust.getIdKhachHang(), earnedPoints);
                }
                receiptCust = khachHangDAO.findById(receiptCust.getIdKhachHang());

                if (bill.getIdKhuyenMai() != null) {
                    viDAO.consumeOneUnusedAtomic(receiptCust.getIdKhachHang(), bill.getIdKhuyenMai());
                }
            }
        }
        if (bill.getIdKhuyenMai() != null) {
            khuyenMaiDAO.incrementUsageAtomic(bill.getIdKhuyenMai());
        }

        if (bill.getIdCaLam() != null && total > 0L) {
            if ("CASH".equals(method)) {
                shiftDAO.addCashTotal(bill.getIdCaLam(), total);
            } else {
                shiftDAO.addQrTotal(bill.getIdCaLam(), total);
            }
        }

        Map<Long, List<ChiTietTopping>> receiptToppingMap = new HashMap<>();
        for (ChiTietDonHang d : details) {
            receiptToppingMap.put(d.getIdCtDonHang(), ctToppingDAO.findByCtDonHang(d.getIdCtDonHang()));
        }

        HttpSession session = req.getSession();
        session.setAttribute("lastReceiptBill", bill);
        session.setAttribute("lastReceiptDetails", details);
        session.setAttribute("lastReceiptToppingMap", receiptToppingMap);
        session.setAttribute("lastReceiptCustomer", receiptCust);
        if (receiptCust != null) {
            session.setAttribute("lastReceiptCustomerMaskedPhone", ParamUtil.maskPhone(receiptCust.getSoDienThoai()));
        } else {
            session.removeAttribute("lastReceiptCustomerMaskedPhone");
        }

        helper.logAction(req, user, "CHECKOUT_POS_BILL", bill.getMaDonHang(),
                "{\"tong_thanh_toan\":" + total + ",\"phuong_thuc\":\"" + method + "\"}");
        OrderNotificationSocket.broadcast("ORDER_COMPLETED", bill.getMaDonHang(), DonHangDAO.STATUS_FINISH,
                "Đơn " + bill.getMaDonHang() + " đã hoàn tất thanh toán " + total + "đ");
        boolean autoPrint = "1".equals(ParamUtil.getString(req, "autoPrint")) || "QR_TRANSFER".equals(method);
        resp.sendRedirect(req.getContextPath() + "/employee/pos?msg=paid&paidBill=" + bill.getMaDonHang()
                + (autoPrint ? "&autoPrint=1" : ""));
    }
}
