<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%-- @author Kiệt (Nhóm PolyCoffee - JAV102) --%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/views/layout/header_portal.jsp"/>

<c:if test="${not empty authError or param.error eq '403'}">
    <div class="alert alert-danger d-flex align-items-center gap-2 shadow-sm mb-4">
        <i class="bi bi-shield-lock-fill fs-5"></i>
        <span>
            <c:choose>
                <c:when test="${not empty authError}"><c:out value="${authError}"/></c:when>
                <c:otherwise>Bạn không có quyền Quản lý (403) để truy cập chức năng này!</c:otherwise>
            </c:choose>
        </span>
    </div>
</c:if>

<!-- BENTO EDITORIAL HERO + REAL ROASTERY PHOTOGRAPHY -->
<section class="row g-3 mb-5 align-items-stretch">
    <div class="col-lg-7">
        <div class="bento-hero-main v22-animate v22-d1">
            <div>
                <span class="badge bg-white bg-opacity-10 border border-white border-opacity-25 text-white fw-semibold px-3 py-2 rounded-pill mb-3">
                    <i class="bi bi-lightning-charge-fill me-1" style="color:#7CE7C6;"></i> PolyCoffee Roastery • Mở cửa 07:00 – 22:00
                </span>
                <h1 class="display-5 fw-bold mb-3 font-display">Hương Vị Cà Phê <em class="v22-italic">Rang Mộc</em> — Tinh Tuyển Mỗi Ngày</h1>
                <p class="opacity-75 mb-4" style="max-width:540px;font-size:0.98rem;">
                    Khám phá thực đơn Cà phê phin truyền thống, Trà trái cây &amp; Đá xay. Xem chi tiết Size S / M / L, tùy chọn Đường / Đá và Topping đi kèm theo đúng gu của bạn.
                </p>

                <!-- Search Pill -->
                <form action="${ctx}/san-pham" method="get" class="portal-hero-search mb-4">
                    <i class="bi bi-search text-muted"></i>
                    <input type="text" name="keyword" placeholder="Tìm đồ uống...">
                    <button type="submit" class="btn btn-caramel rounded-pill px-4 py-2 fw-bold text-nowrap">Tìm món</button>
                </form>
            </div>
            <div class="d-flex flex-wrap gap-2">
                <a href="${ctx}/san-pham" class="btn btn-caramel btn-lg rounded-pill px-4">
                    <i class="bi bi-cup-hot-fill me-1"></i> Trang Sản phẩm
                </a>
                <c:choose>
                    <c:when test="${isManager}">
                        <a href="${ctx}/manager/drinks" class="btn btn-outline-light btn-lg rounded-pill px-4">
                            <i class="bi bi-sliders me-1"></i> Quản lý Sản phẩm
                        </a>
                    </c:when>
                    <c:when test="${isLoggedIn}">
                        <a href="${ctx}/employee/shift" class="btn btn-outline-light btn-lg rounded-pill px-4">
                            <i class="bi bi-clock-history me-1"></i> Ca làm việc
                        </a>
                    </c:when>
                    <c:otherwise>
                        <a href="${ctx}/dang-nhap" class="btn btn-outline-light btn-lg rounded-pill px-4">
                            <i class="bi bi-shield-lock me-1"></i> Đăng nhập Nội bộ
                        </a>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>

    <div class="col-lg-5">
        <div class="bento-hero-photo v22-animate v22-d2">
            <img src="${ctx}/assets/img/hero-coffee.jpg" alt="Quầy pha chế cà phê đặc sản PolyCoffee"
                 onerror="this.src='${ctx}/assets/img/drink-default.jpg'">
            <div class="bento-hero-photo-scrim">
                <div class="hero-glass-panel">
                    <div class="d-flex flex-wrap justify-content-between align-items-center gap-1 mb-2">
                        <span class="badge bg-espresso border border-white border-opacity-25 fw-bold px-2.5 py-1" style="color:#7CE7C6;">ROASTERY BAR</span>
                        <span class="small fw-semibold text-white opacity-90 pc-num text-nowrap">
                            ${drinks.size()} thức uống • ${toppingsCount} topping
                        </span>
                    </div>
                    <div class="fw-bold font-display fs-5 mb-1">Thức uống Bán chạy &amp; Món mới</div>
                    <div class="small opacity-85 mb-2">Tra cứu bảng giá từng kích cỡ Size S / M / L và danh sách Topping tại quầy.</div>
                    <a href="${ctx}/san-pham?filter=hot" class="btn btn-sm btn-caramel rounded-pill fw-bold px-3">
                        Xem Món Bán Chạy &rarr;
                    </a>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- DANH MỤC ĐỒ UỐNG SHOWCASE -->
