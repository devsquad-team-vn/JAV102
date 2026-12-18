<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="vi_VN" scope="request"/>
<%-- @author Khoa (Nhóm PolyCoffee - JAV102) --%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="icon" type="image/svg+xml" href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 32 32'%3E%3Crect width='32' height='32' rx='8' fill='%23092620'/%3E%3Ctext x='16' y='22' font-size='18' text-anchor='middle'%3E☕%3C/text%3E%3C/svg%3E">
    <title>PolyCoffee Backoffice — Hệ thống Quản trị</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700;800&family=JetBrains+Mono:wght@500;600&family=Playfair+Display:ital,wght@0,600;0,700;0,800;1,600;1,700&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="${ctx}/assets/css/global.css?v=202619" rel="stylesheet">
    <link href="${ctx}/assets/css/admin.css?v=202619" rel="stylesheet">
</head>
<body class="admin-body">
<div class="admin-wrapper">
    <jsp:include page="/views/layout/sidebar_admin.jsp"/>
    <div class="admin-sidebar-backdrop" id="adminSidebarBackdrop" onclick="PolyCoffee.toggleAdminSidebar()"></div>
    <div class="admin-main">
        <header class="admin-topbar">
            <div class="d-flex align-items-center gap-2 min-w-0 flex-grow-1">
                <button class="btn btn-outline-secondary btn-sm d-lg-none" type="button"
                        onclick="PolyCoffee.toggleAdminSidebar()" aria-label="Mở danh mục quản trị">
                    <i class="bi bi-list fs-5"></i>
                </button>
                <button class="btn btn-outline-coffee btn-sm d-none d-lg-inline-flex align-items-center justify-content-center" type="button"
                        onclick="PolyCoffee.toggleSidebarRail()" title="Thu gọn / Mở rộng thanh điều hướng" aria-label="Thu gọn / Mở rộng thanh điều hướng">
                    <i class="bi bi-layout-sidebar" id="pcRailToggleIcon"></i>
                </button>
                <div class="min-w-0">
                    <div class="fw-bold text-espresso text-truncate">PolyCoffee Quản trị</div>
                    <div class="small text-muted d-none d-md-flex align-items-center gap-2"><span class="pc-live-dot"></span><span>Cửa hàng chính • Đang hoạt động 07:00 – 22:00</span></div>
                </div>
            </div>
            <div class="d-flex align-items-center gap-2 flex-shrink-0">
                <a href="${ctx}/employee/pos" class="btn btn-caramel btn-sm rounded-pill px-3 text-nowrap d-inline-flex align-items-center gap-1">
                    <i class="bi bi-calculator"></i><span>POS</span>
                </a>
                <c:if test="${not empty sessionScope.user}">
                    <div class="d-none d-md-flex align-items-center gap-2 px-3 py-1 rounded-pill bg-mint-soft border border-success-subtle">
                        <i class="bi bi-person-badge text-espresso"></i>
                        <span class="small fw-semibold text-espresso"><c:out value="${sessionScope.user.hoTen}"/></span>
                        <span class="badge bg-espresso rounded-pill"><c:out value="${sessionScope.user.vaiTro}"/></span>
                    </div>
                    <a href="${ctx}/dang-xuat" class="btn btn-outline-danger btn-sm rounded-pill text-nowrap">
                        <i class="bi bi-box-arrow-right"></i> <span class="d-none d-sm-inline">Đăng xuất</span>
                    </a>
                </c:if>
            </div>
        </header>
        <main class="admin-content">
