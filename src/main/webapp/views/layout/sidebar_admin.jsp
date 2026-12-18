<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- @author Khoa (Nhóm PolyCoffee - JAV102) --%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="navPath" value="${not empty requestScope['jakarta.servlet.forward.servlet_path'] ? requestScope['jakarta.servlet.forward.servlet_path'] : pageContext.request.requestURI}"/>
<aside class="admin-sidebar rail-collapsed" id="adminSidebar">
    <div class="admin-sidebar-brand">
        <a href="${sessionScope.user.vaiTro eq 'ADMIN' ? ctx.concat('/manager/statistics') : ctx.concat('/employee/pos')}"
           class="v22-brand-mark" data-tooltip="${sessionScope.user.vaiTro eq 'ADMIN' ? 'Thống kê Quản trị' : 'Màn hình POS'}"
           title="${sessionScope.user.vaiTro eq 'ADMIN' ? 'Thống kê Quản trị' : 'Màn hình POS'}"><i class="bi bi-cup-hot-fill"></i></a>
        <div class="admin-brand-text min-w-0">
            <div class="fw-bold fs-6 lh-1 text-white text-truncate">PolyCoffee</div>
            <div class="small text-truncate" style="color:#7CE7C6;font-size:0.7rem;">Botanical Backoffice</div>
        </div>
    </div>

    <div class="flex-grow-1 pb-4">
        <div class="admin-sidebar-group">Vận hành &amp; Báo cáo</div>
        <c:if test="${sessionScope.user.vaiTro eq 'ADMIN'}">
            <a href="${ctx}/manager/statistics"
               class="admin-nav-link ${navPath.contains('/statistics') ? 'active' : ''}"
               data-tooltip="Tổng quan Dashboard" title="Tổng quan Dashboard">
                <i class="bi bi-grid-1x2-fill"></i> <span class="admin-nav-label">Thống kê Doanh thu</span>
            </a>
            <a href="${ctx}/manager/bills"
               class="admin-nav-link ${navPath.contains('/bills') ? 'active' : ''}"
               data-tooltip="Quản lý Hóa đơn" title="Quản lý Hóa đơn">
                <i class="bi bi-receipt-cutoff"></i> <span class="admin-nav-label">Quản lý Hóa đơn</span>
            </a>
        </c:if>
        <a href="${ctx}/employee/pos" class="admin-nav-link"
           data-tooltip="Màn hình Bán hàng POS" title="Màn hình Bán hàng POS">
            <i class="bi bi-display"></i> <span class="admin-nav-label">Màn hình Bán hàng POS</span>
        </a>
        <a href="${ctx}/employee/pos/online-orders" class="admin-nav-link"
           data-tooltip="Điều phối Đơn Online" title="Điều phối Đơn Online">
            <i class="bi bi-bag-check"></i> <span class="admin-nav-label">Điều phối Đơn Online</span>
        </a>
        <c:if test="${sessionScope.user.vaiTro ne 'ADMIN'}">
            <a href="${ctx}/employee/my-bills"
               class="admin-nav-link ${navPath.contains('/my-bills') ? 'active' : ''}"
               data-tooltip="Đơn hàng của tôi" title="Đơn hàng của tôi">
                <i class="bi bi-receipt"></i> <span class="admin-nav-label">Đơn hàng của tôi</span>
            </a>
        </c:if>
        <a href="${ctx}/employee/shift"
           class="admin-nav-link ${navPath.contains('/shift') ? 'active' : ''}"
           data-tooltip="Đóng / Mở Ca làm" title="Đóng / Mở Ca làm">
            <i class="bi bi-clock-history"></i> <span class="admin-nav-label">Đóng / Mở Ca làm</span>
        </a>

        <c:if test="${sessionScope.user.vaiTro eq 'ADMIN'}">
            <div class="admin-rail-divider d-none d-lg-block"></div>
            <div class="admin-sidebar-group">Thực đơn &amp; Danh mục</div>
            <a href="${ctx}/manager/categories"
               class="admin-nav-link ${navPath.contains('/categories') ? 'active' : ''}"
               data-tooltip="Danh mục Đồ uống" title="Danh mục Đồ uống">
                <i class="bi bi-tags"></i> <span class="admin-nav-label">Danh mục Đồ uống</span>
            </a>
            <a href="${ctx}/manager/drinks"
               class="admin-nav-link ${navPath.contains('/drinks') or navPath.contains('/drink/') ? 'active' : ''}"
               data-tooltip="Sản phẩm & Size S/M/L" title="Sản phẩm & Size S/M/L">
                <i class="bi bi-cup-hot"></i> <span class="admin-nav-label">Sản phẩm &amp; Size S/M/L</span>
            </a>
            <a href="${ctx}/manager/toppings"
               class="admin-nav-link ${navPath.contains('/toppings') ? 'active' : ''}"
               data-tooltip="Quản lý Topping" title="Quản lý Topping">
                <i class="bi bi-plus-circle"></i> <span class="admin-nav-label">Quản lý Topping</span>
            </a>

            <div class="admin-rail-divider d-none d-lg-block"></div>
            <div class="admin-sidebar-group">Khách hàng &amp; Hệ thống</div>
            <a href="${ctx}/manager/customers"
               class="admin-nav-link ${navPath.contains('/customers') ? 'active' : ''}"
               data-tooltip="Khách hàng & Hạng" title="Khách hàng & Hạng">
                <i class="bi bi-person-hearts"></i> <span class="admin-nav-label">Khách hàng &amp; Hạng</span>
            </a>
            <a href="${ctx}/manager/vouchers"
               class="admin-nav-link ${navPath.contains('/vouchers') or navPath.contains('/voucher/') ? 'active' : ''}"
               data-tooltip="Ví & Mã Khuyến mãi" title="Ví & Mã Khuyến mãi">
                <i class="bi bi-ticket-perforated"></i> <span class="admin-nav-label">Ví &amp; Mã Khuyến mãi</span>
            </a>
            <a href="${ctx}/manager/staff"
               class="admin-nav-link ${navPath.contains('/staff') ? 'active' : ''}"
               data-tooltip="Nhân sự Cửa hàng" title="Nhân sự Cửa hàng">
                <i class="bi bi-people"></i> <span class="admin-nav-label">Nhân sự Cửa hàng</span>
            </a>
            <a href="${ctx}/manager/audit-logs"
               class="admin-nav-link ${navPath.contains('/audit') ? 'active' : ''}"
               data-tooltip="Nhật ký Hệ thống" title="Nhật ký Hệ thống">
                <i class="bi bi-journal-text"></i> <span class="admin-nav-label">Nhật ký Hệ thống</span>
            </a>
        </c:if>

        <div class="admin-rail-divider d-none d-lg-block"></div>
        <div class="admin-sidebar-group">Cổng Web Khách</div>
        <a href="${ctx}/trang-chu" class="admin-nav-link"
           data-tooltip="Xem Trang chủ Khách" title="Xem Trang chủ Khách">
            <i class="bi bi-globe"></i> <span class="admin-nav-label">Xem Trang chủ Khách</span>
        </a>
    </div>
</aside>
