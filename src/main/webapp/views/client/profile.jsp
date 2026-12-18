<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%-- @author Nam (Nhóm PolyCoffee - JAV102) --%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="kh" value="${profileCustomer}"/>
<jsp:useBean id="nowDate" class="java.util.Date"/>
<fmt:formatDate value="${nowDate}" pattern="yyyy-MM-dd" var="todayStr"/>
<jsp:include page="/views/layout/header_portal.jsp"/>

<div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
    <div>
        <h3 class="fw-bold text-espresso mb-0 font-display"><i class="bi bi-person-vcard-fill text-caramel me-2"></i>Hồ Sơ Thành Viên PolyCoffee</h3>
        <div class="small text-muted">Quản lý thông tin cá nhân, hạng thành viên, bảo mật mật khẩu &amp; quyền lợi tích điểm</div>
    </div>
    <div class="d-flex gap-2">
        <a href="${ctx}/khach-hang/vi-voucher" class="btn btn-sm btn-outline-coffee rounded-pill px-3 pc-num">
            <i class="bi bi-wallet2 me-1"></i>Ví Voucher (${unusedVoucherCount})
        </a>
        <a href="${ctx}/khach-hang/don-hang" class="btn btn-sm btn-caramel rounded-pill px-3 pc-num">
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
    <c:when test="${param.msg eq 'invalid_dob'}">
        <div class="alert alert-danger py-2 small"><i class="bi bi-exclamation-triangle-fill me-1"></i>Ngày sinh không hợp lệ! Vui lòng chọn ngày sinh từ năm 1920 đến hôm nay (không chọn ngày trong tương lai).</div>
    </c:when>
    <c:when test="${param.msg eq 'dup_info'}">
        <div class="alert alert-warning py-2 small"><i class="bi bi-exclamation-circle-fill me-1"></i>Số điện thoại hoặc Email đã thuộc về tài khoản khác!</div>
    </c:when>
    <c:when test="${param.msg eq 'invalid_avatar'}">
        <div class="alert alert-danger py-2 small"><i class="bi bi-exclamation-triangle-fill me-1"></i>Ảnh đại diện không hợp lệ! Vui lòng chọn ảnh JPG, PNG, WEBP hoặc GIF dung lượng tối đa 5MB.</div>
    </c:when>
</c:choose>

<style>
.avatar-preset-btn {
    width: 46px;
    height: 46px;
    padding: 2px;
    border-radius: 50%;
    border: 2px solid transparent;
    background: #fff;
    transition: transform 0.15s ease, border-color 0.15s ease, box-shadow 0.15s ease;
    cursor: pointer;
}
.avatar-preset-btn:hover {
    transform: scale(1.06);
    border-color: #d7b89c;
}
.avatar-preset-btn.active {
    border-color: #E07A3D;
    box-shadow: 0 0 0 3px rgba(224, 122, 61, 0.28);
}
.avatar-preset-btn img {
    width: 100%;
    height: 100%;
    border-radius: 50%;
    object-fit: cover;
    display: block;
}
</style>

