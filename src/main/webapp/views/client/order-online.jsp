<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%-- @author Nam (Nhóm PolyCoffee - JAV102) --%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/views/layout/header_portal.jsp"/>

<!-- Alerts -->
<c:choose>
    <c:when test="${param.msg eq 'added'}">
        <div class="alert alert-success alert-dismissible fade show py-2 small d-flex justify-content-between align-items-center mb-3">
            <span><i class="bi bi-check-circle-fill me-1"></i>Đã thêm vào giỏ hàng (các món giống cấu hình đã được tự động gộp số lượng)!</span>
            <a href="${ctx}/khach-hang/gio-hang" class="btn btn-sm btn-success fw-bold ms-3">Xem Giỏ hàng &amp; Thanh toán &rarr;</a>
        </div>
    </c:when>
    <c:when test="${param.msg eq 'empty'}">
        <div class="alert alert-warning alert-dismissible fade show py-2 small mb-3">Giỏ hàng đang trống. Hãy chọn ít nhất 1 món!</div>
    </c:when>
</c:choose>

<!-- 2-Column Catalog Layout (inspired by hetcuu danh_sach_san_pham.jsp) -->
<div class="row g-4 align-items-start">
    <!-- Left Sticky Filter Sidebar -->
    <aside class="col-12 col-lg-3 d-none d-lg-block">
        <div class="portal-sidebar-filter card-poly p-3">
            <h6 class="fw-bold text-espresso small text-uppercase mb-2" style="letter-spacing:0.06em;">
                <i class="bi bi-search text-caramel me-1"></i>Tìm kiếm đồ uống
            </h6>
            <form action="${ctx}/khach-hang/menu" method="get" class="mb-4">
                <c:if test="${categoryId > 0}"><input type="hidden" name="categoryId" value="${categoryId}"></c:if>
                <c:if test="${not empty currentFilter}"><input type="hidden" name="filter" value="${currentFilter}"></c:if>
                <c:if test="${not empty currentSort}"><input type="hidden" name="sort" value="${currentSort}"></c:if>
                <div class="input-group input-group-sm">
                    <input type="text" name="keyword" value="<c:out value='${keyword}'/>" class="form-control" placeholder="Tìm tên món...">
                    <button type="submit" class="btn btn-coffee px-3" aria-label="Tìm kiếm"><i class="bi bi-search"></i></button>
                </div>
            </form>

            <h6 class="fw-bold text-espresso small text-uppercase mb-2" style="letter-spacing:0.06em;">
                <i class="bi bi-grid-fill text-caramel me-1"></i>Danh mục
            </h6>
            <div class="d-flex flex-column gap-1 mb-4">
                <a href="${ctx}/khach-hang/menu${not empty currentSort ? '?sort='.concat(currentSort) : ''}"
                   class="portal-filter-link ${categoryId == 0 and empty currentFilter ? 'active' : ''}">
                    <span>Tất cả đồ uống</span>
                    <i class="bi bi-chevron-right small opacity-50"></i>
                </a>
                <c:forEach items="${categories}" var="cat">
                    <a href="${ctx}/khach-hang/menu?categoryId=${cat.idDanhMuc}${not empty currentSort ? '&sort='.concat(currentSort) : ''}"
                       class="portal-filter-link ${categoryId == cat.idDanhMuc ? 'active' : ''}">
                        <span><c:out value="${cat.tenDanhMuc}"/></span>
                        <i class="bi bi-chevron-right small opacity-50 flex-shrink-0"></i>
                    </a>
                </c:forEach>
            </div>

            <h6 class="fw-bold text-espresso small text-uppercase mb-2" style="letter-spacing:0.06em;">
                <i class="bi bi-stars text-caramel me-1"></i>Gợi ý nổi bật
            </h6>
            <div class="d-flex flex-column gap-1">
                <a href="${ctx}/khach-hang/menu?filter=hot${not empty currentSort ? '&sort='.concat(currentSort) : ''}"
                   class="portal-filter-link ${currentFilter eq 'hot' ? 'active' : ''}">
                    <span><i class="bi bi-fire text-danger me-1"></i>Món bán chạy</span>
                </a>
                <a href="${ctx}/khach-hang/menu?filter=new${not empty currentSort ? '&sort='.concat(currentSort) : ''}"
                   class="portal-filter-link ${currentFilter eq 'new' ? 'active' : ''}">
                    <span><i class="bi bi-stars text-success me-1"></i>Món mới ra mắt</span>
                </a>
            </div>
        </div>
    </aside>

    <!-- Right Product Grid -->
    <div class="col-12 col-lg-9">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
            <div>
                <h3 class="fw-bold text-espresso mb-0 font-display">Thực Đơn Click &amp; Collect</h3>
                <div class="small text-muted">
                    Hiển thị <strong class="text-caramel pc-num">${displayFrom}–${displayTo}</strong> trong <strong class="text-espresso pc-num">${totalItems}</strong> món
                    (Trang <span class="pc-num">${currentPage}/${totalPages}</span>)
                </div>
            </div>

            <!-- Sort Dropdown (5 options) -->
            <div class="dropdown">
                <button class="btn btn-sm btn-outline-coffee rounded-pill px-3 dropdown-toggle" type="button" data-bs-toggle="dropdown">
                    <c:choose>
                        <c:when test="${currentSort eq 'best_seller'}"><i class="bi bi-fire me-1 text-danger"></i>Bán chạy nhất</c:when>
                        <c:when test="${currentSort eq 'newest'}"><i class="bi bi-stars me-1 text-success"></i>Món mới nhất</c:when>
                        <c:when test="${currentSort eq 'price_asc'}"><i class="bi bi-sort-numeric-down me-1"></i>Giá: Thấp đến Cao</c:when>
                        <c:when test="${currentSort eq 'price_desc'}"><i class="bi bi-sort-numeric-up-alt me-1"></i>Giá: Cao đến Thấp</c:when>
                        <c:otherwise><i class="bi bi-funnel me-1"></i>Sắp xếp: Mặc định</c:otherwise>
                    </c:choose>
                </button>
                <ul class="dropdown-menu dropdown-menu-end shadow border-0 rounded-4 py-2">
                    <li>
                        <c:url var="sortDefaultUrl" value="/khach-hang/menu">
                            <c:if test="${categoryId > 0}"><c:param name="categoryId" value="${categoryId}"/></c:if>
                            <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
                            <c:if test="${not empty currentFilter}"><c:param name="filter" value="${currentFilter}"/></c:if>
                        </c:url>
                        <a class="dropdown-item small fw-semibold py-2 ${empty currentSort ? 'active' : ''}" href="${sortDefaultUrl}">Mặc định</a>
                    </li>
                    <li>
                        <c:url var="sortBestUrl" value="/khach-hang/menu">
                            <c:param name="sort" value="best_seller"/>
                            <c:if test="${categoryId > 0}"><c:param name="categoryId" value="${categoryId}"/></c:if>
                            <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
                            <c:if test="${not empty currentFilter}"><c:param name="filter" value="${currentFilter}"/></c:if>
                        </c:url>
                        <a class="dropdown-item small fw-semibold py-2 ${currentSort eq 'best_seller' ? 'active' : ''}" href="${sortBestUrl}">
                            <i class="bi bi-fire text-danger me-1"></i>Bán chạy nhất
                        </a>
                    </li>
                    <li>
                        <c:url var="sortNewUrl" value="/khach-hang/menu">
                            <c:param name="sort" value="newest"/>
                            <c:if test="${categoryId > 0}"><c:param name="categoryId" value="${categoryId}"/></c:if>
                            <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
                            <c:if test="${not empty currentFilter}"><c:param name="filter" value="${currentFilter}"/></c:if>
                        </c:url>
                        <a class="dropdown-item small fw-semibold py-2 ${currentSort eq 'newest' ? 'active' : ''}" href="${sortNewUrl}">
                            <i class="bi bi-stars text-success me-1"></i>Món mới nhất
                        </a>
                    </li>
                    <li>
                        <c:url var="sortAscUrl" value="/khach-hang/menu">
                            <c:param name="sort" value="price_asc"/>
                            <c:if test="${categoryId > 0}"><c:param name="categoryId" value="${categoryId}"/></c:if>
                            <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
                            <c:if test="${not empty currentFilter}"><c:param name="filter" value="${currentFilter}"/></c:if>
                        </c:url>
                        <a class="dropdown-item small fw-semibold py-2 ${currentSort eq 'price_asc' ? 'active' : ''}" href="${sortAscUrl}">
                            <i class="bi bi-sort-numeric-down text-caramel me-1"></i>Giá: Thấp đến Cao
                        </a>
                    </li>
                    <li>
                        <c:url var="sortDescUrl" value="/khach-hang/menu">
                            <c:param name="sort" value="price_desc"/>
                            <c:if test="${categoryId > 0}"><c:param name="categoryId" value="${categoryId}"/></c:if>
                            <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
                            <c:if test="${not empty currentFilter}"><c:param name="filter" value="${currentFilter}"/></c:if>
                        </c:url>
                        <a class="dropdown-item small fw-semibold py-2 ${currentSort eq 'price_desc' ? 'active' : ''}" href="${sortDescUrl}">
                            <i class="bi bi-sort-numeric-up-alt text-caramel me-1"></i>Giá: Cao đến Thấp
                        </a>
                    </li>
                </ul>
            </div>
        </div>

        <!-- Active Filter Chips -->
        <c:if test="${categoryId > 0 or not empty keyword or not empty currentFilter or not empty currentSort}">
            <div class="d-flex flex-wrap align-items-center gap-2 mb-3">
                <span class="small text-muted">Đang lọc:</span>
                <c:if test="${not empty selectedCategoryName}">
                    <span class="badge bg-mint-soft text-espresso border border-success-subtle rounded-pill px-3 py-1">
                        Danh mục: <c:out value="${selectedCategoryName}"/>
                    </span>
                </c:if>
                <c:if test="${currentFilter eq 'hot'}">
                    <span class="badge bg-warning-subtle text-dark border rounded-pill px-3 py-1">Món bán chạy</span>
                </c:if>
                <c:if test="${currentFilter eq 'new'}">
                    <span class="badge bg-success-subtle text-success border rounded-pill px-3 py-1">Món mới ra mắt</span>
                </c:if>
                <c:if test="${not empty keyword}">
                    <span class="badge bg-cream text-espresso border rounded-pill px-3 py-1">Từ khóa: &ldquo;<c:out value="${keyword}"/>&rdquo;</span>
                </c:if>
                <c:if test="${not empty currentSort}">
                    <span class="badge bg-cream text-espresso border rounded-pill px-3 py-1">
                        Sắp xếp: ${currentSort eq 'price_asc' ? 'Giá tăng dần' : (currentSort eq 'price_desc' ? 'Giá giảm dần' : (currentSort eq 'newest' ? 'Mới nhất' : 'Bán chạy'))}
                    </span>
                </c:if>
                <a href="${ctx}/khach-hang/menu" class="btn btn-sm btn-link text-danger text-decoration-none p-0 ms-1 small fw-semibold">
                    <i class="bi bi-x-circle me-1"></i>Xóa bộ lọc
                </a>
            </div>
        </c:if>

        <!-- Mobile Search + Swipe Category Pills -->
        <div class="d-lg-none mb-3">
            <form action="${ctx}/khach-hang/menu" method="get" class="input-group input-group-sm mb-2">
                <c:if test="${categoryId > 0}"><input type="hidden" name="categoryId" value="${categoryId}"></c:if>
                <c:if test="${not empty currentFilter}"><input type="hidden" name="filter" value="<c:out value='${currentFilter}'/>"></c:if>
                <c:if test="${not empty currentSort}"><input type="hidden" name="sort" value="<c:out value='${currentSort}'/>"></c:if>
                <input type="text" name="keyword" value="<c:out value='${keyword}'/>" class="form-control" placeholder="Tìm món...">
                <button type="submit" class="btn btn-coffee px-3"><i class="bi bi-search"></i></button>
            </form>
            <div class="portal-mobile-cats">
                <c:url var="mobAllUrl" value="/khach-hang/menu">
                    <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
                    <c:if test="${not empty currentFilter}"><c:param name="filter" value="${currentFilter}"/></c:if>
                    <c:if test="${not empty currentSort}"><c:param name="sort" value="${currentSort}"/></c:if>
                </c:url>
                <a href="${mobAllUrl}" class="btn btn-sm rounded-pill text-nowrap ${categoryId == 0 ? 'btn-coffee' : 'btn-outline-coffee'}">Tất cả</a>
                <c:forEach items="${categories}" var="cat">
                    <c:url var="mobCatUrl" value="/khach-hang/menu">
                        <c:param name="categoryId" value="${cat.idDanhMuc}"/>
                        <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
                        <c:if test="${not empty currentFilter}"><c:param name="filter" value="${currentFilter}"/></c:if>
                        <c:if test="${not empty currentSort}"><c:param name="sort" value="${currentSort}"/></c:if>
                    </c:url>
                    <a href="${mobCatUrl}"
                       class="btn btn-sm rounded-pill text-nowrap ${categoryId == cat.idDanhMuc ? 'btn-coffee' : 'btn-outline-coffee'}">
                        <c:out value="${cat.tenDanhMuc}"/>
                    </a>
                </c:forEach>
            </div>
        </div>

        <!-- Symmetrical 3-Column Product Grid (9 items/page) -->
        <div class="row row-cols-1 row-cols-sm-2 row-cols-lg-3 g-3 mb-4">
            <c:forEach items="${menuDrinks}" var="sp">
                <c:set var="sizes" value="${sizeMap[sp.idSanPham]}"/>
                <c:if test="${not empty sizes}">
                    <c:set var="resolvedImg" value="${ctx}/assets/img/no-image.svg"/>
                    <c:if test="${not empty sp.hinhAnh and sp.hinhAnh.startsWith('http')}"><c:set var="resolvedImg" value="${sp.hinhAnh}"/></c:if>
                    <c:if test="${not empty sp.hinhAnh and sp.hinhAnh.startsWith('/')}"><c:set var="resolvedImg" value="${ctx}${sp.hinhAnh}"/></c:if>
                    <div class="col">
                        <div class="portal-drink-card">
                            <a href="${ctx}/khach-hang/san-pham?id=${sp.idSanPham}" class="portal-drink-thumb text-decoration-none">
                                <img src="${resolvedImg}" alt="<c:out value='${sp.tenSanPham}'/>"
                                     onerror="this.src='${ctx}/assets/img/no-image.svg'">
                                <c:if test="${sp.laMonBanChay or sp.laMonMoi}">
                                    <div class="portal-drink-badges">
                                        <c:if test="${sp.laMonBanChay}">
                                            <span class="badge-bestseller"><i class="bi bi-fire me-1 text-warning"></i>Bán chạy</span>
                                        </c:if>
                                        <c:if test="${sp.laMonMoi}">
                                            <span class="badge-bestseller badge-new"><i class="bi bi-stars me-1"></i>Món mới</span>
                                        </c:if>
                                    </div>
                                </c:if>
                            </a>
                            <div class="p-3 d-flex flex-column justify-content-between flex-grow-1">
                                <div>
                                    <c:set var="rt" value="${ratingSummaryMap[sp.idSanPham]}"/>
                                    <div class="d-flex justify-content-between align-items-start gap-2 mb-1">
                                        <a href="${ctx}/khach-hang/san-pham?id=${sp.idSanPham}" class="text-decoration-none">
                                            <h6 class="fw-bold text-espresso mb-0"><c:out value="${sp.tenSanPham}"/></h6>
                                        </a>
                                        <span class="badge bg-cream text-muted border flex-shrink-0" style="font-size:0.68rem;">${sizes.size()} Size</span>
                                    </div>
                                    <c:if test="${not empty rt}">
                                        <div class="mb-2">
                                            <a href="${ctx}/khach-hang/san-pham?id=${sp.idSanPham}#productReviews"
                                               class="d-inline-flex align-items-center gap-1 text-decoration-none bg-cream border rounded-pill px-2 py-0"
                                               style="font-size:0.74rem;line-height:1.5;">
                                                <i class="bi bi-star-fill text-warning"></i>
                                                <strong class="text-espresso pc-num">${rt.avgText}</strong>
                                                <span class="text-muted pc-num">(${rt.count} đánh giá)</span>
                                            </a>
                                        </div>
                                    </c:if>
                                    <p class="small text-muted mb-3" style="font-size:0.8rem;min-height:2.55em;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden;">
                                        <c:out value="${not empty sp.moTa ? sp.moTa : 'Pha chế tươi mới mỗi ngày tại PolyCoffee.'}"/>
                                    </p>
                                </div>
                                <div>
                                    <div class="d-flex justify-content-between align-items-center pb-2 mb-2 border-bottom">
                                        <span class="small text-muted">Giá từ</span>
                                        <span class="portal-drink-price"><fmt:formatNumber value="${sizes[0].giaBan}" type="number"/>đ</span>
                                    </div>
                                    <div class="d-flex gap-2 align-items-center">
                                        <button type="button" class="btn btn-sm btn-outline-coffee rounded-pill flex-fill"
                                                data-name="<c:out value='${sp.tenSanPham}'/>"
                                                data-thumb="${resolvedImg}"
                                                data-sugar="${sp.choPhepDuongDa}"
                                                data-topping="${sp.choPhepTopping}"
                                                onclick="openWebCustomize(this)">
                                            <i class="bi bi-sliders me-1"></i>Tùy biến
                                        </button>
                                        <form action="${ctx}/khach-hang/dat-mon" method="post" class="flex-fill m-0">
                                            <input type="hidden" name="action" value="add">
                                            <input type="hidden" name="buyNow" value="1">
                                            <input type="hidden" name="idKichCoSp" value="${sizes[0].idKichCoSp}">
                                            <input type="hidden" name="soLuong" value="1">
                                            <input type="hidden" name="mucDuong" value="${sp.choPhepDuongDa ? '100%' : 'Không áp dụng'}">
                                            <input type="hidden" name="mucDa" value="${sp.choPhepDuongDa ? '100%' : 'Không áp dụng'}">
                                            <button type="submit" class="btn btn-sm btn-caramel rounded-pill w-100 fw-bold">
                                                <i class="bi bi-lightning-fill me-1"></i>Mua ngay
                                            </button>
                                        </form>
                                        <div class="d-none size-options">
                                            <c:forEach items="${sizes}" var="kc">
                                                <input type="hidden" class="size-opt"
                                                       data-size-id="${kc.idKichCoSp}"
                                                       data-size-name="<c:out value='${kc.tenKichCo}'/>"
                                                       data-price="${kc.giaBan}">
                                            </c:forEach>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </c:if>
            </c:forEach>
            <c:if test="${empty menuDrinks}">
                <div class="col-12 w-100">
                    <div class="card-poly p-5 text-center text-muted">
                        <i class="bi bi-cup-straw fs-1 d-block mb-2 opacity-50"></i>
                        Không tìm thấy đồ uống nào phù hợp với bộ lọc.
                        <div class="mt-2"><a href="${ctx}/khach-hang/menu" class="btn btn-sm btn-outline-coffee rounded-pill">Xem tất cả món</a></div>
                    </div>
                </div>
            </c:if>
        </div>

        <!-- Pagination -->
        <c:if test="${totalPages > 1}">
            <nav aria-label="Phân trang thực đơn" class="mb-4">
                <ul class="pagination justify-content-center mb-0">
                    <c:url var="prevUrl" value="/khach-hang/menu">
                        <c:param name="page" value="${currentPage > 1 ? currentPage - 1 : 1}"/>
                        <c:if test="${categoryId > 0}"><c:param name="categoryId" value="${categoryId}"/></c:if>
                        <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
                        <c:if test="${not empty currentFilter}"><c:param name="filter" value="${currentFilter}"/></c:if>
                        <c:if test="${not empty currentSort}"><c:param name="sort" value="${currentSort}"/></c:if>
                    </c:url>
                    <li class="page-item ${currentPage <= 1 ? 'disabled' : ''}">
                        <a class="page-link" href="${prevUrl}"><i class="bi bi-chevron-left"></i><span>Trước</span></a>
                    </li>
                    <c:forEach begin="1" end="${totalPages}" var="p">
                        <c:url var="pageUrl" value="/khach-hang/menu">
                            <c:param name="page" value="${p}"/>
                            <c:if test="${categoryId > 0}"><c:param name="categoryId" value="${categoryId}"/></c:if>
                            <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
                            <c:if test="${not empty currentFilter}"><c:param name="filter" value="${currentFilter}"/></c:if>
                            <c:if test="${not empty currentSort}"><c:param name="sort" value="${currentSort}"/></c:if>
                        </c:url>
                        <li class="page-item ${p == currentPage ? 'active' : ''}">
                            <a class="page-link" href="${pageUrl}">${p}</a>
                        </li>
                    </c:forEach>
                    <c:url var="nextUrl" value="/khach-hang/menu">
                        <c:param name="page" value="${currentPage < totalPages ? currentPage + 1 : totalPages}"/>
                        <c:if test="${categoryId > 0}"><c:param name="categoryId" value="${categoryId}"/></c:if>
                        <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
                        <c:if test="${not empty currentFilter}"><c:param name="filter" value="${currentFilter}"/></c:if>
                        <c:if test="${not empty currentSort}"><c:param name="sort" value="${currentSort}"/></c:if>
                    </c:url>
                    <li class="page-item ${currentPage >= totalPages ? 'disabled' : ''}">
                        <a class="page-link" href="${nextUrl}"><span>Sau</span><i class="bi bi-chevron-right"></i></a>
                    </li>
                </ul>
            </nav>
        </c:if>
    </div>
