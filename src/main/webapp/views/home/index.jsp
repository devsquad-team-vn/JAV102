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

<!-- BENTO EDITORIAL HERO + REAL ROASTERY PHOTOGRAPHY -->
<section class="row g-3 mb-5 align-items-stretch">
    <div class="col-lg-7">
        <div class="bento-hero-main v22-animate v22-d1">
            <div>
                <span class="badge bg-white bg-opacity-10 border border-white border-opacity-25 text-white fw-semibold px-3 py-2 rounded-pill mb-3">
                    <i class="bi bi-lightning-charge-fill me-1" style="color:#7CE7C6;"></i> Click &amp; Collect • Mở cửa 07:00 – 22:00
                </span>
                <h1 class="display-5 fw-bold mb-3 font-display">Hương Vị Cà Phê <em class="v22-italic">Rang Mộc</em> — Đặt Trước, Nhận Liền Tay</h1>
                <p class="opacity-75 mb-4" style="max-width:540px;font-size:0.98rem;">
                    Tùy biến Size S/M/L, độ đường, lượng đá &amp; topping theo đúng gu của bạn. Thanh toán VietQR trong 5 giây và nhận nước bằng mã PIN bảo mật tại quầy.
                </p>

                <!-- Search Pill (from hetcuu portal UX) -->
                <form action="${ctx}/khach-hang/menu" method="get" class="portal-hero-search mb-4">
                    <i class="bi bi-search text-muted"></i>
                    <input type="text" name="keyword" placeholder="Tìm đồ uống...">
                    <button type="submit" class="btn btn-caramel rounded-pill px-4 py-2 fw-bold text-nowrap">Tìm món</button>
                </form>
            </div>
            <div class="d-flex flex-wrap gap-2">
                <a href="${ctx}/khach-hang/menu" class="btn btn-caramel btn-lg rounded-pill px-4">
                    <i class="bi bi-bag-heart-fill me-1"></i> Khám phá Thực đơn
                </a>
                <a href="${ctx}/khach-hang/vi-voucher" class="btn btn-outline-light btn-lg rounded-pill px-4">
                    <i class="bi bi-ticket-perforated me-1"></i> Săn Ví Voucher
                </a>
            </div>
        </div>
    </div>

    <div class="col-lg-5">
        <div class="bento-hero-photo">
            <img src="${ctx}/assets/img/hero-coffee.jpg" alt="Quầy pha chế cà phê đặc sản PolyCoffee"
                 onerror="this.src='${ctx}/assets/img/no-image.svg'">
            <div class="bento-hero-photo-scrim">
                <div class="hero-glass-panel">
                    <div class="d-flex flex-wrap justify-content-between align-items-center gap-1 mb-2">
                        <span class="badge bg-warning text-dark fw-bold px-2.5 py-1">ROASTERY BAR</span>
                        <span class="small fw-semibold text-white opacity-90 pc-num text-nowrap">
                            ${totalAvailableDrinks} thức uống • ${toppingsCount} topping
                        </span>
                    </div>
                    <div class="fw-bold font-display fs-5 mb-1">Đặc quyền Thành viên PolyCoffee</div>
                    <div class="small opacity-85 mb-2">Tích điểm mỗi đơn &rarr; Đổi Voucher giảm giá &amp; nâng hạng Tự động.</div>
                    <c:choose>
                        <c:when test="${not empty sessionScope.customer}">
                            <a href="${ctx}/khach-hang/ho-so" class="btn btn-sm btn-light rounded-pill fw-bold px-3">
                                <i class="bi bi-award-fill text-caramel me-1"></i>Xem Hạng của bạn &rarr;
                            </a>
                        </c:when>
                        <c:otherwise>
                            <a href="${ctx}/khach-hang/dang-nhap" class="btn btn-sm btn-caramel rounded-pill fw-bold px-3">
                                Đăng nhập / Kích hoạt PIN &rarr;
                            </a>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- DANH MỤC ĐỒ UỐNG SHOWCASE (Hiển thị 4 nhóm đầu theo thứ tự, lưới responsive 2x2 / 1x4 không cuộn ngang) -->
