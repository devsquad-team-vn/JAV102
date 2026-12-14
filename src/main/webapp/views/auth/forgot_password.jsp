<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- @author Nam (Nhóm PolyCoffee - JAV102) --%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quên mật khẩu Nội bộ — PolyCoffee</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="${ctx}/assets/css/global.css?v=202608" rel="stylesheet">
    <style>
        body {
            min-height: 100vh;
            background: linear-gradient(135deg, #061B17 0%, #0D352D 45%, #EEF3F0 100%);
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }
        .staff-auth-shell {
            width: 100%;
            max-width: 900px;
            background: #fff;
            border-radius: 26px;
            overflow: hidden;
            box-shadow: 0 22px 60px rgba(6, 27, 23, 0.28);
            border: 1px solid rgba(9, 38, 32, 0.1);
        }
        .staff-auth-brand {
            background: linear-gradient(160deg, #092620 0%, #134238 72%, #0D9488 100%);
            color: #fff;
            padding: 40px 34px;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }
    </style>
</head>
<body>
<div class="staff-auth-shell row g-0">
    <div class="col-lg-5 staff-auth-brand">
        <div>
            <div class="d-flex align-items-center gap-2 mb-4">
                <span class="rounded-3 d-inline-flex align-items-center justify-content-center"
                      style="width:42px;height:42px;background:var(--pc-caramel);color:#fff;">
                    <i class="bi bi-cup-hot-fill fs-5"></i>
                </span>
                <div>
                    <div class="fw-bold fs-4 lh-1">PolyCoffee</div>
                    <div class="small opacity-75">Enterprise Coffee POS</div>
                </div>
            </div>
            <h4 class="fw-bold mb-3">Khôi Phục Mật Khẩu Nhân Viên</h4>
            <p class="small opacity-75 mb-4">
                Xác thực đúng Email / Tên đăng nhập và Số điện thoại nội bộ để nhận mã OTP 6 số dùng một lần (hiệu lực 15 phút) qua Gmail miễn phí.
            </p>
            <div class="small d-flex flex-column gap-2 opacity-90">
                <div><i class="bi bi-shield-check text-warning me-2"></i>Tự động mở khóa nếu bị khóa Brute-Force</div>
                <div><i class="bi bi-journal-check text-warning me-2"></i>Ghi nhận Audit Log khi đặt lại mật khẩu</div>
            </div>
        </div>
        <div class="pt-4 mt-4 border-top border-white border-opacity-10 small opacity-75">
            Bạn là Khách hàng Thành viên?
            <a href="${ctx}/khach-hang/quen-mat-khau" class="link-warning fw-semibold text-decoration-none">Khôi phục tại đây &rarr;</a>
        </div>
    </div>

    <div class="col-lg-7 p-4 p-md-5">
        <div class="d-flex justify-content-between align-items-center mb-3">
            <h4 class="fw-bold text-espresso mb-0">
                ${otpStep ? 'Nhập Mã OTP &amp; Đổi Mật Khẩu' : 'Quên Mật Khẩu Nội Bộ'}
            </h4>
            <a href="${ctx}/dang-nhap" class="btn btn-sm btn-outline-secondary rounded-pill">
                &larr; Đăng nhập
            </a>
        </div>

        <c:if test="${not empty error}">
            <div class="alert alert-danger py-2 small"><i class="bi bi-exclamation-triangle-fill me-1"></i><c:out value="${error}"/></div>
        </c:if>
        <c:if test="${not empty message}">
            <div class="alert alert-success py-2 small"><i class="bi bi-check-circle-fill me-1"></i><c:out value="${message}"/></div>
        </c:if>

        <c:choose>
            <c:when test="${otpStep}">
                <form action="${ctx}/dat-lai-mat-khau" method="post">
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Tài khoản Email nhận OTP</label>
                        <input type="email" name="email" class="form-control bg-light" value="<c:out value='${prefillEmail}'/>" readonly required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Mã OTP 6 số (kiểm tra trong Gmail)</label>
                        <input type="text" name="otpCode" class="form-control fw-bold text-center fs-5 tracking-widest"
                               required pattern="[0-9]{6}" maxlength="6" inputmode="numeric" autocomplete="one-time-code"
                               value="<c:out value='${prefillOtp}'/>" placeholder="Nhập 6 chữ số OTP...">
                    </div>
                    <div class="row g-2 mb-3">
                        <div class="col-md-6">
                            <label class="form-label small fw-semibold">Mật khẩu mới (&ge; 6 ký tự)</label>
                            <input type="password" name="matKhauMoi" class="form-control" required minlength="6" placeholder="Nhập mật khẩu mới...">
                        </div>
                        <div class="col-md-6">
                            <label class="form-label small fw-semibold">Xác nhận mật khẩu mới</label>
                            <input type="password" name="xacNhanMatKhau" class="form-control" required minlength="6" placeholder="Nhập lại mật khẩu...">
                        </div>
                    </div>
                    <button type="submit" class="btn btn-caramel w-100 py-2 fw-bold">
                        <i class="bi bi-check2-circle me-1"></i> Xác nhận OTP &amp; Đổi Mật Khẩu
                    </button>
                    <div class="text-center mt-3 small">
                        <a href="${ctx}/quen-mat-khau" class="text-decoration-none fw-semibold text-coffee">
                            <i class="bi bi-arrow-repeat me-1"></i> Gửi lại mã OTP / Đổi tài khoản
                        </a>
                    </div>
                </form>
            </c:when>
            <c:otherwise>
                <form action="${ctx}/quen-mat-khau" method="post">
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Email hoặc Tên đăng nhập nhân viên</label>
                        <input type="text" name="email" class="form-control" required
                               value="<c:out value='${param.email}'/>" placeholder="nhanvien@polycoffee.vn">
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Số điện thoại đăng ký hồ sơ</label>
                        <input type="text" name="soDienThoai" class="form-control" required
                               value="<c:out value='${param.soDienThoai}'/>" placeholder="09xxxxxxxx">
                    </div>
                    <button type="submit" class="btn btn-coffee w-100 py-2 fw-bold">
                        <i class="bi bi-envelope-check me-1"></i> Gửi Mã OTP Qua Email
                    </button>
                </form>
            </c:otherwise>
        </c:choose>
    </div>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
