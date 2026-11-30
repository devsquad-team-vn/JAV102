<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="navPath" value="${not empty requestScope['jakarta.servlet.forward.servlet_path'] ? requestScope['jakarta.servlet.forward.servlet_path'] : pageContext.request.requestURI}"/>
<aside class="admin-sidebar rail-collapsed" id="adminSidebar">
    <div class="admin-sidebar-brand">
        <a href="${ctx}/trang-chu" class="v22-brand-mark" data-tooltip="Trang chủ PolyCoffee" title="Trang chủ PolyCoffee">//</a>
        <div class="admin-brand-text min-w-0">
            <div class="fw-bold fs-6 lh-1 text-white text-truncate">PolyCoffee</div>
            <div class="small text-truncate" style="color:#7CE7C6;font-size:0.7rem;">Quản trị Lab 5</div>
        </div>
    </div>

    <div class="flex-grow-1 pb-4">
        <c:if test="${sessionScope.user.vaiTro eq 'ADMIN'}">
            <div class="admin-sidebar-group">Thực đơn &amp; Sản phẩm</div>
            <a href="${ctx}/manager/drinks"
               class="admin-nav-link ${navPath.contains('/drinks') or navPath.contains('/drink/') ? 'active' : ''}"
               data-tooltip="Quản lý Sản phẩm" title="Quản lý Sản phẩm">
                <i class="bi bi-cup-hot"></i> <span class="admin-nav-label">Quản lý Sản phẩm</span>
            </a>
            <a href="${ctx}/manager/categories"
               class="admin-nav-link ${navPath.contains('/categories') ? 'active' : ''}"
               data-tooltip="Danh mục Đồ uống" title="Danh mục Đồ uống">
                <i class="bi bi-tags"></i> <span class="admin-nav-label">Danh mục Đồ uống</span>
            </a>
            <a href="${ctx}/manager/toppings"
               class="admin-nav-link ${navPath.contains('/toppings') ? 'active' : ''}"
               data-tooltip="Quản lý Topping" title="Quản lý Topping">
                <i class="bi bi-plus-circle"></i> <span class="admin-nav-label">Quản lý Topping</span>
            </a>

            <div class="admin-rail-divider d-none d-lg-block"></div>
            <div class="admin-sidebar-group">Nhân sự &amp; Khách hàng</div>
            <a href="${ctx}/manager/staff"
               class="admin-nav-link ${navPath.contains('/staff') ? 'active' : ''}"
               data-tooltip="Quản lý Nhân viên" title="Quản lý Nhân viên">
                <i class="bi bi-people"></i> <span class="admin-nav-label">Quản lý Nhân viên</span>
            </a>
            <a href="${ctx}/manager/customers"
               class="admin-nav-link ${navPath.contains('/customers') ? 'active' : ''}"
               data-tooltip="Khách hàng & Hạng" title="Khách hàng & Hạng">
                <i class="bi bi-person-hearts"></i> <span class="admin-nav-label">Khách hàng &amp; Hạng</span>
            </a>
            <a href="${ctx}/manager/vouchers"
               class="admin-nav-link ${navPath.contains('/vouchers') or navPath.contains('/voucher/') ? 'active' : ''}"
               data-tooltip="Mã Khuyến mãi" title="Mã Khuyến mãi">
                <i class="bi bi-ticket-perforated"></i> <span class="admin-nav-label">Mã Khuyến mãi</span>
            </a>
            <div class="admin-rail-divider d-none d-lg-block"></div>
        </c:if>

        <div class="admin-sidebar-group">Vận hành Ca làm</div>
        <a href="${ctx}/employee/workspace"
           class="admin-nav-link ${navPath eq '/employee/workspace' ? 'active' : ''}"
           data-tooltip="Trung tâm RBAC" title="Trung tâm RBAC">
            <i class="bi bi-shield-check"></i> <span class="admin-nav-label">Trung tâm RBAC</span>
        </a>
        <a href="${ctx}/employee/shift"
           class="admin-nav-link ${navPath.contains('/shift') ? 'active' : ''}"
           data-tooltip="Đóng / Mở Ca làm" title="Đóng / Mở Ca làm">
            <i class="bi bi-clock-history"></i> <span class="admin-nav-label">Đóng / Mở Ca làm</span>
        </a>

        <div class="admin-rail-divider d-none d-lg-block"></div>
        <div class="admin-sidebar-group">Cổng Web Khách</div>
        <a href="${ctx}/trang-chu" class="admin-nav-link"
           data-tooltip="Trang chủ Khách" title="Trang chủ Khách">
            <i class="bi bi-house-door"></i> <span class="admin-nav-label">Trang chủ Khách</span>
        </a>
        <a href="${ctx}/san-pham" class="admin-nav-link"
           data-tooltip="Trang Sản phẩm" title="Trang Sản phẩm">
            <i class="bi bi-grid-3x3-gap"></i> <span class="admin-nav-label">Trang Sản phẩm</span>
        </a>
    </div>
</aside>
