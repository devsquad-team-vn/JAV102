<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%-- @author Nam (Nhóm PolyCoffee - JAV102) --%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/views/layout/header_portal.jsp"/>

<nav aria-label="breadcrumb" class="mb-3 small">
    <ol class="breadcrumb mb-0">
        <li class="breadcrumb-item"><a href="${ctx}/trang-chu" class="text-decoration-none text-coffee">Trang chủ</a></li>
        <li class="breadcrumb-item"><a href="${ctx}/khach-hang/menu" class="text-decoration-none text-coffee">Thực đơn</a></li>
        <c:if test="${not empty category}">
            <li class="breadcrumb-item">
                <a href="${ctx}/khach-hang/menu?categoryId=${category.idDanhMuc}" class="text-decoration-none text-coffee">
                    <c:out value="${category.tenDanhMuc}"/>
                </a>
            </li>
        </c:if>
        <li class="breadcrumb-item active"><c:out value="${drink.tenSanPham}"/></li>
    </ol>
</nav>

<c:if test="${param.msg eq 'added'}">
    <div class="alert alert-success alert-dismissible fade show py-2 small d-flex justify-content-between align-items-center mb-3">
        <span><i class="bi bi-check-circle-fill me-1"></i>Đã thêm <strong><c:out value="${drink.tenSanPham}"/></strong> vào Giỏ hàng!</span>
        <a href="${ctx}/khach-hang/gio-hang" class="btn btn-sm btn-success fw-bold">Đi tới Giỏ hàng (${sessionScope.cartTotalItems}) &rarr;</a>
    </div>
</c:if>
<c:if test="${param.msg eq 'out_of_stock' or drink.trangThai ne 'AVAILABLE'}">
    <div class="alert alert-warning py-2 small mb-3">
        <i class="bi bi-exclamation-triangle-fill me-1"></i>
        <strong>Tạm hết hàng:</strong> Món <strong><c:out value="${drink.tenSanPham}"/></strong> hiện tạm hết tại quầy, vui lòng chọn thức uống khác!
    </div>
</c:if>