<div class="row g-4">
    <!-- Cột trái: Thẻ Thành viên & KPI -->
    <div class="col-lg-4">
        <div class="card-poly p-4 text-center mb-3">
            <c:set var="avSrc" value="${not empty kh.anhDaiDien and kh.anhDaiDien.startsWith('/') ? ctx.concat(kh.anhDaiDien) : (not empty kh.anhDaiDien ? kh.anhDaiDien : ctx.concat('/assets/avatar/default.jpg'))}"/>
            <div class="position-relative d-inline-block mb-3">
                <img id="profileAvatarPreview" src="${avSrc}" alt="Avatar"
                     class="rounded-circle border border-3 border-warning object-fit-cover shadow-sm"
                     style="width:108px;height:108px;"
                     onerror="this.src='${ctx}/assets/avatar/default.jpg'">
                <label for="profileAvatarFile"
                       class="btn btn-sm btn-caramel rounded-circle position-absolute bottom-0 end-0 d-inline-flex align-items-center justify-content-center shadow-sm"
                       style="width:34px;height:34px;border:2px solid #fff;cursor:pointer;"
                       title="Chọn ảnh đại diện từ máy">
                    <i class="bi bi-camera-fill"></i>
                </label>
            </div>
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
                        <div class="fs-5 fw-bold text-caramel pc-num">${kh.diemKhaDung}</div>
                    </div>
                </div>
                <div class="col-6">
                    <div class="p-2 rounded-3 bg-light border">
                        <div class="text-muted" style="font-size:0.74rem;">Tổng điểm tích lũy</div>
                        <div class="fs-5 fw-bold text-espresso pc-num">${kh.tongDiemTichLuy}</div>
                    </div>
                </div>
                <div class="col-6">
                    <div class="p-2 rounded-3 bg-light border">
                        <div class="text-muted" style="font-size:0.74rem;">Đơn đã đặt</div>
                        <div class="fs-5 fw-bold text-coffee pc-num">${totalOrders}</div>
                    </div>
                </div>
                <div class="col-6">
                    <div class="p-2 rounded-3 bg-light border">
                        <div class="text-muted" style="font-size:0.74rem;">Voucher sẵn dùng</div>
                        <div class="fs-5 fw-bold text-success pc-num">${unusedVoucherCount}</div>
                    </div>
                </div>
            </div>

            <div class="mt-3 pt-3 border-top d-flex justify-content-between align-items-center small">
                <span class="text-muted">Tổng chi tiêu đã thanh toán:</span>
                <strong class="text-espresso fs-6 pc-num"><fmt:formatNumber value="${totalSpent}" type="number"/>đ</strong>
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
                    <form action="${ctx}/khach-hang/ho-so" method="post" enctype="multipart/form-data">
                        <input type="hidden" name="action" value="update-info">
                        <input type="hidden" name="anhDaiDien" id="profileAvatarInput" value="<c:out value='${kh.anhDaiDien}'/>">
                        <input type="file" id="profileAvatarFile" name="avatarFile"
                               accept=".jpg,.jpeg,.png,.webp,.gif,image/*"
                               class="d-none" onchange="handleAvatarFileSelect(this)">

                        <!-- Khu vực Upload & Chọn ảnh đại diện chuẩn -->
                        <div class="mb-4 p-3 rounded-4 bg-cream border">
                            <div class="d-flex flex-wrap align-items-center gap-3">
                                <img id="profileAvatarFormPreview" src="${avSrc}" alt="Xem trước ảnh đại diện"
                                     class="rounded-circle border border-2 border-warning object-fit-cover flex-shrink-0 shadow-sm"
                                     style="width:72px;height:72px;"
                                     onerror="this.src='${ctx}/assets/avatar/default.jpg'">
                                <div class="flex-grow-1 min-w-0">
                                    <div class="d-flex flex-wrap align-items-center justify-content-between gap-2 mb-1">
                                        <span class="fw-bold text-espresso small">Ảnh đại diện</span>
                                        <span class="text-muted" style="font-size:0.75rem;">JPG, PNG, WEBP, GIF &bull; Tối đa 5MB</span>
                                    </div>
                                    <div class="d-flex flex-wrap align-items-center gap-2">
                                        <label for="profileAvatarFile" class="btn btn-sm btn-coffee rounded-pill px-3 mb-0" style="cursor:pointer;">
                                            <i class="bi bi-upload me-1"></i>Chọn ảnh từ máy
                                        </label>
                                        <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill px-3"
                                                onclick="setPresetAvatar('/assets/avatar/default.jpg')">
                                            <i class="bi bi-arrow-counterclockwise me-1"></i>Đặt lại mặc định
                                        </button>
                                    </div>
                                    <div id="avatarFileStatus" class="small mt-2 d-none"></div>
                                </div>
                            </div>

                            <div class="mt-3 pt-2 border-top d-flex flex-wrap align-items-center gap-2">
                                <span class="small text-muted me-1">Hoặc chọn nhanh ảnh mẫu:</span>
                                <button type="button" class="avatar-preset-btn" data-avatar-path="/assets/avatar/default.jpg"
                                        title="Ảnh mặc định" aria-label="Ảnh mặc định"
                                        onclick="setPresetAvatar('/assets/avatar/default.jpg')">
                                    <img src="${ctx}/assets/avatar/default.jpg" alt="Mặc định">
                                </button>
                                <button type="button" class="avatar-preset-btn" data-avatar-path="/assets/avatar/kh001.jpg"
                                        title="Ảnh mẫu 1" aria-label="Ảnh mẫu 1"
                                        onclick="setPresetAvatar('/assets/avatar/kh001.jpg')">
                                    <img src="${ctx}/assets/avatar/kh001.jpg" alt="Mẫu 1">
                                </button>
                                <button type="button" class="avatar-preset-btn" data-avatar-path="/assets/avatar/kh002.jpg"
                                        title="Ảnh mẫu 2" aria-label="Ảnh mẫu 2"
                                        onclick="setPresetAvatar('/assets/avatar/kh002.jpg')">
                                    <img src="${ctx}/assets/avatar/kh002.jpg" alt="Mẫu 2">
                                </button>
                            </div>
                        </div>

                        <div class="row g-3">
                            <div class="col-md-4">
                                <label class="form-label small fw-bold text-espresso">Mã khách hàng</label>
                                <input type="text" class="form-control bg-light font-monospace" value="<c:out value='${kh.maKhachHang}'/>" readonly>
                            </div>
                            <div class="col-md-8">
                                <label class="form-label small fw-bold text-espresso">Họ và tên <span class="text-danger">*</span></label>
                                <input type="text" name="hoTen" class="form-control" required value="<c:out value='${kh.hoTen}'/>">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label small fw-bold text-espresso">Số điện thoại (10 số) <span class="text-danger">*</span></label>
                                <input type="text" name="soDienThoai" class="form-control" required pattern="0[0-9]{9}" value="<c:out value='${kh.soDienThoai}'/>">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label small fw-bold text-espresso">Ngày sinh (Nhận ưu đãi sinh nhật)</label>
                                <fmt:formatDate value="${kh.ngaySinh}" pattern="yyyy-MM-dd" var="dobStr"/>
                                <input type="date" name="ngaySinh" class="form-control" value="${dobStr}"
                                       min="1920-01-01" max="${todayStr}">
                            </div>
                            <div class="col-12">
                                <label class="form-label small fw-bold text-espresso">Email nhận hóa đơn &amp; khôi phục MK <span class="text-danger">*</span></label>
                                <input type="email" name="email" class="form-control" required value="<c:out value='${kh.email}'/>">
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
let avatarPreviewObjectUrl = null;

