<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/views/layout/header_portal.jsp"/>

<div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
    <div>
        <h3 class="fw-bold text-espresso mb-0 font-display"><i class="bi bi-cup-hot-fill text-caramel me-2"></i>Thực Đơn Click &amp; Collect</h3>
        <div class="small text-muted">Chọn món để xem chi tiết hương vị hoặc tùy biến nhanh Size • Đường • Đá • Topping</div>
    </div>
    <div class="d-flex align-items-center gap-2">
        <a href="${ctx}/khach-hang/gio-hang" class="btn btn-sm btn-caramel rounded-pill px-3">
            <i class="bi bi-bag-heart-fill me-1"></i>Giỏ hàng (${not empty sessionScope.cartTotalItems ? sessionScope.cartTotalItems : 0})
        </a>
        <a href="${ctx}/khach-hang/don-hang" class="btn btn-sm btn-outline-coffee rounded-pill px-3">
            <i class="bi bi-box-seam me-1"></i>Đơn đang đặt
        </a>
    </div>
</div>

<!-- Alerts -->
<c:choose>
    <c:when test="${param.msg eq 'added'}">
        <div class="alert alert-success py-2 small d-flex justify-content-between align-items-center">
            <span><i class="bi bi-check-circle-fill me-1"></i>Đã thêm vào giỏ hàng (các món giống cấu hình đã được tự động gộp số lượng)!</span>
            <a href="${ctx}/khach-hang/gio-hang" class="btn btn-sm btn-success fw-bold">Xem Giỏ hàng &amp; Thanh toán &rarr;</a>
        </div>
    </c:when>
    <c:when test="${param.msg eq 'empty'}"><div class="alert alert-warning py-2 small">Giỏ hàng đang trống. Hãy chọn ít nhất 1 món!</div></c:when>
</c:choose>

<!-- Filter & Search Bar -->
<div class="card-poly p-3 mb-4">
    <div class="d-flex flex-wrap gap-2 justify-content-between align-items-center">
        <div class="d-flex flex-wrap gap-2">
            <a href="${ctx}/khach-hang/menu" class="btn btn-sm rounded-pill ${categoryId == 0 ? 'btn-coffee' : 'btn-outline-coffee'}">Tất cả</a>
            <c:forEach items="${categories}" var="cat">
                <a href="${ctx}/khach-hang/menu?categoryId=${cat.idDanhMuc}"
                   class="btn btn-sm rounded-pill ${categoryId == cat.idDanhMuc ? 'btn-coffee' : 'btn-outline-coffee'}">
                    <c:out value="${cat.tenDanhMuc}"/>
                </a>
            </c:forEach>
        </div>
        <form action="${ctx}/khach-hang/menu" method="get" class="d-flex gap-1">
            <input type="text" name="keyword" value="<c:out value='${keyword}'/>" class="form-control form-control-sm" placeholder="Tìm món...">
            <button type="submit" class="btn btn-sm btn-coffee"><i class="bi bi-search"></i></button>
        </form>
    </div>
</div>