<div class="card-poly p-4 mb-5">
    <div class="row g-4 align-items-start">
        <!-- Cột trái: Ảnh sản phẩm Sticky (inspired by hetcuu chi_tiet_san_pham.jsp) -->
        <div class="col-lg-5">
            <div class="sticky-top" style="top:86px;">
                <div class="rounded-4 overflow-hidden border position-relative bg-cream" style="height:295px;">
                    <c:choose>
                        <c:when test="${not empty drink.hinhAnh and drink.hinhAnh.startsWith('http')}">
                            <img src="${drink.hinhAnh}" alt="<c:out value='${drink.tenSanPham}'/>"
                                 class="w-100 h-100 object-fit-cover" onerror="this.src='${ctx}/assets/img/no-image.svg'">
                        </c:when>
                        <c:when test="${not empty drink.hinhAnh and drink.hinhAnh.startsWith('/')}">
                            <img src="${ctx}${drink.hinhAnh}" alt="<c:out value='${drink.tenSanPham}'/>"
                                 class="w-100 h-100 object-fit-cover" onerror="this.src='${ctx}/assets/img/no-image.svg'">
                        </c:when>
                        <c:otherwise>
                            <img src="${ctx}/assets/img/no-image.svg" alt="<c:out value='${drink.tenSanPham}'/>"
                                 class="w-100 h-100 object-fit-cover">
                        </c:otherwise>
                    </c:choose>
                    <c:if test="${drink.laMonBanChay or drink.laMonMoi}">
                        <div class="portal-drink-badges">
                            <c:if test="${drink.laMonBanChay}">
                                <span class="badge-bestseller fs-6 px-3 py-2"><i class="bi bi-fire me-1 text-warning"></i>Bán chạy</span>
                            </c:if>
                            <c:if test="${drink.laMonMoi}">
                                <span class="badge-bestseller badge-new fs-6 px-3 py-2"><i class="bi bi-stars me-1"></i>Món mới</span>
                            </c:if>
                        </div>
                    </c:if>
                </div>

                <div class="row g-2 mt-3 small text-center">
                    <div class="col-4">
                        <div class="p-2 rounded-3 bg-cream border h-100">
                            <i class="bi bi-sliders text-caramel fs-5 d-block"></i>
                            <span class="text-muted">${drink.choPhepDuongDa ? 'Chỉnh Đường/Đá' : 'Công thức chuẩn'}</span>
                        </div>
                    </div>
                    <div class="col-4">
                        <div class="p-2 rounded-3 bg-cream border h-100">
                            <i class="bi bi-plus-circle text-caramel fs-5 d-block"></i>
                            <span class="text-muted">${drink.choPhepTopping ? 'Thêm Topping' : 'Không Topping'}</span>
                        </div>
                    </div>
                    <div class="col-4">
                        <div class="p-2 rounded-3 bg-cream border h-100">
                            <i class="bi bi-lightning-charge text-caramel fs-5 d-block"></i>
                            <span class="text-muted">Nhận tại quầy</span>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Cột phải: Tùy biến cấu hình & Đặt hàng -->
        <div class="col-lg-7">
            <div class="d-flex align-items-center gap-2 mb-1">
                <c:if test="${not empty category}">
                    <span class="badge bg-caramel-soft text-espresso border"><c:out value="${category.tenDanhMuc}"/></span>
                </c:if>
            </div>
            <h2 class="fw-bold text-espresso mb-1 font-display"><c:out value="${drink.tenSanPham}"/></h2>
            <div class="d-flex flex-wrap align-items-center gap-2 mb-2 small">
                <c:choose>
                    <c:when test="${ratingCount > 0}">
                        <a href="#productReviews"
                           class="d-inline-flex align-items-center gap-2 text-decoration-none bg-cream border rounded-pill px-3 py-1">
                            <span class="d-inline-flex align-items-center gap-1">
                                <c:forEach begin="1" end="5" var="stIdx">
                                    <i class="bi ${stIdx <= ratingRoundedStars ? 'bi-star-fill text-warning' : 'bi-star text-muted opacity-50'}"></i>
                                </c:forEach>
                            </span>
                            <strong class="text-espresso pc-num">${ratingAvgText}/5</strong>
                            <span class="text-muted pc-num">(${ratingCount} đánh giá từ khách đã mua)</span>
                        </a>
                    </c:when>
                    <c:otherwise>
                        <a href="#productReviews" class="text-decoration-none text-muted">
                            <i class="bi bi-star text-warning me-1"></i>Chưa có đánh giá
                        </a>
                    </c:otherwise>
                </c:choose>
            </div>
            <p class="text-muted small mb-2"><c:out value="${drink.moTa}"/></p>

            <div class="p-2.5 rounded-4 bg-cream border mb-3 d-flex justify-content-between align-items-center">
                <div>
                    <div class="small text-muted">Giá tạm tính</div>
                    <div class="fs-3 fw-bold text-caramel pc-num" id="pdTotalPreview">
                        <c:if test="${not empty sizes}"><fmt:formatNumber value="${sizes[0].giaBan}" type="number"/>đ</c:if>
                    </div>
                </div>
                <div class="text-end small text-muted">
                    <div>Giờ nhận: 07:00 – 22:00</div>
                    <div>Thanh toán chuyển khoản VietQR</div>
                </div>
            </div>

            <form action="${ctx}/khach-hang/dat-mon" method="post" id="productDetailForm">
                <input type="hidden" name="action" value="add">
                <input type="hidden" name="returnTo" value="detail">
                <input type="hidden" name="buyNow" id="pdBuyNowInput" value="0">

                <div class="mb-3">
                    <label class="form-label fw-bold small text-espresso">1. Chọn Kích cỡ (Size)</label>
                    <div class="d-flex flex-wrap gap-2">
                        <c:forEach items="${sizes}" var="kc" varStatus="st">
                            <input type="radio" class="btn-check pd-size-rad" name="idKichCoSp"
                                   id="pdSz_${kc.idKichCoSp}" value="${kc.idKichCoSp}"
                                   data-price="${kc.giaBan}" ${st.first ? 'checked' : ''} onchange="recalcProductDetail()">
                            <label class="btn btn-outline-coffee rounded-pill px-3" for="pdSz_${kc.idKichCoSp}">
                                <c:out value="${kc.tenKichCo}"/> • <strong class="pc-num"><fmt:formatNumber value="${kc.giaBan}" type="number"/>đ</strong>
                            </label>
                        </c:forEach>
                        <c:if test="${empty sizes}">
                            <div class="alert alert-warning py-2 small mb-0 w-100">Món này hiện tạm hết tất cả các size.</div>
                        </c:if>
                    </div>
                </div>

                <c:if test="${drink.choPhepDuongDa}">
                    <div class="row g-3 mb-3">
                        <div class="col-md-6">
                            <label class="form-label fw-bold small text-espresso">2. Tỷ lệ Đường</label>
                            <div class="option-pill-group">
                                <c:forTokens items="100%,70%,50%,30%,0%" delims="," var="sg" varStatus="st">
                                    <input type="radio" class="btn-check" name="mucDuong" id="sg_${st.index}" value="${sg}" ${st.first ? 'checked' : ''}>
                                    <label class="btn" for="sg_${st.index}">${sg}</label>
                                </c:forTokens>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-bold small text-espresso">3. Lượng Đá</label>
                            <div class="option-pill-group">
                                <c:forTokens items="100%,70%,50%,0%,Đá riêng" delims="," var="ic" varStatus="st">
                                    <input type="radio" class="btn-check" name="mucDa" id="ic_${st.index}" value="${ic}" ${st.first ? 'checked' : ''}>
                                    <label class="btn" for="ic_${st.index}">${ic}</label>
                                </c:forTokens>
                            </div>
                        </div>
                    </div>
                </c:if>

                <c:if test="${drink.choPhepTopping and not empty availableToppings}">
                    <div class="mb-3">
                        <label class="form-label fw-bold small text-espresso">4. Topping thêm (Tùy chọn)</label>
                        <div class="row g-2">
                            <c:forEach items="${availableToppings}" var="tp">
                                <div class="col-sm-6">
                                    <label class="topping-tile">
                                        <span class="d-flex align-items-center gap-2 min-w-0">
                                            <input type="checkbox" name="toppingIds" value="${tp.idTopping}"
                                                   class="form-check-input m-0 flex-shrink-0 pd-tp-cb" data-price="${tp.giaTopping}" onchange="recalcProductDetail()">
                                            <span class="fw-semibold text-espresso"><c:out value="${tp.tenTopping}"/></span>
                                        </span>
                                        <span class="fw-bold text-caramel text-nowrap pc-num">+<fmt:formatNumber value="${tp.giaTopping}" type="number"/>đ</span>
                                    </label>
                                </div>
                            </c:forEach>
                        </div>
                    </div>
                </c:if>

                <div class="row g-3 mb-3 align-items-end">
                    <div class="col-sm-4">
                        <label class="form-label fw-bold small text-espresso">Số lượng</label>
                        <div class="input-group">
                            <button type="button" class="btn btn-outline-secondary" onclick="stepPdQty(-1)" aria-label="Giảm">-</button>
                            <input type="number" name="soLuong" id="pdQty" value="1" min="1" max="99" class="form-control text-center fw-bold pc-num" onchange="recalcProductDetail()">
                            <button type="button" class="btn btn-outline-secondary" onclick="stepPdQty(1)" aria-label="Tăng">+</button>
                        </div>
                    </div>
                    <div class="col-sm-8">
                        <label class="form-label fw-bold small text-espresso">Ghi chú riêng pha chế</label>
                        <input type="text" name="ghiChuPhaChe" class="form-control" placeholder="Ví dụ: Ít sữa đặc, ly giấy, lấy muỗng...">
                    </div>
                </div>

                <div class="d-flex flex-wrap gap-2">
                    <button type="submit" class="btn btn-outline-coffee btn-lg rounded-pill px-4 fw-bold flex-fill"
                            onclick="document.getElementById('pdBuyNowInput').value='0'"
                            <c:if test="${empty sizes or drink.trangThai ne 'AVAILABLE'}">disabled</c:if>>
                        <i class="bi bi-bag-plus me-1"></i> Thêm vào Giỏ hàng
                    </button>
                    <button type="submit" class="btn btn-caramel btn-lg rounded-pill px-4 fw-bold flex-fill"
                            onclick="document.getElementById('pdBuyNowInput').value='1'"
                            <c:if test="${empty sizes or drink.trangThai ne 'AVAILABLE'}">disabled</c:if>>
                        <i class="bi bi-lightning-fill me-1"></i> Mua ngay &amp; Thanh toán
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Đánh giá công khai từ khách hàng -->
<section id="productReviews" class="card-poly p-4 mb-5">
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div>
            <h5 class="fw-bold text-espresso mb-0 font-display">
                <i class="bi bi-star-fill text-warning me-1"></i>Đánh giá từ Khách hàng
            </h5>
            <div class="small text-muted">Phản hồi thực tế từ khách hàng đã hoàn thành đơn có món này</div>
        </div>
        <span class="badge bg-mint-soft text-espresso border border-success-subtle rounded-pill px-3 py-1">
            <i class="bi bi-patch-check-fill text-success me-1"></i>Đơn hàng đã hoàn thành
        </span>
    </div>

    <c:choose>
        <c:when test="${ratingCount > 0}">
            <div class="row g-4 align-items-start">
                <div class="col-lg-4">
                    <div class="bg-cream rounded-4 border p-3">
                        <div class="text-center pb-3 mb-3 border-bottom">
                            <div class="display-5 fw-bold text-espresso pc-num mb-1">
                                ${ratingAvgText}<span class="fs-5 text-muted fw-normal">/5</span>
                            </div>
                            <div class="fs-5 mb-1">
                                <c:forEach begin="1" end="5" var="stIdx">
                                    <i class="bi ${stIdx <= ratingRoundedStars ? 'bi-star-fill text-warning' : 'bi-star text-muted opacity-50'}"></i>
                                </c:forEach>
                            </div>
                            <div class="small text-muted pc-num">${ratingCount} lượt đánh giá</div>
                        </div>
                        <div class="d-flex flex-column gap-1">
                            <c:forEach items="${starBreakdown}" var="sb">
                                <a href="${ctx}/khach-hang/san-pham?id=${drink.idSanPham}&star=${sb.star}#productReviews"
                                   class="d-flex align-items-center gap-2 small text-decoration-none px-2 py-1 rounded-3 ${selectedStar == sb.star ? 'bg-white border shadow-sm' : ''}">
                                    <span class="text-nowrap fw-semibold text-espresso pc-num" style="width:42px;">
                                        ${sb.star} <i class="bi bi-star-fill text-warning"></i>
                                    </span>
                                    <div class="progress flex-grow-1" style="height:8px;">
                                        <div class="progress-bar bg-warning" role="progressbar"
                                             style="width: ${sb.percent}%;"
                                             aria-valuenow="${sb.percent}" aria-valuemin="0" aria-valuemax="100"></div>
                                    </div>
                                    <span class="text-muted text-end pc-num" style="width:28px;">${sb.count}</span>
                                </a>
                            </c:forEach>
                        </div>
                    </div>
                </div>

                <div class="col-lg-8">
                    <!-- Thanh lọc theo từng sao -->
                    <div class="d-flex flex-wrap align-items-center gap-2 mb-3">
                        <a href="${ctx}/khach-hang/san-pham?id=${drink.idSanPham}#productReviews"
                           class="btn btn-sm rounded-pill px-3 ${selectedStar == 0 ? 'btn-coffee' : 'btn-outline-coffee'} pc-num">
                            Tất cả (${ratingCount})
                        </a>
                        <c:forEach items="${starBreakdown}" var="sb">
                            <a href="${ctx}/khach-hang/san-pham?id=${drink.idSanPham}&star=${sb.star}#productReviews"
                               class="btn btn-sm rounded-pill px-3 ${selectedStar == sb.star ? 'btn-coffee' : 'btn-outline-coffee'} pc-num">
                                ${sb.star} <i class="bi bi-star-fill text-warning"></i> (${sb.count})
                            </a>
                        </c:forEach>
                    </div>

                    <c:if test="${filteredReviewCount > 0}">
                        <div class="small text-muted mb-2 pc-num">
                            Hiển thị <strong class="text-espresso">${reviewDisplayFrom}–${reviewDisplayTo}</strong> / <strong class="text-espresso">${filteredReviewCount}</strong> đánh giá
                            <c:if test="${reviewTotalPages > 1}">(Trang ${reviewPage}/${reviewTotalPages})</c:if>
                        </div>
                    </c:if>

                    <c:choose>
                        <c:when test="${not empty productReviews}">
                            <div class="d-flex flex-column gap-3">
                                <c:forEach items="${productReviews}" var="rev">
                                    <div class="p-3 rounded-4 border bg-white">
                                        <div class="d-flex flex-wrap justify-content-between align-items-start gap-2 mb-2">
                                            <div class="d-flex align-items-center gap-2">
                                                <span class="rounded-circle bg-coffee text-white d-inline-flex align-items-center justify-content-center fw-bold flex-shrink-0"
                                                      style="width:38px;height:38px;font-size:0.95rem;">
                                                    <c:out value="${rev.avatarInitial}"/>
                                                </span>
                                                <div>
                                                    <div class="d-flex flex-wrap align-items-center gap-2">
                                                        <strong class="text-espresso small"><c:out value="${rev.customerName}"/></strong>
                                                        <span class="badge bg-cream text-espresso border rounded-pill" style="font-size:0.7rem;">
                                                            <c:out value="${rev.tier}"/>
                                                        </span>
                                                        <span class="small text-success fw-semibold" style="font-size:0.74rem;">
                                                            <i class="bi bi-patch-check-fill me-1"></i>Đã mua hàng
                                                        </span>
                                                    </div>
                                                    <div class="small text-muted" style="font-size:0.75rem;">
                                                        <c:if test="${not empty rev.sizeName}">
                                                            <c:out value="${rev.sizeName}"/> &bull;
                                                        </c:if>
                                                        <c:if test="${not empty rev.orderDate}">
                                                            <fmt:formatDate value="${rev.orderDate}" pattern="dd/MM/yyyy HH:mm"/>
                                                        </c:if>
                                                    </div>
                                                </div>
                                            </div>
                                            <div class="text-nowrap small">
                                                <c:forEach begin="1" end="5" var="rStar">
                                                    <i class="bi ${rStar <= rev.stars ? 'bi-star-fill text-warning' : 'bi-star text-muted opacity-25'}"></i>
                                                </c:forEach>
                                            </div>
                                        </div>
                                        <c:choose>
                                            <c:when test="${not empty rev.comment}">
                                                <p class="mb-0 text-espresso small" style="line-height:1.55;"><c:out value="${rev.comment}"/></p>
                                            </c:when>
                                            <c:otherwise>
                                                <p class="mb-0 text-muted fst-italic small">Khách hàng đã đánh giá ${rev.stars} sao cho món này.</p>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </c:forEach>
                            </div>

                            <c:if test="${reviewTotalPages > 1}">
                                <nav aria-label="Phân trang đánh giá sản phẩm" class="mt-3">
                                    <ul class="pagination pagination-sm justify-content-center mb-0">
                                        <c:url var="revPrevUrl" value="/khach-hang/san-pham">
                                            <c:param name="id" value="${drink.idSanPham}"/>
                                            <c:if test="${selectedStar > 0}"><c:param name="star" value="${selectedStar}"/></c:if>
                                            <c:param name="reviewPage" value="${reviewPage > 1 ? reviewPage - 1 : 1}"/>
                                        </c:url>
                                        <li class="page-item ${reviewPage <= 1 ? 'disabled' : ''}">
                                            <a class="page-link" href="${revPrevUrl}#productReviews"><i class="bi bi-chevron-left"></i> Trước</a>
                                        </li>
                                        <c:forEach begin="1" end="${reviewTotalPages}" var="rp">
                                            <c:url var="revPageUrl" value="/khach-hang/san-pham">
                                                <c:param name="id" value="${drink.idSanPham}"/>
                                                <c:if test="${selectedStar > 0}"><c:param name="star" value="${selectedStar}"/></c:if>
                                                <c:param name="reviewPage" value="${rp}"/>
                                            </c:url>
                                            <li class="page-item ${rp == reviewPage ? 'active' : ''}">
                                                <a class="page-link pc-num" href="${revPageUrl}#productReviews">${rp}</a>
                                            </li>
                                        </c:forEach>
                                        <c:url var="revNextUrl" value="/khach-hang/san-pham">
                                            <c:param name="id" value="${drink.idSanPham}"/>
                                            <c:if test="${selectedStar > 0}"><c:param name="star" value="${selectedStar}"/></c:if>
                                            <c:param name="reviewPage" value="${reviewPage < reviewTotalPages ? reviewPage + 1 : reviewTotalPages}"/>
                                        </c:url>
                                        <li class="page-item ${reviewPage >= reviewTotalPages ? 'disabled' : ''}">
                                            <a class="page-link" href="${revNextUrl}#productReviews">Sau <i class="bi bi-chevron-right"></i></a>
                                        </li>
                                    </ul>
                                </nav>
                            </c:if>
                        </c:when>
                        <c:otherwise>
                            <div class="p-4 rounded-4 border bg-cream text-center text-muted">
                                <i class="bi bi-funnel fs-3 d-block mb-2 text-caramel opacity-75"></i>
                                <div class="fw-semibold text-espresso mb-1">Chưa có đánh giá ${selectedStar} sao nào cho món này</div>
                                <a href="${ctx}/khach-hang/san-pham?id=${drink.idSanPham}#productReviews"
                                   class="btn btn-sm btn-outline-coffee rounded-pill px-3 mt-1">
                                    Xem tất cả đánh giá
                                </a>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </c:when>
        <c:otherwise>
            <div class="bg-cream rounded-4 border p-4 text-center text-muted">
                <i class="bi bi-chat-heart fs-2 d-block mb-2 text-caramel opacity-75"></i>
                <div class="fw-semibold text-espresso mb-1">Chưa có đánh giá nào cho món này</div>
                <div class="small">Hãy đặt món và chia sẻ cảm nhận của bạn sau khi đơn hàng hoàn thành nhé!</div>
            </div>
        </c:otherwise>
    </c:choose>
