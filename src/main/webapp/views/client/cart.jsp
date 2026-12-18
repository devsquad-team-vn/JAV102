<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%-- @author Nam (Nhóm PolyCoffee - JAV102) --%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/views/layout/header_portal.jsp"/>

<div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
    <div>
        <h3 class="fw-bold text-espresso mb-0 font-display"><i class="bi bi-bag-heart-fill text-caramel me-2"></i>Giỏ Hàng Của Bạn</h3>
        <div class="small text-muted">Tích chọn các món muốn mua, chỉnh số lượng hoặc nhấn Mua hàng để chuyển sang trang Thanh toán</div>
    </div>
    <div class="d-flex gap-2">
        <a href="${ctx}/khach-hang/menu" class="btn btn-sm btn-outline-coffee rounded-pill px-3">
            <i class="bi bi-plus-circle me-1"></i>Chọn thêm món
        </a>
        <a href="${ctx}/khach-hang/don-hang" class="btn btn-sm btn-light border rounded-pill px-3">
            <i class="bi bi-box-seam me-1"></i>Xem Đơn mua
        </a>
    </div>
</div>

<!-- Flash Alerts -->
<c:choose>
    <c:when test="${param.msg eq 'added'}"><div class="alert alert-success py-2 small">Đã thêm món vào Giỏ hàng thành công!</div></c:when>
    <c:when test="${param.msg eq 'reordered'}"><div class="alert alert-success py-2 small">Đã đưa toàn bộ món từ đơn cũ vào Giỏ hàng!</div></c:when>
    <c:when test="${param.msg eq 'qty_updated'}"><div class="alert alert-info py-2 small">Đã cập nhật số lượng món trong Giỏ hàng.</div></c:when>
    <c:when test="${param.msg eq 'no_selection'}"><div class="alert alert-warning py-2 small">Vui lòng tích chọn ít nhất 1 món trong Giỏ hàng trước khi bấm Mua hàng!</div></c:when>
    <c:when test="${param.msg eq 'qr_cancelled'}"><div class="alert alert-warning py-2 small"><i class="bi bi-arrow-counterclockwise me-1"></i>Giao dịch QR chưa hoàn tất nên đơn chưa gửi lên quầy POS — các món đã được giữ nguyên / trả về Giỏ hàng.</div></c:when>
    <c:when test="${param.msg eq 'empty'}"><div class="alert alert-warning py-2 small">Giỏ hàng đang trống. Vui lòng chọn món trước khi thanh toán.</div></c:when>
</c:choose>
<c:if test="${priceUpdatedNotice or param.msg eq 'price_changed'}">
    <div class="alert alert-warning py-2 small"><i class="bi bi-exclamation-triangle-fill me-1"></i>Giá bán hoặc trạng thái phục vụ của một số món trong giỏ hàng vừa được quán cập nhật theo thực đơn mới nhất. Vui lòng kiểm tra lại trước khi thanh toán.</div>
</c:if>

