<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="kh" value="${profileCustomer}"/>
<jsp:include page="/views/layout/header_portal.jsp"/>

<div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
    <div>
        <h3 class="fw-bold text-espresso mb-0"><i class="bi bi-person-vcard-fill text-caramel me-2"></i>Hồ Sơ Thành Viên PolyCoffee</h3>
        <div class="small text-muted">Quản lý thông tin cá nhân, hạng thành viên, bảo mật mật khẩu &amp; quyền lợi tích điểm</div>
    </div>
    <div class="d-flex gap-2">
        <a href="${ctx}/khach-hang/vi-voucher" class="btn btn-sm btn-outline-coffee rounded-pill px-3">
            <i class="bi bi-wallet2 me-1"></i>Ví Voucher (${unusedVoucherCount})
        </a>
        <a href="${ctx}/khach-hang/don-hang" class="btn btn-sm btn-caramel rounded-pill px-3">
            <i class="bi bi-box-seam me-1"></i>Đơn mua (${totalOrders})
        </a>
    </div>
</div>

<c:choose>
    <c:when test="${param.msg eq 'profile_updated'}">
        <div class="alert alert-success py-2 small"><i class="bi bi-check-circle-fill me-1"></i>Đã cập nhật thông tin hồ sơ thành viên thành công!</div>
    </c:when>
    <c:when test="${param.msg eq 'pw_changed'}">
        <div class="alert alert-success py-2 small"><i class="bi bi-shield-check me-1"></i>Đổi mật khẩu mới thành công!</div>
    </c:when>
    <c:when test="${param.msg eq 'wrong_old_pw'}">
        <div class="alert alert-danger py-2 small"><i class="bi bi-exclamation-triangle-fill me-1"></i>Mật khẩu hiện tại không chính xác!</div>
    </c:when>
    <c:when test="${param.msg eq 'invalid_new_pw'}">
        <div class="alert alert-danger py-2 small"><i class="bi bi-exclamation-triangle-fill me-1"></i>Mật khẩu mới phải từ 6 ký tự trở lên và khớp với phần xác nhận!</div>
    </c:when>
    <c:when test="${param.msg eq 'invalid_info'}">
        <div class="alert alert-danger py-2 small"><i class="bi bi-exclamation-triangle-fill me-1"></i>Họ tên không được để trống, SĐT phải đủ 10 số bắt đầu bằng 0 và Email đúng định dạng!</div>
    </c:when>
    <c:when test="${param.msg eq 'dup_info'}">
        <div class="alert alert-warning py-2 small"><i class="bi bi-exclamation-circle-fill me-1"></i>Số điện thoại hoặc Email đã thuộc về tài khoản khác!</div>
    </c:when>
</c:choose>

