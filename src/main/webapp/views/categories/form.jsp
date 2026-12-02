<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- @author Quang (Nhóm PolyCoffee - JAV102) --%>
<jsp:include page="/views/layout/header.jsp"/>

<c:set var="isEdit" value="${not empty category and not empty category.idDanhMuc}"/>

<div class="d-flex flex-wrap justify-content-between align-items-center mb-3 gap-2">
    <div>
        <h4 class="fw-bold text-dark mb-1">
            <i class="bi bi-tags-fill text-warning"></i>
            ${isEdit ? 'Cập nhật Loại đồ uống' : 'Thêm Loại đồ uống mới'}
        </h4>
        <p class="text-muted small mb-0">Thiết lập tên danh mục, mô tả, thứ tự hiển thị trên POS &amp; Web và trạng thái kinh doanh.</p>
    </div>
    <a href="${pageContext.request.contextPath}/manager/categories" class="btn btn-outline-secondary btn-sm">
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
    <form method="post" enctype="multipart/form-data"
          action="${pageContext.request.contextPath}${isEdit ? '/manager/categories/edit' : '/manager/categories/add'}">
        <input type="hidden" name="idDanhMuc" value="${category.idDanhMuc}">
        <input type="hidden" name="existingImage" value="<c:out value='${category.hinhAnh}'/>">

        <div class="row g-3">
            <div class="col-md-4">
                <label class="form-label fw-semibold">Mã danh mục <span class="badge bg-light text-muted border fw-normal">Tự sinh</span></label>
                <input type="text" class="form-control" name="maDanhMuc" placeholder="Tự sinh tự động khi lưu (VD: DM0001)"
                       value="<c:out value='${category.maDanhMuc}'/>" readonly>
            </div>
            <div class="col-md-8">
                <label class="form-label fw-semibold">Tên loại đồ uống <span class="text-danger">*</span></label>
                <input type="text" class="form-control" name="tenDanhMuc" required maxlength="100"
                       placeholder="VD: Cà phê Việt Nam, Trà trái cây..."
                       value="<c:out value='${category.tenDanhMuc}'/>">
            </div>

            <div class="col-md-3">
                <label class="form-label fw-semibold">Thứ tự hiển thị</label>
                <input type="number" min="0" class="form-control" name="thuTuHienThi"
                       value="${empty category ? 1 : category.thuTuHienThi}">
            </div>
            <div class="col-md-3">
                <label class="form-label fw-semibold">Trạng thái</label>
                <select class="form-select" name="trangThai">
                    <option value="ACTIVE" ${category.trangThai eq 'ACTIVE' or empty category ? 'selected' : ''}>ACTIVE (Đang hoạt động)</option>
                    <option value="INACTIVE" ${category.trangThai eq 'INACTIVE' ? 'selected' : ''}>INACTIVE (Đang ẩn)</option>
                </select>
            </div>
            <div class="col-md-6">
                <label class="form-label fw-semibold">Ảnh đại diện danh mục</label>
                <div class="d-flex align-items-center gap-2">
                    <c:set var="catPreviewSrc" value="${not empty category.hinhAnh and category.hinhAnh.startsWith('/') ? pageContext.request.contextPath.concat(category.hinhAnh) : (not empty category.hinhAnh ? category.hinhAnh : pageContext.request.contextPath.concat('/assets/img/no-image.svg'))}"/>
                    <img id="categoryPreviewImg" src="${catPreviewSrc}" alt="Preview" width="56" height="56"
                         class="rounded object-fit-cover border flex-shrink-0"
                         onerror="this.src='${pageContext.request.contextPath}/assets/img/no-image.svg'">
                    <div class="flex-grow-1">
                        <input type="file" class="form-control" name="image" accept="image/*" onchange="previewCategoryImg(this)">
                        <c:if test="${not empty category.hinhAnh}">
                            <div class="small text-muted mt-1 text-truncate" style="max-width:240px;"><code><c:out value="${category.hinhAnh}"/></code></div>
                        </c:if>
                    </div>
                </div>
            </div>

            <div class="col-12">
                <label class="form-label fw-semibold">Mô tả</label>
                <textarea class="form-control" name="moTa" rows="3" maxlength="300"
                          placeholder="Mô tả ngắn về nhóm đồ uống..."><c:out value="${category.moTa}"/></textarea>
            </div>
        </div>

        <div class="mt-4 d-flex gap-2">
            <button type="submit" class="btn btn-coffee">
                <i class="bi bi-save"></i> ${isEdit ? 'Lưu thay đổi' : 'Thêm danh mục'}
            </button>
            <a href="${pageContext.request.contextPath}/manager/categories" class="btn btn-outline-secondary">Hủy bỏ</a>
        </div>
    </form>
</div>

<script>
function previewCategoryImg(input) {
    if (!input || !input.files || !input.files[0]) return;
    const reader = new FileReader();
    reader.onload = function (ev) {
        const img = document.getElementById('categoryPreviewImg');
        if (img && ev.target && ev.target.result) {
            img.src = ev.target.result;
        }
    };
    reader.readAsDataURL(input.files[0]);
}
</script>

<jsp:include page="/views/layout/footer.jsp"/>