</div>

<!-- Floating Bottom Bar: Cart & Active Order Shortcut -->
<c:if test="${sessionScope.cartTotalItems > 0 or not empty sessionScope.lastWebOrder}">
<div class="position-sticky bottom-0 pb-2 pb-md-3 mt-4" style="z-index:1020;">
    <div class="card-poly px-3 py-2 py-md-3 shadow-lg d-flex flex-wrap justify-content-between align-items-center gap-2"
         style="background:rgba(23,19,17,0.96);color:#fff;border-color:rgba(200,90,38,0.4);">
        <div class="d-flex align-items-center gap-2 gap-md-3">
            <span class="rounded-circle bg-warning text-dark d-inline-flex align-items-center justify-content-center fw-bold pc-num"
                  style="width:34px;height:34px;">
                ${not empty sessionScope.cartTotalItems ? sessionScope.cartTotalItems : 0}
            </span>
            <div>
                <div class="fw-bold small">Giỏ hàng: <span class="text-warning fs-6 pc-num"><fmt:formatNumber value="${cartSubtotal}" type="number"/>đ</span></div>
                <div class="small opacity-75 d-none d-md-block">Các ly giống cấu hình đã được tự động gộp nhóm</div>
            </div>
        </div>
        <div class="d-flex flex-wrap gap-2">
            <c:if test="${not empty sessionScope.lastWebOrder}">
                <a href="${ctx}/khach-hang/don-hang?id=${sessionScope.lastWebOrder.idDonHang}"
                   class="btn btn-sm btn-outline-light rounded-pill px-2 px-md-3">
                    <i class="bi bi-box-seam me-1"></i>Đơn #${sessionScope.lastWebOrder.maDonHang}
                </a>
            </c:if>
            <c:if test="${sessionScope.cartTotalItems > 0}">
                <a href="${ctx}/khach-hang/gio-hang" class="btn btn-sm btn-caramel rounded-pill px-3 px-md-4 fw-bold">
                    Giỏ hàng &amp; Thanh toán &rarr;
                </a>
            </c:if>
        </div>
    </div>
