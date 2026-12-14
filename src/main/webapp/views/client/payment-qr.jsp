<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%-- @author Nam (Nhóm PolyCoffee - JAV102) --%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/views/layout/header_portal.jsp"/>

<div class="row justify-content-center my-2">
    <div class="col-lg-10">
        <c:if test="${param.msg eq 'not_paid'}">
            <div class="alert alert-danger py-2 small mb-3">
                <i class="bi bi-exclamation-octagon-fill me-1"></i>
                <strong>SePay chưa ghi nhận giao dịch!</strong> Hệ thống không cho phép xác nhận khi chưa nhận đủ tiền chuyển khoản thật (mã nội dung <code>${pendingQr.maGiaoDichTam}</code>).
            </div>
        </c:if>

        <div class="alert alert-warning py-2 small d-flex justify-content-between align-items-center mb-4">
            <span>
                <i class="bi bi-info-circle-fill me-1"></i>
                <strong>Thanh toán SePay tự động:</strong> Quét mã VietQR bằng App Ngân hàng giữ nguyên nội dung chuyển khoản. Trang sẽ tự động xác nhận ngay khi tiền về tài khoản!
            </span>
            <span class="badge text-bg-dark font-monospace fs-6" id="qrTimerBadge">05:00</span>
        </div>

        <div class="row g-4">
            <!-- Cột trái: Khung Mã QR thanh toán SePay -->
            <div class="col-md-5">
                <div class="card-poly p-4 text-center h-100 d-flex flex-column justify-content-between">
                    <div>
                        <span class="badge bg-caramel-soft text-espresso border mb-2">${pendingQr.phuongThucTt eq 'QR_TRANSFER' ? 'VietQR' : pendingQr.phuongThucTt} • SePay</span>
                        <h4 class="fw-bold text-espresso mb-1 font-display">Cổng Thanh Toán QR</h4>
                        <div class="small text-muted mb-3">Nội dung CK: <strong class="font-monospace text-danger"><c:out value="${pendingQr.maGiaoDichTam}"/></strong></div>

                        <c:choose>
                            <c:when test="${pendingQr.tongThanhToan > 0}">
                                <c:choose>
                                    <c:when test="${sepayConfigured and not empty qrImageUrl}">
                                        <div class="p-3 rounded-4 bg-white border d-inline-block mb-3 shadow-sm">
                                            <img src="${qrImageUrl}" alt="SePay VietQR" class="img-fluid rounded" style="max-height:240px;">
                                        </div>
                                        <div class="small text-muted">
                                            Ngân hàng: <strong><c:out value="${sepayBank.bankCode}"/></strong> •
                                            STK: <strong class="font-monospace"><c:out value="${sepayBank.accountNumber}"/></strong>
                                        </div>
                                    </c:when>
                                    <c:otherwise>
                                        <div class="alert alert-danger small text-start mb-3">
                                            Chưa lấy được thông tin ngân hàng từ SePay API (hoặc chưa cấu hình <code>sepay.bank.code</code> / <code>sepay.account.number</code>).
                                        </div>
                                    </c:otherwise>
                                </c:choose>
                                <div class="small text-muted mt-2">Số tiền cần chuyển khoản:</div>
                                <div class="fs-3 fw-bold text-caramel mb-2 pc-num">
                                    <fmt:formatNumber value="${pendingQr.tongThanhToan}" type="number"/>đ
                                </div>
                                <div class="small text-coffee" id="sepayStatusHint">
                                    <span class="spinner-border spinner-border-sm me-1"></span> Đang chờ SePay xác nhận tiền về...
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="p-4 rounded-4 bg-success-subtle border mb-3">
                                    <i class="bi bi-check-circle-fill text-success fs-1 d-block mb-2"></i>
                                    <div class="fw-bold text-success">Đơn hàng đã được khấu trừ 100% (0đ)</div>
                                    <div class="small text-muted mt-1">Bấm nút Xác nhận bên cạnh để đẩy đơn xuống quầy pha chế ngay!</div>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <div class="small text-muted pt-3 border-top mt-3">
                        Phiên thanh toán tự động hết hạn sau <strong id="qrTimerText" class="text-danger">05:00</strong>
                    </div>
                </div>
            </div>

            <!-- Cột phải: Thông tin đơn & Nút Xác nhận / Hủy về giỏ hàng -->
            <div class="col-md-7">
                <div class="card-poly p-4 h-100 d-flex flex-column justify-content-between">
                    <div>
                        <h5 class="fw-bold text-espresso pb-2 mb-3 border-bottom">Chi tiết Thanh toán Đơn hàng</h5>

                        <div class="d-flex flex-column gap-2 mb-3" style="max-height:240px;overflow-y:auto;">
                            <c:forEach items="${checkoutItems}" var="item">
                                <c:set var="d" value="${item.detail}"/>
                                <c:set var="kc" value="${sizeDetailMap[d.idKichCoSp]}"/>
                                <div class="d-flex justify-content-between align-items-start small border-bottom pb-2">
                                    <div>
                                        <strong>x${d.soLuong} <c:out value="${drinkNameMap[kc.idSanPham]}"/></strong> (${kc.tenKichCo})
                                        <div class="text-muted" style="font-size:0.76rem;">
                                            Đường: ${d.mucDuong} • Đá: ${d.mucDa}
                                            <c:if test="${not empty item.toppings}">
                                                • +<c:forEach items="${item.toppings}" var="tp" varStatus="ts"><c:out value="${tp.tenTopping}"/><c:if test="${!ts.last}">, </c:if></c:forEach>
                                            </c:if>
                                        </div>
                                    </div>
                                    <span class="fw-bold text-espresso text-nowrap">
                                        <fmt:formatNumber value="${d.soLuong * (d.donGiaChot + d.tongTienTopping)}" type="number"/>đ
                                    </span>
                                </div>
                            </c:forEach>
                        </div>

                        <div class="p-3 rounded-4 bg-cream border small mb-4">
                            <div class="d-flex justify-content-between mb-1">
                                <span>Giờ hẹn lấy tại quầy:</span>
                                <strong><fmt:formatDate value="${pendingQr.gioHenLay}" pattern="HH:mm dd/MM/yyyy"/></strong>
                            </div>
                            <div class="d-flex justify-content-between mb-1">
                                <span>Tổng tiền món:</span>
                                <strong><fmt:formatNumber value="${pendingQr.tongTienMon}" type="number"/>đ</strong>
                            </div>
                            <c:if test="${pendingQr.tienGiamVoucher > 0}">
                                <div class="d-flex justify-content-between text-success mb-1">
                                    <span>Voucher (<c:out value="${pendingQr.voucherCode}"/>):</span>
                                    <strong>-<fmt:formatNumber value="${pendingQr.tienGiamVoucher}" type="number"/>đ</strong>
                                </div>
                            </c:if>
                            <c:if test="${pendingQr.tienGiamDiem > 0}">
                                <div class="d-flex justify-content-between text-success mb-1">
                                    <span>Đổi điểm (${pendingQr.diemSuDung} điểm):</span>
                                    <strong>-<fmt:formatNumber value="${pendingQr.tienGiamDiem}" type="number"/>đ</strong>
                                </div>
                            </c:if>
                            <div class="d-flex justify-content-between fs-5 fw-bold text-espresso pt-2 border-top mt-1">
                                <span>Thanh toán:</span>
                                <span class="text-caramel"><fmt:formatNumber value="${pendingQr.tongThanhToan}" type="number"/>đ</span>
                            </div>
                        </div>
                    </div>

                    <div class="d-flex flex-column gap-2">
                        <form action="${ctx}/khach-hang/xac-nhan-qr" method="post" id="confirmQrForm" class="m-0">
                            <button type="submit" class="btn btn-coffee w-100 py-3 fw-bold fs-6 rounded-pill">
                                <i class="bi bi-check2-circle me-1"></i> Kiểm tra SePay &amp; Hoàn tất đơn hàng
                            </button>
                        </form>
                        <form action="${ctx}/khach-hang/thanh-toan-qr" method="post" id="cancelQrForm" class="m-0">
                            <input type="hidden" name="action" value="cancel">
                            <button type="submit" class="btn btn-outline-danger w-100 py-2 fw-semibold rounded-pill">
                                <i class="bi bi-x-circle me-1"></i> Hủy thanh toán &amp; Quay về Giỏ hàng
                            </button>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