<c:if test="${not empty categories}">
<section class="mb-5">
    <div class="d-flex justify-content-between align-items-center mb-3">
        <div>
            <h4 class="fw-bold text-espresso mb-0 font-display">Danh mục Đồ uống</h4>
            <div class="small text-muted">Chọn nhóm thức uống yêu thích để lọc nhanh thực đơn</div>
        </div>
        <a href="${ctx}/san-pham" class="small fw-bold text-caramel text-decoration-none">Xem toàn bộ sản phẩm &rarr;</a>
    </div>
    <div class="row g-3">
        <c:forEach items="${categories}" var="cat" varStatus="st">
            <div class="col-6 col-md-3">
                <a href="${ctx}/san-pham?categoryId=${cat.idDanhMuc}" class="category-showcase-card">
                    <span class="category-showcase-icon">
                        <c:choose>
                            <c:when test="${st.index == 0}"><i class="bi bi-cup-hot-fill"></i></c:when>
                            <c:when test="${st.index == 1}"><i class="bi bi-cup-straw"></i></c:when>
                            <c:when test="${st.index == 2}"><i class="bi bi-snow2"></i></c:when>
                            <c:otherwise><i class="bi bi-cake2"></i></c:otherwise>
                        </c:choose>
                    </span>
                    <div class="min-w-0">
                        <div class="fw-bold text-espresso text-truncate"><c:out value="${cat.tenDanhMuc}"/></div>
                        <div class="small text-muted text-truncate" style="font-size:0.76rem;">
                            <c:out value="${not empty cat.moTa ? cat.moTa : 'Khám phá ngay'}"/>
                        </div>
                    </div>
                </a>
            </div>
        </c:forEach>
    </div>
</section>
</c:if>

<!-- KHO VOUCHER KHUYẾN MÃI NỔI BẬT -->
<c:if test="${not empty activeVouchers}">
<section class="mb-5">
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div>
            <h4 class="fw-bold text-espresso mb-0 font-display"><i class="bi bi-ticket-perforated-fill text-caramel me-1"></i>Ưu đãi &amp; Khuyến mãi Đang áp dụng</h4>
            <div class="small text-muted">Nhấn vào mã để sao chép nhanh và sử dụng khi gọi món tại quầy</div>
        </div>
        <a href="${ctx}/san-pham" class="btn btn-sm btn-outline-coffee rounded-pill px-3 text-nowrap flex-shrink-0">Xem Sản phẩm &rarr;</a>
    </div>
    <div class="row g-3">
        <c:forEach items="${activeVouchers}" var="km" begin="0" end="2">
            <c:set var="scopeLabel" value="Mọi đơn hàng"/>
            <c:choose>
                <c:when test="${km.phamViApDung eq 'REDEEM_POINTS'}"><c:set var="scopeLabel" value="Đổi bằng điểm"/></c:when>
                <c:when test="${km.phamViApDung eq 'TIER_REWARD'}"><c:set var="scopeLabel" value="Ưu đãi Hạng"/></c:when>
                <c:when test="${km.phamViApDung eq 'WEB'}"><c:set var="scopeLabel" value="Đặt Online"/></c:when>
                <c:when test="${km.phamViApDung eq 'POS'}"><c:set var="scopeLabel" value="Tại quầy POS"/></c:when>
            </c:choose>
            <div class="col-md-4">
                <div class="voucher-ticket">
                    <div class="voucher-ticket-stub">
                        <div class="fs-5 fw-bold pc-num">
                            <c:choose>
                                <c:when test="${km.loaiGiamGia eq 'PERCENT'}">-${km.giaTriGiam}%</c:when>
                                <c:otherwise>-<fmt:formatNumber value="${km.giaTriGiam / 1000}" type="number"/>K</c:otherwise>
                            </c:choose>
                        </div>
                        <span class="badge bg-light text-dark mt-1">${scopeLabel}</span>
                    </div>
                    <div class="voucher-ticket-body">
                        <div>
                            <div class="fw-bold text-espresso small"><c:out value="${km.tenKhuyenMai}"/></div>
                            <div class="text-muted mt-1" style="font-size:0.76rem;">
                                Mã: <button type="button" class="btn btn-link p-0 text-caramel fw-bold font-monospace text-decoration-none align-baseline"
                                            title="Nhấn để sao chép mã"
                                            onclick="PolyCoffee.copyText('${km.maCodeKm}', 'mã Voucher')"><c:out value="${km.maCodeKm}"/> <i class="bi bi-copy ms-1"></i></button>
                                • Đơn từ <fmt:formatNumber value="${km.donToiThieu}" type="number"/>đ
                            </div>
                        </div>
                        <div class="mt-2 d-flex justify-content-between align-items-center gap-2">
                            <span class="badge bg-cream text-espresso border">
                                <c:choose>
                                    <c:when test="${km.diemCanDoi > 0}">Đổi ${km.diemCanDoi} điểm</c:when>
                                    <c:otherwise>Áp dụng tại quầy</c:otherwise>
                                </c:choose>
                            </span>
                            <button type="button" class="btn btn-sm btn-caramel py-1 px-3 rounded-pill"
                                    onclick="PolyCoffee.copyText('${km.maCodeKm}', 'mã Voucher')">
                                Sao chép
                            </button>
                        </div>
                    </div>
                </div>
            </div>
        </c:forEach>
    </div>
