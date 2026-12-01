<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%-- @author Kiệt (Nhóm PolyCoffee - JAV102) --%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/views/layout/header_portal.jsp"/>

<nav aria-label="breadcrumb" class="mb-3 small">
    <ol class="breadcrumb mb-0">
        <li class="breadcrumb-item"><a href="${ctx}/trang-chu" class="text-decoration-none text-espresso">Trang chủ</a></li>
        <li class="breadcrumb-item"><a href="${ctx}/san-pham" class="text-decoration-none text-espresso">Sản phẩm</a></li>
        <c:if test="${not empty category}">
            <li class="breadcrumb-item"><a href="${ctx}/san-pham?categoryId=${category.idDanhMuc}" class="text-decoration-none text-espresso"><c:out value="${category.tenDanhMuc}"/></a></li>
        </c:if>
        <li class="breadcrumb-item active" aria-current="page"><c:out value="${drink.tenSanPham}"/></li>
    </ol>
</nav>

<div class="card-poly p-3 p-md-4 mb-5">
    <div class="row g-4 align-items-start">
        <div class="col-lg-5">
            <div class="rounded-4 overflow-hidden position-relative border bg-mint-soft" style="height:360px;">
                <c:choose>
                    <c:when test="${not empty drink.hinhAnh and drink.hinhAnh.startsWith('http')}">
                        <img src="${drink.hinhAnh}" alt="<c:out value='${drink.tenSanPham}'/>" class="w-100 h-100 object-fit-cover"
                             onerror="this.src='${ctx}/assets/img/drink-default.jpg'">
                    </c:when>
                    <c:when test="${not empty drink.hinhAnh and drink.hinhAnh.startsWith('/')}">
                        <img src="${ctx}${drink.hinhAnh}" alt="<c:out value='${drink.tenSanPham}'/>" class="w-100 h-100 object-fit-cover"
                             onerror="this.src='${ctx}/assets/img/drink-default.jpg'">
                    </c:when>
                    <c:otherwise>
                        <img src="${ctx}/assets/img/drink-default.jpg" alt="<c:out value='${drink.tenSanPham}'/>" class="w-100 h-100 object-fit-cover">
                    </c:otherwise>
                </c:choose>
                <div class="position-absolute top-0 start-0 p-3 d-flex gap-2 flex-wrap">
                    <c:if test="${drink.laMonBanChay}">
                        <span class="badge bg-espresso px-3 py-2"><i class="bi bi-fire me-1" style="color:#7CE7C6;"></i>Bán chạy</span>
                    </c:if>
                    <c:if test="${drink.laMonMoi}">
                        <span class="badge bg-caramel text-white px-3 py-2"><i class="bi bi-stars me-1"></i>Món mới</span>
                    </c:if>
                </div>
            </div>
        </div>

        <div class="col-lg-7">
            <div class="d-flex flex-wrap align-items-center gap-2 mb-2">
                <code><c:out value="${drink.maSanPham}"/></code>
                <c:if test="${not empty category}">
                    <a href="${ctx}/san-pham?categoryId=${category.idDanhMuc}" class="badge bg-mint-soft text-espresso border border-success-subtle text-decoration-none">
                        <c:out value="${category.tenDanhMuc}"/>
                    </a>
                </c:if>
                <span class="badge ${drink.trangThai eq 'AVAILABLE' ? 'bg-success-subtle text-success border border-success-subtle' : 'bg-warning-subtle text-dark border'}">
                    ${drink.trangThai eq 'AVAILABLE' ? 'Đang phục vụ' : 'Tạm hết món'}
                </span>
            </div>

            <h2 class="fw-bold text-espresso mb-2 font-display"><c:out value="${drink.tenSanPham}"/></h2>
            <p class="text-muted mb-4">
                <c:out value="${not empty drink.moTa ? drink.moTa : 'Thức uống pha chế thủ công từ nguyên liệu tuyển chọn mỗi ngày tại PolyCoffee.'}"/>
            </p>

            <!-- Bảng chọn Kích cỡ S / M / L (Tính giá dự kiến) -->
            <div class="mb-4">
                <div class="fw-bold text-espresso small mb-2">1. Chọn Kích cỡ (Size S / M / L)</div>
                <div class="option-pill-group">
                    <c:forEach items="${sizes}" var="kc" varStatus="st">
                        <input type="radio" class="btn-check detail-size-radio" name="selectedSize" id="sizeOpt_${kc.idKichCoSp}"
                               value="${kc.giaBan}" ${st.first ? 'checked' : ''}
                               ${kc.trangThai eq 'OUT_OF_STOCK' ? 'disabled' : ''} onchange="recalcProductDetailPrice()">
                        <label class="btn" for="sizeOpt_${kc.idKichCoSp}">
                            <c:out value="${kc.tenKichCo}"/> — <span class="pc-num"><fmt:formatNumber value="${kc.giaBan}" type="number"/>đ</span>
                            <c:if test="${kc.trangThai eq 'OUT_OF_STOCK'}"> (Hết)</c:if>
                        </label>
                    </c:forEach>
                </div>
            </div>

            <c:if test="${drink.choPhepDuongDa}">
                <div class="row g-3 mb-4">
                    <div class="col-sm-6">
                        <div class="fw-bold text-espresso small mb-2">2. Mức Đường</div>
                        <div class="option-pill-group">
                            <input type="radio" class="btn-check" name="sugarOpt" id="sg100" checked>
                            <label class="btn" for="sg100">100% Đường</label>
                            <input type="radio" class="btn-check" name="sugarOpt" id="sg70">
                            <label class="btn" for="sg70">70%</label>
                            <input type="radio" class="btn-check" name="sugarOpt" id="sg50">
                            <label class="btn" for="sg50">50%</label>
                            <input type="radio" class="btn-check" name="sugarOpt" id="sg0">
                            <label class="btn" for="sg0">Không đường</label>
                        </div>
                    </div>
                    <div class="col-sm-6">
                        <div class="fw-bold text-espresso small mb-2">3. Mức Đá</div>
                        <div class="option-pill-group">
                            <input type="radio" class="btn-check" name="iceOpt" id="ice100" checked>
                            <label class="btn" for="ice100">Đá vừa</label>
                            <input type="radio" class="btn-check" name="iceOpt" id="ice70">
                            <label class="btn" for="ice70">Ít đá</label>
                            <input type="radio" class="btn-check" name="iceOpt" id="ice0">
                            <label class="btn" for="ice0">Không đá</label>
                        </div>
                    </div>
                </div>
            </c:if>

            <c:if test="${drink.choPhepTopping and not empty toppings}">
                <div class="mb-4">
                    <div class="fw-bold text-espresso small mb-2">Topping thêm kèm (tùy chọn)</div>
                    <div class="row g-2">
                        <c:forEach items="${toppings}" var="tp">
                            <div class="col-sm-6">
                                <label class="topping-tile">
                                    <span class="d-flex align-items-center gap-2 min-w-0">
                                        <input type="checkbox" class="form-check-input m-0 detail-topping-cb"
                                               value="${tp.giaTopping}" onchange="recalcProductDetailPrice()">
                                        <span class="fw-semibold text-espresso text-truncate"><c:out value="${tp.tenTopping}"/></span>
                                    </span>
                                    <span class="fw-bold text-caramel pc-num text-nowrap">+<fmt:formatNumber value="${tp.giaTopping}" type="number"/>đ</span>
                                </label>
                            </div>
                        </c:forEach>
                    </div>
                </div>
            </c:if>

            <!-- Tạm tính giá -->
            <div class="p-3 rounded-4 v22-card-mint d-flex flex-wrap justify-content-between align-items-center gap-3">
                <div>
                    <div class="small text-muted fw-semibold">Giá tham khảo (theo Size &amp; Topping đã chọn)</div>
                    <div class="fs-3 fw-bold text-espresso pc-num lh-sm" id="detailPricePreview">
                        <c:choose>
                            <c:when test="${not empty sizes}"><fmt:formatNumber value="${sizes[0].giaBan}" type="number"/>đ</c:when>
                            <c:otherwise>Liên hệ</c:otherwise>
                        </c:choose>
                    </div>
                </div>
                <div class="d-flex flex-wrap gap-2">
                    <a href="${ctx}/san-pham" class="btn btn-coffee rounded-pill px-4 fw-bold">
                        &larr; Quay lại Sản phẩm
                    </a>
                    <c:if test="${not empty sessionScope.user and sessionScope.user.vaiTro eq 'ADMIN'}">
                        <a href="${ctx}/manager/drinks/edit?id=${drink.idSanPham}" class="btn btn-outline-coffee rounded-pill px-3">
                            <i class="bi bi-pencil-square me-1"></i>Chỉnh sửa món
                        </a>
                    </c:if>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Sản phẩm cùng danh mục -->
