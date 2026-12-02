<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/views/layout/header_portal.jsp"/>

<div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
    <div>
        <div class="d-flex align-items-center gap-2">
            <h3 class="fw-bold text-espresso mb-0"><i class="bi bi-credit-card-2-front-fill text-caramel me-2"></i>Thanh Toán Click &amp; Collect</h3>
            <span class="badge ${sessionScope.checkoutMode eq 'BUY_NOW' ? 'bg-warning text-dark' : 'bg-cream text-coffee border'}">
                ${sessionScope.checkoutMode eq 'BUY_NOW' ? 'Mua ngay trực tiếp' : 'Thanh toán từ Giỏ hàng'}
            </span>
        </div>
        <div class="small text-muted">Kiểm tra sản phẩm, áp Voucher / đổi điểm và tiến hành thanh toán VietQR (Không COD)</div>
    </div>
    <div class="d-flex gap-2">
        <a href="${ctx}/khach-hang/gio-hang" class="btn btn-sm btn-outline-coffee rounded-pill px-3">
            &larr; Quay lại Giỏ hàng
        </a>
        <a href="${ctx}/khach-hang/menu" class="btn btn-sm btn-light border rounded-pill px-3">
            Xem Thực đơn
        </a>
    </div>
</div>

<c:if test="${param.msg eq 'outside_hours'}">
    <div class="alert alert-danger py-2 small mb-3">
        Giờ hẹn nhận món phải nằm trong khung phục vụ <strong>07:00 – 22:00</strong>.
    </div>
</c:if>

