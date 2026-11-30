<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- @author Kiệt (Nhóm PolyCoffee - JAV102) --%>
<jsp:include page="/views/layout/header.jsp"/>

<c:set var="isEdit" value="${not empty customer and not empty customer.idKhachHang}"/>

<div class="d-flex flex-wrap justify-content-between align-items-center mb-3 gap-2">
    <div>
        <h4 class="fw-bold text-dark mb-1">
            <i class="bi bi-person-hearts text-warning"></i>
            ${isEdit ? 'Cập nhật Khách hàng thành viên' : 'Tạo Khách hàng thành viên mới'}
        </h4>
        <p class="text-muted small mb-0">
            ${isEdit ? 'Điều chỉnh hồ sơ, điểm tích lũy và trạng thái kích hoạt tài khoản.' : 'Tạo nhanh hồ sơ thành viên kèm tự động sinh Mã KH &amp; Mã PIN 6 số.'}
        </p>
    </div>
    <a href="${pageContext.request.contextPath}/manager/customers" class="btn btn-outline-secondary btn-sm">
        <i class="bi bi-arrow-left"></i> Quay lại danh sách
    </a>
</div>

<c:if test="${not empty error}">
    <div class="alert alert-danger alert-dismissible fade show">
        <c:out value="${error}"/>
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
</c:if>

<div class="card card-poly p-4 bg-white">
    <form method="post" action="${pageContext.request.contextPath}${isEdit ? '/manager/customers/edit' : '/manager/customers/add'}">
        <c:if test="${isEdit}">
            <input type="hidden" name="idKhachHang" value="${customer.idKhachHang}">
        </c:if>

        <div class="row g-3">
            <div class="col-md-4">
                <label class="form-label fw-semibold">Mã khách hàng <span class="badge bg-light text-muted border fw-normal">${isEdit ? 'Cố định' : 'Tự sinh'}</span></label>
                <input type="text" class="form-control" name="maKhachHang"
                       placeholder="Tự sinh tự động (VD: KH0001)"
                       value="<c:out value='${customer.maKhachHang}'/>" readonly>
            </div>
            <div class="col-md-4">
                <label class="form-label fw-semibold">Số điện thoại <span class="text-danger">*</span></label>
                <input type="text" class="form-control" name="soDienThoai" required pattern="0[0-9]{9}"
                       placeholder="09xxxxxxxx (10 số)"
                       value="<c:out value='${customer.soDienThoai}'/>" ${isEdit ? 'readonly' : ''}>
            </div>
            <div class="col-md-4">
                <label class="form-label fw-semibold">Họ và tên <span class="text-danger">*</span></label>
                <input type="text" class="form-control" name="hoTen" required
                       placeholder="Nhập họ tên khách hàng..."
                       value="<c:out value='${customer.hoTen}'/>">
            </div>

            <div class="col-md-6">
                <label class="form-label fw-semibold">Email</label>
                <input type="email" class="form-control" name="email" placeholder="example@gmail.com"
                       value="<c:out value='${customer.email}'/>">
            </div>

            <c:choose>
                <c:when test="${isEdit}">
                    <div class="col-md-3">
                        <label class="form-label fw-semibold">Điểm khả dụng</label>
                        <input type="number" class="form-control" name="diemKhaDung" min="0" value="${customer.diemKhaDung}">
                    </div>
                    <div class="col-md-3">
                        <label class="form-label fw-semibold">Tổng điểm tích lũy</label>
                        <input type="number" class="form-control" name="tongDiemTichLuy" min="0" value="${customer.tongDiemTichLuy}">
                    </div>

                    <div class="col-12">
                        <div class="alert alert-light border small mb-0 d-flex flex-wrap justify-content-between align-items-center gap-2">
                            <div>
                                Hạng hiện tại: <span class="badge bg-warning text-dark"><c:out value="${customer.hangThanhVien}"/></span>
                                &nbsp;|&nbsp; PIN kích hoạt: <code><c:out value="${customer.maPinKichHoat}"/></code>
                            </div>
                            <span class="text-muted">Quy đổi hạng theo tổng điểm: Bạc &ge; 100 • Vàng &ge; 400 • Kim Cương &ge; 1000</span>
                        </div>
                    </div>

                    <div class="col-12">
                        <div class="form-check">
                            <input class="form-check-input" type="checkbox" id="chkKhActive" name="dangHoatDong" value="true"
                                   ${customer.dangHoatDong ? 'checked' : ''}>
                            <label class="form-check-label fw-semibold" for="chkKhActive">Tài khoản đang hoạt động</label>
                        </div>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="col-md-6 d-flex align-items-end">
                        <div class="alert alert-info small mb-0 w-100 py-2">
                            <i class="bi bi-info-circle me-1"></i>
                            Hệ thống sẽ tự sinh <strong>Mã KH (KH0001...)</strong> và <strong>Mã PIN 6 số</strong> để khách hàng kích hoạt Cổng Web.
                        </div>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>

        <div class="mt-4 d-flex gap-2">
            <button type="submit" class="btn btn-coffee">
                <i class="bi bi-save"></i> ${isEdit ? 'Lưu thay đổi' : 'Tạo khách hàng'}
            </button>
            <a href="${pageContext.request.contextPath}/manager/customers" class="btn btn-outline-secondary">Hủy bỏ</a>
        </div>
    </form>
</div>

<jsp:include page="/views/layout/footer.jsp"/>
