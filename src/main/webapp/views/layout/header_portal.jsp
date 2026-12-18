<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="vi_VN" scope="request"/>
<%-- @author Khoa (Nhóm PolyCoffee - JAV102) --%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="navPath" value="${not empty requestScope['jakarta.servlet.forward.servlet_path'] ? requestScope['jakarta.servlet.forward.servlet_path'] : pageContext.request.requestURI}"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="icon" type="image/svg+xml" href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 32 32'%3E%3Crect width='32' height='32' rx='8' fill='%23092620'/%3E%3Ctext x='16' y='22' font-size='18' text-anchor='middle'%3E☕%3C/text%3E%3C/svg%3E">
    <title>PolyCoffee — Cà Phê Rang Xay &amp; Click-and-Collect</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700;800&family=JetBrains+Mono:wght@500;600&family=Playfair+Display:ital,wght@0,600;0,700;0,800;1,600;1,700&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="${ctx}/assets/css/global.css?v=202619" rel="stylesheet">
    <link href="${ctx}/assets/css/portal.css?v=202619" rel="stylesheet">
</head>
<body class="portal-body">
<div class="portal-promo-bar text-center">
    <i class="bi bi-stars promo-highlight me-1"></i>
    TÍCH <span class="promo-highlight">1 ĐIỂM</span> CHO MỖI 10.000Đ — ĐỔI VOUCHER &amp; NÂNG HẠNG THÀNH VIÊN TỰ ĐỘNG
</div>

