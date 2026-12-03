<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- @author Quý (Nhóm PolyCoffee - JAV102) --%>
<jsp:include page="/views/layout/header.jsp"/>

<c:set var="isEdit" value="${not empty topping and not empty topping.idTopping}"/>

<div class="d-flex flex-wrap justify-content-between align-items-center mb-3 gap-2">
    <div>
        <h4 class="fw-bold text-dark mb-1">
            <i class="bi bi-cup-straw text-warning"></i>
            ${isEdit ? 'Cập nhật Topping' : 'Thêm Topping mới'}
        </h4>
        <p class="text-muted small mb-0">Thiết lập tên topping, giá bán thêm và trạng thái còn hàng / tạm hết.</p>
    </div>
    <a href="${pageContext.request.contextPath}/manager/toppings" class="btn btn-outline-secondary btn-sm">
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
    <form method="post" action="${pageContext.request.contextPath}${isEdit ? '/manager/toppings/edit' : '/manager/toppings/add'}">
        <input type="hidden" name="idTopping" value="${topping.idTopping}">

        <div class="row g-3">
            <div class="col-md-4">
                <label class="form-label fw-semibold">Mã Topping <span class="badge bg-light text-muted border fw-normal">Tự sinh</span></label>
                <input type="text" class="form-control" name="maTopping" placeholder="Tự sinh tự động khi lưu (VD: TP0001)"
                       value="<c:out value='${topping.maTopping}'/>" readonly>
            </div>
            <div class="col-md-8">
                <label class="form-label fw-semibold">Tên Topping <span class="text-danger">*</span></label>
                <input type="text" class="form-control" name="tenTopping" required maxlength="100"
                       placeholder="VD: Trân châu đường đen, Kem cheese..."
                       value="<c:out value='${topping.tenTopping}'/>">
            </div>

            <div class="col-md-4">
                <label class="form-label fw-semibold">Giá bán thêm (VNĐ) <span class="text-danger">*</span></label>
                <input type="number" min="0" step="1000" class="form-control" name="giaTopping" required
                       value="${empty topping ? 10000 : topping.giaTopping}">
            </div>
            <div class="col-md-4">
                <label class="form-label fw-semibold">Thứ tự hiển thị</label>
                <input type="number" min="0" class="form-control" name="thuTuHienThi"
                       value="${empty topping or empty topping.thuTuHienThi ? 1 : topping.thuTuHienThi}">
            </div>
            <div class="col-md-4">
                <label class="form-label fw-semibold">Trạng thái</label>
                <select class="form-select" name="trangThai">
                    <option value="AVAILABLE" ${topping.trangThai eq 'AVAILABLE' or empty topping ? 'selected' : ''}>AVAILABLE (Còn hàng)</option>
                    <option value="OUT_OF_STOCK" ${topping.trangThai eq 'OUT_OF_STOCK' ? 'selected' : ''}>OUT_OF_STOCK (Tạm hết)</option>
                    <option value="INACTIVE" ${topping.trangThai eq 'INACTIVE' ? 'selected' : ''}>INACTIVE (Ngừng kinh doanh)</option>
                </select>
            </div>
        </div>

        <div class="mt-4 d-flex gap-2">
            <button type="submit" class="btn btn-coffee">
                <i class="bi bi-save"></i> ${isEdit ? 'Lưu thay đổi' : 'Thêm Topping'}
            </button>
            <a href="${pageContext.request.contextPath}/manager/toppings" class="btn btn-outline-secondary">Hủy bỏ</a>
        </div>
    </form>
</div>

<jsp:include page="/views/layout/footer.jsp"/>
