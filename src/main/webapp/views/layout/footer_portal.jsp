<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- @author Khoa (Nhóm PolyCoffee - JAV102) --%>
</main>
<footer class="portal-footer pt-5 pb-4 mt-5">
    <div class="container">
        <div class="row g-4">
            <div class="col-lg-4 col-md-6">
                <div class="d-flex align-items-center gap-2 fw-bold fs-4 text-white mb-2 font-display">
                    <span class="rounded-3 d-inline-flex align-items-center justify-content-center"
                          style="width:34px;height:34px;background:var(--pc-caramel);color:#fff;">
                        <i class="bi bi-cup-hot-fill fs-6"></i>
                    </span>
                    <span>PolyCoffee Roastery</span>
                </div>
                <p class="small mb-3 opacity-75" style="line-height:1.65;">
                    Cà phê rang xay nguyên bản, trà trái cây tươi và mô hình đặt trước Click &amp; Collect thanh toán VietQR nhanh chóng, nhận nước bằng mã PIN bảo mật.
                </p>
                <div class="d-flex gap-2">
                    <a href="${pageContext.request.contextPath}/khach-hang/menu" class="social-icon-btn" aria-label="Thực đơn"><i class="bi bi-cup-hot"></i></a>
                    <a href="${pageContext.request.contextPath}/khach-hang/vi-voucher" class="social-icon-btn" aria-label="Ví Voucher"><i class="bi bi-ticket-perforated"></i></a>
                    <a href="${pageContext.request.contextPath}/khach-hang/don-hang" class="social-icon-btn" aria-label="Theo dõi đơn"><i class="bi bi-box-seam"></i></a>
                </div>
            </div>
            <div class="col-lg-2 col-md-6 col-6">
                <h6 class="fw-bold text-white mb-3">Khám phá</h6>
                <ul class="list-unstyled d-flex flex-column gap-2 small mb-0">
                    <li><a href="${pageContext.request.contextPath}/trang-chu" class="portal-footer-link">Trang chủ</a></li>
                    <li><a href="${pageContext.request.contextPath}/khach-hang/menu" class="portal-footer-link">Thực đơn</a></li>
                    <li><a href="${pageContext.request.contextPath}/khach-hang/menu?filter=hot" class="portal-footer-link">Món bán chạy</a></li>
                    <li><a href="${pageContext.request.contextPath}/khach-hang/gio-hang" class="portal-footer-link">Giỏ hàng</a></li>
                </ul>
            </div>
            <div class="col-lg-3 col-md-6 col-6">
                <h6 class="fw-bold text-white mb-3">Thành viên</h6>
                <ul class="list-unstyled d-flex flex-column gap-2 small mb-0">
                    <li><a href="${pageContext.request.contextPath}/khach-hang/vi-voucher" class="portal-footer-link">Ví Voucher ưu đãi</a></li>
                    <li><a href="${pageContext.request.contextPath}/khach-hang/don-hang" class="portal-footer-link">Tra cứu đơn hàng</a></li>
                    <li><a href="${pageContext.request.contextPath}/khach-hang/ho-so" class="portal-footer-link">Hồ sơ &amp; Hạng thành viên</a></li>
                    <li><a href="${pageContext.request.contextPath}/khach-hang/kich-hoat-tai-khoan" class="portal-footer-link">Kích hoạt tài khoản PIN</a></li>
                </ul>
            </div>
            <div class="col-lg-3 col-md-6">
                <h6 class="fw-bold text-white mb-3">Cửa hàng &amp; Vận hành</h6>
                <ul class="list-unstyled d-flex flex-column gap-2 small mb-0 opacity-75">
                    <li><i class="bi bi-geo-alt-fill me-2" style="color:#7CE7C6;"></i>120 Nguyễn Văn Linh, Q.7, TP.HCM</li>
                    <li><i class="bi bi-clock-fill me-2" style="color:#7CE7C6;"></i>Mở cửa: 07:00 – 22:00 hàng ngày</li>
                    <li><i class="bi bi-qr-code-scan me-2" style="color:#7CE7C6;"></i>Thanh toán VietQR SePay tự động</li>
                    <li class="pt-1">
                        <a href="${pageContext.request.contextPath}/dang-nhap" class="fw-semibold text-decoration-none" style="color:#7CE7C6;">
                            Cổng Nhân viên / Quản lý &rarr;
                        </a>
                    </li>
                </ul>
            </div>
        </div>
        <hr class="my-4 border-secondary opacity-25">
        <div class="d-flex flex-wrap justify-content-between align-items-center small opacity-75 gap-2">
            <span>&copy; 2026 PolyCoffee System (JAV102) — Nhóm thực hiện: Quang, Nam, Khoa, Kiệt, Quý.</span>
            <span>Bento Roastery Experience • Click &amp; Collect</span>
        </div>
    </div>
</footer>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/polycoffee.js?v=202608"></script>
<script>
(function syncClientCartLocalStorage() {
    const scopeKey = '${not empty sessionScope.customer and not empty sessionScope.customer.idKhachHang ? "KH_".concat(sessionScope.customer.idKhachHang) : "GUEST"}';
    const lsKey = 'polycoffee_web_cart_v1_' + scopeKey;
    const serverPayload = '<c:out value="${sessionScope.clientCartSerialized}" default=""/>';
    const explicitlyCleared = '${sessionScope.cartExplicitlyCleared}' === 'true';
    const orderJustCompleted = '${param.msg}' === 'ordered';
    try {
        if (orderJustCompleted || explicitlyCleared) {
            localStorage.removeItem(lsKey);
            return;
        }
        if (serverPayload) {
            localStorage.setItem(lsKey, serverPayload);
            sessionStorage.removeItem('pc_cart_restored_' + scopeKey);
            return;
        }
        const savedLocal = localStorage.getItem(lsKey);
        const alreadyTried = sessionStorage.getItem('pc_cart_restored_' + scopeKey);
        if (savedLocal && !alreadyTried) {
            sessionStorage.setItem('pc_cart_restored_' + scopeKey, '1');
            const body = new URLSearchParams();
            body.append('action', 'restore_local');
            body.append('payload', savedLocal);
            fetch('${pageContext.request.contextPath}/khach-hang/dat-mon', { method: 'POST', body: body })
                .then(r => r.json())
                .then(d => { if (d && d.restored > 0) window.location.reload(); })
                .catch(() => {});
        }
    } catch (_) {}
})();
</script>
</body>
</html>