<c:if test="${not empty relatedDrinks}">
    <section class="mb-4">
        <div class="d-flex justify-content-between align-items-center mb-3">
            <h4 class="fw-bold text-espresso mb-0 font-display">Sản phẩm cùng danh mục</h4>
            <a href="${ctx}/san-pham?categoryId=${drink.idDanhMuc}" class="small fw-bold text-caramel text-decoration-none">Xem thêm &rarr;</a>
        </div>
        <div class="row g-3">
            <c:forEach items="${relatedDrinks}" var="rel">
                <c:set var="relSizes" value="${relatedSizeMap[rel.idSanPham]}"/>
                <div class="col-12 col-sm-6 col-md-4">
                    <div class="portal-drink-card">
                        <a href="${ctx}/san-pham/chi-tiet?id=${rel.idSanPham}" class="portal-drink-thumb text-decoration-none">
                            <c:choose>
                                <c:when test="${not empty rel.hinhAnh and rel.hinhAnh.startsWith('/')}">
                                    <img src="${ctx}${rel.hinhAnh}" alt="<c:out value='${rel.tenSanPham}'/>" onerror="this.src='${ctx}/assets/img/drink-default.jpg'">
                                </c:when>
                                <c:otherwise>
                                    <img src="${ctx}/assets/img/drink-default.jpg" alt="<c:out value='${rel.tenSanPham}'/>">
                                </c:otherwise>
                            </c:choose>
                        </a>
                        <div class="p-3 d-flex flex-column justify-content-between flex-grow-1">
                            <div>
                                <h6 class="fw-bold text-espresso mb-1"><c:out value="${rel.tenSanPham}"/></h6>
                                <p class="small text-muted mb-2" style="font-size:0.8rem;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden;">
                                    <c:out value="${rel.moTa}"/>
                                </p>
                            </div>
                            <div class="d-flex justify-content-between align-items-center pt-2 border-top">
                                <span class="portal-drink-price pc-num">
                                    <c:choose>
                                        <c:when test="${not empty relSizes}"><fmt:formatNumber value="${relSizes[0].giaBan}" type="number"/>đ</c:when>
                                        <c:otherwise>Liên hệ</c:otherwise>
                                    </c:choose>
                                </span>
                                <a href="${ctx}/san-pham/chi-tiet?id=${rel.idSanPham}" class="btn btn-sm btn-outline-coffee rounded-pill px-3">Chi tiết</a>
                            </div>
                        </div>
                    </div>
                </div>
            </c:forEach>
        </div>
    </section>
</c:if>

<script>
function recalcProductDetailPrice() {
    const sizeEl = document.querySelector('.detail-size-radio:checked');
    let base = sizeEl ? Number(sizeEl.value || 0) : 0;
    let extra = 0;
    document.querySelectorAll('.detail-topping-cb:checked').forEach(function (cb) {
        extra += Number(cb.value || 0);
    });
    const el = document.getElementById('detailPricePreview');
    if (el && base > 0) {
        el.textContent = PolyCoffee.formatVnd(base + extra);
    }
}
window.addEventListener('DOMContentLoaded', recalcProductDetailPrice);
</script>

<jsp:include page="/views/layout/footer_portal.jsp"/>
