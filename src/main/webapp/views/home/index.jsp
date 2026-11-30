<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%-- @author Kiệt (Nhóm PolyCoffee - JAV102) --%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/views/layout/header_portal.jsp"/>

<c:if test="${not empty authError}">
    <div class="alert alert-danger d-flex align-items-center gap-2 shadow-sm mb-4">
        <i class="bi bi-shield-lock-fill fs-5"></i>
        <span><c:out value="${authError}"/></span>
    </div>
</c:if>

<!-- BENTO ROASTERY HERO GRID -->
<section class="row g-3 mb-5 align-items-stretch">
    <div class="col-lg-8">
        <div class="bento-hero-main">
            <div>
                <span class="badge bg-white bg-opacity-10 border border-white border-opacity-25 text-white fw-semibold px-3 py-2 rounded-pill mb-3">
                    <i class="bi bi-lightning-charge-fill text-warning me-1"></i> PolyCoffee Artisan • Mở cửa 07:00 – 22:00
                </span>
                <h1 class="display-5 fw-bold mb-3 font-display">Hương Vị Cà Phê Rang Mộc — Quản Trị Toàn Diện</h1>
                <p class="opacity-75 mb-4" style="max-width:560px;font-size:1.02rem;">
                    Thực đơn đa kích cỡ Size S/M/L, chương trình khuyến mãi thành viên, quản lý nhân sự &amp; đóng mở ca làm việc chuẩn quầy cà phê.
                </p>
            </div>
            <div class="d-flex flex-wrap gap-2">
                <a href="#thuc-don" class="btn btn-caramel btn-lg rounded-pill px-4">
                    <i class="bi bi-cup-hot-fill me-1"></i> Xem Thực đơn
                </a>
                <c:choose>
                    <c:when test="${isLoggedIn and isManager}">
                        <a href="${ctx}/manager/drinks" class="btn btn-outline-light btn-lg rounded-pill px-4">
                            <i class="bi bi-speedometer2 me-1"></i> Vào Quản trị
                        </a>
                    </c:when>
                    <c:when test="${isLoggedIn}">
                        <a href="${ctx}/employee/shift" class="btn btn-outline-light btn-lg rounded-pill px-4">
                            <i class="bi bi-clock-history me-1"></i> Ca làm việc
                        </a>
                    </c:when>
                    <c:otherwise>
                        <a href="${ctx}/dang-nhap" class="btn btn-outline-light btn-lg rounded-pill px-4">
                            <i class="bi bi-shield-lock me-1"></i> Đăng nhập Nhân viên
                        </a>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
    <div class="col-lg-4 d-flex flex-column gap-3">
        <div class="bento-hero-tile bento-tile-copper flex-grow-1 d-flex flex-column justify-content-between">
            <div class="d-flex justify-content-between align-items-center mb-2">
                <span class="small fw-bold text-uppercase" style="letter-spacing:0.06em;color:#9A3B12;">Menu Thủ Công Hôm Nay</span>
                <span class="rounded-3 d-inline-flex align-items-center justify-content-center" style="width:36px;height:36px;background:#C85A26;color:#fff;">
                    <i class="bi bi-cup-hot-fill"></i>
                </span>
            </div>
            <div class="d-flex gap-4 my-1">
                <div>
                    <div class="fs-2 fw-bold lh-1 pc-num">${drinks.size()}</div>
                    <div class="small text-muted mt-1">Đồ uống tươi</div>
                </div>
                <div class="border-start ps-4" style="border-color:rgba(154,59,18,0.2) !important;">
                    <div class="fs-2 fw-bold lh-1 pc-num">${toppingsCount}</div>
                    <div class="small text-muted mt-1">Loại Topping</div>
                </div>
            </div>
        </div>
        <div class="bento-hero-tile bento-tile-light flex-grow-1 d-flex flex-column justify-content-between">
            <div class="d-flex justify-content-between align-items-center mb-2">
                <span class="small fw-bold text-uppercase text-muted" style="letter-spacing:0.06em;">Hạng Thành Viên</span>
                <i class="bi bi-award-fill fs-5 text-caramel"></i>
            </div>
            <div class="small text-espresso fw-semibold">Tích điểm mỗi đơn &rarr; Nâng hạng Đồng / Bạc / Vàng / Kim Cương ngay tại quầy.</div>
        </div>
    </div>
</section>