<c:if test="${not empty categories}">
<section class="mb-5">
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div>
            <h4 class="fw-bold text-espresso mb-0 font-display">Danh mục Đồ uống</h4>
            <div class="small text-muted">Nhóm thức uống tiêu biểu theo thứ tự ưu tiên</div>
        </div>
        <a href="${ctx}/khach-hang/menu" class="small fw-bold text-caramel text-decoration-none text-nowrap">
            Xem toàn bộ (${categories.size()} danh mục) &rarr;
        </a>
    </div>
    <div class="row g-3">
        <c:forEach items="${categories}" var="cat" begin="0" end="3">
            <c:set var="catImgSrc" value="${ctx}/assets/img/no-image.svg"/>
            <c:if test="${not empty cat.hinhAnh and cat.hinhAnh.startsWith('http')}"><c:set var="catImgSrc" value="${cat.hinhAnh}"/></c:if>
            <c:if test="${not empty cat.hinhAnh and cat.hinhAnh.startsWith('/')}"><c:set var="catImgSrc" value="${ctx}${cat.hinhAnh}"/></c:if>
            <div class="col-6 col-lg-3">
                <a href="${ctx}/khach-hang/menu?categoryId=${cat.idDanhMuc}" class="category-showcase-card">
                    <span class="category-showcase-thumb">
                        <img src="${catImgSrc}" alt="<c:out value='${cat.tenDanhMuc}'/>"
                             onerror="this.src='${ctx}/assets/img/no-image.svg'">
                    </span>
                    <div class="min-w-0">
                        <div class="fw-bold text-espresso" style="font-size:0.92rem;line-height:1.25;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden;">
                            <c:out value="${cat.tenDanhMuc}"/>
                        </div>
                        <div class="small text-muted text-truncate mt-1" style="font-size:0.74rem;">
                            <c:out value="${not empty cat.moTa ? cat.moTa : 'Khám phá ngay'}"/>
                        </div>
                    </div>
                </a>
            </div>
        </c:forEach>
    </div>
</section>
</c:if>

<!-- KHO VOUCHER KHUYẾN MÃI NỔI BẬT (Fixed scope labels & copy code button) -->
<c:if test="${not empty activeVouchers}">
<section class="mb-5">
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div>
            <h4 class="fw-bold text-espresso mb-0 font-display"><i class="bi bi-ticket-perforated-fill text-caramel me-1"></i>Ưu đãi Độc quyền Thành viên</h4>
            <div class="small text-muted">Sao chép mã hoặc thu thập vào Ví Voucher cá nhân</div>
        </div>
        <a href="${ctx}/khach-hang/vi-voucher" class="btn btn-sm btn-outline-coffee rounded-pill px-3 text-nowrap flex-shrink-0">Ví Voucher &rarr;</a>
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
                        <div class="small opacity-85" style="font-size:0.72rem;line-height:1.2;">${scopeLabel}</div>
                    </div>
                    <div class="voucher-ticket-body">
                        <div>
                            <div class="fw-bold text-espresso small"><c:out value="${km.tenKhuyenMai}"/></div>
                            <div class="text-muted mt-1" style="font-size:0.76rem;">
                                <div>
                                    Mã: <button type="button" class="btn btn-link p-0 text-caramel fw-bold font-monospace text-decoration-none align-baseline"
                                                title="Nhấn để sao chép mã"
                                                onclick="PolyCoffee.copyText('${km.maCodeKm}', 'mã Voucher')"><c:out value="${km.maCodeKm}"/> <i class="bi bi-copy ms-1"></i></button>
                                </div>
                                <div>Đơn từ <fmt:formatNumber value="${km.donToiThieu}" type="number"/>đ</div>
                            </div>
                        </div>
                        <div class="mt-2 d-flex flex-wrap justify-content-between align-items-center gap-1">
                            <span class="badge bg-cream text-espresso border text-nowrap" style="font-size:0.7rem;">
                                <c:choose>
                                    <c:when test="${km.diemCanDoi > 0}">Đổi ${km.diemCanDoi} điểm</c:when>
                                    <c:otherwise>Miễn phí</c:otherwise>
                                </c:choose>
                            </span>
                            <a href="${ctx}/khach-hang/vi-voucher" class="btn btn-sm btn-caramel py-1 px-2.5 rounded-pill text-nowrap flex-shrink-0" style="font-size:0.78rem;">Nhận mã</a>
                        </div>
                    </div>
                </div>
            </div>
        </c:forEach>
    </div>
