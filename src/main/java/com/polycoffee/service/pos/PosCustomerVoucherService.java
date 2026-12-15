package com.polycoffee.service.pos;

import com.polycoffee.dao.DonHangDAO;
import com.polycoffee.dao.KhachHangDAO;
import com.polycoffee.dao.KhuyenMaiDAO;
import com.polycoffee.dao.ViVoucherKhachHangDAO;
import com.polycoffee.entity.DonHang;
import com.polycoffee.entity.KhachHang;
import com.polycoffee.entity.KhuyenMai;
import com.polycoffee.entity.NhanVien;
import com.polycoffee.util.AuthUtil;
import com.polycoffee.util.CodeGeneratorUtil;
import com.polycoffee.util.ParamUtil;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.security.SecureRandom;
import java.util.Date;
import java.util.List;

/**
 * Service xu ly Thanh vien, tao nhanh PIN 80mm, xac minh & kiem tra Voucher/Diem tren POS.
 * @author Kiệt (Nhóm PolyCoffee - JAV102)
 */
public class PosCustomerVoucherService {

    public static final String SESSION_VERIFIED_CUST_PREFIX = "POS_VERIFIED_CUST_";
    private static final SecureRandom RANDOM = new SecureRandom();

    private final DonHangDAO donHangDAO = new DonHangDAO();
    private final KhachHangDAO khachHangDAO = new KhachHangDAO();
    private final KhuyenMaiDAO khuyenMaiDAO = new KhuyenMaiDAO();
    private final ViVoucherKhachHangDAO viDAO = new ViVoucherKhachHangDAO();
    private final PosSupportHelper helper;

    public PosCustomerVoucherService(PosSupportHelper helper) {
        this.helper = helper;
    }

    public void detachCustomer(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        long billId = ParamUtil.getLong(req, "billId");
        DonHang bill = donHangDAO.findById(billId);
        if (bill != null && DonHangDAO.STATUS_WAITING.equals(bill.getTrangThaiDon())) {
            bill.setIdKhachHang(null);
            bill.setDiemSuDung(0);
            bill.setTienGiamDiem(0L);
            donHangDAO.update(bill);
            donHangDAO.updateTotal(billId);
        }
        resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=detached");
    }