<form action="${ctx}/khach-hang/thanh-toan" method="post">
    <div class="row g-4">
        <!-- Cột trái: Danh sách món & Thông tin nhận đồ -->
        <div class="col-lg-7">
            <div class="card-poly p-4 mb-4">
                <h5 class="fw-bold text-espresso pb-2 mb-3 border-bottom">
                    Sản phẩm thanh toán (${checkoutTotalQty} ly)
                </h5>
                <div class="d-flex flex-column gap-3">
                    <c:forEach items="${checkoutItems}" var="item">
                        <c:set var="d" value="${item.detail}"/>
                        <c:set var="kc" value="${sizeDetailMap[d.idKichCoSp]}"/>
                        <c:set var="imgPath" value="${drinkImageMap[kc.idSanPham]}"/>
                        <div class="d-flex align-items-center justify-content-between gap-3 pb-2 border-bottom">
                            <div class="d-flex align-items-center gap-3">
                                <img src="${not empty imgPath and imgPath.startsWith('/') ? ctx.concat(imgPath) : ctx.concat('/assets/img/drink-default.jpg')}"
                                     alt="" class="rounded-3 border object-fit-cover" style="width:56px;height:56px;"
                                     onerror="this.src='${ctx}/assets/img/drink-default.jpg'">
                                <div>
                                    <div class="fw-bold text-espresso small">
                                        x${d.soLuong} <c:out value="${drinkNameMap[kc.idSanPham]}"/>
                                        <span class="badge bg-caramel-soft text-espresso border ms-1">${kc.tenKichCo}</span>
                                    </div>
                                    <div class="text-muted" style="font-size:0.78rem;">
                                        Đường: ${d.mucDuong} • Đá: ${d.mucDa}
                                    </div>
                                    <c:if test="${not empty item.toppings}">
                                        <div class="text-coffee" style="font-size:0.76rem;">
                                            + Topping:
                                            <c:forEach items="${item.toppings}" var="tp" varStatus="ts">
                                                <c:out value="${tp.tenTopping}"/><c:if test="${!ts.last}">, </c:if>
                                            </c:forEach>
                                        </div>
                                    </c:if>
                                    <c:if test="${not empty d.ghiChuPhaChe}">
                                        <div class="text-muted fst-italic" style="font-size:0.75rem;">Ghi chú: <c:out value="${d.ghiChuPhaChe}"/></div>
                                    </c:if>
                                </div>
                            </div>
                            <div class="fw-bold text-espresso text-nowrap">
                                <fmt:formatNumber value="${d.soLuong * (d.donGiaChot + d.tongTienTopping)}" type="number"/>đ
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </div>

            <div class="card-poly p-4">
                <h5 class="fw-bold text-espresso pb-2 mb-3 border-bottom">Thông tin Hẹn lấy &amp; Thanh toán Online</h5>
                <div class="row g-3">
                    <div class="col-md-6">
                        <label class="form-label small fw-bold">Số điện thoại tích điểm</label>
                        <input type="text" name="soDienThoai" class="form-control"
                               value="<c:out value='${not empty sessionScope.customer ? sessionScope.customer.soDienThoai : ""}'/>"
                               placeholder="0912345678">
                    </div>
                    <div class="col-md-6">
                        <label class="form-label small fw-bold">Giờ hẹn nhận tại quầy (07:00 – 22:00)</label>
                        <input type="time" name="gioHenLay" min="07:00" max="22:00" class="form-control">
                        <div class="small text-muted mt-1">Bỏ trống hệ thống tự hẹn sau 20 phút</div>
                    </div>
                    <div class="col-12">
                        <label class="form-label small fw-bold">Phương thức thanh toán (Không áp dụng COD)</label>
                        <div class="row g-2">
                            <div class="col-12">
                                <label class="border rounded-3 p-3 d-flex align-items-center gap-2 bg-cream cursor-pointer">
                                    <input type="radio" name="phuongThucTt" value="QR_TRANSFER" class="form-check-input" checked>
                                    <div>
                                        <div class="fw-bold small text-espresso"><i class="bi bi-qr-code me-1 text-caramel"></i>Chuyển khoản VietQR 24/7 (SePay)</div>
                                        <div class="text-muted" style="font-size:0.75rem;">Quét mã tự động đối soát giao dịch</div>
                                    </div>
                                </label>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Cột phải: Voucher, Điểm thưởng & Xác nhận sang cổng QR -->
        <div class="col-lg-5">
            <div class="card-poly p-4 sticky-top" style="top:84px;">
                <h5 class="fw-bold text-espresso pb-2 mb-3 border-bottom">Ưu đãi &amp; Chi tiết Thanh toán</h5>

                <div class="mb-3">
                    <label class="form-label small fw-bold">Mã Voucher giảm giá</label>
                    <input type="text" name="voucherCode" id="coVoucherInput" class="form-control text-uppercase"
                           placeholder="Nhập mã (VD: POLY10)" oninput="recalcCheckoutPreview()">
                    <c:if test="${not empty unusedWallet}">
                        <select id="coWalletSelect" class="form-select form-select-sm mt-2" onchange="applyWalletVoucherSelect(this)">
                            <option value="">-- Chọn từ Ví Voucher (${unusedWallet.size()} mã chưa dùng) --</option>
                            <c:forEach items="${unusedWallet}" var="w">
                                <c:set var="km" value="${voucherMap[w.idKhuyenMai]}"/>
                                <option value="${km.maCodeKm}"
                                        data-type="${km.loaiGiamGia}"
                                        data-val="${km.giaTriGiam}"
                                        data-max="${empty km.giamToiDa ? 0 : km.giamToiDa}"
                                        data-min="${empty km.donToiThieu ? 0 : km.donToiThieu}">
                                    <c:out value="${km.maCodeKm}"/> — <c:out value="${km.tenKhuyenMai}"/>
                                </option>
                            </c:forEach>
                        </select>
                    </c:if>
                    <c:if test="${not empty activeVouchers}">
                        <div class="d-flex flex-wrap gap-1 mt-2">
                            <c:forEach items="${activeVouchers}" var="km" begin="0" end="2">
                                <button type="button" class="btn btn-sm btn-light border font-monospace" style="font-size:0.74rem;"
                                        onclick="pickCheckoutVoucher('${km.maCodeKm}', '${km.loaiGiamGia}', ${km.giaTriGiam}, ${empty km.giamToiDa ? 0 : km.giamToiDa}, ${empty km.donToiThieu ? 0 : km.donToiThieu})">
                                    <c:out value="${km.maCodeKm}"/>
                                </button>
                            </c:forEach>
                        </div>
                    </c:if>
                </div>

                <div class="mb-3">
                    <label class="form-label small fw-bold">Đổi điểm tích lũy (1 điểm = 1.000đ)</label>
                    <c:choose>
                        <c:when test="${not empty sessionScope.customer}">
                            <input type="number" name="diemSuDung" id="coPointsInput" min="0"
                                   max="${sessionScope.customer.diemKhaDung}" value="0" class="form-control"
                                   oninput="recalcCheckoutPreview()">
                            <div class="small text-muted mt-1">
                                Bạn có <strong>${sessionScope.customer.diemKhaDung}</strong> điểm khả dụng
                            </div>
                        </c:when>
                        <c:otherwise>
                            <input type="number" name="diemSuDung" id="coPointsInput" value="0" readonly class="form-control">
                            <div class="small text-muted mt-1">
                                <a href="${ctx}/khach-hang/dang-nhap" class="text-caramel fw-semibold text-decoration-none">Đăng nhập Thành viên</a> để đổi điểm tích lũy
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>

                <div class="p-3 rounded-4 bg-cream border mb-4 small">
                    <div class="d-flex justify-content-between mb-1">
                        <span>Tổng tiền món:</span>
                        <strong id="coSubtotal" data-val="${checkoutSubtotal}"><fmt:formatNumber value="${checkoutSubtotal}" type="number"/>đ</strong>
                    </div>
                    <div class="d-flex justify-content-between text-success mb-1">
                        <span>Ước tính giảm Voucher:</span>
                        <strong id="coVoucherDisc">-0đ</strong>
                    </div>
                    <div class="d-flex justify-content-between text-success mb-2">
                        <span>Đổi điểm:</span>
                        <strong id="coPointDisc">-0đ</strong>
                    </div>
                    <div class="d-flex justify-content-between fs-5 fw-bold text-espresso pt-2 border-top">
                        <span>Tổng thanh toán:</span>
                        <span class="text-caramel" id="coFinalTotal"><fmt:formatNumber value="${checkoutSubtotal}" type="number"/>đ</span>
                    </div>
                </div>

                <div class="alert alert-info py-2 small mb-3">
                    <i class="bi bi-shield-check me-1"></i>
                    Đơn hàng chỉ được gửi lên quầy POS pha chế sau khi bạn hoàn tất bước quét mã thanh toán QR tiếp theo.
                </div>

                <button type="submit" class="btn btn-caramel w-100 py-3 fw-bold fs-6 rounded-pill shadow-sm">
                    TIẾN HÀNH THANH TOÁN QR &rarr;
                </button>
            </div>
        </div>
    </div>
