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
                    <i class="bi bi-stars text-caramel"></i> PolyCoffee Membership
                </span>
                <h4 class="fw-bold text-espresso mb-1">Tài khoản Khách hàng Thành viên</h4>
                <p class="small text-muted mb-0">Đăng nhập để tích điểm đổi quà, lưu Ví Voucher &amp; đặt Click-and-Collect</p>
            </div>

            <c:if test="${param.msg eq 'require_login'}">
                <div class="alert alert-warning py-2 small">Vui lòng đăng nhập thành viên để mở Ví Voucher &amp; Đổi điểm tích lũy!</div>
            </c:if>
            <c:if test="${param.msg eq 'login_failed'}">
                <div class="alert alert-danger py-2 small">Sai số điện thoại / Email hoặc mật khẩu thành viên (hoặc tài khoản chưa kích hoạt).</div>
            </c:if>
            <c:if test="${param.msg eq 'locked'}">
                <div class="alert alert-danger py-2 small">Tài khoản khách hàng đang bị tạm khóa 15 phút do nhập sai nhiều lần.</div>
            </c:if>
            <c:if test="${param.msg eq 'reg_exists'}">
                <div class="alert alert-warning py-2 small">Số điện thoại hoặc Email này đã tồn tại trên hệ thống. Vui lòng đăng nhập hoặc kích hoạt bằng mã PIN trên hóa đơn quầy!</div>
            </c:if>
            <c:if test="${param.msg eq 'reg_invalid'}">
                <div class="alert alert-danger py-2 small">Vui lòng nhập SĐT hợp lệ (10 số), Họ tên, Email đúng định dạng và Mật khẩu tối thiểu 6 ký tự.</div>
            </c:if>
            <c:if test="${param.msg eq 'activated' or param.msg eq 'registered'}">
                <div class="alert alert-success py-2 small">Hoàn tất kích hoạt / đăng ký! Hãy đăng nhập để trải nghiệm PolyCoffee.</div>
            </c:if>
            <c:if test="${param.msg eq 'reset_ok'}">
                <div class="alert alert-success py-2 small">Đặt lại mật khẩu thành công! Vui lòng đăng nhập bằng mật khẩu mới.</div>
            </c:if>

            <ul class="nav nav-pills nav-fill mb-4 bg-cream p-1 rounded-3 border" role="tablist">
                <li class="nav-item" role="presentation">
                    <button class="nav-link ${param.tab ne 'register' and activeTab ne 'register' ? 'active' : ''}" data-bs-toggle="pill"
                            data-bs-target="#tabCusLogin" type="button">Đăng nhập</button>
                </li>
                <li class="nav-item" role="presentation">
                    <button class="nav-link ${param.tab eq 'register' or activeTab eq 'register' ? 'active' : ''}" data-bs-toggle="pill"
                            data-bs-target="#tabCusReg" type="button">Đăng ký mới</button>
                </li>
            </ul>

            <div class="tab-content">
                <div class="tab-pane fade ${param.tab ne 'register' and activeTab ne 'register' ? 'show active' : ''}" id="tabCusLogin">
                    <form action="${ctx}/khach-hang/dang-nhap" method="post">
                        <div class="mb-3">
                            <label class="form-label small fw-semibold">Số điện thoại hoặc Email</label>
                            <input type="text" id="cusIdInput" name="identity" class="form-control" required
                                   placeholder="0912345678 hoặc email@domain.com">
                        </div>
                        <div class="mb-3">
                            <label class="form-label small fw-semibold">Mật khẩu</label>
                            <input type="password" id="cusPwInput" name="matKhau" class="form-control" required
                                   placeholder="Nhập mật khẩu thành viên...">
                        </div>
                        <div class="d-flex justify-content-end mb-3">
                            <a href="${ctx}/khach-hang/quen-mat-khau" class="small text-caramel fw-semibold text-decoration-none">
                                <i class="bi bi-question-circle me-1"></i>Quên mật khẩu / Cấp lại mật khẩu?
                            </a>
                        </div>
                        <button type="submit" class="btn btn-coffee w-100 py-2 fw-bold">
                            <i class="bi bi-box-arrow-in-right me-1"></i> Đăng nhập Khách hàng
                        </button>
                    </form>
                    <div class="mt-3 p-2 bg-cream rounded-3 border small">
                        <div class="text-muted mb-1">Tài khoản khách mẫu (Mật khẩu: <code>123456</code>):</div>
                        <div class="d-flex flex-wrap gap-2">
                            <button type="button" class="btn btn-sm btn-light border"
                                    onclick="document.getElementById('cusIdInput').value='0912345678';document.getElementById('cusPwInput').value='123456';">
                                Minh (Hạng Vàng)
                            </button>
                            <button type="button" class="btn btn-sm btn-light border"
                                    onclick="document.getElementById('cusIdInput').value='0987654321';document.getElementById('cusPwInput').value='123456';">
                                Thảo (Hạng Bạc)
                            </button>
                        </div>
                    </div>
                </div>

                <div class="tab-pane fade ${param.tab eq 'register' or activeTab eq 'register' ? 'show active' : ''}" id="tabCusReg">
                    <form action="${ctx}/khach-hang/dang-ky" method="post">
                        <div class="row g-2 mb-2">
                            <div class="col-md-6">
                                <label class="form-label small fw-semibold">Họ và tên</label>
                                <input type="text" name="hoTen" class="form-control" required placeholder="Nguyễn Minh An">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label small fw-semibold">Số điện thoại (10 số)</label>
                                <input type="text" name="soDienThoai" class="form-control" required pattern="0[0-9]{9}" placeholder="09xxxxxxxx">
                            </div>
                        </div>
                        <div class="mb-2">
                            <label class="form-label small fw-semibold">Email</label>
                            <input type="email" name="email" class="form-control" required placeholder="email@example.com">
                        </div>
                        <div class="mb-3">
                            <label class="form-label small fw-semibold">Mật khẩu (&ge; 6 ký tự)</label>
                            <input type="password" name="matKhau" class="form-control" required minlength="6" placeholder="Tạo mật khẩu...">
                        </div>
                        <button type="submit" class="btn btn-caramel w-100 py-2 fw-bold">
                            <i class="bi bi-person-plus-fill me-1"></i> Tạo tài khoản Thành viên
                        </button>
                    </form>
                </div>
            </div>

            <div class="mt-4 pt-3 border-top text-center small">
                Bạn từng đọc SĐT tích điểm tại quầy POS và có mã PIN 6 số trên hóa đơn?
                <br>
                <a href="${ctx}/khach-hang/kich-hoat-tai-khoan" class="fw-bold text-caramel text-decoration-none">
                    <i class="bi bi-key-fill"></i> Kích hoạt Tài khoản bằng Mã PIN Bill ngay &rarr;
                </a>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/views/layout/footer_portal.jsp"/>