<!-- Full-width 4-Column Drink Grid -->
<div class="row g-3 mb-5">
    <c:forEach items="${menuDrinks}" var="sp">
        <c:set var="sizes" value="${sizeMap[sp.idSanPham]}"/>
        <c:if test="${not empty sizes}">
            <div class="col-6 col-md-4 col-lg-3">
                <div class="portal-drink-card">
                    <a href="${ctx}/khach-hang/san-pham?id=${sp.idSanPham}" class="portal-drink-thumb text-decoration-none">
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
                        <c:if test="${sp.laMonBanChay}"><span class="badge-bestseller"><i class="bi bi-fire"></i> Best Seller</span></c:if>
                        <c:if test="${not sp.laMonBanChay and sp.laMonMoi}"><span class="badge-bestseller" style="background:#15803D;">Món mới</span></c:if>
                        <span class="portal-price-pill">Từ <fmt:formatNumber value="${sizes[0].giaBan}" type="number"/>đ</span>
                    </a>
                    <div class="p-3 d-flex flex-column justify-content-between flex-grow-1">
                        <div>
                            <div class="d-flex justify-content-between align-items-start gap-1 mb-1">
                                <a href="${ctx}/khach-hang/san-pham?id=${sp.idSanPham}" class="text-decoration-none">
                                    <h6 class="fw-bold text-espresso mb-0"><c:out value="${sp.tenSanPham}"/></h6>
                                </a>
                                <span class="badge bg-cream text-muted border flex-shrink-0" style="font-size:0.68rem;">${sizes.size()} size</span>
                            </div>
                            <p class="small text-muted mb-3" style="font-size:0.78rem;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden;">
                                <c:out value="${sp.moTa}"/>
                            </p>
                        </div>
                        <div>
                            <div class="d-flex gap-1 align-items-center">
                                <a href="${ctx}/khach-hang/san-pham?id=${sp.idSanPham}"
                                   class="btn btn-sm btn-outline-coffee rounded-pill px-2" title="Xem chi tiết">
                                    <i class="bi bi-eye"></i>
                                </a>
                                <button type="button" class="btn btn-sm btn-coffee rounded-pill flex-fill"
                                        data-name="<c:out value='${sp.tenSanPham}'/>"
                                        data-sugar="${sp.choPhepDuongDa}"
                                        data-topping="${sp.choPhepTopping}"
                                        onclick="openWebCustomize(this)">
                                    <i class="bi bi-sliders"></i> Tùy biến
                                </button>
                                <form action="${ctx}/khach-hang/dat-mon" method="post" class="flex-fill m-0">
                                    <input type="hidden" name="action" value="add">
                                    <input type="hidden" name="buyNow" value="1">
                                    <input type="hidden" name="idKichCoSp" value="${sizes[0].idKichCoSp}">
                                    <input type="hidden" name="soLuong" value="1">
                                    <input type="hidden" name="mucDuong" value="${sp.choPhepDuongDa ? '100%' : 'Không áp dụng'}">
                                    <input type="hidden" name="mucDa" value="${sp.choPhepDuongDa ? '100%' : 'Không áp dụng'}">
                                    <button type="submit" class="btn btn-sm btn-caramel rounded-pill w-100 fw-bold">
                                        <i class="bi bi-lightning-fill"></i> Mua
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
        <div class="col-12">
            <div class="card-poly p-5 text-center text-muted">Không tìm thấy đồ uống nào phù hợp.</div>
        </div>
    </c:if>
</div>

<!-- Floating Bottom Bar: Cart & Active Order Shortcut -->
<c:if test="${sessionScope.cartTotalItems > 0 or not empty sessionScope.lastWebOrder}">
<div class="position-sticky bottom-0 pb-3" style="z-index:1020;">
    <div class="card-poly p-3 shadow-lg border-warning d-flex flex-wrap justify-content-between align-items-center gap-2"
         style="background:rgba(43,26,23,0.96);color:#fff;">
        <div class="d-flex align-items-center gap-3">
            <span class="rounded-circle bg-warning text-dark d-inline-flex align-items-center justify-content-center fw-bold"
                  style="width:38px;height:38px;">
                ${not empty sessionScope.cartTotalItems ? sessionScope.cartTotalItems : 0}
            </span>
            <div>
                <div class="fw-bold small">Giỏ hàng hiện tại: <span class="text-warning fs-6"><fmt:formatNumber value="${cartSubtotal}" type="number"/>đ</span></div>
                <div class="small opacity-75">Các ly giống cấu hình đã được tự động gộp nhóm</div>
            </div>
        </div>
        <div class="d-flex flex-wrap gap-2">
            <c:if test="${not empty sessionScope.lastWebOrder}">
                <a href="${ctx}/khach-hang/don-hang?id=${sessionScope.lastWebOrder.idDonHang}"
                   class="btn btn-sm btn-outline-light rounded-pill px-3">
                    <i class="bi bi-box-seam me-1"></i>Đơn #${sessionScope.lastWebOrder.maDonHang} (${sessionScope.lastWebOrder.trangThaiDon})
                </a>
            </c:if>
            <c:if test="${sessionScope.cartTotalItems > 0}">
                <a href="${ctx}/khach-hang/gio-hang" class="btn btn-sm btn-caramel rounded-pill px-4 fw-bold">
                    Xem Giỏ hàng &amp; Thanh toán &rarr;
                </a>
            </c:if>
        </div>
    </div>