</section>
</c:if>

<!-- THỰC ĐƠN NỔI BẬT HÔM NAY (Giới hạn 6 món - 2 hàng chuẩn Web bán hàng) -->
<section class="mb-5">
    <div class="mb-3">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-2">
            <div>
                <h4 class="fw-bold text-espresso mb-0 font-display">Thực Đơn Nổi Bật Hôm Nay</h4>
                <div class="small text-muted">Hiển thị ${drinks.size()} món nổi bật (trong tổng ${totalCategoryDrinks} món khả dụng)</div>
            </div>
            <a href="${ctx}/khach-hang/menu" class="small fw-bold text-caramel text-decoration-none text-nowrap">Xem toàn bộ menu &rarr;</a>
        </div>
        <div class="portal-hscroll-pills" role="tablist" aria-label="Lọc theo danh mục">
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
                    <a href="${ctx}/khach-hang/san-pham?id=${sp.idSanPham}" class="portal-drink-thumb text-decoration-none">
                        <c:choose>
                            <c:when test="${not empty sp.hinhAnh and sp.hinhAnh.startsWith('http')}">
                                <img src="${sp.hinhAnh}" alt="<c:out value='${sp.tenSanPham}'/>"
                                     onerror="this.src='${ctx}/assets/img/no-image.svg'">
                            </c:when>
                            <c:when test="${not empty sp.hinhAnh and sp.hinhAnh.startsWith('/')}">
                                <img src="${ctx}${sp.hinhAnh}" alt="<c:out value='${sp.tenSanPham}'/>"
                                     onerror="this.src='${ctx}/assets/img/no-image.svg'">
                            </c:when>
                            <c:otherwise>
                                <img src="${ctx}/assets/img/no-image.svg" alt="<c:out value='${sp.tenSanPham}'/>">
                            </c:otherwise>
                        </c:choose>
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
                                <span class="badge bg-cream text-muted border flex-shrink-0" style="font-size:0.7rem;">${not empty sizes ? sizes.size() : 0} Size</span>
                            </div>
                            <c:if test="${not empty rt}">
                                <div class="mb-2">
                                    <a href="${ctx}/khach-hang/san-pham?id=${sp.idSanPham}#productReviews"
                                       class="d-inline-flex align-items-center gap-1 text-decoration-none bg-cream border rounded-pill px-2 py-0"
                                       style="font-size:0.75rem;line-height:1.5;">
                                        <i class="bi bi-star-fill text-warning"></i>
                                        <strong class="text-espresso pc-num">${rt.avgText}</strong>
                                        <span class="text-muted pc-num">(${rt.count} đánh giá)</span>
                                    </a>
                                </div>
                            </c:if>
                            <p class="small text-muted mb-3" style="font-size:0.82rem;min-height:2.55em;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden;">
                                <c:out value="${not empty sp.moTa ? sp.moTa : 'Pha chế tươi mới mỗi ngày tại PolyCoffee.'}"/>
                            </p>
                        </div>
                        <div>
                            <div class="d-flex justify-content-between align-items-center pb-2 mb-2 border-bottom">
                                <span class="small text-muted">Giá từ</span>
                                <span class="portal-drink-price">
                                    <c:choose>
                                        <c:when test="${not empty sizes}"><fmt:formatNumber value="${sizes[0].giaBan}" type="number"/>đ</c:when>
                                        <c:otherwise>Liên hệ</c:otherwise>
                                    </c:choose>
                                </span>
                            </div>
                            <div class="d-flex gap-2">
                                <a href="${ctx}/khach-hang/san-pham?id=${sp.idSanPham}"
                                   class="btn btn-sm btn-outline-coffee rounded-pill flex-fill">
                                    <i class="bi bi-sliders me-1"></i>Tùy biến
                                </a>
                                <c:if test="${not empty sizes}">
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
                                </c:if>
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

    <div class="text-center mt-4">
        <c:choose>
            <c:when test="${selectedCategoryId > 0}">
                <a href="${ctx}/khach-hang/menu?categoryId=${selectedCategoryId}" class="btn btn-coffee rounded-pill px-4 py-2 fw-bold shadow-sm">
                    <i class="bi bi-grid me-1"></i> Xem tất cả ${totalCategoryDrinks} món trong danh mục &rarr;
                </a>
            </c:when>
            <c:otherwise>
                <a href="${ctx}/khach-hang/menu" class="btn btn-coffee rounded-pill px-4 py-2 fw-bold shadow-sm">
                    <i class="bi bi-cup-hot me-1"></i> Xem toàn bộ thực đơn (${totalAvailableDrinks} món) &rarr;
                </a>
            </c:otherwise>
        </c:choose>
    </div>