<div class="row g-4">
    <!-- Cột trái: Thẻ Thành viên & KPI -->
    <div class="col-lg-4">
        <div class="card-poly p-4 text-center mb-3">
            <c:set var="avSrc" value="${not empty kh.anhDaiDien and kh.anhDaiDien.startsWith('/') ? ctx.concat(kh.anhDaiDien) : (not empty kh.anhDaiDien ? kh.anhDaiDien : ctx.concat('/assets/avatar/default.jpg'))}"/>
            <img id="profileAvatarPreview" src="${avSrc}" alt="Avatar"
                 class="rounded-circle border border-3 border-warning object-fit-cover mx-auto mb-3 shadow-sm"
                 style="width:108px;height:108px;"
                 onerror="this.src='${ctx}/assets/avatar/default.jpg'">
            <h5 class="fw-bold text-espresso mb-1"><c:out value="${kh.hoTen}"/></h5>
            <div class="small text-muted font-monospace mb-2">
                <c:out value="${kh.maKhachHang}"/> • <c:out value="${kh.soDienThoai}"/>
            </div>
            <span class="badge bg-warning text-dark px-3 py-2 rounded-pill fw-bold mb-3">
                <i class="bi bi-award-fill me-1"></i>Hạng <c:out value="${kh.hangThanhVien}"/>
            </span>

            <div class="text-start bg-cream p-3 rounded-4 border mb-3">
                <div class="d-flex justify-content-between small fw-semibold mb-1">
                    <span>Tiến trình lên hạng</span>
                    <span class="text-caramel">${kh.tongDiemTichLuy} / ${nextTierTarget} điểm</span>
                </div>
                <div class="progress mb-1" style="height:8px;">
                    <div class="progress-bar bg-warning" style="width:${tierProgressPct}%;"></div>
                </div>
                <div class="text-muted" style="font-size:0.75rem;">Mục tiêu tiếp theo: <strong><c:out value="${nextTierName}"/></strong></div>
            </div>

            <div class="row g-2 text-start">
                <div class="col-6">
                    <div class="p-2 rounded-3 bg-light border">
                        <div class="text-muted" style="font-size:0.74rem;">Điểm khả dụng</div>
                        <div class="fs-5 fw-bold text-caramel">${kh.diemKhaDung}</div>
                    </div>
                </div>
                <div class="col-6">
                    <div class="p-2 rounded-3 bg-light border">
                        <div class="text-muted" style="font-size:0.74rem;">Tổng điểm tích lũy</div>
                        <div class="fs-5 fw-bold text-espresso">${kh.tongDiemTichLuy}</div>
                    </div>
                </div>
                <div class="col-6">
                    <div class="p-2 rounded-3 bg-light border">
                        <div class="text-muted" style="font-size:0.74rem;">Đơn đã đặt</div>
                        <div class="fs-5 fw-bold text-coffee">${totalOrders}</div>
                    </div>
                </div>
                <div class="col-6">
                    <div class="p-2 rounded-3 bg-light border">
                        <div class="text-muted" style="font-size:0.74rem;">Voucher sẵn dùng</div>
                        <div class="fs-5 fw-bold text-success">${unusedVoucherCount}</div>
                    </div>
                </div>
            </div>

            <div class="mt-3 pt-3 border-top d-flex justify-content-between align-items-center small">
                <span class="text-muted">Tổng chi tiêu đã thanh toán:</span>
                <strong class="text-espresso fs-6"><fmt:formatNumber value="${totalSpent}" type="number"/>đ</strong>
            </div>
        </div>
    </div>

    <!-- Cột phải: Chỉnh sửa Thông tin & Đổi mật khẩu -->
    <div class="col-lg-8">
        <div class="card-poly p-4">
            <ul class="nav nav-pills mb-4 bg-cream p-1 rounded-3 border" role="tablist">
                <li class="nav-item flex-fill" role="presentation">
                    <button class="nav-link w-100 ${param.tab ne 'password' ? 'active' : ''}" data-bs-toggle="pill"
                            data-bs-target="#tabProfileInfo" type="button">
                        <i class="bi bi-person-lines-fill me-1"></i>Thông tin cá nhân
                    </button>
                </li>
                <li class="nav-item flex-fill" role="presentation">
                    <button class="nav-link w-100 ${param.tab eq 'password' ? 'active' : ''}" data-bs-toggle="pill"
                            data-bs-target="#tabProfilePassword" type="button">
                        <i class="bi bi-shield-lock-fill me-1"></i>Đổi mật khẩu
                    </button>
                </li>
            </ul>

            <div class="tab-content">
                <!-- Tab Thông tin cá nhân -->
                <div class="tab-pane fade ${param.tab ne 'password' ? 'show active' : ''}" id="tabProfileInfo">
                    <form action="${ctx}/khach-hang/ho-so" method="post">
                        <input type="hidden" name="action" value="update-info">
                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="form-label small fw-bold text-espresso">Mã khách hàng</label>
                                <input type="text" class="form-control bg-light font-monospace" value="<c:out value='${kh.maKhachHang}'/>" readonly>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label small fw-bold text-espresso">Họ và tên <span class="text-danger">*</span></label>
                                <input type="text" name="hoTen" class="form-control" required value="<c:out value='${kh.hoTen}'/>">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label small fw-bold text-espresso">Số điện thoại (10 số) <span class="text-danger">*</span></label>
                                <input type="text" name="soDienThoai" class="form-control" required pattern="0[0-9]{9}" value="<c:out value='${kh.soDienThoai}'/>">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label small fw-bold text-espresso">Email nhận hóa đơn &amp; khôi phục MK <span class="text-danger">*</span></label>
                                <input type="email" name="email" class="form-control" required value="<c:out value='${kh.email}'/>">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label small fw-bold text-espresso">Ngày sinh (Nhận ưu đãi sinh nhật)</label>
                                <fmt:formatDate value="${kh.ngaySinh}" pattern="yyyy-MM-dd" var="dobStr"/>
                                <input type="date" name="ngaySinh" class="form-control" value="${dobStr}">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label small fw-bold text-espresso">Ảnh đại diện (Đường dẫn / URL)</label>
                                <input type="text" name="anhDaiDien" id="profileAvatarInput" class="form-control"
                                       value="<c:out value='${kh.anhDaiDien}'/>"
                                       placeholder="/assets/avatar/default.jpg"
                                       oninput="updateProfileAvPreview(this.value)">
                            </div>
                            <div class="col-12">
                                <div class="small text-muted mb-1">Chọn nhanh Avatar mẫu:</div>
                                <div class="d-flex flex-wrap gap-2">
                                    <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill"
                                            onclick="setPresetAvatar('/assets/avatar/default.jpg')">Mặc định</button>
                                    <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill"
                                            onclick="setPresetAvatar('/assets/avatar/kh001.jpg')">Avatar Nam (KH001)</button>
                                    <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill"
                                            onclick="setPresetAvatar('/assets/avatar/kh002.jpg')">Avatar Nữ (KH002)</button>
                                </div>
                            </div>
                        </div>

                        <div class="mt-4 pt-3 border-top d-flex justify-content-end gap-2">
                            <a href="${ctx}/trang-chu" class="btn btn-light border rounded-pill px-4">Quay lại</a>
                            <button type="submit" class="btn btn-coffee rounded-pill px-4 fw-bold">
                                <i class="bi bi-save2 me-1"></i>Lưu thay đổi Hồ sơ
                            </button>
                        </div>
                    </form>
                </div>

                <!-- Tab Đổi mật khẩu -->
                <div class="tab-pane fade ${param.tab eq 'password' ? 'show active' : ''}" id="tabProfilePassword">
                    <form action="${ctx}/khach-hang/ho-so" method="post">
                        <input type="hidden" name="action" value="change-password">
                        <div class="mb-3">
                            <label class="form-label small fw-bold text-espresso">Mật khẩu hiện tại</label>
                            <input type="password" name="matKhauCu" class="form-control" required placeholder="Nhập mật khẩu đang sử dụng...">
                        </div>
                        <div class="row g-3 mb-3">
                            <div class="col-md-6">
                                <label class="form-label small fw-bold text-espresso">Mật khẩu mới (&ge; 6 ký tự)</label>
                                <input type="password" name="matKhauMoi" class="form-control" required minlength="6" placeholder="Nhập mật khẩu mới...">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label small fw-bold text-espresso">Xác nhận mật khẩu mới</label>
                                <input type="password" name="xacNhanMatKhau" class="form-control" required minlength="6" placeholder="Nhập lại mật khẩu mới...">
                            </div>
                        </div>
                        <div class="d-flex justify-content-between align-items-center pt-3 border-top">
                            <a href="${ctx}/khach-hang/quen-mat-khau" class="small text-caramel fw-semibold text-decoration-none">
                                Quên mật khẩu hiện tại? Cấp lại ngay &rarr;
                            </a>
                            <button type="submit" class="btn btn-caramel rounded-pill px-4 fw-bold">
                                <i class="bi bi-key-fill me-1"></i>Cập nhật Mật khẩu
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
function setPresetAvatar(path) {
    document.getElementById('profileAvatarInput').value = path;
    updateProfileAvPreview(path);
}
function updateProfileAvPreview(val) {
    const img = document.getElementById('profileAvatarPreview');
    if (!val || !val.trim()) {
        img.src = '${ctx}/assets/avatar/default.jpg';
        return;
    }
    const v = val.trim();
    img.src = v.startsWith('/') ? ('${ctx}' + v) : v;
}
</script>

<jsp:include page="/views/layout/footer_portal.jsp"/>