<div class="card-poly p-4 mb-5 pb-4">
    <div class="d-flex flex-wrap justify-content-between align-items-center pb-3 mb-3 border-bottom gap-2">
        <div class="d-flex align-items-center gap-3">
            <c:if test="${not empty sessionScope.clientCart}">
                <label class="d-flex align-items-center gap-2 fw-bold text-espresso cursor-pointer mb-0">
                    <input type="checkbox" id="selectAllTopCb" class="form-check-input" checked onchange="toggleAllCartItems(this.checked)">
                    <span>Chọn tất cả (${sessionScope.clientCart.size()} món • ${sessionScope.cartTotalItems} ly)</span>
                </label>
            </c:if>
            <c:if test="${empty sessionScope.clientCart}">
                <h5 class="fw-bold text-espresso mb-0">Giỏ hàng trống</h5>
            </c:if>
        </div>
        <c:if test="${not empty sessionScope.clientCart}">
            <form action="${ctx}/khach-hang/dat-mon" method="post" class="m-0">
                <input type="hidden" name="action" value="clear">
                <button type="submit" class="btn btn-sm btn-outline-danger rounded-pill"
                        onclick="return confirm('Xóa toàn bộ món trong giỏ hàng?');">
                    <i class="bi bi-trash"></i> Xóa sạch giỏ
                </button>
            </form>
        </c:if>
    </div>

    <c:choose>
        <c:when test="${empty sessionScope.clientCart}">
            <div class="text-center py-5">
                <i class="bi bi-bag-x fs-1 text-coffee opacity-50 d-block mb-2"></i>
                <h5 class="fw-bold text-espresso">Giỏ hàng của bạn đang trống</h5>
                <p class="small text-muted mb-3">Bạn có thể thêm nhiều món vào giỏ hàng để đặt chung hoặc bấm Mua ngay tại trang chi tiết món.</p>
                <a href="${ctx}/khach-hang/menu" class="btn btn-caramel rounded-pill px-4 fw-bold">
                    Khám phá Thực đơn &rarr;
                </a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="d-flex flex-column gap-3 mb-4">
                <c:forEach items="${sessionScope.clientCart}" var="item" varStatus="st">
                    <c:set var="d" value="${item.detail}"/>
                    <c:set var="kc" value="${sizeDetailMap[d.idKichCoSp]}"/>
                    <c:set var="imgPath" value="${drinkImageMap[kc.idSanPham]}"/>
                    <c:set var="lineTotal" value="${d.soLuong * (d.donGiaChot + d.tongTienTopping)}"/>
                    <div class="border rounded-4 p-3 bg-white shadow-sm">
                        <div class="row g-3 align-items-center">
                            <div class="col-auto">
                                <input type="checkbox" form="prepareCheckoutForm" name="selectedIndices"
                                       value="${st.index}" checked
                                       class="form-check-input cart-item-cb fs-5"
                                       data-qty="${d.soLuong}" data-total="${lineTotal}"
                                       onchange="recalcCartSelection()">
                            </div>
                            <div class="col-auto">
                                <a href="${ctx}/khach-hang/san-pham?id=${kc.idSanPham}" class="d-block rounded-3 overflow-hidden border bg-cream" style="height:66px;width:66px;">
                                    <c:choose>
                                        <c:when test="${not empty imgPath and imgPath.startsWith('http')}">
                                            <img src="${imgPath}" alt="" class="w-100 h-100 object-fit-cover" onerror="this.src='${ctx}/assets/img/no-image.svg'">
                                        </c:when>
                                        <c:when test="${not empty imgPath and imgPath.startsWith('/')}">
                                            <img src="${ctx}${imgPath}" alt="" class="w-100 h-100 object-fit-cover" onerror="this.src='${ctx}/assets/img/no-image.svg'">
                                        </c:when>
                                        <c:otherwise>
                                            <img src="${ctx}/assets/img/no-image.svg" alt="" class="w-100 h-100 object-fit-cover">
                                        </c:otherwise>
                                    </c:choose>
                                </a>
                            </div>
                            <div class="col-12 col-sm">
                                <a href="${ctx}/khach-hang/san-pham?id=${kc.idSanPham}" class="fw-bold text-espresso text-decoration-none d-block">
                                    <c:out value="${drinkNameMap[kc.idSanPham]}"/>
                                </a>
                                <span class="badge bg-caramel-soft text-espresso border my-1">${kc.tenKichCo}</span>
                                <c:if test="${not empty d.mucDuong or not empty d.mucDa}">
                                    <div class="small text-muted">
                                        <c:if test="${not empty d.mucDuong}">Đường: <strong>${d.mucDuong}</strong></c:if>
                                        <c:if test="${not empty d.mucDuong and not empty d.mucDa}"> • </c:if>
                                        <c:if test="${not empty d.mucDa}">Đá: <strong>${d.mucDa}</strong></c:if>
                                    </div>
                                </c:if>
                                <c:if test="${not empty item.toppings}">
                                    <div class="small text-coffee">
                                        + Topping:
                                        <c:forEach items="${item.toppings}" var="tp" varStatus="ts">
                                            <c:out value="${tp.tenTopping}"/><c:if test="${!ts.last}">, </c:if>
                                        </c:forEach>
                                    </div>
                                </c:if>
                                <c:if test="${not empty d.ghiChuPhaChe}">
                                    <div class="small text-muted fst-italic">Ghi chú: <c:out value="${d.ghiChuPhaChe}"/></div>
                                </c:if>
                            </div>
                            <div class="col-6 col-sm-3">
                                <div class="small text-muted mb-1">
                                    <fmt:formatNumber value="${d.donGiaChot + d.tongTienTopping}" type="number"/>đ / ly
                                </div>
                                <div class="d-flex align-items-center gap-1">
                                    <form action="${ctx}/khach-hang/dat-mon" method="post" class="m-0">
                                        <input type="hidden" name="action" value="update-qty">
                                        <input type="hidden" name="index" value="${st.index}">
                                        <input type="hidden" name="soLuong" value="${d.soLuong - 1}">
                                        <button type="submit" class="btn btn-sm btn-outline-secondary px-2">-</button>
                                    </form>
                                    <span class="px-2 fw-bold">${d.soLuong}</span>
                                    <form action="${ctx}/khach-hang/dat-mon" method="post" class="m-0">
                                        <input type="hidden" name="action" value="update-qty">
                                        <input type="hidden" name="index" value="${st.index}">
                                        <input type="hidden" name="soLuong" value="${d.soLuong + 1}">
                                        <button type="submit" class="btn btn-sm btn-outline-secondary px-2">+</button>
                                    </form>
                                </div>
                            </div>
                            <div class="col-6 col-sm-2 text-end">
                                <div class="fw-bold text-caramel fs-6 mb-1">
                                    <fmt:formatNumber value="${lineTotal}" type="number"/>đ
                                </div>
                                <form action="${ctx}/khach-hang/dat-mon" method="post" class="m-0">
                                    <input type="hidden" name="action" value="remove">
                                    <input type="hidden" name="index" value="${st.index}">
                                    <button type="submit" class="btn btn-link btn-sm text-danger p-0 text-decoration-none">
                                        <i class="bi bi-trash"></i> Xóa
                                    </button>
                                </form>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>

            <!-- Sticky Checkout Footer Bar -->
            <form action="${ctx}/khach-hang/dat-mon" method="post" id="prepareCheckoutForm"
                  class="p-3 rounded-4 bg-cream border border-warning-subtle d-flex flex-wrap justify-content-between align-items-center gap-3 sticky-bottom shadow-sm">
                <input type="hidden" name="action" value="prepare-checkout">
                <div class="d-flex align-items-center gap-3">
                    <label class="d-flex align-items-center gap-2 small fw-semibold cursor-pointer mb-0">
                        <input type="checkbox" id="selectAllBottomCb" class="form-check-input" checked onchange="toggleAllCartItems(this.checked)">
                        <span>Chọn tất cả</span>
                    </label>
                    <span class="text-muted small">Đã chọn <strong id="selLineCount" class="text-espresso">${sessionScope.clientCart.size()}</strong> món (<strong id="selDrinkQty">${sessionScope.cartTotalItems}</strong> ly)</span>
                </div>
                <div class="d-flex align-items-center gap-3 ms-auto">
                    <div class="text-end">
                        <span class="small text-muted">Tổng thanh toán:</span>
                        <div class="fs-4 fw-bold text-caramel lh-1" id="selSubtotalDisplay">
                            <fmt:formatNumber value="${cartSubtotal}" type="number"/>đ
                        </div>
                    </div>
                    <button type="submit" id="btnProceedCheckout" class="btn btn-coffee btn-lg px-4 fw-bold rounded-pill">
                        Mua hàng (<span id="btnCheckoutQty">${sessionScope.cartTotalItems}</span>) &rarr;
                    </button>
                </div>
            </form>
        </c:otherwise>
    </c:choose>
