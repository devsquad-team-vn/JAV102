<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="navPath" value="${not empty requestScope['jakarta.servlet.forward.servlet_path'] ? requestScope['jakarta.servlet.forward.servlet_path'] : pageContext.request.requestURI}"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PolyCoffee — Cà Phê Rang Xay &amp; Thực Đơn</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700;800&family=JetBrains+Mono:wght@500;600&family=Playfair+Display:ital,wght@0,600;0,700;0,800;1,600;1,700&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="${ctx}/assets/css/global.css?v=202608" rel="stylesheet">
    <link href="${ctx}/assets/css/portal.css?v=202608" rel="stylesheet">
</head>
<body class="portal-body">
<div class="portal-promo-bar text-center">
    <i class="bi bi-stars promo-highlight me-1"></i>
    POLYCOFFEE LAB 5 — <span class="promo-highlight">CÀ PHÊ RANG MỘC</span> • MỞ CỬA HÀNG NGÀY 07:00 – 22:00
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
            <c:choose>
                <c:when test="${not empty sessionScope.user}">
                    <div class="dropdown">
                        <button class="btn btn-sm btn-coffee rounded-pill px-3 dropdown-toggle text-nowrap" type="button" data-bs-toggle="dropdown">
                            <i class="bi bi-grid-1x2-fill me-1"></i>
                            <span class="d-none d-sm-inline"><c:out value="${sessionScope.user.hoTen}"/></span>
                            <span class="badge bg-caramel ms-1">${sessionScope.user.vaiTro}</span>
                        </button>
                        <ul class="dropdown-menu dropdown-menu-end shadow border-0 rounded-4 mt-2 py-2" style="min-width:220px;">
                            <c:if test="${sessionScope.user.vaiTro eq 'ADMIN'}">
                                <li><a class="dropdown-item py-2 small fw-semibold" href="${ctx}/manager/drinks"><i class="bi bi-cup-hot me-2 text-caramel"></i>Quản lý Sản phẩm</a></li>
                                <li><a class="dropdown-item py-2 small fw-semibold" href="${ctx}/manager/staff"><i class="bi bi-people me-2 text-espresso"></i>Quản lý Nhân viên</a></li>
                                <li><a class="dropdown-item py-2 small fw-semibold" href="${ctx}/manager/categories"><i class="bi bi-tags me-2 text-espresso"></i>Quản lý Danh mục</a></li>
                                <li><a class="dropdown-item py-2 small fw-semibold" href="${ctx}/manager/customers"><i class="bi bi-person-hearts me-2 text-espresso"></i>Khách hàng &amp; Hạng</a></li>
                                <li><a class="dropdown-item py-2 small fw-semibold" href="${ctx}/manager/vouchers"><i class="bi bi-ticket-perforated me-2 text-espresso"></i>Mã Khuyến mãi</a></li>
                                <li><hr class="dropdown-divider my-1"></li>
                            </c:if>
                            <li><a class="dropdown-item py-2 small fw-semibold" href="${ctx}/employee/shift"><i class="bi bi-clock-history me-2 text-caramel"></i>Đóng / Mở Ca làm</a></li>
                            <li><a class="dropdown-item py-2 small fw-bold text-danger" href="${ctx}/dang-xuat"><i class="bi bi-box-arrow-right me-2"></i>Đăng xuất</a></li>
                        </ul>
                    </div>
                </c:when>
                <c:otherwise>
                    <a href="${ctx}/dang-nhap" class="btn btn-sm btn-coffee rounded-pill px-3 text-nowrap d-inline-flex align-items-center">
                        <i class="bi bi-shield-lock me-1"></i>Đăng nhập Nội bộ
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
                    <a class="nav-link portal-nav-link ${navPath.contains('/san-pham') or navPath.contains('/menu') or navPath.contains('/views/product/') ? 'active' : ''}"
                       href="${ctx}/san-pham"><i class="bi bi-cup-hot me-1"></i>Sản phẩm</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link portal-nav-link"
                       href="${ctx}/san-pham?filter=hot"><i class="bi bi-fire me-1"></i>Bán chạy</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link portal-nav-link"
                       href="${ctx}/san-pham?filter=new"><i class="bi bi-stars me-1"></i>Món mới</a>
                </li>
            </ul>
        </div>
    </div>
</nav>
<main class="container py-4 flex-grow-1">