(function () {
    let remain = Math.max(1, Number(${remainSeconds}) || 300);
    const badge = document.getElementById('qrTimerBadge');
    const txt = document.getElementById('qrTimerText');
    function fmtTime(sec) {
        const m = Math.floor(sec / 60);
        const s = sec % 60;
        return String(m).padStart(2, '0') + ':' + String(s).padStart(2, '0');
    }
    function tick() {
        const display = fmtTime(remain);
        if (badge) badge.textContent = display;
        if (txt) txt.textContent = display;
        if (remain <= 0) {
            const f = document.getElementById('cancelQrForm');
            if (f && f.dataset.submitting !== 'true') {
                f.submit();
            }
            return;
        }
        remain--;
        setTimeout(tick, 1000);
    }
    tick();

    const totalAmt = Number(${pendingQr.tongThanhToan}) || 0;
    const refCode = '${pendingQr.maGiaoDichTam}';
    if (totalAmt > 0 && refCode) {
        const pollTimer = setInterval(function () {
            fetch('${ctx}/api/sepay/check-status?ref=' + encodeURIComponent(refCode) + '&amount=' + totalAmt)
                .then(r => r.json())
                .then(data => {
                    if (data && data.paid) {
                        clearInterval(pollTimer);
                        const hint = document.getElementById('sepayStatusHint');
                        if (hint) hint.innerHTML = '<i class="bi bi-check-circle-fill text-success me-1"></i> Đã nhận được chuyển khoản SePay! Đang tạo đơn...';
                        const cf = document.getElementById('confirmQrForm');
                        if (cf) cf.submit();
                    }
                })
                .catch(() => {});
        }, 5000);
    }
})();
</script>

<jsp:include page="/views/layout/footer_portal.jsp"/>