</section>
</c:if>

<!-- THỰC ĐƠN NỔI BẬT HÔM NAY -->
<section class="mb-4">
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div>
            <h4 class="fw-bold text-espresso mb-0 font-display">Thực Đơn Nổi Bật Hôm Nay</h4>
            <div class="small text-muted">Chọn món để xem đầy đủ chi tiết, kích cỡ S / M / L và Topping</div>
        </div>
        <div class="d-flex flex-wrap gap-2">
            <a href="${ctx}/trang-chu"
               class="btn btn-sm rounded-pill px-3 ${selectedCategoryId == 0 ? 'btn-coffee' : 'btn-outline-coffee'}">Tất cả</a>
            <c:forEach items="${categories}" var="cat">
                <a href="${ctx}/trang-chu?categoryId=${cat.idDanhMuc}"
                   class="btn btn-sm rounded-pill px-3 ${selectedCategoryId == cat.idDanhMuc ? 'btn-coffee' : 'btn-outline-coffee'}">
                    <c:out value="${cat.tenDanhMuc}"/>
                </a>
            </c:forEach>
        </div>
    </div>

    <div class="row g-3">
        <c:forEach items="${drinks}" var="sp">
            <c:set var="sizes" value="${sizeMap[sp.idSanPham]}"/>
            <div class="col-12 col-sm-6 col-lg-4">
                <div class="portal-drink-card">
                    <a href="${ctx}/san-pham/chi-tiet?id=${sp.idSanPham}" class="portal-drink-thumb text-decoration-none">
                        <c:choose>
                            <c:when test="${not empty sp.hinhAnh and sp.hinhAnh.startsWith('http')}">
                                <img src="${sp.hinhAnh}" alt="<c:out value='${sp.tenSanPham}'/>"
                                     onerror="this.src='${ctx}/assets/img/drink-default.jpg'">
                            </c:when>
                            <c:when test="${not empty sp.hinhAnh and sp.hinhAnh.startsWith('/')}">
                                <img src="${ctx}${sp.hinhAnh}" alt="<c:out value='${sp.tenSanPham}'/>"
                                     onerror="this.src='${ctx}/assets/img/drink-default.jpg'">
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
                                <a href="${ctx}/san-pham/chi-tiet?id=${sp.idSanPham}" class="text-decoration-none">
                                    <h6 class="fw-bold text-espresso mb-0"><c:out value="${sp.tenSanPham}"/></h6>
                                </a>
                                <span class="badge bg-cream text-muted border flex-shrink-0" style="font-size:0.7rem;">${not empty sizes ? sizes.size() : 0} Size</span>
                            </div>
                            <p class="small text-muted mb-3" style="font-size:0.82rem;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden;">
                                <c:out value="${sp.moTa}"/>
                            </p>
                        </div>
                        <div>
                            <div class="d-flex justify-content-between align-items-center pb-2 mb-2 border-bottom">
                                <span class="small text-muted">Giá khởi điểm</span>
                                <span class="portal-drink-price pc-num">
                                    <c:choose>
                                        <c:when test="${not empty sizes}"><fmt:formatNumber value="${sizes[0].giaBan}" type="number"/>đ</c:when>
                                        <c:otherwise>Liên hệ</c:otherwise>
                                    </c:choose>
                                </span>
                            </div>
                            <div class="d-flex gap-2">
                                <a href="${ctx}/san-pham/chi-tiet?id=${sp.idSanPham}"
                                   class="btn btn-sm btn-coffee rounded-pill flex-fill fw-bold">
                                    <i class="bi bi-eye me-1"></i>Xem chi tiết &amp; Size &rarr;
                                </a>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </c:forEach>
        <c:if test="${empty drinks}">
            <div class="col-12">
                <div class="card-poly p-5 text-center text-muted">Hiện chưa có món khả dụng trong danh mục này.</div>
            </div>
        </c:if>
    </div>
</section>

<jsp:include page="/views/layout/footer_portal.jsp"/>
