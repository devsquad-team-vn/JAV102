<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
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
                    Cà phê rang xay nguyên bản, trà trái cây tươi và hệ thống quản trị sản phẩm, nhân sự, phân quyền đồng bộ PolyCoffee JAV102.
                </p>
                <div class="d-flex gap-2">
                    <a href="${pageContext.request.contextPath}/san-pham" class="social-icon-btn" aria-label="Sản phẩm"><i class="bi bi-cup-hot"></i></a>
                    <a href="${pageContext.request.contextPath}/san-pham?filter=hot" class="social-icon-btn" aria-label="Món bán chạy"><i class="bi bi-fire"></i></a>
                    <a href="${pageContext.request.contextPath}/dang-nhap" class="social-icon-btn" aria-label="Đăng nhập nội bộ"><i class="bi bi-shield-lock"></i></a>
                </div>
            </div>
            <div class="col-lg-2 col-md-6 col-6">
                <h6 class="fw-bold text-white mb-3">Khám phá</h6>
                <ul class="list-unstyled d-flex flex-column gap-2 small mb-0">
                    <li><a href="${pageContext.request.contextPath}/trang-chu" class="portal-footer-link">Trang chủ</a></li>
                    <li><a href="${pageContext.request.contextPath}/san-pham" class="portal-footer-link">Trang Sản phẩm</a></li>
                    <li><a href="${pageContext.request.contextPath}/san-pham?filter=hot" class="portal-footer-link">Món bán chạy</a></li>
                    <li><a href="${pageContext.request.contextPath}/san-pham?filter=new" class="portal-footer-link">Món mới ra mắt</a></li>
                </ul>
            </div>
            <div class="col-lg-3 col-md-6 col-6">
                <h6 class="fw-bold text-white mb-3">Nội bộ &amp; Tài khoản</h6>
                <ul class="list-unstyled d-flex flex-column gap-2 small mb-0">
                    <li><a href="${pageContext.request.contextPath}/dang-nhap" class="portal-footer-link">Đăng nhập Nhân viên / Quản lý</a></li>
                    <li><a href="${pageContext.request.contextPath}/quen-mat-khau" class="portal-footer-link">Quên / Cấp lại mật khẩu</a></li>
                    <li><a href="${pageContext.request.contextPath}/employee/shift" class="portal-footer-link">Đóng / Mở Ca làm việc</a></li>
                </ul>
            </div>
            <div class="col-lg-3 col-md-6">
                <h6 class="fw-bold text-white mb-3">Cửa hàng &amp; Vận hành</h6>
                <ul class="list-unstyled d-flex flex-column gap-2 small mb-0 opacity-75">
                    <li><i class="bi bi-geo-alt-fill me-2" style="color:#7CE7C6;"></i>120 Nguyễn Văn Linh, Q.7, TP.HCM</li>
                    <li><i class="bi bi-clock-fill me-2" style="color:#7CE7C6;"></i>Mở cửa: 07:00 – 22:00 hàng ngày</li>
                    <li><i class="bi bi-shield-check me-2" style="color:#7CE7C6;"></i>Phân quyền ADMIN / STAFF &amp; Mail SMTP</li>
                </ul>
            </div>
        </div>
        <hr class="my-4 border-secondary opacity-25">
        <div class="d-flex flex-wrap justify-content-between align-items-center small opacity-75 gap-2">
            <span>&copy; 2026 PolyCoffee System (JAV102 — Lab 5) — Nhóm thực hiện: Quang, Nam, Khoa, Kiệt, Quý.</span>
            <span>Botanical Emerald Experience • PolyCoffee</span>
        </div>
    </div>
</footer>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/polycoffee.js?v=202608"></script>
</body>
</html>