<!-- KHO VOUCHER KHUYEN MAI NOI BAT -->
<c:if test="${not empty activeVouchers}">
<section class="mb-5">
    <div class="d-flex justify-content-between align-items-center mb-3">
        <div>
            <h4 class="fw-bold text-espresso mb-0 font-display"><i class="bi bi-ticket-perforated-fill text-caramel me-1"></i>Ưu đãi Độc quyền Thành viên</h4>
            <div class="small text-muted">Các chương trình khuyến mãi đang áp dụng tại hệ thống PolyCoffee</div>
        </div>
    </div>
    <div class="row g-3">
        <c:forEach items="${activeVouchers}" var="km" begin="0" end="2">
            <div class="col-md-4">
                <div class="voucher-ticket">
                    <div class="voucher-ticket-stub">
                        <div class="fs-5 fw-bold pc-num">
                            <c:choose>
                                <c:when test="${km.loaiGiamGia eq 'PERCENT'}">-${km.giaTriGiam}%</c:when>
                                <c:otherwise>-<fmt:formatNumber value="${km.giaTriGiam / 1000}" type="number"/>K</c:otherwise>
                            </c:choose>
                        </div>
                        <div class="small opacity-75">${km.phamViApDung}</div>
                    </div>
                    <div class="voucher-ticket-body">
                        <div>
                            <div class="fw-bold text-espresso small"><c:out value="${km.tenKhuyenMai}"/></div>
                            <div class="text-muted" style="font-size:0.76rem;">
                                Mã: <strong class="text-caramel font-monospace"><c:out value="${km.maCodeKm}"/></strong> •
                                Đơn từ <fmt:formatNumber value="${km.donToiThieu}" type="number"/>đ
                            </div>
                        </div>
                        <div class="mt-2 d-flex justify-content-between align-items-center">
                            <span class="badge bg-cream text-espresso border">
                                <c:choose>
                                    <c:when test="${km.diemCanDoi > 0}">Đổi ${km.diemCanDoi} điểm</c:when>
                                    <c:otherwise>Miễn phí</c:otherwise>
                                </c:choose>
                            </span>
                            <span class="badge bg-caramel-soft text-espresso border">Áp dụng tại quầy</span>
                        </div>
                    </div>
                </div>
            </div>
        </c:forEach>
    </div>
</section>
</c:if>

<!-- DANH MUC THUC DON -->
<section class="mb-4" id="thuc-don">
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div>
            <h4 class="fw-bold text-espresso mb-0 font-display">Thực Đơn Hôm Nay</h4>
            <div class="small text-muted">Lọc theo danh mục và tham khảo bảng giá kích cỡ S / M / L tại quầy</div>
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
            <div class="col-6 col-md-4 col-lg-3">
                <div class="portal-drink-card">
                    <div class="portal-drink-thumb">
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
                            <span class="badge-bestseller"><i class="bi bi-fire"></i> Best Seller</span>
                        </c:if>
                        <c:if test="${not sp.laMonBanChay and sp.laMonMoi}">
                            <span class="badge-bestseller" style="background:#15803D;">Món mới</span>
                        </c:if>
                        <c:if test="${not empty sizes}">
                            <span class="portal-price-pill">Từ <fmt:formatNumber value="${sizes[0].giaBan}" type="number"/>đ</span>
                        </c:if>
                    </div>
                    <div class="p-3 d-flex flex-column justify-content-between flex-grow-1">
                        <div>
                            <div class="d-flex justify-content-between align-items-start gap-1 mb-1">
                                <h6 class="fw-bold text-espresso mb-0"><c:out value="${sp.tenSanPham}"/></h6>
                                <span class="badge bg-cream text-muted border flex-shrink-0" style="font-size:0.68rem;">${not empty sizes ? sizes.size() : 0} Size</span>
                            </div>
                            <p class="small text-muted mb-2" style="font-size:0.8rem;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden;">
                                <c:out value="${sp.moTa}"/>
                            </p>
                        </div>
                        <c:if test="${not empty sizes}">
                            <div class="d-flex flex-wrap gap-1 pt-2 border-top">
                                <c:forEach items="${sizes}" var="sz">
                                    <span class="badge bg-cream text-espresso border fw-normal">
                                        <c:out value="${sz.tenKichCo}"/>: <fmt:formatNumber value="${sz.giaBan}" type="number"/>đ
                                    </span>
                                </c:forEach>
                            </div>
                        </c:if>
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
