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
                    <h4 class="fw-bold text-espresso mb-0">Kích hoạt Tài khoản Thành viên</h4>
                    <div class="small text-muted">Dành cho khách hàng đã tích điểm tại quầy với Mã PIN trên hóa đơn</div>
                </div>
            </div>

            <div class="alert alert-warning py-2 small mb-3">
                <i class="bi bi-receipt me-1"></i>
                <strong>Bước 1:</strong> Nhập SĐT, <strong>Mã PIN 6 số</strong> trên hóa đơn tại quầy và <strong>Gmail</strong> để nhận mã OTP.
                <strong>Bước 2:</strong> Nhập mã OTP từ Gmail và tạo mật khẩu đăng nhập.
            </div>
            <div class="small text-muted bg-cream border rounded-3 px-3 py-2 mb-4">
                <i class="bi bi-info-circle text-caramel me-1"></i>
                Trong quy mô demo học tập, hệ thống gửi mã OTP về <strong>Gmail</strong> để tiết kiệm chi phí SMS; khi triển khai thực tế tại quán sẽ gửi OTP trực tiếp qua SMS đến số điện thoại khách hàng.
            </div>

            <c:if test="${not empty error}">
                <div class="alert alert-danger small"><i class="bi bi-exclamation-triangle-fill me-1"></i><c:out value="${error}"/></div>
            </c:if>
            <c:if test="${not empty message}">
                <div class="alert alert-success small"><i class="bi bi-envelope-check-fill me-1"></i><c:out value="${message}"/></div>
            </c:if>

            <c:choose>
                <c:when test="${param.msg eq 'pin_activated'}">
                    <div class="alert alert-success small">
                        <i class="bi bi-check-circle-fill me-1"></i>
                        <strong>Kích hoạt thành công!</strong> Tài khoản của bạn đã được liên kết Gmail và giữ nguyên toàn bộ điểm tích lũy trước đó.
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
                    <div class="alert alert-danger small">Gmail này đã được sử dụng cho một tài khoản khác.</div>
                </c:when>
                <c:when test="${param.msg eq 'pin_invalid_input'}">
                    <div class="alert alert-danger small">Thông tin nhập chưa hợp lệ. Vui lòng kiểm tra lại!</div>
                </c:when>
            </c:choose>

            <c:choose>
                <c:when test="${otpStep}">
                    <form action="${ctx}/khach-hang/kich-hoat" method="post">
                        <input type="hidden" name="step" value="confirm_otp">
                        <div class="mb-3 p-3 rounded-3 bg-cream border small">
                            <div>SĐT thành viên: <strong class="pc-num"><c:out value="${prefillPhone}"/></strong>
                                <c:if test="${not empty customerName}"> — <strong><c:out value="${customerName}"/></strong></c:if>
                            </div>
                            <div>Gmail nhận OTP: <strong class="text-coffee"><c:out value="${prefillEmail}"/></strong></div>
                        </div>
                        <div class="mb-3">
                            <label class="form-label small fw-semibold">Mã OTP 6 số từ Gmail <span class="text-danger">*</span></label>
                            <input type="text" name="otpCode" class="form-control font-monospace fw-bold text-center fs-5"
                                   required maxlength="6" pattern="[0-9]{6}"
                                   value="<c:out value='${prefillOtp}'/>" placeholder="••••••">
                        </div>
                        <div class="mb-3">
                            <label class="form-label small fw-semibold">Thiết lập Mật khẩu mới (&ge; 6 ký tự) <span class="text-danger">*</span></label>
                            <input type="password" name="matKhau" class="form-control" required minlength="6" placeholder="Nhập mật khẩu bảo mật...">
                        </div>
                        <div class="mb-4">
                            <label class="form-label small fw-semibold">Xác nhận lại Mật khẩu mới <span class="text-danger">*</span></label>
                            <input type="password" name="xacNhanMatKhau" class="form-control" required minlength="6" placeholder="Nhập lại mật khẩu...">
                        </div>
                        <button type="submit" class="btn btn-caramel w-100 py-2 fw-bold">
                            <i class="bi bi-shield-check me-1"></i> Xác thực OTP Gmail &amp; Kích hoạt
                        </button>
                    </form>
                    <div class="mt-3 text-center small">
                        <a href="${ctx}/khach-hang/kich-hoat-tai-khoan?soDienThoai=${prefillPhone}" class="text-decoration-none text-muted">
                            &larr; Nhập lại SĐT / Mã PIN / Gmail khác
                        </a>
                    </div>
                </c:when>
                <c:otherwise>
                    <form action="${ctx}/khach-hang/kich-hoat" method="post">
                        <input type="hidden" name="step" value="request_otp">
                        <div class="mb-3">
                            <label class="form-label small fw-semibold">Số điện thoại đã đọc tại quầy POS</label>
                            <input type="text" name="soDienThoai" class="form-control" required pattern="0[0-9]{9}"
                                   value="<c:out value='${not empty prefillPhone ? prefillPhone : param.soDienThoai}'/>" placeholder="Ví dụ: 0933445566">
                        </div>
                        <div class="mb-3">
                            <label class="form-label small fw-semibold">Mã PIN kích hoạt trên hóa đơn (6 ký tự)</label>
                            <input type="text" name="maPinKichHoat" class="form-control font-monospace fw-bold text-uppercase"
                                   required maxlength="10" value="<c:out value='${prefillPin}'/>" placeholder="Ví dụ: 482910">
                        </div>
                        <div class="mb-4">
                            <label class="form-label small fw-semibold">Gmail liên kết &amp; nhận mã OTP xác thực</label>
                            <input type="email" name="email" class="form-control" required
                                   value="<c:out value='${prefillEmail}'/>" placeholder="you@gmail.com">
                        </div>
                        <button type="submit" class="btn btn-coffee w-100 py-2 fw-bold">
                            <i class="bi bi-envelope-paper me-1"></i> Kiểm tra PIN &amp; Gửi OTP về Gmail
                        </button>
                    </form>
                </c:otherwise>
            </c:choose>

            <div class="mt-3 text-center small">
                <a href="${ctx}/khach-hang/dang-nhap" class="text-decoration-none text-coffee fw-semibold">
                    &larr; Quay lại trang Đăng nhập Khách hàng
                </a>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/views/layout/footer_portal.jsp"/>
