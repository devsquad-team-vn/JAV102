<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%-- @author Kiệt (Nhóm PolyCoffee - JAV102) --%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/views/layout/header_portal.jsp"/>

<div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
    <div>
        <h3 class="fw-bold text-espresso mb-0 font-display"><i class="bi bi-cup-hot-fill text-caramel me-2"></i>Sản Phẩm &amp; Thực Đơn PolyCoffee</h3>
        <div class="small text-muted">Khám phá hương vị cà phê rang xay, trà trái cây &amp; tra cứu giá theo từng Size S / M / L</div>
    </div>
    <a href="${ctx}/trang-chu" class="btn btn-sm btn-outline-coffee rounded-pill px-3">
        &larr; Trang chủ
    </a>
</div>

<!-- Bộ lọc danh mục nhanh trên Mobile (< lg) -->
<div class="d-lg-none portal-mobile-cats mb-3">
    <a href="${ctx}/san-pham?filter=${filter}&sort=${sort}<c:if test='${not empty keyword}'>&amp;keyword=${keyword}</c:if>"
       class="btn btn-sm rounded-pill text-nowrap ${categoryId == 0 ? 'btn-coffee' : 'btn-outline-coffee'}">
        Tất cả (${totalAvailableCount})
    </a>
    <c:forEach items="${categories}" var="cat">
        <a href="${ctx}/san-pham?categoryId=${cat.idDanhMuc}&filter=${filter}&sort=${sort}<c:if test='${not empty keyword}'>&amp;keyword=${keyword}</c:if>"
           class="btn btn-sm rounded-pill text-nowrap ${categoryId == cat.idDanhMuc ? 'btn-coffee' : 'btn-outline-coffee'}">
            <c:out value="${cat.tenDanhMuc}"/>
        </a>
    </c:forEach>
</div>

