<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- @author Nam (Nhóm PolyCoffee - JAV102) --%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/views/layout/header_portal.jsp"/>

<div class="row justify-content-center my-4">
    <div class="col-lg-6 col-md-8">
        <div class="card-poly p-4 p-md-5">
            <div class="text-center mb-4">
                <span class="badge bg-caramel-soft text-espresso px-3 py-2 rounded-pill mb-2">
                    <i class="bi bi-shield-lock-fill text-caramel"></i> Khôi phục Tài khoản Thành viên
                </span>
                <h4 class="fw-bold text-espresso mb-1">
                    ${otpStep ? 'Nhập Mã OTP &amp; Đặt Lại Mật Khẩu' : 'Quên Mật Khẩu Thành Viên'}
                </h4>
                <p class="small text-muted mb-0">
                    Xác thực Số điện thoại &amp; Email để nhận mã OTP 6 số đặt lại mật khẩu (hiệu lực 15 phút qua Email)
                </p>
            </div>

            <c:if test="${not empty error}">
                <div class="alert alert-danger py-2 small"><i class="bi bi-exclamation-triangle-fill me-1"></i><c:out value="${error}"/></div>
            </c:if>
            <c:if test="${not empty message}">
                <div class="alert alert-success py-2 small"><i class="bi bi-check-circle-fill me-1"></i><c:out value="${message}"/></div>
            </c:if>

            <c:choose>
                <c:when test="${otpStep}">
                    <form action="${ctx}/khach-hang/dat-lai-mat-khau" method="post">
                        <div class="mb-3">
                            <label class="form-label small fw-semibold">Email thành viên nhận OTP</label>
                            <input type="email" name="email" class="form-control bg-light" value="<c:out value='${prefillEmail}'/>" readonly required>
                        </div>
                        <div class="mb-3">
                            <label class="form-label small fw-semibold">Mã OTP 6 số (kiểm tra trong Gmail)</label>
                            <input type="text" name="otpCode" class="form-control fw-bold text-center fs-5"
                                   required pattern="[0-9]{6}" maxlength="6" inputmode="numeric" autocomplete="one-time-code"
                                   value="<c:out value='${prefillOtp}'/>" placeholder="Nhập 6 chữ số OTP...">
                        </div>
                        <div class="row g-2 mb-3">
                            <div class="col-md-6">
                                <label class="form-label small fw-semibold">Mật khẩu mới (&ge; 6 ký tự)</label>
                                <input type="password" name="matKhauMoi" class="form-control" required minlength="6" placeholder="Mật khẩu mới...">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label small fw-semibold">Xác nhận mật khẩu mới</label>
                                <input type="password" name="xacNhanMatKhau" class="form-control" required minlength="6" placeholder="Nhập lại mật khẩu...">
                            </div>
                        </div>
                        <button type="submit" class="btn btn-caramel w-100 py-2 fw-bold">
                            <i class="bi bi-check2-circle me-1"></i> Xác nhận OTP &amp; Đặt Lại Mật Khẩu
                        </button>
                        <div class="text-center mt-3 small">
                            <a href="${ctx}/khach-hang/quen-mat-khau" class="text-decoration-none fw-semibold text-coffee">
                                <i class="bi bi-arrow-repeat me-1"></i> Gửi lại mã OTP / Đổi thông tin
                            </a>
                        </div>
                    </form>
                </c:when>
                <c:otherwise>
                    <form action="${ctx}/khach-hang/quen-mat-khau" method="post">
                        <div class="mb-3">
                            <label class="form-label small fw-semibold">Số điện thoại đăng ký (10 số)</label>
                            <input type="text" name="soDienThoai" class="form-control" required pattern="0[0-9]{9}"
                                   value="<c:out value='${param.soDienThoai}'/>" placeholder="09xxxxxxxx">
                        </div>
                        <div class="mb-3">
                            <label class="form-label small fw-semibold">Email thành viên đã đăng ký</label>
                            <input type="email" name="email" class="form-control" required
                                   value="<c:out value='${param.email}'/>" placeholder="email@domain.com">
                        </div>
                        <button type="submit" class="btn btn-coffee w-100 py-2 fw-bold">
                            <i class="bi bi-envelope-check me-1"></i> Gửi Mã OTP Qua Email
                        </button>
                    </form>
                </c:otherwise>
            </c:choose>

            <div class="mt-4 pt-3 border-top text-center small">
                <a href="${ctx}/khach-hang/dang-nhap" class="fw-bold text-coffee text-decoration-none">
                    &larr; Quay lại trang Đăng nhập Khách hàng
                </a>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/views/layout/footer_portal.jsp"/>
