package com.polycoffee.service.client;

import com.polycoffee.dao.DonHangDAO;
import com.polycoffee.dao.KhachHangDAO;
import com.polycoffee.dao.KhuyenMaiDAO;
import com.polycoffee.dao.ViVoucherKhachHangDAO;
import com.polycoffee.dto.WalletVoucherGroup;
import com.polycoffee.entity.KhachHang;
import com.polycoffee.entity.KhuyenMai;
import com.polycoffee.entity.ViVoucherKhachHang;
import com.polycoffee.util.DateUtil;
import com.polycoffee.util.ParamUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.Date;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Service quan ly Vi Voucher ca nhan, xep chong the (xN) & Doi diem lay Voucher (Lab 6).
 * @author Nam (Nhóm PolyCoffee - JAV102)
 */
public class ClientVoucherService {

    private static final Map<Integer, Object> REDEEM_LOCKS = new ConcurrentHashMap<>();

    private final KhachHangDAO khachHangDAO = new KhachHangDAO();
    private final KhuyenMaiDAO khuyenMaiDAO = new KhuyenMaiDAO();
    private final ViVoucherKhachHangDAO viDAO = new ViVoucherKhachHangDAO();
    private final DonHangDAO donHangDAO = new DonHangDAO();

    public static int tierRank(String tier) {
        if ("Kim Cương".equalsIgnoreCase(tier)) return 4;
        if ("Vàng".equalsIgnoreCase(tier)) return 3;
        if ("Bạc".equalsIgnoreCase(tier)) return 2;
        return 1;
    }

    public void showWallet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        Map<Integer, Integer> ownedTotalMap = new HashMap<>();
        Map<Integer, Integer> unusedCountMap = new HashMap<>();
        List<WalletVoucherGroup> walletGroups = new ArrayList<>();

        // Chi cho phep xem vi/lich su don cua khach hang da dang nhap trong session (chan IDOR theo SDT)
        if (session.getAttribute("customer") instanceof KhachHang) {
            KhachHang logged = (KhachHang) session.getAttribute("customer");
            KhachHang kh = khachHangDAO.findById(logged.getIdKhachHang());
            req.setAttribute("customer", kh);
            if (kh != null) {
                session.setAttribute("customer", kh);
                List<ViVoucherKhachHang> walletItems = viDAO.findByKhachHang(kh.getIdKhachHang());
                req.setAttribute("walletItems", walletItems);

                Map<String, WalletVoucherGroup> groupMap = new LinkedHashMap<>();
                for (ViVoucherKhachHang w : walletItems) {
                    if (w.getIdKhuyenMai() == null) continue;
                    ownedTotalMap.merge(w.getIdKhuyenMai(), 1, Integer::sum);
                    String status = w.getTrangThai() != null ? w.getTrangThai().trim().toUpperCase() : "UNUSED";
                    if ("UNUSED".equals(status)) {
                        unusedCountMap.merge(w.getIdKhuyenMai(), 1, Integer::sum);
                    }
                    String key = w.getIdKhuyenMai() + "|" + status;
                    WalletVoucherGroup grp = groupMap.get(key);
                    if (grp == null) {
                        groupMap.put(key, new WalletVoucherGroup(w));
                    } else {
                        grp.add(w);
                    }
                }
                walletGroups = new ArrayList<>(groupMap.values());
                walletGroups.sort(Comparator.comparingInt(g -> {
                    String st = g.getTrangThai() != null ? g.getTrangThai().trim().toUpperCase() : "";
                    if ("UNUSED".equals(st)) return 0;
                    if ("USED".equals(st)) return 1;
                    if ("EXPIRED".equals(st)) return 2;
                    return 3;
                }));
                req.setAttribute("walletGroups", walletGroups);

                req.setAttribute("orderHistory", donHangDAO.findByCustomerId(kh.getIdKhachHang()));
                int totalPts = kh.getTongDiemTichLuy() != null ? kh.getTongDiemTichLuy() : 0;
                int nextTarget = totalPts >= 1000 ? 1000 : (totalPts >= 400 ? 1000 : (totalPts >= 100 ? 400 : 100));
                String nextTier = totalPts >= 1000 ? "Tối đa (Kim Cương)" : (totalPts >= 400 ? "Kim Cương" : (totalPts >= 100 ? "Vàng" : "Bạc"));
                int pct = totalPts >= 1000 ? 100 : Math.min(100, (int) Math.round((totalPts * 100.0) / nextTarget));
                req.setAttribute("tierNextTarget", nextTarget);
                req.setAttribute("tierNextName", nextTier);
                req.setAttribute("tierProgressPct", pct);
            }
        } else {
            req.setAttribute("walletGroups", walletGroups);
        }