</section>

<!-- Món ngon cùng danh mục -->
<c:if test="${not empty relatedDrinks}">
<section class="mb-4">
    <h5 class="fw-bold text-espresso mb-3 font-display">Món Ngon Cùng Danh Mục</h5>
    <div class="row g-3">
        <c:forEach items="${relatedDrinks}" var="rel">
            <c:set var="relSizes" value="${sizeMap[rel.idSanPham]}"/>
            <c:set var="relRt" value="${ratingSummaryMap[rel.idSanPham]}"/>
            <div class="col-6 col-md-3">
                <a href="${ctx}/khach-hang/san-pham?id=${rel.idSanPham}" class="portal-drink-card text-decoration-none">
                    <div class="portal-drink-thumb" style="height:145px;">
                        <c:choose>
                            <c:when test="${not empty rel.hinhAnh and rel.hinhAnh.startsWith('http')}">
                                <img src="${rel.hinhAnh}" alt="<c:out value='${rel.tenSanPham}'/>"
                                     onerror="this.src='${ctx}/assets/img/no-image.svg'">
                            </c:when>
                            <c:when test="${not empty rel.hinhAnh and rel.hinhAnh.startsWith('/')}">
                                <img src="${ctx}${rel.hinhAnh}" alt="<c:out value='${rel.tenSanPham}'/>"
                                     onerror="this.src='${ctx}/assets/img/no-image.svg'">
                            </c:when>
                            <c:otherwise>
                                <img src="${ctx}/assets/img/no-image.svg" alt="<c:out value='${rel.tenSanPham}'/>">
                            </c:otherwise>
                        </c:choose>
                        <c:if test="${rel.laMonBanChay or rel.laMonMoi}">
                            <div class="portal-drink-badges">
                                <c:if test="${rel.laMonBanChay}">
                                    <span class="badge-bestseller"><i class="bi bi-fire me-1 text-warning"></i>Bán chạy</span>
                                </c:if>
                                <c:if test="${rel.laMonMoi}">
                                    <span class="badge-bestseller badge-new"><i class="bi bi-stars me-1"></i>Món mới</span>
                                </c:if>
                            </div>
                        </c:if>
                    </div>
                    <div class="p-3">
                        <div class="fw-bold text-espresso small"><c:out value="${rel.tenSanPham}"/></div>
                        <c:if test="${not empty relRt}">
                            <div class="small mt-1" style="font-size:0.74rem;">
                                <i class="bi bi-star-fill text-warning me-1"></i><strong class="text-espresso pc-num">${relRt.avgText}</strong>
                                <span class="text-muted pc-num">(${relRt.count})</span>
                            </div>
                        </c:if>
                        <c:if test="${not empty relSizes}">
                            <div class="text-caramel fw-bold small mt-1 pc-num">Từ <fmt:formatNumber value="${relSizes[0].giaBan}" type="number"/>đ</div>
                        </c:if>
                    </div>
                </a>
            </div>
        </c:forEach>
    </div>
</section>
</c:if>

<script>
function stepPdQty(delta) {
    const el = document.getElementById('pdQty');
    el.value = Math.max(1, (parseInt(el.value || '1', 10) || 1) + delta);
    recalcProductDetail();
}
function recalcProductDetail() {
    const sel = document.querySelector('.pd-size-rad:checked');
    const base = sel ? Number(sel.dataset.price || 0) : 0;
    let tp = 0;
    document.querySelectorAll('.pd-tp-cb:checked').forEach(cb => tp += Number(cb.dataset.price || 0));
    const qty = Math.max(1, parseInt(document.getElementById('pdQty').value || '1', 10) || 1);
    document.getElementById('pdTotalPreview').textContent = PolyCoffee.formatVnd((base + tp) * qty);
}
window.addEventListener('DOMContentLoaded', recalcProductDetail);
</script>

<jsp:include page="/views/layout/footer_portal.jsp"/>