</section>

<!-- MÓN BÁN CHẠY NHẤT (3 món nổi bật) -->
<c:if test="${selectedCategoryId == 0 and not empty bestSellerDrinks}">
<section class="mb-5">
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div>
            <h4 class="fw-bold text-espresso mb-0 font-display"><i class="bi bi-fire text-caramel me-1"></i>Món Bán Chạy Nhất</h4>
            <div class="small text-muted">Những thức uống được khách hàng PolyCoffee yêu thích nhất</div>
        </div>
        <a href="${ctx}/khach-hang/menu?filter=hot" class="small fw-bold text-caramel text-decoration-none">Xem tất cả món bán chạy &rarr;</a>
    </div>
    <div class="row g-3">
        <c:forEach items="${bestSellerDrinks}" var="sp">
            <c:set var="sizes" value="${sizeMap[sp.idSanPham]}"/>
            <div class="col-12 col-sm-6 col-lg-4">
                <div class="portal-drink-card">
                    <a href="${ctx}/khach-hang/san-pham?id=${sp.idSanPham}" class="portal-drink-thumb text-decoration-none">
                        <c:choose>
                            <c:when test="${not empty sp.hinhAnh and sp.hinhAnh.startsWith('http')}">
                                <img src="${sp.hinhAnh}" alt="<c:out value='${sp.tenSanPham}'/>"
                                     onerror="this.src='${ctx}/assets/img/no-image.svg'">
                            </c:when>
                            <c:when test="${not empty sp.hinhAnh and sp.hinhAnh.startsWith('/')}">
                                <img src="${ctx}${sp.hinhAnh}" alt="<c:out value='${sp.tenSanPham}'/>"
                                     onerror="this.src='${ctx}/assets/img/no-image.svg'">
                            </c:when>
                            <c:otherwise>
                                <img src="${ctx}/assets/img/no-image.svg" alt="<c:out value='${sp.tenSanPham}'/>">
                            </c:otherwise>
                        </c:choose>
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
                                <span class="badge bg-cream text-muted border flex-shrink-0" style="font-size:0.7rem;">${not empty sizes ? sizes.size() : 0} Size</span>
                            </div>
                            <c:if test="${not empty rt}">
                                <div class="mb-2">
                                    <a href="${ctx}/khach-hang/san-pham?id=${sp.idSanPham}#productReviews"
                                       class="d-inline-flex align-items-center gap-1 text-decoration-none bg-cream border rounded-pill px-2 py-0"
                                       style="font-size:0.75rem;line-height:1.5;">
                                        <i class="bi bi-star-fill text-warning"></i>
                                        <strong class="text-espresso pc-num">${rt.avgText}</strong>
                                        <span class="text-muted pc-num">(${rt.count} đánh giá)</span>
                                    </a>
                                </div>
                            </c:if>
                            <p class="small text-muted mb-3" style="font-size:0.82rem;min-height:2.55em;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden;">
                                <c:out value="${not empty sp.moTa ? sp.moTa : 'Pha chế tươi mới mỗi ngày tại PolyCoffee.'}"/>
                            </p>
                        </div>
                        <div>
                            <div class="d-flex justify-content-between align-items-center pb-2 mb-2 border-bottom">
                                <span class="small text-muted">Giá từ</span>
                                <span class="portal-drink-price">
                                    <c:choose>
                                        <c:when test="${not empty sizes}"><fmt:formatNumber value="${sizes[0].giaBan}" type="number"/>đ</c:when>
                                        <c:otherwise>Liên hệ</c:otherwise>
                                    </c:choose>
                                </span>
                            </div>
                            <div class="d-flex gap-2">
                                <a href="${ctx}/khach-hang/san-pham?id=${sp.idSanPham}"
                                   class="btn btn-sm btn-outline-coffee rounded-pill flex-fill">
                                    <i class="bi bi-sliders me-1"></i>Tùy biến
                                </a>
                                <c:if test="${not empty sizes}">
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
                                </c:if>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </c:forEach>
    </div>