</form>

<script>
let selectedVoucherMeta = null;

function applyWalletVoucherSelect(sel) {
    const opt = sel.options[sel.selectedIndex];
    if (!sel.value) {
        selectedVoucherMeta = null;
        document.getElementById('coVoucherInput').value = '';
    } else {
        document.getElementById('coVoucherInput').value = sel.value;
        selectedVoucherMeta = {
            code: sel.value,
            type: opt.dataset.type,
            val: Number(opt.dataset.val || 0),
            max: Number(opt.dataset.max || 0),
            min: Number(opt.dataset.min || 0)
        };
    }
    recalcCheckoutPreview();
}

function pickCheckoutVoucher(code, type, val, maxCap, minOrder) {
    document.getElementById('coVoucherInput').value = code;
    selectedVoucherMeta = { code: code, type: type, val: val, max: maxCap, min: minOrder };
    recalcCheckoutPreview();
}

function recalcCheckoutPreview() {
    const subtotal = Number(document.getElementById('coSubtotal').dataset.val || 0);
    const code = (document.getElementById('coVoucherInput').value || '').trim().toUpperCase();
    let vDisc = 0;
    if (selectedVoucherMeta && selectedVoucherMeta.code.toUpperCase() === code && subtotal >= selectedVoucherMeta.min) {
        if (selectedVoucherMeta.type === 'PERCENT') {
            vDisc = Math.floor((subtotal * selectedVoucherMeta.val) / 100);
            if (selectedVoucherMeta.max > 0 && vDisc > selectedVoucherMeta.max) {
                vDisc = selectedVoucherMeta.max;
            }
        } else {
            vDisc = selectedVoucherMeta.val;
        }
        vDisc = Math.min(subtotal, Math.max(0, vDisc));
    }
    const ptsInput = document.getElementById('coPointsInput');
    const maxAvail = Number(ptsInput.max || 0);
    const reqPts = Math.max(0, Math.min(maxAvail, Number(ptsInput.value || 0)));
    const afterVoucher = Math.max(0, subtotal - vDisc);
    const usablePts = Math.min(reqPts, Math.floor(afterVoucher / 1000));
    const pDisc = usablePts * 1000;
    const finalTotal = Math.max(0, afterVoucher - pDisc);

    document.getElementById('coVoucherDisc').textContent = '-' + PolyCoffee.formatVnd(vDisc);
    document.getElementById('coPointDisc').textContent = '-' + PolyCoffee.formatVnd(pDisc);
    document.getElementById('coFinalTotal').textContent = PolyCoffee.formatVnd(finalTotal);
}
</script>

<jsp:include page="/views/layout/footer_portal.jsp"/>
