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
                <div class="rounded-4 overflow-hidden border position-relative bg-cream" style="height:360px;">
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
                    <c:if test="${drink.laMonBanChay}">
                        <span class="badge-bestseller fs-6 px-3 py-2"><i class="bi bi-fire me-1"></i>Bán chạy</span>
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
                <code><c:out value="${drink.maSanPham}"/></code>
            </div>
            <h2 class="fw-bold text-espresso mb-2 font-display"><c:out value="${drink.tenSanPham}"/></h2>
            <p class="text-muted mb-3"><c:out value="${drink.moTa}"/></p>

            <div class="p-3 rounded-4 bg-cream border mb-4 d-flex justify-content-between align-items-center">
                <div>
                    <div class="small text-muted">Đơn giá cấu hình đang chọn</div>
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

                <div class="row g-3 mb-4 align-items-end">
                    <div class="col-sm-4">
                        <label class="form-label fw-bold small text-espresso">Số lượng</label>
                        <div class="input-group">
                            <button type="button" class="btn btn-outline-secondary" onclick="stepPdQty(-1)" aria-label="Giảm">-</button>
                            <input type="number" name="soLuong" id="pdQty" value="1" min="1" class="form-control text-center fw-bold pc-num" onchange="recalcProductDetail()">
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

<!-- Món ngon cùng danh mục -->
<c:if test="${not empty relatedDrinks}">
<section class="mb-4">
    <h5 class="fw-bold text-espresso mb-3 font-display">Món Ngon Cùng Danh Mục</h5>
    <div class="row g-3">
        <c:forEach items="${relatedDrinks}" var="rel">
            <c:set var="relSizes" value="${sizeMap[rel.idSanPham]}"/>
            <div class="col-6 col-md-3">
                <a href="${ctx}/khach-hang/san-pham?id=${rel.idSanPham}" class="portal-drink-card text-decoration-none">
                    <div class="portal-drink-thumb" style="height:145px;">
                        <c:choose>
                            <c:when test="${not empty rel.hinhAnh and rel.hinhAnh.startsWith('/')}">
                                <img src="${ctx}${rel.hinhAnh}" alt="<c:out value='${rel.tenSanPham}'/>"
                                     onerror="this.src='${ctx}/assets/img/no-image.svg'">
                            </c:when>
                            <c:otherwise>
                                <img src="${ctx}/assets/img/no-image.svg" alt="<c:out value='${rel.tenSanPham}'/>">
                            </c:otherwise>
                        </c:choose>
                    </div>
                    <div class="p-3">
                        <div class="fw-bold text-espresso small"><c:out value="${rel.tenSanPham}"/></div>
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