</div>
</c:if>

<!-- Quick Customize Modal -->
<div class="modal fade" id="webCustomizeModal" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow-lg rounded-4">
            <form action="${ctx}/khach-hang/dat-mon" method="post">
                <input type="hidden" name="action" value="add">
                <input type="hidden" name="returnTo" value="menu">
                <input type="hidden" name="buyNow" id="webModalBuyNowInput" value="0">
                <div class="modal-header bg-cream">
                    <h5 class="modal-title fw-bold text-espresso" id="webCustTitle">Tùy biến thức uống</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label small fw-bold">Chọn kích cỡ</label>
                        <div id="webSizeGroup" class="d-flex flex-wrap gap-2"></div>
                    </div>
                    <div id="webSugarIceBox" class="row g-2 mb-3">
                        <div class="col-6">
                            <label class="form-label small fw-bold">Mức Đường</label>
                            <select name="mucDuong" class="form-select form-select-sm">
                                <option value="100%">100%</option>
                                <option value="70%">70%</option>
                                <option value="50%">50%</option>
                                <option value="30%">30%</option>
                                <option value="0%">0%</option>
                            </select>
                        </div>
                        <div class="col-6">
                            <label class="form-label small fw-bold">Mức Đá</label>
                            <select name="mucDa" class="form-select form-select-sm">
                                <option value="100%">100%</option>
                                <option value="70%">70%</option>
                                <option value="50%">50%</option>
                                <option value="0%">0%</option>
                                <option value="Đá riêng">Đá riêng</option>
                            </select>
                        </div>
                    </div>
                    <div id="webToppingBox" class="mb-3">
                        <label class="form-label small fw-bold">Topping thêm</label>
                        <div class="row g-2">
                            <c:forEach items="${availableToppings}" var="tp">
                                <div class="col-6">
                                    <label class="border rounded-3 p-2 d-flex justify-content-between small bg-light">
                                        <span>
                                            <input type="checkbox" name="toppingIds" value="${tp.idTopping}"
                                                   class="form-check-input me-1 web-tp-cb" data-price="${tp.giaTopping}" onchange="recalcWebModal()">
                                            <c:out value="${tp.tenTopping}"/>
                                        </span>
                                        <span class="fw-semibold">+<fmt:formatNumber value="${tp.giaTopping}" type="number"/>đ</span>
                                    </label>
                                </div>
                            </c:forEach>
                        </div>
                    </div>
                    <div class="row g-2">
                        <div class="col-4">
                            <label class="form-label small fw-bold">Số lượng</label>
                            <input type="number" name="soLuong" id="webCustQty" value="1" min="1" class="form-control form-control-sm" onchange="recalcWebModal()">
                        </div>
                        <div class="col-8">
                            <label class="form-label small fw-bold">Ghi chú pha chế</label>
                            <input type="text" name="ghiChuPhaChe" class="form-control form-control-sm" placeholder="Ít sữa, không ống hút...">
                        </div>
                    </div>
                </div>
                <div class="modal-footer bg-cream justify-content-between">
                    <div>
                        <span class="small text-muted">Tạm tính:</span>
                        <div class="fs-5 fw-bold text-caramel" id="webCustTotal">0đ</div>
                    </div>
                    <div class="d-flex gap-2">
                        <button type="submit" class="btn btn-caramel fw-bold"
                                onclick="document.getElementById('webModalBuyNowInput').value='1'">Mua ngay</button>
                        <button type="submit" class="btn btn-coffee px-4 fw-bold"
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
    document.getElementById('webSugarIceBox').style.display = btn.dataset.sugar === 'false' ? 'none' : '';
    document.getElementById('webToppingBox').style.display = btn.dataset.topping === 'false' ? 'none' : '';
    document.querySelectorAll('.web-tp-cb').forEach(cb => cb.checked = false);
    document.getElementById('webCustQty').value = 1;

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
            '<label class="btn btn-outline-coffee btn-sm" for="' + id + '">' + sname + ' (' + PolyCoffee.formatVnd(price) + ')</label>';
        sizeBox.appendChild(wrap);
    });
    recalcWebModal();
    new bootstrap.Modal(document.getElementById('webCustomizeModal')).show();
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