        List<KhuyenMai> allVouchers = khuyenMaiDAO.findAll();
        Map<Integer, KhuyenMai> voucherMap = new HashMap<>();
        List<KhuyenMai> activeVouchers = new ArrayList<>();
        Date nowWallet = new Date();
        for (KhuyenMai km : allVouchers) {
            voucherMap.put(km.getIdKhuyenMai(), km);
            String scope = km.getPhamViApDung() != null ? km.getPhamViApDung().trim().toUpperCase() : "ALL";
            boolean active = "ACTIVE".equals(km.getTrangThai());
            boolean webWalletEligible = !"POS".equals(scope) && !"PRIVATE".equals(scope);
            boolean inTime = (km.getNgayBatDau() == null || !nowWallet.before(km.getNgayBatDau()))
                    && (km.getNgayKetThuc() == null || !nowWallet.after(km.getNgayKetThuc()));
            int used = km.getSoLuotDaDung() != null ? km.getSoLuotDaDung() : 0;
            boolean hasQuota = km.getTongLuotPhatHanh() == null || used < km.getTongLuotPhatHanh();
            int owned = ownedTotalMap.getOrDefault(km.getIdKhuyenMai(), 0);
            int unusedOwned = unusedCountMap.getOrDefault(km.getIdKhuyenMai(), 0);
            int maxPerCust = km.getGioiHanMoiKhach() != null ? km.getGioiHanMoiKhach() : 1;
            boolean alreadySavedOrMaxed = (unusedOwned > 0) || (owned >= maxPerCust);
            if (active && webWalletEligible && inTime && hasQuota && !alreadySavedOrMaxed) {
                activeVouchers.add(km);
            }
        }
        req.setAttribute("voucherMap", voucherMap);
        req.setAttribute("activeVouchers", activeVouchers);
        req.getRequestDispatcher("/views/client/wallet.jsp").forward(req, resp);
    }

    public void redeemVoucher(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session == null || !(session.getAttribute("customer") instanceof KhachHang)) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/dang-nhap?msg=require_login");
            return;
        }
        int custId = ((KhachHang) session.getAttribute("customer")).getIdKhachHang();
        int voucherId = ParamUtil.getInt(req, "idKhuyenMai");
        KhuyenMai km = voucherId > 0 ? khuyenMaiDAO.findById(voucherId) : null;

        Date nowCheck = new Date();
        String scope = km != null && km.getPhamViApDung() != null ? km.getPhamViApDung().trim().toUpperCase() : "ALL";
        boolean inTime = km != null
                && (km.getNgayBatDau() == null || !nowCheck.before(km.getNgayBatDau()))
                && (km.getNgayKetThuc() == null || !nowCheck.after(km.getNgayKetThuc()));
        int used = km != null && km.getSoLuotDaDung() != null ? km.getSoLuotDaDung() : 0;
        boolean hasQuota = km != null && (km.getTongLuotPhatHanh() == null || used < km.getTongLuotPhatHanh());
        if (km == null || !"ACTIVE".equals(km.getTrangThai()) || "POS".equals(scope) || "PRIVATE".equals(scope)
                || !inTime || !hasQuota) {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/vi-voucher?msg=invalid");
            return;
        }

        Object lock = REDEEM_LOCKS.computeIfAbsent(custId, k -> new Object());
        synchronized (lock) {
            KhachHang kh = khachHangDAO.findById(custId);
            if (kh == null) {
                resp.sendRedirect(req.getContextPath() + "/khach-hang/vi-voucher?msg=invalid");
                return;
            }
            if (km.getHangToiThieu() != null && !km.getHangToiThieu().isBlank()
                    && tierRank(kh.getHangThanhVien()) < tierRank(km.getHangToiThieu())) {
                resp.sendRedirect(req.getContextPath() + "/khach-hang/vi-voucher?msg=tier_low");
                return;
            }

            int owned = viDAO.findBySql(
                    "SELECT * FROM dbo.VI_VOUCHER_KHACH_HANG WHERE id_khach_hang = ? AND id_khuyen_mai = ?",
                    kh.getIdKhachHang(), km.getIdKhuyenMai()).size();
            int maxPerCust = km.getGioiHanMoiKhach() != null ? km.getGioiHanMoiKhach() : 1;
            if (owned >= maxPerCust) {
                resp.sendRedirect(req.getContextPath() + "/khach-hang/vi-voucher?msg=limit_reached");
                return;
            }

            int cost = km.getDiemCanDoi() != null ? km.getDiemCanDoi() : 0;
            String nguon = "COLLECT";
            if ("REDEEM_POINTS".equals(scope) || cost > 0) {
                nguon = "REDEEM_POINTS";
                if (cost > 0 && !khachHangDAO.deductAvailablePointsAtomic(kh.getIdKhachHang(), cost)) {
                    resp.sendRedirect(req.getContextPath() + "/khach-hang/vi-voucher?msg=low_points");
                    return;
                }
                KhachHang refreshed = khachHangDAO.findById(kh.getIdKhachHang());
                if (refreshed != null) {
                    session.setAttribute("customer", refreshed);
                }
            } else if ("TIER_REWARD".equals(scope)) {
                nguon = "TIER_REWARD";
            }

            Date now = new Date();
            Date exp = km.getNgayKetThuc() != null ? km.getNgayKetThuc() : DateUtil.addDays(now, 30);
            viDAO.create(ViVoucherKhachHang.builder()
                    .idKhachHang(kh.getIdKhachHang())
                    .idKhuyenMai(km.getIdKhuyenMai())
                    .nguonNhan(nguon)
                    .ngayNhan(now)
                    .ngayHetHan(exp)
                    .trangThai("UNUSED")
                    .build());
        }
        resp.sendRedirect(req.getContextPath() + "/khach-hang/vi-voucher?msg=redeemed");
    }
}
