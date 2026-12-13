package com.polycoffee.servlet;

import com.polycoffee.dao.DonHangDAO;
import com.polycoffee.dao.KhachHangDAO;
import com.polycoffee.entity.DonHang;
import com.polycoffee.entity.KhachHang;
import com.polycoffee.util.AppConfig;
import com.polycoffee.util.SePayUtil;
import com.polycoffee.websocket.OrderNotificationSocket;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.List;

/**
 * Webhook nhan thong bao chuyen khoan real-time tu SePay va API kiem tra trang thai thanh toan.
 * @author Quang (Nhóm PolyCoffee - JAV102)
 */
@WebServlet({"/api/sepay/webhook", "/api/sepay-webhook", "/api/sepay/check-status"})
public class SePayWebhookServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final DonHangDAO donHangDAO = new DonHangDAO();
    private final KhachHangDAO khachHangDAO = new KhachHangDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.setContentType("application/json; charset=UTF-8");
        resp.setCharacterEncoding("UTF-8");

        String uri = req.getRequestURI();
        if (!uri.endsWith("/check-status")) {
            resp.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
            return;
        }

        String ref = req.getParameter("ref");
        long amount = 0L;
        try {
            amount = Math.max(0L, Long.parseLong(req.getParameter("amount")));
        } catch (Exception ignored) {
        }

        SePayUtil.VerificationResult result = SePayUtil.verifyPayment(ref, amount);
        String json = "{\"paid\":" + result.paid()
                + ",\"transactionId\":\"" + escJson(result.transactionId()) + "\""
                + ",\"amountIn\":" + result.amountIn()
                + ",\"bypass\":" + AppConfig.isSepayBypassAllowed()
                + ",\"message\":\"" + escJson(result.message()) + "\"}";
        resp.getWriter().write(json);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.setContentType("application/json; charset=UTF-8");
        resp.setCharacterEncoding("UTF-8");

        String authHeader = req.getHeader("Authorization");
        if (!SePayUtil.isValidWebhookToken(authHeader)) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            resp.getWriter().write("{\"success\":false,\"message\":\"Unauthorized SePay API token\"}");
            return;
        }

        String body = new String(req.getInputStream().readAllBytes(), StandardCharsets.UTF_8);
        String transferType = SePayUtil.extractJsonString(body, "transferType");
        long transferAmount = SePayUtil.parseAmount(SePayUtil.extractJsonNumberOrString(body, "transferAmount"));
        String content = SePayUtil.extractJsonString(body, "content");
        String code = SePayUtil.extractJsonString(body, "code");
        String txId = SePayUtil.extractJsonNumberOrString(body, "id");

        String combinedContent = (content + " " + code).trim();
        if ("in".equalsIgnoreCase(transferType) && transferAmount > 0 && !combinedContent.isBlank()) {
            SePayUtil.recordWebhookPayment(combinedContent, transferAmount, txId);
            markMatchingUnpaidOrdersPaid(combinedContent, transferAmount);
        }

        resp.setStatus(HttpServletResponse.SC_OK);
        resp.getWriter().write("{\"success\":true}");
    }

    private void markMatchingUnpaidOrdersPaid(String content, long transferAmount) {
        String normContent = SePayUtil.normalizeRef(content);
        if (normContent.isEmpty()) {
            return;
        }
        List<DonHang> unpaidOrders = donHangDAO.findBySql(
                "SELECT * FROM dbo.DON_HANG WHERE trang_thai_tt = 'UNPAID' AND trang_thai_don <> 'CANCELLED' AND kenh_ban = 'WEB'");
        for (DonHang order : unpaidOrders) {
            long total = order.getTongThanhToan() != null ? order.getTongThanhToan() : 0L;
            String normOrder = SePayUtil.normalizeRef(order.getMaDonHang());
            if (!normOrder.isEmpty() && normContent.contains(normOrder) && transferAmount >= total) {
                int earned = (int) (total / 10000L);
                order.setTrangThaiTt("PAID");
                order.setDiemCongThem(earned);
                donHangDAO.update(order);

                if (order.getIdKhachHang() != null && earned > 0) {
                    KhachHang kh = khachHangDAO.findById(order.getIdKhachHang());
                    if (kh != null) {
                        int newAvail = (kh.getDiemKhaDung() != null ? kh.getDiemKhaDung() : 0) + earned;
                        int newTotal = (kh.getTongDiemTichLuy() != null ? kh.getTongDiemTichLuy() : 0) + earned;
                        kh.setDiemKhaDung(newAvail);
                        kh.setTongDiemTichLuy(newTotal);
                        kh.setHangThanhVien(newTotal >= 1000 ? "Kim Cương" : (newTotal >= 400 ? "Vàng" : (newTotal >= 100 ? "Bạc" : "Đồng")));
                        khachHangDAO.update(kh);
                    }
                }
                OrderNotificationSocket.broadcast("QR_PAID", order.getMaDonHang(), order.getTrangThaiDon(),
                        "SePay da xac nhan chuyen khoan don " + order.getMaDonHang() + " (" + transferAmount + "d)");
            }
        }
    }

    private String escJson(String s) {
        return s == null ? "" : s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