</div>
</c:if>

<!-- Upgraded Quick Customize Modal (Thumbnail + 1-Tap Sugar/Ice Chips + Equal-Height Topping Cards) -->
<div class="modal fade" id="webCustomizeModal" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered modal-lg pos-customize-dialog">
        <div class="modal-content border-0 shadow-lg rounded-4 overflow-hidden">
            <form action="${ctx}/khach-hang/dat-mon" method="post">
                <input type="hidden" name="action" value="add">
                <input type="hidden" name="returnTo" value="menu">
                <input type="hidden" name="buyNow" id="webModalBuyNowInput" value="0">
                <div class="modal-header bg-cream border-bottom align-items-center gap-3 py-3 px-4">
                    <img id="webCustThumb" src="${ctx}/assets/img/no-image.svg" alt=""
                         class="rounded-3 object-fit-cover border flex-shrink-0" style="width:60px;height:60px;">
                    <div class="flex-grow-1 min-w-0">
                        <h5 class="modal-title fw-bold text-espresso text-truncate mb-0" id="webCustTitle">Tùy biến thức uống</h5>
                        <div class="small text-muted">Chọn kích cỡ, độ ngọt đá và topping theo gu của bạn</div>
                    </div>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button>
                </div>
                <div class="modal-body p-3 p-sm-4">
                    <div class="mb-3">
                        <label class="form-label fw-bold text-espresso mb-2">1. Kích cỡ (Size)</label>
                        <div id="webSizeGroup" class="d-flex flex-wrap gap-2"></div>
                    </div>

                    <div id="webSugarIceBox" class="mb-3">
                        <div class="mb-3">
                            <label class="form-label fw-bold text-espresso mb-2">2. Mức Đường</label>
                            <div class="option-pill-group">
                                <c:forTokens items="100%,70%,50%,30%,0%" delims="," var="sg" varStatus="st">
                                    <input type="radio" class="btn-check web-sugar-rad" name="mucDuong" id="webSg_${st.index}" value="${sg}" ${st.first ? 'checked' : ''}>
                                    <label class="btn" for="webSg_${st.index}">${sg}</label>
                                </c:forTokens>
                            </div>
                        </div>
                        <div>
                            <label class="form-label fw-bold text-espresso mb-2">3. Mức Đá</label>
                            <div class="option-pill-group">
                                <c:forTokens items="100%,70%,50%,0%,Đá riêng" delims="," var="ic" varStatus="st">
                                    <input type="radio" class="btn-check web-ice-rad" name="mucDa" id="webIc_${st.index}" value="${ic}" ${st.first ? 'checked' : ''}>
                                    <label class="btn" for="webIc_${st.index}">${ic}</label>
                                </c:forTokens>
                            </div>
                        </div>
                    </div>

                    <div id="webToppingBox" class="mb-3">
                        <label class="form-label fw-bold text-espresso mb-2">4. Topping thêm</label>
                        <div class="row g-2" style="max-height:280px;overflow-y:auto;padding-right:4px;">
                            <c:forEach items="${availableToppings}" var="tp">
                                <div class="col-12 col-sm-6">
                                    <label class="topping-tile">
                                        <span class="d-flex align-items-center gap-2 min-w-0">
                                            <input type="checkbox" name="toppingIds" value="${tp.idTopping}"
                                                   class="form-check-input m-0 flex-shrink-0 web-tp-cb" data-price="${tp.giaTopping}" onchange="recalcWebModal()">
                                            <span class="fw-semibold text-espresso"><c:out value="${tp.tenTopping}"/></span>
                                        </span>
                                        <span class="fw-bold text-caramel text-nowrap pc-num">+<fmt:formatNumber value="${tp.giaTopping}" type="number"/>đ</span>
                                    </label>
                                </div>
                            </c:forEach>
                        </div>
                    </div>

                    <div class="row g-3 align-items-end pt-1">
                        <div class="col-5 col-sm-4">
                            <label class="form-label fw-bold text-espresso mb-2">Số lượng</label>
                            <div class="input-group">
                                <button type="button" class="btn btn-outline-secondary px-3 fw-bold fs-5" onclick="stepWebQty(-1)" aria-label="Giảm số lượng">-</button>
                                <input type="number" name="soLuong" id="webCustQty" value="1" min="1" max="99" class="form-control text-center fw-bold fs-6 pc-num" onchange="recalcWebModal()">
                                <button type="button" class="btn btn-outline-secondary px-3 fw-bold fs-5" onclick="stepWebQty(1)" aria-label="Tăng số lượng">+</button>
                            </div>
                        </div>
                        <div class="col-7 col-sm-8">
                            <label class="form-label fw-bold text-espresso mb-2">Ghi chú pha chế</label>
                            <input type="text" name="ghiChuPhaChe" id="webCustNote" class="form-control" placeholder="Ít sữa, không ống hút...">
                        </div>
                    </div>
                </div>
                <div class="modal-footer bg-cream justify-content-between">
                    <div>
                        <span class="small text-muted">Tạm tính:</span>
                        <div class="fs-5 fw-bold text-caramel pc-num" id="webCustTotal">0đ</div>
                    </div>
                    <div class="d-flex gap-2">
                        <button type="submit" class="btn btn-caramel rounded-pill fw-bold"
                                onclick="document.getElementById('webModalBuyNowInput').value='1'">Mua ngay</button>
                        <button type="submit" class="btn btn-coffee rounded-pill px-4 fw-bold"
                                onclick="document.getElementById('webModalBuyNowInput').value='0'">Thêm vào giỏ</button>
                    </div>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
