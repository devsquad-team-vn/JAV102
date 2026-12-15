package com.polycoffee.servlet;

import com.polycoffee.entity.NhanVien;
import com.polycoffee.service.pos.PosCheckoutService;
import com.polycoffee.service.pos.PosCounterOrderService;
import com.polycoffee.service.pos.PosCustomerVoucherService;
import com.polycoffee.service.pos.PosOnlineOrderService;
import com.polycoffee.service.pos.PosSupportHelper;
import com.polycoffee.util.AuthUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * Servlet dieu phoi Ban hang tai quay POS (Point Of Sale - Lab 6, da tach tang Service).
 *
 * @author Kiệt (Nhóm PolyCoffee - JAV102)
 */
@WebServlet({
        "/employee/pos",
        "/employee/pos/create",
        "/employee/pos/update-info",
        "/employee/pos/confirm-web",
        "/employee/pos/online-orders",
        "/employee/pos/mark-ready",
        "/employee/pos/complete-online",
        "/employee/pos/no-show",
        "/employee/pos/add-item",
        "/employee/pos/update-qty",
        "/employee/pos/clear-items",
        "/employee/pos/stock-toggle",
        "/employee/pos/quick-customer",
        "/employee/pos/attach-customer",
        "/employee/pos/verify-customer",
        "/employee/pos/detach-customer",
        "/employee/pos/apply-voucher",
        "/employee/pos/redeem-points",
        "/employee/pos/checkout",
        "/employee/pos/checkout-draft",
        "/employee/pos/cancel",
        "/employee/pos/api/customer",
        "/employee/pos/api/quick-customer",
        "/employee/pos/api/verify-customer",
        "/employee/pos/api/check-voucher",
        "/employee/pos/api/prepare-qr",
        "/pos",
        "/pos/online-orders"
})
public class PosServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final PosSupportHelper helper = new PosSupportHelper();
    private final PosOnlineOrderService onlineOrderService = new PosOnlineOrderService(helper);
    private final PosCounterOrderService counterOrderService = new PosCounterOrderService(helper);
    private final PosCustomerVoucherService customerVoucherService = new PosCustomerVoucherService(helper);
    private final PosCheckoutService checkoutService = new PosCheckoutService(customerVoucherService, helper);

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String uri = req.getRequestURI();
        if (uri.endsWith("/api/customer")) {
            customerVoucherService.apiCustomerLookup(req, resp);
            return;
        }
        if (uri.endsWith("/online-orders")) {
            onlineOrderService.showOnlineOrders(req, resp);
            return;
        }
        counterOrderService.showPosView(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        NhanVien user = AuthUtil.getUser(req);
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/dang-nhap");
            return;
        }
        String uri = req.getRequestURI();
        if (uri.endsWith("/create")) {
            counterOrderService.createBill(req, resp, user);
        } else if (uri.endsWith("/update-info")) {
            counterOrderService.updateOrderInfo(req, resp);
        } else if (uri.endsWith("/confirm-web")) {
            onlineOrderService.confirmWebOrder(req, resp, user);
        } else if (uri.endsWith("/mark-ready")) {
            onlineOrderService.markOnlineReady(req, resp, user);
        } else if (uri.endsWith("/complete-online")) {
            onlineOrderService.completeOnlineOrder(req, resp, user);
        } else if (uri.endsWith("/no-show")) {
            onlineOrderService.markOnlineNoShow(req, resp, user);
        } else if (uri.endsWith("/add-item")) {
            counterOrderService.addItem(req, resp, user);
        } else if (uri.endsWith("/update-qty")) {
            counterOrderService.updateQty(req, resp);
        } else if (uri.endsWith("/clear-items")) {
            counterOrderService.clearItems(req, resp, user);
        } else if (uri.endsWith("/stock-toggle")) {
            counterOrderService.toggleStock(req, resp, user);
        } else if (uri.endsWith("/api/quick-customer")) {
            customerVoucherService.apiQuickCustomer(req, resp, user);
        } else if (uri.endsWith("/api/verify-customer")) {
            customerVoucherService.apiVerifyCustomer(req, resp);
        } else if (uri.endsWith("/api/check-voucher")) {
            customerVoucherService.apiCheckVoucher(req, resp);
        } else if (uri.endsWith("/api/prepare-qr")) {
            checkoutService.apiPrepareQr(req, resp);
        } else if (uri.endsWith("/quick-customer")) {
            customerVoucherService.quickCustomer(req, resp, user);
        } else if (uri.endsWith("/attach-customer")) {
            customerVoucherService.attachCustomer(req, resp);
        } else if (uri.endsWith("/verify-customer")) {
            customerVoucherService.verifyCustomer(req, resp);
        } else if (uri.endsWith("/detach-customer")) {
            customerVoucherService.detachCustomer(req, resp);
        } else if (uri.endsWith("/apply-voucher")) {
            customerVoucherService.applyVoucher(req, resp);
        } else if (uri.endsWith("/redeem-points")) {
            customerVoucherService.redeemPointsOnBill(req, resp);
        } else if (uri.endsWith("/checkout-draft")) {
            checkoutService.checkoutDraft(req, resp, user);
        } else if (uri.endsWith("/checkout")) {
            checkoutService.checkout(req, resp, user);
        } else if (uri.endsWith("/cancel")) {
            counterOrderService.cancelBill(req, resp, user);
        } else {
            resp.sendRedirect(req.getContextPath() + "/employee/pos");
        }
    }
}