function highlightPresetAvatar(path) {
    document.querySelectorAll('.avatar-preset-btn').forEach(btn => {
        btn.classList.toggle('active', !!path && btn.dataset.avatarPath === path);
    });
}

function setAvatarStatus(msg, isError) {
    const el = document.getElementById('avatarFileStatus');
    if (!el) return;
    if (!msg) {
        el.className = 'small mt-2 d-none';
        el.textContent = '';
        return;
    }
    el.className = 'small mt-2 ' + (isError ? 'text-danger fw-semibold' : 'text-success fw-semibold');
    el.textContent = msg;
}

function updateProfileAvPreview(val) {
    const src = (!val || !val.trim())
        ? '${ctx}/assets/avatar/default.jpg'
        : (val.trim().startsWith('/') ? ('${ctx}' + val.trim()) : val.trim());
    ['profileAvatarPreview', 'profileAvatarFormPreview'].forEach(id => {
        const img = document.getElementById(id);
        if (img) img.src = src;
    });
}

function setPresetAvatar(path) {
    const fileInput = document.getElementById('profileAvatarFile');
    if (fileInput) fileInput.value = '';
    if (avatarPreviewObjectUrl) {
        URL.revokeObjectURL(avatarPreviewObjectUrl);
        avatarPreviewObjectUrl = null;
    }
    document.getElementById('profileAvatarInput').value = path;
    updateProfileAvPreview(path);
    highlightPresetAvatar(path);
    setAvatarStatus('Đã chọn ảnh mẫu — nhấn "Lưu thay đổi Hồ sơ" để áp dụng.', false);
}

function handleAvatarFileSelect(input) {
    const file = input && input.files ? input.files[0] : null;
    if (!file) return;

    const allowedExt = /\.(jpe?g|png|webp|gif)$/i;
    if ((!file.type || !file.type.startsWith('image/')) && !allowedExt.test(file.name)) {
        input.value = '';
        setAvatarStatus('Định dạng không hỗ trợ! Chỉ chấp nhận ảnh JPG, PNG, WEBP hoặc GIF.', true);
        return;
    }
    if (file.size > 5 * 1024 * 1024) {
        input.value = '';
        setAvatarStatus('Ảnh vượt quá 5MB! Vui lòng chọn ảnh nhẹ hơn.', true);
        return;
    }

    const infoTabBtn = document.querySelector('[data-bs-target="#tabProfileInfo"]');
    if (infoTabBtn && window.bootstrap) {
        bootstrap.Tab.getOrCreateInstance(infoTabBtn).show();
    }

    if (avatarPreviewObjectUrl) {
        URL.revokeObjectURL(avatarPreviewObjectUrl);
    }
    avatarPreviewObjectUrl = URL.createObjectURL(file);
    ['profileAvatarPreview', 'profileAvatarFormPreview'].forEach(id => {
        const img = document.getElementById(id);
        if (img) img.src = avatarPreviewObjectUrl;
    });
    highlightPresetAvatar('');
    const sizeKb = Math.max(1, Math.round(file.size / 1024));
    setAvatarStatus('Đã chọn: ' + file.name + ' (' + sizeKb + ' KB) — nhấn "Lưu thay đổi Hồ sơ" để tải lên.', false);
}

document.addEventListener('DOMContentLoaded', () => {
    const cur = (document.getElementById('profileAvatarInput')?.value || '').trim();
    highlightPresetAvatar(cur || '/assets/avatar/default.jpg');
});
</script>

<jsp:include page="/views/layout/footer_portal.jsp"/>