</section>
</c:if>

<!-- MÓN MỚI RA MẮT (3 món nổi bật) -->
<c:if test="${selectedCategoryId == 0 and not empty newDrinks}">
<section class="mb-4">
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div>
            <h4 class="fw-bold text-espresso mb-0 font-display"><i class="bi bi-stars text-caramel me-1"></i>Món Mới Ra Mắt</h4>
            <div class="small text-muted">Những hương vị mới vừa cập bến tại quầy PolyCoffee</div>
        </div>
        <a href="${ctx}/khach-hang/menu?filter=new" class="small fw-bold text-caramel text-decoration-none">Xem tất cả món mới &rarr;</a>
    </div>
    <div class="row g-3">
        <c:forEach items="${newDrinks}" var="sp">
            <c:set var="sizes" value="${sizeMap[sp.idSanPham]}"/>
            <div class="col-12 col-sm-6 col-lg-4">
                <div class="portal-drink-card">
                    <a href="${ctx}/khach-hang/san-pham?id=${sp.idSanPham}" class="portal-drink-thumb text-decoration-none">
                        <c:choose>
                            <c:when test="${not empty sp.hinhAnh and sp.hinhAnh.startsWith('http')}">
                                <img src="${sp.hinhAnh}" alt="<c:out value='${sp.tenSanPham}'/>"
                                     onerror="this.src='${ctx}/assets/img/no-image.svg'">
                            </c:when>
                            <c:when test="${not empty sp.hinhAnh and sp.hinhAnh.startsWith('/')}">
                                <img src="${ctx}${sp.hinhAnh}" alt="<c:out value='${sp.tenSanPham}'/>"
                                     onerror="this.src='${ctx}/assets/img/no-image.svg'">
                            </c:when>
                            <c:otherwise>
                                <img src="${ctx}/assets/img/no-image.svg" alt="<c:out value='${sp.tenSanPham}'/>">
                            </c:otherwise>
                        </c:choose>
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
                                <span class="badge bg-cream text-muted border flex-shrink-0" style="font-size:0.7rem;">${not empty sizes ? sizes.size() : 0} Size</span>
                            </div>
                            <c:if test="${not empty rt}">
                                <div class="mb-2">
                                    <a href="${ctx}/khach-hang/san-pham?id=${sp.idSanPham}#productReviews"
                                       class="d-inline-flex align-items-center gap-1 text-decoration-none bg-cream border rounded-pill px-2 py-0"
                                       style="font-size:0.75rem;line-height:1.5;">
                                        <i class="bi bi-star-fill text-warning"></i>
                                        <strong class="text-espresso pc-num">${rt.avgText}</strong>
                                        <span class="text-muted pc-num">(${rt.count} đánh giá)</span>
                                    </a>
                                </div>
                            </c:if>
                            <p class="small text-muted mb-3" style="font-size:0.82rem;min-height:2.55em;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden;">
                                <c:out value="${not empty sp.moTa ? sp.moTa : 'Pha chế tươi mới mỗi ngày tại PolyCoffee.'}"/>
                            </p>
                        </div>
                        <div>
                            <div class="d-flex justify-content-between align-items-center pb-2 mb-2 border-bottom">
                                <span class="small text-muted">Giá từ</span>
                                <span class="portal-drink-price">
                                    <c:choose>
                                        <c:when test="${not empty sizes}"><fmt:formatNumber value="${sizes[0].giaBan}" type="number"/>đ</c:when>
                                        <c:otherwise>Liên hệ</c:otherwise>
                                    </c:choose>
                                </span>
                            </div>
                            <div class="d-flex gap-2">
                                <a href="${ctx}/khach-hang/san-pham?id=${sp.idSanPham}"
                                   class="btn btn-sm btn-outline-coffee rounded-pill flex-fill">
                                    <i class="bi bi-sliders me-1"></i>Tùy biến
                                </a>
                                <c:if test="${not empty sizes}">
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
                                </c:if>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </c:forEach>
    </div>
</section>
</c:if>

<jsp:include page="/views/layout/footer_portal.jsp"/>