    public void quickCustomer(HttpServletRequest req, HttpServletResponse resp, NhanVien user) throws IOException {
        long billId = ParamUtil.getLong(req, "billId");
        String sdt = ParamUtil.getString(req, "soDienThoai");
        String hoTen = ParamUtil.getString(req, "hoTen");
        if (sdt == null || !sdt.matches("^0\\d{9}$") || hoTen == null || hoTen.isBlank()) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=quick_cust_invalid");
            return;
        }
        KhachHang kh = khachHangDAO.findBySoDienThoai(sdt);
        if (kh == null) {
            String pin = String.format("%06d", RANDOM.nextInt(1_000_000));
            String ma = CodeGeneratorUtil.nextCustomerCode();
            khachHangDAO.create(KhachHang.builder()
                    .maKhachHang(ma)
                    .soDienThoai(sdt)
                    .hoTen(hoTen)
                    .email(null)
                    .diemKhaDung(0)
                    .tongDiemTichLuy(0)
                    .hangThanhVien("Đồng")
                    .maPinKichHoat(pin)
                    .daKichHoat(false)
                    .soLanSaiMk(0)
                    .dangHoatDong(true)
                    .ngayTao(new Date())
                    .build());
            kh = khachHangDAO.findBySoDienThoai(sdt);
            helper.logAction(req, user, "KHACH_HANG", "QUICK_CREATE_CUSTOMER", ma, null, "{\"sdt\":\"" + sdt + "\"}");
        }
        DonHang bill = donHangDAO.findById(billId);
        if (bill != null && kh != null && DonHangDAO.STATUS_WAITING.equals(bill.getTrangThaiDon())) {
            bill.setIdKhachHang(kh.getIdKhachHang());
            donHangDAO.update(bill);
            req.getSession().setAttribute("posVerifiedCust_" + billId, kh.getIdKhachHang());
        }
        resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=customer_ok");
    }

    public void attachCustomer(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        long billId = ParamUtil.getLong(req, "billId");
        String phone = ParamUtil.getString(req, "customerPhone");
        DonHang bill = donHangDAO.findById(billId);
        KhachHang kh = (phone != null && !phone.isBlank()) ? khachHangDAO.findBySoDienThoai(phone) : null;
        if (bill != null && kh != null && DonHangDAO.STATUS_WAITING.equals(bill.getTrangThaiDon())) {
            bill.setIdKhachHang(kh.getIdKhachHang());
            bill.setDiemSuDung(0);
            bill.setTienGiamDiem(0L);
            donHangDAO.update(bill);
            donHangDAO.updateTotal(billId);
            req.getSession().removeAttribute("posVerifiedCust_" + billId);
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=customer_ok");
        } else {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=customer_notfound");
        }
    }

    public void verifyCustomer(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        long billId = ParamUtil.getLong(req, "billId");
        String verifyCode = ParamUtil.getString(req, "verifyCode");
        DonHang bill = donHangDAO.findById(billId);
        KhachHang kh = (bill != null && bill.getIdKhachHang() != null)
                ? khachHangDAO.findById(bill.getIdKhachHang()) : null;
        if (bill == null || kh == null) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=customer_notfound");
            return;
        }
        String code = verifyCode != null ? verifyCode.trim() : "";
        boolean pinMatch = kh.getMaPinKichHoat() != null && kh.getMaPinKichHoat().equalsIgnoreCase(code);
        boolean tailPhoneMatch = code.length() >= 4 && kh.getSoDienThoai() != null && kh.getSoDienThoai().endsWith(code);
        if (pinMatch || tailPhoneMatch) {
            req.getSession().setAttribute("posVerifiedCust_" + billId, kh.getIdKhachHang());
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=verified_ok");
        } else {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=verify_failed");
        }
    }

    public void applyVoucher(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        long billId = ParamUtil.getLong(req, "billId");
        String code = ParamUtil.getString(req, "voucherCode");
        DonHang bill = donHangDAO.findById(billId);
        if (bill == null || code == null || code.isBlank() || !DonHangDAO.STATUS_WAITING.equals(bill.getTrangThaiDon())) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=voucher_invalid");
            return;
        }
        long subtotal = bill.getTongTienMon() != null ? bill.getTongTienMon() : 0L;
        KhachHang kh = bill.getIdKhachHang() != null ? khachHangDAO.findById(bill.getIdKhachHang()) : null;
        KhuyenMai[] outKm = new KhuyenMai[1];
        long[] outDisc = new long[1];
        String err = validatePosVoucher(code, subtotal, kh, outKm, outDisc);
        if (err != null) {
            String msgCode = "voucher_invalid";
            if (err.contains("hết hạn")) {
                msgCode = "voucher_expired";
            } else if (err.contains("hết lượt")) {
                msgCode = "voucher_quota";
            } else if (err.contains("Online")) {
                msgCode = "voucher_scope";
            } else if (err.contains("tối đa")) {
                msgCode = "voucher_limit";
            } else if (err.contains("Ví") || err.contains("gắn")) {
                msgCode = "voucher_wallet";
            } else if (err.contains("hạng")) {
                msgCode = "voucher_tier";
            } else if (err.contains("tối thiểu")) {
                msgCode = "voucher_min";
            }
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=" + msgCode);
            return;
        }
        KhuyenMai km = outKm[0];
        bill.setIdKhuyenMai(km.getIdKhuyenMai());
        bill.setTienGiamVoucher(Math.min(outDisc[0], subtotal));
        donHangDAO.update(bill);
        donHangDAO.updateTotal(billId);
        resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=voucher_ok");
    }

    public void redeemPointsOnBill(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        long billId = ParamUtil.getLong(req, "billId");
        int pts = Math.max(0, ParamUtil.getInt(req, "diemSuDung"));
        DonHang bill = donHangDAO.findById(billId);
        if (bill == null || bill.getIdKhachHang() == null || !DonHangDAO.STATUS_WAITING.equals(bill.getTrangThaiDon())) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=customer_notfound");
            return;
        }
        Object verifiedObj = req.getSession().getAttribute("posVerifiedCust_" + billId);
        if (verifiedObj == null || !verifiedObj.equals(bill.getIdKhachHang())) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=verify_required");
            return;
        }
        KhachHang kh = khachHangDAO.findById(bill.getIdKhachHang());
        int avail = (kh != null && kh.getDiemKhaDung() != null) ? kh.getDiemKhaDung() : 0;
        if (pts > avail) {
            resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=points_insufficient");
            return;
        }
        long afterVoucher = Math.max(0L, (bill.getTongTienMon() != null ? bill.getTongTienMon() : 0L)
                - (bill.getTienGiamVoucher() != null ? bill.getTienGiamVoucher() : 0L));
        long maxPtsByBill = afterVoucher / 1000L;
        int usedPts = (int) Math.min(pts, maxPtsByBill);

        bill.setDiemSuDung(usedPts);
        bill.setTienGiamDiem(usedPts * 1000L);
        donHangDAO.update(bill);
        donHangDAO.updateTotal(billId);
        resp.sendRedirect(req.getContextPath() + "/employee/pos?billId=" + billId + "&msg=points_ok");
    }

    public void apiCustomerLookup(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        if (AuthUtil.getUser(req) == null) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            helper.writeJson(resp, "{\"ok\":false,\"message\":\"Phiên đăng nhập đã hết hạn.\"}");
            return;
        }
        String phone = ParamUtil.getString(req, "phone");
        KhachHang kh = (phone != null && !phone.isBlank()) ? khachHangDAO.findBySoDienThoai(phone.trim()) : null;
        if (kh == null) {
            helper.writeJson(resp, "{\"ok\":false,\"message\":\"Không tìm thấy SĐT thành viên\"}");
            return;
        }
        HttpSession session = req.getSession(false);
        boolean verified = session != null && Boolean.TRUE.equals(session.getAttribute(SESSION_VERIFIED_CUST_PREFIX + kh.getIdKhachHang()));
        helper.writeJson(resp, "{\"ok\":true,\"customer\":" + helper.customerToJson(kh, verified) + "}");
    }

    public void apiQuickCustomer(HttpServletRequest req, HttpServletResponse resp, NhanVien user) throws IOException {
        String sdt = ParamUtil.getString(req, "soDienThoai");
        String hoTen = ParamUtil.getString(req, "hoTen");
        if (sdt == null || !sdt.matches("^0\\d{9}$") || hoTen == null || hoTen.isBlank()) {
            helper.writeJson(resp, "{\"ok\":false,\"message\":\"SĐT phải gồm 10 số bắt đầu bằng 0 và họ tên không trống.\"}");
            return;
        }
        KhachHang kh = khachHangDAO.findBySoDienThoai(sdt);
        if (kh == null) {
            String pin = String.format("%06d", RANDOM.nextInt(1_000_000));
            String ma = CodeGeneratorUtil.nextCustomerCode();
            khachHangDAO.create(KhachHang.builder()
                    .maKhachHang(ma)
                    .soDienThoai(sdt)
                    .hoTen(hoTen.trim())
                    .email(null)
                    .diemKhaDung(0)
                    .tongDiemTichLuy(0)
                    .hangThanhVien("Đồng")
                    .maPinKichHoat(pin)
                    .daKichHoat(false)
                    .soLanSaiMk(0)
                    .dangHoatDong(true)
                    .ngayTao(new Date())
                    .build());
            kh = khachHangDAO.findBySoDienThoai(sdt);
            helper.logAction(req, user, "KHACH_HANG", "QUICK_CREATE_CUSTOMER", ma, null, "{\"sdt\":\"" + sdt + "\"}");
        }
        if (kh == null) {
            helper.writeJson(resp, "{\"ok\":false,\"message\":\"Không thể tạo khách hàng mới.\"}");
            return;
        }
        req.getSession(true).setAttribute(SESSION_VERIFIED_CUST_PREFIX + kh.getIdKhachHang(), Boolean.TRUE);
        helper.writeJson(resp, "{\"ok\":true,\"customer\":" + helper.customerToJson(kh, true) + "}");
    }

    public void apiVerifyCustomer(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int customerId = ParamUtil.getInt(req, "customerId");
        String verifyCode = ParamUtil.getString(req, "verifyCode");
        KhachHang kh = customerId > 0 ? khachHangDAO.findById(customerId) : null;
        if (kh == null) {
            helper.writeJson(resp, "{\"ok\":false,\"message\":\"Không tìm thấy thành viên.\"}");
            return;
        }
        String code = verifyCode != null ? verifyCode.trim() : "";
        boolean pinMatch = kh.getMaPinKichHoat() != null && kh.getMaPinKichHoat().equalsIgnoreCase(code);
        boolean tailPhoneMatch = code.length() >= 4 && kh.getSoDienThoai() != null && kh.getSoDienThoai().endsWith(code);
        if (pinMatch || tailPhoneMatch) {
            req.getSession(true).setAttribute(SESSION_VERIFIED_CUST_PREFIX + kh.getIdKhachHang(), Boolean.TRUE);
            helper.writeJson(resp, "{\"ok\":true,\"customer\":" + helper.customerToJson(kh, true) + "}");
        } else {
            helper.writeJson(resp, "{\"ok\":false,\"message\":\"Sai mã PIN 6 số hoặc 4 số cuối SĐT.\"}");
        }
    }

    public String validatePosVoucher(String code, long subtotal, KhachHang kh, KhuyenMai[] outKm, long[] outDiscount) {
        if (code == null || code.isBlank()) {
            return "Vui lòng nhập mã khuyến mãi.";
        }
        List<KhuyenMai> list = khuyenMaiDAO.findBySql(
                "SELECT * FROM dbo.KHUYEN_MAI WHERE UPPER(ma_code_km) = UPPER(?) AND trang_thai = 'ACTIVE'", code.trim());
        if (list.isEmpty()) {
            return "Mã khuyến mãi không tồn tại hoặc đã ngừng áp dụng.";
        }
        KhuyenMai km = list.get(0);
        Date now = new Date();
        if ((km.getNgayBatDau() != null && now.before(km.getNgayBatDau()))
                || (km.getNgayKetThuc() != null && now.after(km.getNgayKetThuc()))) {
            return "Voucher đã hết hạn áp dụng.";
        }
        if (km.getTongLuotPhatHanh() != null
                && (km.getSoLuotDaDung() != null ? km.getSoLuotDaDung() : 0) >= km.getTongLuotPhatHanh()) {
            return "Voucher đã hết lượt phát hành.";
        }
        String scope = km.getPhamViApDung() != null ? km.getPhamViApDung().trim().toUpperCase() : "ALL";
        if ("WEB".equals(scope)) {
            return "Voucher này chỉ áp dụng kênh Online (WEB).";
        }
        if ("REDEEM_POINTS".equals(scope)) {
            if (kh == null) {
                return "Voucher đổi điểm yêu cầu gắn thành viên sở hữu mã trong Ví.";
            }
            boolean inWallet = !viDAO.findBySql(
                    "SELECT * FROM dbo.VI_VOUCHER_KHACH_HANG WHERE id_khach_hang = ? AND id_khuyen_mai = ? AND trang_thai = 'UNUSED'",
                    kh.getIdKhachHang(), km.getIdKhuyenMai()).isEmpty();
            if (!inWallet) {
                return "Khách hàng chưa đổi mã này vào Ví Voucher.";
            }
        }
        if (("TIER_REWARD".equals(scope) || "PRIVATE".equals(scope)) && kh == null) {
            return "Vui lòng gắn khách hàng thành viên để áp dụng ưu đãi này.";
        }
        if (kh != null) {
            boolean hasUnusedWallet = !viDAO.findBySql(
                    "SELECT * FROM dbo.VI_VOUCHER_KHACH_HANG WHERE id_khach_hang = ? AND id_khuyen_mai = ? AND trang_thai = 'UNUSED'",
                    kh.getIdKhachHang(), km.getIdKhuyenMai()).isEmpty();
            int maxPerCust = km.getGioiHanMoiKhach() != null ? km.getGioiHanMoiKhach() : 1;
            if (!hasUnusedWallet) {
                int usedByCust = donHangDAO.findBySql(
                        "SELECT * FROM dbo.DON_HANG WHERE id_khach_hang = ? AND id_khuyen_mai = ? AND trang_thai_don <> 'CANCELLED'",
                        kh.getIdKhachHang(), km.getIdKhuyenMai()).size();
                if (usedByCust >= maxPerCust) {
                    return "Khách đã sử dụng tối đa số lượt cho phép của mã này.";
                }
            }
        }
        if (km.getHangToiThieu() != null && !km.getHangToiThieu().isBlank()) {
            if (kh == null || helper.tierRank(kh.getHangThanhVien()) < helper.tierRank(km.getHangToiThieu())) {
                return "Khách chưa đạt hạng thành viên tối thiểu (" + km.getHangToiThieu() + ").";
            }
        }
        if (km.getDonToiThieu() != null && subtotal < km.getDonToiThieu()) {
            return "Đơn chưa đạt tối thiểu " + km.getDonToiThieu() + "đ.";
        }
        long discount;
        if ("PERCENT".equals(km.getLoaiGiamGia())) {
            discount = (subtotal * km.getGiaTriGiam()) / 100L;
            if (km.getGiamToiDa() != null && km.getGiamToiDa() > 0 && discount > km.getGiamToiDa()) {
                discount = km.getGiamToiDa();
            }
        } else {
            discount = km.getGiaTriGiam();
        }
        outKm[0] = km;
        outDiscount[0] = Math.min(discount, subtotal);
        return null;
    }

    public void apiCheckVoucher(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String code = ParamUtil.getString(req, "voucherCode");
        long subtotal = Math.max(0L, ParamUtil.getLong(req, "subtotal"));
        int customerId = ParamUtil.getInt(req, "customerId");
        KhachHang kh = customerId > 0 ? khachHangDAO.findById(customerId) : null;
        KhuyenMai[] outKm = new KhuyenMai[1];
        long[] outDiscount = new long[1];
        String err = validatePosVoucher(code, subtotal, kh, outKm, outDiscount);
        if (err != null) {
            helper.writeJson(resp, "{\"ok\":false,\"message\":\"" + helper.esc(err) + "\"}");
            return;
        }
        KhuyenMai km = outKm[0];
        String json = "{\"ok\":true,\"discount\":" + outDiscount[0]
                + ",\"voucher\":{\"idKhuyenMai\":" + km.getIdKhuyenMai()
                + ",\"maCodeKm\":\"" + helper.esc(km.getMaCodeKm()) + "\""
                + ",\"tenKhuyenMai\":\"" + helper.esc(km.getTenKhuyenMai()) + "\""
                + ",\"loaiGiamGia\":\"" + helper.esc(km.getLoaiGiamGia()) + "\""
                + ",\"giaTriGiam\":" + km.getGiaTriGiam()
                + ",\"giamToiDa\":" + (km.getGiamToiDa() != null ? km.getGiamToiDa() : 0L)
                + ",\"donToiThieu\":" + (km.getDonToiThieu() != null ? km.getDonToiThieu() : 0L)
                + "}}";
        helper.writeJson(resp, json);
    }
}
