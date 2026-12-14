<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- @author Nam (Nhóm PolyCoffee - JAV102) --%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/views/layout/header_portal.jsp"/>

<div class="row justify-content-center my-4">
    <div class="col-lg-6 col-md-8">
        <div class="card-poly p-4 p-md-5">
            <div class="d-flex align-items-center gap-3 mb-3">
                <div class="rounded-3 d-flex align-items-center justify-content-center bg-caramel-soft text-caramel"
                     style="width:48px;height:48px;">
                    <i class="bi bi-qr-code-scan fs-3"></i>
                </div>
                <div>
                    <h4 class="fw-bold text-espresso mb-0">Kích hoạt Tài khoản 2 Lớp bằng PIN</h4>
                    <div class="small text-muted">Dành cho khách hàng đã tạo nhanh hồ sơ tích điểm tại quầy POS</div>
                </div>
            </div>

            <div class="alert alert-warning py-2 small mb-4">
                <i class="bi bi-receipt me-1"></i>
                Kiểm tra phần cuối hóa đơn in nhiệt 80mm nhận tại quầy thu ngân để lấy <strong>Mã PIN kích hoạt (6 ký tự)</strong>. Nhập sai PIN 5 lần sẽ tạm khóa 15 phút để bảo vệ điểm thưởng.
            </div>

            <c:choose>
                <c:when test="${param.msg eq 'pin_activated'}">
                    <div class="alert alert-success small">
                        <i class="bi bi-check-circle-fill me-1"></i>
                        <strong>Kích hoạt thành công!</strong> Tài khoản của bạn đã sẵn sàng với đầy đủ điểm tích lũy trước đó.
                        <a href="${ctx}/khach-hang/dang-nhap" class="fw-bold ms-1">Đăng nhập ngay &rarr;</a>
                    </div>
                </c:when>
                <c:when test="${param.msg eq 'pin_locked'}">
                    <div class="alert alert-danger small">Tài khoản đang bị tạm khóa 15 phút do nhập sai mã PIN quá 5 lần.</div>
                </c:when>
                <c:when test="${param.msg eq 'pin_wrong'}">
                    <div class="alert alert-danger small">Mã PIN kích hoạt không chính xác. Vui lòng kiểm tra lại hóa đơn tại quầy!</div>
                </c:when>
                <c:when test="${param.msg eq 'pin_notfound'}">
                    <div class="alert alert-warning small">Không tìm thấy hồ sơ khách hàng khớp số điện thoại này.</div>
                </c:when>
                <c:when test="${param.msg eq 'already_activated'}">
                    <div class="alert alert-info small">Tài khoản này đã được kích hoạt trước đó. <a href="${ctx}/khach-hang/dang-nhap" class="fw-bold ms-1">Đăng nhập ngay &rarr;</a></div>
                </c:when>
                <c:when test="${param.msg eq 'pin_email_exists'}">
                    <div class="alert alert-danger small">Email này đã được sử dụng cho một tài khoản khác.</div>
                </c:when>
                <c:when test="${param.msg eq 'pin_invalid_input'}">
                    <div class="alert alert-danger small">Email không đúng định dạng hoặc mật khẩu mới ít hơn 6 ký tự.</div>
                </c:when>
            </c:choose>

            <form action="${ctx}/khach-hang/kich-hoat" method="post">
                <div class="mb-3">
                    <label class="form-label small fw-semibold">Số điện thoại đã đọc tại quầy POS</label>
                    <input type="text" name="soDienThoai" class="form-control" required
                           value="<c:out value='${param.soDienThoai}'/>" placeholder="Ví dụ: 0933445566">
                </div>
                <div class="mb-3">
                    <label class="form-label small fw-semibold">Mã PIN kích hoạt trên hóa đơn (6 ký tự)</label>
                    <input type="text" name="maPinKichHoat" class="form-control font-monospace fw-bold text-uppercase"
                           required maxlength="10" placeholder="Ví dụ: 482910">
                </div>
                <div class="mb-3">
                    <label class="form-label small fw-semibold">Email liên kết tài khoản mới</label>
                    <input type="email" name="email" class="form-control" required placeholder="you@example.com">
                </div>
                <div class="mb-4">
                    <label class="form-label small fw-semibold">Thiết lập Mật khẩu mới (&ge; 6 ký tự)</label>
                    <input type="password" name="matKhau" class="form-control" required minlength="6" placeholder="Nhập mật khẩu bảo mật...">
                </div>
                <button type="submit" class="btn btn-coffee w-100 py-2 fw-bold">
                    <i class="bi bi-shield-check me-1"></i> Xác thực PIN &amp; Kích hoạt Tài khoản
                </button>
            </form>

            <div class="mt-3 text-center small">
                <a href="${ctx}/khach-hang/dang-nhap" class="text-decoration-none text-coffee fw-semibold">
                    &larr; Quay lại trang Đăng nhập Khách hàng
                </a>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/views/layout/footer_portal.jsp"/>