<nav class="navbar navbar-expand-lg portal-navbar sticky-top">
    <div class="container-xl py-1">
        <a class="navbar-brand portal-brand d-flex align-items-center gap-2" href="${ctx}/trang-chu">
            <span class="rounded-3 d-inline-flex align-items-center justify-content-center"
                  style="width:34px;height:34px;background:var(--pc-espresso);color:#7CE7C6;">
                <i class="bi bi-cup-hot-fill"></i>
            </span>
            <span>PolyCoffee</span>
        </a>
        <div class="d-flex align-items-center gap-2 order-lg-2 ms-auto">
            <a href="${ctx}/khach-hang/gio-hang" class="portal-cart-btn text-decoration-none" title="Giỏ hàng Click &amp; Collect" aria-label="Giỏ hàng">
                <i class="bi bi-bag-heart fs-5"></i>
                <span class="portal-cart-badge">${not empty sessionScope.cartTotalItems ? sessionScope.cartTotalItems : 0}</span>
            </a>

            <c:if test="${not empty sessionScope.customer}">
                <div class="dropdown">
                    <button class="btn btn-sm bg-mint-soft border border-success-subtle text-espresso fw-semibold rounded-pill px-2.5 dropdown-toggle text-nowrap"
                            type="button" id="customerAccountDropdown" data-bs-toggle="dropdown" aria-expanded="false">
                        <i class="bi bi-person-circle text-espresso me-1"></i>
                        <span class="d-none d-sm-inline"><c:out value="${sessionScope.customer.hoTen}"/></span>
                        <span class="badge bg-espresso ms-1 pc-num">${sessionScope.customer.diemKhaDung} điểm</span>
                    </button>
                    <ul class="dropdown-menu dropdown-menu-end shadow border-0 rounded-4 mt-2 py-2" aria-labelledby="customerAccountDropdown" style="min-width:210px;">
                        <li class="px-3 py-1 border-bottom mb-1">
                            <div class="small text-muted">Thành viên PolyCoffee</div>
                            <div class="fw-bold small text-espresso text-truncate"><c:out value="${sessionScope.customer.hoTen}"/></div>
                        </li>
                        <li><a class="dropdown-item py-2 small fw-semibold" href="${ctx}/khach-hang/ho-so"><i class="bi bi-person-vcard me-2 text-caramel"></i>Hồ sơ &amp; Hạng</a></li>
                        <li><a class="dropdown-item py-2 small fw-semibold" href="${ctx}/khach-hang/don-hang"><i class="bi bi-clock-history me-2 text-coffee"></i>Đơn mua &amp; Trạng thái</a></li>
                        <li><a class="dropdown-item py-2 small fw-semibold" href="${ctx}/khach-hang/vi-voucher"><i class="bi bi-wallet2 me-2 text-success"></i>Ví Voucher cá nhân</a></li>
                        <li><hr class="dropdown-divider my-1"></li>
                        <li><a class="dropdown-item py-2 small fw-bold text-danger" href="${ctx}/khach-hang/dang-xuat"><i class="bi bi-box-arrow-right me-2"></i>Đăng xuất</a></li>
                    </ul>
                </div>
            </c:if>

            <c:if test="${empty sessionScope.customer}">
                <a href="${ctx}/khach-hang/dang-nhap" class="btn btn-sm btn-coffee rounded-pill px-3 text-nowrap d-none d-md-inline-flex align-items-center">
                    <i class="bi bi-person me-1"></i>Đăng nhập
                </a>
                <a href="${ctx}/khach-hang/kich-hoat-tai-khoan" class="btn btn-sm btn-light border text-muted rounded-pill px-3 text-nowrap d-none d-xl-inline-flex align-items-center">
                    <i class="bi bi-key me-1"></i>Kích hoạt PIN
                </a>
            </c:if>

            <c:choose>
                <c:when test="${not empty sessionScope.user}">
                    <div class="dropdown">
                        <button class="btn btn-sm btn-coffee rounded-pill px-3 dropdown-toggle text-nowrap" type="button" data-bs-toggle="dropdown">
                            <i class="bi bi-grid-1x2-fill me-1"></i>Nội bộ
                        </button>
                        <ul class="dropdown-menu dropdown-menu-end shadow border-0 rounded-4 mt-2 py-2">
                            <li><a class="dropdown-item py-2 small fw-semibold" href="${ctx}/employee/pos"><i class="bi bi-calculator me-2 text-caramel"></i>Màn hình POS</a></li>
                            <c:if test="${sessionScope.user.vaiTro eq 'ADMIN'}">
                                <li><a class="dropdown-item py-2 small fw-semibold" href="${ctx}/manager/statistics"><i class="bi bi-speedometer2 me-2 text-coffee"></i>Quản trị Backoffice</a></li>
                            </c:if>
                        </ul>
                    </div>
                </c:when>
                <c:otherwise>
                    <a href="${ctx}/dang-nhap" class="btn btn-sm btn-light border rounded-pill text-muted px-2.5" title="Cổng đăng nhập nhân viên" aria-label="Cổng đăng nhập nhân viên">
                        <i class="bi bi-shield-lock"></i>
                    </a>
                </c:otherwise>
            </c:choose>

            <button class="navbar-toggler border-0 p-1" type="button" data-bs-toggle="collapse" data-bs-target="#portalNav" aria-label="Mở menu">
                <span class="navbar-toggler-icon"></span>
            </button>
        </div>

        <div class="collapse navbar-collapse order-lg-1" id="portalNav">
            <ul class="navbar-nav me-auto mb-2 mb-lg-0 gap-1 ms-lg-3">
                <li class="nav-item">
                    <a class="nav-link portal-nav-link ${navPath.contains('/trang-chu') or navPath.contains('/home') ? 'active' : ''}"
                       href="${ctx}/trang-chu"><i class="bi bi-house-door me-1"></i>Trang chủ</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link portal-nav-link ${navPath.contains('/khach-hang/menu') or navPath.contains('/order-online') or navPath.contains('/san-pham') or navPath.contains('/product-detail') ? 'active' : ''}"
                       href="${ctx}/khach-hang/menu"><i class="bi bi-cup-hot me-1"></i>Thực đơn</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link portal-nav-link ${navPath.contains('/vi-voucher') or navPath.contains('/wallet') ? 'active' : ''}"
                       href="${ctx}/khach-hang/vi-voucher"><i class="bi bi-ticket-perforated me-1"></i>Ví Voucher</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link portal-nav-link ${navPath.contains('/don-hang') or navPath.contains('/order-status') ? 'active' : ''}"
                       href="${ctx}/khach-hang/don-hang"><i class="bi bi-box-seam me-1"></i>Đơn hàng</a>
                </li>
                <c:if test="${empty sessionScope.customer}">
                    <li class="nav-item d-lg-none mt-2 pt-2 border-top d-flex gap-2">
                        <a href="${ctx}/khach-hang/dang-nhap" class="btn btn-sm btn-outline-coffee rounded-pill flex-fill">Đăng nhập</a>
                        <a href="${ctx}/khach-hang/kich-hoat-tai-khoan" class="btn btn-sm btn-caramel rounded-pill flex-fill">Kích hoạt PIN</a>
                    </li>
                </c:if>
            </ul>
        </div>
    </div>
</nav>
<main class="container py-4 flex-grow-1">