<div class="row g-4 align-items-start">
    <!-- CỘT TRÁI: SIDEBAR DANH MỤC (Desktop >= lg) -->
    <aside class="col-lg-3 d-none d-lg-block">
        <div class="card-poly p-3 portal-sidebar-filter">
            <h6 class="fw-bold text-espresso mb-3 px-2 font-display"><i class="bi bi-tags me-2 text-caramel"></i>Danh mục Đồ uống</h6>
            <div class="d-flex flex-column gap-1">
                <a href="${ctx}/san-pham?filter=${filter}&sort=${sort}<c:if test='${not empty keyword}'>&amp;keyword=${keyword}</c:if>"
                   class="portal-filter-link ${categoryId == 0 ? 'active' : ''}">
                    <span>Tất cả sản phẩm</span>
                    <span class="badge rounded-pill ${categoryId == 0 ? 'bg-light text-dark' : 'bg-mint-soft text-espresso'} pc-num">${totalAvailableCount}</span>
                </a>
                <c:forEach items="${categories}" var="cat">
                    <a href="${ctx}/san-pham?categoryId=${cat.idDanhMuc}&filter=${filter}&sort=${sort}<c:if test='${not empty keyword}'>&amp;keyword=${keyword}</c:if>"
                       class="portal-filter-link ${categoryId == cat.idDanhMuc ? 'active' : ''}">
                        <span class="text-truncate"><c:out value="${cat.tenDanhMuc}"/></span>
                        <i class="bi bi-chevron-right small opacity-50"></i>
                    </a>
                </c:forEach>
            </div>

            <hr class="my-3 opacity-10">
            <div class="p-3 rounded-4 bg-mint-soft border border-success-subtle small">
                <div class="fw-bold text-espresso mb-1"><i class="bi bi-cup-straw me-1 text-caramel"></i>Tùy biến linh hoạt</div>
                <div class="text-muted" style="font-size:0.78rem;">Bấm vào từng sản phẩm để xem bảng giá Size S / M / L, mức Đường / Đá và Topping đi kèm.</div>
            </div>
        </div>
    </aside>

    <!-- CỘT PHẢI: TÌM KIẾM, SẮP XẾP & LƯỚI SẢN PHẨM -->
    <div class="col-lg-9">
        <div class="card-poly p-3 mb-4">
            <form method="get" action="${ctx}/san-pham" class="row g-2 align-items-center">
                <input type="hidden" name="categoryId" value="${categoryId}">
                <input type="hidden" name="filter" value="${filter}">
                <div class="col-md-5">
                    <div class="input-group">
                        <span class="input-group-text bg-white border-end-0"><i class="bi bi-search text-muted"></i></span>
                        <input type="text" class="form-control border-start-0" name="keyword"
                               placeholder="Tìm theo tên hoặc mã món..." value="<c:out value='${keyword}'/>">
                    </div>
                </div>
                <div class="col-md-4 d-flex gap-1 flex-wrap">
                    <a href="${ctx}/san-pham?categoryId=${categoryId}&filter=all&sort=${sort}<c:if test='${not empty keyword}'>&amp;keyword=${keyword}</c:if>"
                       class="btn btn-sm rounded-pill ${filter eq 'all' ? 'btn-coffee' : 'btn-outline-coffee'}">Tất cả</a>
                    <a href="${ctx}/san-pham?categoryId=${categoryId}&filter=hot&sort=${sort}<c:if test='${not empty keyword}'>&amp;keyword=${keyword}</c:if>"
                       class="btn btn-sm rounded-pill ${filter eq 'hot' ? 'btn-coffee' : 'btn-outline-coffee'}">Bán chạy</a>
                    <a href="${ctx}/san-pham?categoryId=${categoryId}&filter=new&sort=${sort}<c:if test='${not empty keyword}'>&amp;keyword=${keyword}</c:if>"
                       class="btn btn-sm rounded-pill ${filter eq 'new' ? 'btn-coffee' : 'btn-outline-coffee'}">Món mới</a>
                </div>
                <div class="col-md-3 d-flex gap-2">
                    <select class="form-select form-select-sm" name="sort" onchange="this.form.submit()">
                        <option value="default" ${sort eq 'default' ? 'selected' : ''}>Mặc định</option>
                        <option value="price_asc" ${sort eq 'price_asc' ? 'selected' : ''}>Giá tăng dần</option>
                        <option value="price_desc" ${sort eq 'price_desc' ? 'selected' : ''}>Giá giảm dần</option>
                    </select>
                    <button type="submit" class="btn btn-sm btn-caramel px-3 fw-bold">Lọc</button>
                </div>
            </form>
        </div>

        <div class="d-flex justify-content-between align-items-center mb-3 small text-muted">
            <span>Hiển thị <strong class="text-espresso pc-num">${drinks.size()}</strong> / <strong class="text-espresso pc-num">${totalItems}</strong> sản phẩm (Trang ${currentPage}/${totalPages})</span>
            <c:if test="${not empty keyword or categoryId > 0 or filter ne 'all' or sort ne 'default'}">
                <a href="${ctx}/san-pham" class="text-caramel fw-semibold text-decoration-none"><i class="bi bi-arrow-clockwise me-1"></i>Xóa bộ lọc</a>
            </c:if>
        </div>

        <div class="row g-3">
            <c:forEach items="${drinks}" var="sp">
                <c:set var="sizes" value="${sizeMap[sp.idSanPham]}"/>
                <div class="col-12 col-sm-6 col-xl-4">
                    <div class="portal-drink-card">
                        <a href="${ctx}/san-pham/chi-tiet?id=${sp.idSanPham}" class="portal-drink-thumb text-decoration-none">
                            <c:choose>
                                <c:when test="${not empty sp.hinhAnh and sp.hinhAnh.startsWith('http')}">
                                    <img src="${sp.hinhAnh}" alt="<c:out value='${sp.tenSanPham}'/>" onerror="this.src='${ctx}/assets/img/drink-default.jpg'">
                                </c:when>
                                <c:when test="${not empty sp.hinhAnh and sp.hinhAnh.startsWith('/')}">
                                    <img src="${ctx}${sp.hinhAnh}" alt="<c:out value='${sp.tenSanPham}'/>" onerror="this.src='${ctx}/assets/img/drink-default.jpg'">
                                </c:when>
                                <c:otherwise>
                                    <img src="${ctx}/assets/img/drink-default.jpg" alt="<c:out value='${sp.tenSanPham}'/>">
                                </c:otherwise>
                            </c:choose>
                            <c:if test="${sp.laMonBanChay}">
                                <span class="badge-bestseller"><i class="bi bi-fire me-1"></i>Bán chạy</span>
                            </c:if>
                            <c:if test="${not sp.laMonBanChay and sp.laMonMoi}">
                                <span class="badge-bestseller" style="color:#A7F3D0;"><i class="bi bi-stars me-1"></i>Món mới</span>
                            </c:if>
                        </a>
                        <div class="p-3 d-flex flex-column justify-content-between flex-grow-1">
                            <div>
                                <div class="d-flex justify-content-between align-items-start gap-2 mb-1">
                                    <a href="${ctx}/san-pham/chi-tiet?id=${sp.idSanPham}" class="text-decoration-none min-w-0">
                                        <h6 class="fw-bold text-espresso mb-0"><c:out value="${sp.tenSanPham}"/></h6>
                                    </a>
                                    <span class="badge bg-mint-soft text-espresso border border-success-subtle flex-shrink-0" style="font-size:0.68rem;">
                                        <c:out value="${catNameMap[sp.idDanhMuc]}"/>
                                    </span>
                                </div>
                                <p class="small text-muted mb-2" style="font-size:0.81rem;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden;">
                                    <c:out value="${sp.moTa}"/>
                                </p>
                                <div class="d-flex flex-wrap gap-1 mb-3">
                                    <c:forEach items="${sizes}" var="kc">
                                        <span class="badge bg-cream text-espresso border pc-num" style="font-size:0.69rem;">
                                            ${kc.tenKichCo}: <fmt:formatNumber value="${kc.giaBan / 1000}" maxFractionDigits="0"/>K
                                        </span>
                                    </c:forEach>
                                </div>
                            </div>
                            <div>
                                <div class="d-flex justify-content-between align-items-center pb-2 mb-2 border-bottom">
                                    <span class="small text-muted">Giá từ</span>
                                    <span class="portal-drink-price pc-num">
                                        <c:choose>
                                            <c:when test="${minPriceMap[sp.idSanPham] > 0}"><fmt:formatNumber value="${minPriceMap[sp.idSanPham]}" type="number"/>đ</c:when>
                                            <c:otherwise>Liên hệ</c:otherwise>
                                        </c:choose>
                                    </span>
                                </div>
                                <a href="${ctx}/san-pham/chi-tiet?id=${sp.idSanPham}" class="btn btn-sm btn-coffee rounded-pill w-100 fw-bold">
                                    <i class="bi bi-eye me-1"></i>Xem chi tiết &amp; Size &rarr;
                                </a>
                            </div>
                        </div>
                    </div>
                </div>
            </c:forEach>
            <c:if test="${empty drinks}">
                <div class="col-12">
                    <div class="card-poly p-5 text-center text-muted">
                        <i class="bi bi-cup-hot fs-1 opacity-50 d-block mb-2"></i>
                        Không tìm thấy sản phẩm nào khớp với bộ lọc hiện tại.
                    </div>
                </div>
            </c:if>
        </div>

        <c:if test="${totalPages > 1}">
            <nav class="mt-4">
                <ul class="pagination pagination-sm justify-content-center mb-0">
                    <c:forEach begin="1" end="${totalPages}" var="p">
                        <c:url var="pageUrl" value="/san-pham">
                            <c:param name="page" value="${p}"/>
                            <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
                            <c:if test="${categoryId > 0}"><c:param name="categoryId" value="${categoryId}"/></c:if>
                            <c:if test="${not empty filter}"><c:param name="filter" value="${filter}"/></c:if>
                            <c:if test="${not empty sort}"><c:param name="sort" value="${sort}"/></c:if>
                        </c:url>
                        <li class="page-item ${p == currentPage ? 'active' : ''}">
                            <a class="page-link" href="${pageUrl}">${p}</a>
                        </li>
                    </c:forEach>
                </ul>
            </nav>
        </c:if>
    </div>
</div>

<jsp:include page="/views/layout/footer_portal.jsp"/>
