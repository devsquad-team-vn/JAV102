package com.polycoffee.servlet;

import com.polycoffee.service.client.ClientAccountService;
import com.polycoffee.service.client.ClientCartService;
import com.polycoffee.service.client.ClientCheckoutService;
import com.polycoffee.service.client.ClientMenuService;
import com.polycoffee.service.client.ClientOrderHistoryService;
import com.polycoffee.service.client.ClientVoucherService;
import com.polycoffee.util.ParamUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * Servlet dieu phoi kenh Khach hang dat mon Online (Click & Collect + VietQR khong COD),
 * Vi Voucher Shopee & Tai khoan khach hang (Lab 6 - da tach tang Service).
 *
 * @author Nam (Nhóm PolyCoffee - JAV102)
 */
@MultipartConfig(maxFileSize = 5 * 1024 * 1024, maxRequestSize = 6 * 1024 * 1024)
@WebServlet({
        "/khach-hang/menu",
        "/khach-hang/san-pham",
        "/khach-hang/gio-hang",
        "/khach-hang/thanh-toan",
        "/khach-hang/thanh-toan-qr",
        "/khach-hang/don-hang",
        "/khach-hang/dat-mon",
        "/khach-hang/vi-voucher",
        "/khach-hang/ho-so",
        "/khach-hang/doi-voucher",
        "/khach-hang/kich-hoat",
        "/khach-hang/kich-hoat-tai-khoan",
        "/khach-hang/dang-nhap",
        "/khach-hang/dang-ky",
        "/khach-hang/quen-mat-khau",
        "/khach-hang/dat-lai-mat-khau",
        "/khach-hang/dang-xuat",
        "/khach-hang/huy-don",
        "/khach-hang/dat-lai",
        "/khach-hang/xac-nhan-qr",
        "/khach-hang/danh-gia"
})
public class ClientOrderServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final ClientCartService cartService = new ClientCartService();
    private final ClientMenuService menuService = new ClientMenuService(cartService);
    private final ClientVoucherService voucherService = new ClientVoucherService();
    private final ClientOrderHistoryService orderHistoryService = new ClientOrderHistoryService(cartService, menuService);
    private final ClientCheckoutService checkoutService = new ClientCheckoutService(cartService, menuService, orderHistoryService);
    private final ClientAccountService accountService = new ClientAccountService(cartService);

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        cartService.ensureCartRestoredFromCookie(req);
        String uri = req.getRequestURI();
        if (uri.endsWith("/san-pham")) {
            menuService.showProductDetail(req, resp);
            return;
        }
        if (uri.endsWith("/gio-hang")) {
            cartService.showCartPage(req, resp, menuService);
            return;
        }
        if (uri.endsWith("/thanh-toan")) {
            checkoutService.showCheckoutPage(req, resp);
            return;
        }
        if (uri.endsWith("/thanh-toan-qr")) {
            checkoutService.showQrPaymentPage(req, resp);
            return;
        }
        if (uri.endsWith("/don-hang")) {
            orderHistoryService.showOrderStatusPage(req, resp);
            return;
        }
        if (uri.endsWith("/vi-voucher")) {
            voucherService.showWallet(req, resp);
            return;
        }
        if (uri.endsWith("/ho-so")) {
            accountService.showCustomerProfile(req, resp);
            return;
        }
        if (uri.endsWith("/dang-nhap") || uri.endsWith("/dang-ky")) {
            if (uri.endsWith("/dang-ky")) {
                req.setAttribute("activeTab", "register");
            }
            req.getRequestDispatcher("/views/auth/customer_login.jsp").forward(req, resp);
            return;
        }
        if (uri.endsWith("/quen-mat-khau")) {
            req.getRequestDispatcher("/views/auth/customer_forgot_password.jsp").forward(req, resp);
            return;
        }
        if (uri.endsWith("/dat-lai-mat-khau")) {
            String email = ParamUtil.getString(req, "email");
            if (email != null && !email.isBlank()) {
                req.setAttribute("otpStep", true);
                req.setAttribute("prefillEmail", email.trim());
            }
            req.getRequestDispatcher("/views/auth/customer_forgot_password.jsp").forward(req, resp);
            return;
        }
        if (uri.endsWith("/kich-hoat-tai-khoan") || uri.endsWith("/kich-hoat")) {
            req.getRequestDispatcher("/views/auth/activate.jsp").forward(req, resp);
            return;
        }
        if (uri.endsWith("/dang-xuat")) {
            cartService.switchCartScopeOnAuthChange(req, resp, null);
            resp.sendRedirect(req.getContextPath() + "/trang-chu");
            return;
        }
        menuService.showMenu(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        cartService.ensureCartRestoredFromCookie(req);
        String uri = req.getRequestURI();
        if (uri.endsWith("/doi-voucher")) {
            voucherService.redeemVoucher(req, resp);
        } else if (uri.endsWith("/kich-hoat")) {
            accountService.activateByPin(req, resp);
        } else if (uri.endsWith("/dang-nhap")) {
            accountService.customerLogin(req, resp);
        } else if (uri.endsWith("/dang-ky")) {
            accountService.customerRegister(req, resp);
        } else if (uri.endsWith("/ho-so")) {
            accountService.updateCustomerProfile(req, resp);
        } else if (uri.endsWith("/quen-mat-khau")) {
            accountService.handleCustomerForgotPassword(req, resp);
        } else if (uri.endsWith("/dat-lai-mat-khau")) {
            accountService.handleCustomerResetPassword(req, resp);
        } else if (uri.endsWith("/huy-don")) {
            orderHistoryService.cancelOwnOrder(req, resp);
        } else if (uri.endsWith("/dat-lai")) {
            orderHistoryService.reorderItems(req, resp);
        } else if (uri.endsWith("/thanh-toan")) {
            checkoutService.startQrPayment(req, resp);
        } else if (uri.endsWith("/thanh-toan-qr")) {
            checkoutService.cancelQrPayment(req, resp);
        } else if (uri.endsWith("/xac-nhan-qr")) {
            checkoutService.confirmQrPayment(req, resp);
        } else if (uri.endsWith("/danh-gia")) {
            orderHistoryService.submitRating(req, resp);
        } else if (uri.endsWith("/dat-mon")) {
            if (cartService.handleCartAction(req, resp)) {
                checkoutService.startQrPayment(req, resp);
            }
        } else {
            resp.sendRedirect(req.getContextPath() + "/khach-hang/menu");
        }
    }
}
