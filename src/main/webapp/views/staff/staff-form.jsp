<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- @author Nam (Nhóm PolyCoffee - JAV102) --%>
<jsp:include page="/views/layout/header.jsp"/>

<c:set var="isEdit" value="${not empty staff and not empty staff.idNhanVien}"/>
<c:set var="isSelfEdit" value="${isEdit and sessionScope.user.idNhanVien == staff.idNhanVien}"/>

<div class="d-flex justify-content-between align-items-center mb-3">
    <div>
        <h4 class="fw-bold text-dark mb-1">
            <i class="bi bi-person-badge text-warning"></i>
            ${isEdit ? 'Cập nhật thông tin Nhân viên' : 'Thêm Nhân viên mới'}
        </h4>
        <p class="text-muted small mb-0">Điền đầy đủ thông tin tài khoản, vai trò và thông tin liên hệ.</p>
    </div>
    <a href="${pageContext.request.contextPath}/manager/staff" class="btn btn-outline-secondary btn-sm">
        <i class="bi bi-arrow-left"></i> Quay lại danh sách
    </a>
</div>

<c:if test="${not empty error}">
    <div class="alert alert-danger alert-dismissible fade show"><c:out value="${error}"/><button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${isSelfEdit}">
    <div class="alert alert-info small py-2">
        <i class="bi bi-shield-lock me-1"></i> Bạn đang chỉnh sửa tài khoản Quản trị hiện tại — quyền <strong>ADMIN</strong> và trạng thái hoạt động được khóa bảo vệ tự động.
    </div>
</c:if>

<div class="card card-poly p-4 bg-white">
    <form method="post" action="${pageContext.request.contextPath}${isEdit ? '/manager/staff/edit' : '/manager/staff/add'}">
        <input type="hidden" name="idNhanVien" value="${staff.idNhanVien}">

        <div class="row g-3">
            <c:if test="${isEdit}">
                <div class="col-md-4">
                    <label class="form-label fw-semibold">Mã nhân viên</label>
                    <input type="text" class="form-control bg-light" name="maNhanVien"
                           value="<c:out value='${staff.maNhanVien}'/>" readonly>
                </div>
            </c:if>
            <div class="${isEdit ? 'col-md-4' : 'col-md-6'}">
                <label class="form-label fw-semibold">Tên đăng nhập</label>
                <input type="text" class="form-control" name="tenDangNhap" placeholder="Tự lấy theo Email nếu trống"
                       value="<c:out value='${staff.tenDangNhap}'/>" ${isEdit ? 'readonly' : ''}>
            </div>
            <div class="${isEdit ? 'col-md-4' : 'col-md-6'}">
                <label class="form-label fw-semibold">Vai trò</label>
                <select class="form-select" ${isSelfEdit ? 'disabled' : 'name="vaiTro"'}>
                    <option value="STAFF" ${empty staff.vaiTro or staff.vaiTro eq 'STAFF' ? 'selected' : ''}>Nhân viên vận hành (STAFF)</option>
                    <option value="ADMIN" ${staff.vaiTro eq 'ADMIN' ? 'selected' : ''}>Quản lý (ADMIN)</option>
                </select>
                <c:if test="${isSelfEdit}">
                    <input type="hidden" name="vaiTro" value="ADMIN">
                </c:if>
            </div>

            <div class="col-md-6">
                <label class="form-label fw-semibold">Họ và tên <span class="text-danger">*</span></label>
                <input type="text" class="form-control" name="hoTen" required value="<c:out value='${staff.hoTen}'/>">
                <c:if test="${not empty nameError}"><div class="text-danger small mt-1"><c:out value="${nameError}"/></div></c:if>
            </div>
            <div class="col-md-6">
                <label class="form-label fw-semibold">Email <span class="text-danger">*</span></label>
                <input type="email" class="form-control" name="email" required value="<c:out value='${staff.email}'/>">
                <c:if test="${not empty emailError}"><div class="text-danger small mt-1"><c:out value="${emailError}"/></div></c:if>
            </div>

            <div class="col-md-4">
                <label class="form-label fw-semibold">Số điện thoại <span class="text-danger">*</span></label>
                <input type="text" class="form-control" name="soDienThoai" required placeholder="09xxxxxxxx"
                       value="<c:out value='${staff.soDienThoai}'/>">
                <c:if test="${not empty phoneError}"><div class="text-danger small mt-1"><c:out value="${phoneError}"/></div></c:if>
            </div>

            <c:if test="${not isEdit}">
                <div class="col-md-4">
                    <label class="form-label fw-semibold">Mật khẩu khởi tạo <span class="text-danger">*</span></label>
                    <input type="password" class="form-control" name="password" minlength="6" required placeholder="Tối thiểu 6 ký tự">
                    <c:if test="${not empty passwordError}"><div class="text-danger small mt-1"><c:out value="${passwordError}"/></div></c:if>
                </div>
            </c:if>

            <div class="${isEdit ? 'col-md-8' : 'col-md-4'}">
                <label class="form-label fw-semibold">Địa chỉ</label>
                <input type="text" class="form-control" name="diaChi" value="<c:out value='${staff.diaChi}'/>">
            </div>

            <div class="col-12">
                <div class="form-check">
                    <input class="form-check-input" type="checkbox" id="chkActive"
                           ${isSelfEdit ? 'disabled checked' : 'name="dangHoatDong" value="true"'}
                           ${not isSelfEdit and (empty staff or staff.dangHoatDong) ? 'checked' : ''}>
                    <label class="form-check-label fw-semibold" for="chkActive">Tài khoản đang hoạt động (Cho phép đăng nhập)</label>
                    <c:if test="${isSelfEdit}">
                        <input type="hidden" name="dangHoatDong" value="true">
                    </c:if>
                </div>
            </div>
        </div>

        <div class="mt-4 d-flex gap-2">
            <button type="submit" class="btn btn-coffee">
                <i class="bi bi-save"></i> ${isEdit ? 'Lưu thông tin' : 'Tạo nhân viên'}
            </button>
            <a href="${pageContext.request.contextPath}/manager/staff" class="btn btn-outline-secondary">Hủy bỏ</a>
        </div>
    </form>
</div>

<jsp:include page="/views/layout/footer.jsp"/>