</div>

<script>
function toggleAllCartItems(checked) {
    document.querySelectorAll('.cart-item-cb').forEach(cb => cb.checked = checked);
    const t = document.getElementById('selectAllTopCb');
    const b = document.getElementById('selectAllBottomCb');
    if (t) t.checked = checked;
    if (b) b.checked = checked;
    recalcCartSelection();
}

function recalcCartSelection() {
    const lineCountEl = document.getElementById('selLineCount');
    if (!lineCountEl) return;
    const cbs = document.querySelectorAll('.cart-item-cb');
    let lines = 0, qty = 0, total = 0, allChecked = true;
    cbs.forEach(function (cb) {
        if (cb.checked) {
            lines++;
            qty += Number(cb.dataset.qty || 0);
            total += Number(cb.dataset.total || 0);
        } else {
            allChecked = false;
        }
    });
    const t = document.getElementById('selectAllTopCb');
    const b = document.getElementById('selectAllBottomCb');
    if (t) t.checked = (cbs.length > 0 && allChecked);
    if (b) b.checked = (cbs.length > 0 && allChecked);

    lineCountEl.textContent = lines;
    document.getElementById('selDrinkQty').textContent = qty;
    document.getElementById('btnCheckoutQty').textContent = qty;
    document.getElementById('selSubtotalDisplay').textContent = PolyCoffee.formatVnd(total);
    document.getElementById('btnProceedCheckout').disabled = (lines === 0);
}
window.addEventListener('DOMContentLoaded', recalcCartSelection);
</script>

<jsp:include page="/views/layout/footer_portal.jsp"/>