function openWebCustomize(btn) {
    const parent = btn.parentElement;
    document.getElementById('webModalBuyNowInput').value = '0';
    document.getElementById('webCustTitle').textContent = btn.dataset.name || 'Tùy biến món';
    const thumbEl = document.getElementById('webCustThumb');
    if (thumbEl && btn.dataset.thumb) {
        thumbEl.src = btn.dataset.thumb;
        thumbEl.alt = btn.dataset.name || '';
    }
    const allowSugarIce = btn.dataset.sugar !== 'false';
    document.getElementById('webSugarIceBox').style.display = allowSugarIce ? '' : 'none';
    document.getElementById('webToppingBox').style.display = btn.dataset.topping === 'false' ? 'none' : '';
    document.querySelectorAll('.web-tp-cb').forEach(cb => cb.checked = false);
    const firstSg = document.querySelector('.web-sugar-rad');
    if (firstSg) firstSg.checked = true;
    const firstIc = document.querySelector('.web-ice-rad');
    if (firstIc) firstIc.checked = true;
    document.getElementById('webCustQty').value = 1;
    const noteEl = document.getElementById('webCustNote');
    if (noteEl) noteEl.value = '';

    const sizeBox = document.getElementById('webSizeGroup');
    sizeBox.innerHTML = '';
    parent.querySelectorAll('.size-opt').forEach(function (opt, idx) {
        const sid = opt.dataset.sizeId;
        const sname = opt.dataset.sizeName;
        const price = opt.dataset.price;
        const id = 'webSz_' + sid;
        const wrap = document.createElement('div');
        wrap.innerHTML =
            '<input type="radio" class="btn-check web-sz-rad" name="idKichCoSp" id="' + id + '" value="' + sid + '" data-price="' + price + '"' + (idx === 0 ? ' checked' : '') + ' onchange="recalcWebModal()">' +
            '<label class="btn btn-outline-coffee rounded-pill px-3" for="' + id + '">' + sname + ' • ' + PolyCoffee.formatVnd(price) + '</label>';
        sizeBox.appendChild(wrap);
    });
    recalcWebModal();
    new bootstrap.Modal(document.getElementById('webCustomizeModal')).show();
}

function stepWebQty(delta) {
    const el = document.getElementById('webCustQty');
    el.value = Math.max(1, (parseInt(el.value || '1', 10) || 1) + delta);
    recalcWebModal();
}

function recalcWebModal() {
    const sel = document.querySelector('.web-sz-rad:checked');
    const base = sel ? Number(sel.dataset.price || 0) : 0;
    let tp = 0;
    document.querySelectorAll('.web-tp-cb:checked').forEach(cb => tp += Number(cb.dataset.price || 0));
    const qty = Math.max(1, parseInt(document.getElementById('webCustQty').value || '1', 10) || 1);
    document.getElementById('webCustTotal').textContent = PolyCoffee.formatVnd((base + tp) * qty);
}
</script>

<jsp:include page="/views/layout/footer_portal.jsp"/>
