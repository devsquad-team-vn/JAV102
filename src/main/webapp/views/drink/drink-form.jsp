<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- @author Quang (Nhóm PolyCoffee - JAV102) --%>
<jsp:include page="/views/layout/header.jsp"/>

<c:set var="isEdit" value="${not empty drink and not empty drink.idSanPham}"/>

<div class="d-flex justify-content-between align-items-center mb-3">
    <div>
        <h4 class="fw-bold text-dark mb-1">
            <i class="bi bi-cup-hot text-warning"></i>
            ${isEdit ? 'Cập nhật Đồ uống' : 'Thêm Đồ uống mới'}
        </h4>
        <p class="text-muted small mb-0">Nhập thông tin chi tiết món uống, giá bán mặc định (Size M) và ảnh minh họa.</p>
    </div>
    <a href="${pageContext.request.contextPath}/manager/drinks" class="btn btn-outline-secondary btn-sm">
        <i class="bi bi-arrow-left"></i> Quay lại danh sách
    </a>
</div>

<c:if test="${not empty error}">
    <div class="alert alert-danger alert-dismissible fade show"><c:out value="${error}"/><button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>

<div class="card card-poly p-4 bg-white">
    <form method="post" enctype="multipart/form-data"
          action="${pageContext.request.contextPath}${isEdit ? '/manager/drinks/edit' : '/manager/drinks/add'}">
        <input type="hidden" name="idSanPham" value="${drink.idSanPham}">
        <input type="hidden" name="existingImage" value="<c:out value='${drink.hinhAnh}'/>">

        <div class="row g-3">
            <div class="col-md-3">
                <label class="form-label fw-semibold">Mã sản phẩm <span class="badge bg-light text-muted border fw-normal">Tự sinh</span></label>
                <input type="text" class="form-control" name="maSanPham"
                       placeholder="Tự sinh tự động khi lưu (VD: SP0001)"
                       value="<c:out value='${drink.maSanPham}'/>" readonly>
            </div>
            <div class="col-md-4">
                <label class="form-label fw-semibold">Loại đồ uống <span class="text-danger">*</span></label>
                <select class="form-select" name="idDanhMuc" required>
                    <option value="0">-- Chọn danh mục --</option>
                    <c:forEach items="${categories}" var="cat">
                        <option value="${cat.idDanhMuc}" ${drink.idDanhMuc == cat.idDanhMuc ? 'selected' : ''}>
                            <c:out value="${cat.tenDanhMuc}"/>
                        </option>
                    </c:forEach>
                </select>
                <c:if test="${not empty errorCategory}"><div class="text-danger small mt-1"><c:out value="${errorCategory}"/></div></c:if>
            </div>
            <div class="col-md-2">
                <label class="form-label fw-semibold">Thứ tự hiển thị</label>
                <input type="number" min="0" class="form-control" name="thuTuHienThi"
                       value="${empty drink or empty drink.thuTuHienThi ? 1 : drink.thuTuHienThi}">
            </div>
            <div class="col-md-3">
                <label class="form-label fw-semibold">Trạng thái</label>
                <select class="form-select" name="trangThai">
                    <option value="AVAILABLE" ${empty drink.trangThai or drink.trangThai eq 'AVAILABLE' ? 'selected' : ''}>AVAILABLE (Đang bán)</option>
                    <option value="OUT_OF_STOCK" ${drink.trangThai eq 'OUT_OF_STOCK' ? 'selected' : ''}>OUT_OF_STOCK (Tạm hết)</option>
                    <option value="DISCONTINUED" ${drink.trangThai eq 'DISCONTINUED' ? 'selected' : ''}>DISCONTINUED (Ngừng bán)</option>
                </select>
            </div>

            <div class="col-md-5">
                <label class="form-label fw-semibold">Tên đồ uống <span class="text-danger">*</span></label>
                <input type="text" class="form-control" name="tenSanPham" required placeholder="VD: Cà phê Sữa Đá"
                       value="<c:out value='${drink.tenSanPham}'/>">
                <c:if test="${not empty errorName}"><div class="text-danger small mt-1"><c:out value="${errorName}"/></div></c:if>
            </div>
            <div class="col-md-3">
                <label class="form-label fw-semibold">Giá Size M mặc định (VNĐ) <span class="text-danger">*</span></label>
                <input type="number" class="form-control" name="giaBan" min="1000" step="1000" required
                       value="${empty sizeM ? (empty defaultPrice ? 35000 : defaultPrice) : sizeM.giaBan}">
                <c:if test="${not empty errorPrice}"><div class="text-danger small mt-1"><c:out value="${errorPrice}"/></div></c:if>
            </div>
            <div class="col-md-4">
                <label class="form-label fw-semibold">Hình ảnh đồ uống</label>
                <div class="d-flex align-items-center gap-2">
                    <c:set var="previewSrc" value="${not empty drink.hinhAnh and drink.hinhAnh.startsWith('/') ? pageContext.request.contextPath.concat(drink.hinhAnh) : (not empty drink.hinhAnh ? drink.hinhAnh : pageContext.request.contextPath.concat('/assets/img/no-image.svg'))}"/>
                    <img id="drinkPreviewImg" src="${previewSrc}" alt="Preview" width="64" height="64"
                         class="rounded object-fit-cover border flex-shrink-0"
                         onerror="this.src='${pageContext.request.contextPath}/assets/img/no-image.svg'">
                    <div class="flex-grow-1">
                        <input type="file" class="form-control" name="image" accept="image/*" onchange="previewDrinkImg(this)">
                        <c:if test="${not empty drink.hinhAnh}">
                            <div class="small text-muted mt-1 text-truncate" style="max-width:220px;"><code><c:out value="${drink.hinhAnh}"/></code></div>
                        </c:if>
                    </div>
                </div>
            </div>

            <div class="col-12">
                <div class="border rounded p-3 bg-light">
                    <div class="fw-semibold mb-2"><i class="bi bi-rulers"></i> Cấu hình đa Kích cỡ &amp; Trạng thái từng Size (S / M / L)</div>
                    <div class="row g-2 small">
                        <div class="col-md-4">
                            <label class="form-label fw-semibold">Giá Size S (để trống nếu không bán)</label>
                            <div class="input-group input-group-sm">
                                <input type="number" class="form-control" name="giaSizeS" min="0" step="1000" placeholder="VD: 29000" value="${sizeS.giaBan}">
                                <select class="form-select" name="statusSizeS" style="max-width:130px">
                                    <option value="AVAILABLE" ${empty sizeS or sizeS.trangThai eq 'AVAILABLE' ? 'selected' : ''}>AVAILABLE</option>
                                    <option value="OUT_OF_STOCK" ${sizeS.trangThai eq 'OUT_OF_STOCK' ? 'selected' : ''}>OUT_OF_STOCK</option>
                                </select>
                            </div>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label fw-semibold">Trạng thái Size M (Bắt buộc)</label>
                            <select class="form-select form-select-sm" name="statusSizeM">
                                <option value="AVAILABLE" ${empty sizeM or sizeM.trangThai eq 'AVAILABLE' ? 'selected' : ''}>AVAILABLE (Đang bán)</option>
                                <option value="OUT_OF_STOCK" ${sizeM.trangThai eq 'OUT_OF_STOCK' ? 'selected' : ''}>OUT_OF_STOCK (Tạm hết)</option>
                            </select>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label fw-semibold">Giá Size L (để trống nếu không bán)</label>
                            <div class="input-group input-group-sm">
                                <input type="number" class="form-control" name="giaSizeL" min="0" step="1000" placeholder="VD: 45000" value="${sizeL.giaBan}">
                                <select class="form-select" name="statusSizeL" style="max-width:130px">
                                    <option value="AVAILABLE" ${empty sizeL or sizeL.trangThai eq 'AVAILABLE' ? 'selected' : ''}>AVAILABLE</option>
                                    <option value="OUT_OF_STOCK" ${sizeL.trangThai eq 'OUT_OF_STOCK' ? 'selected' : ''}>OUT_OF_STOCK</option>
                                </select>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="col-12">
                <label class="form-label fw-semibold">Mô tả đồ uống</label>
                <textarea class="form-control" name="moTa" rows="2" placeholder="Hương vị, ghi chú phục vụ..."><c:out value="${drink.moTa}"/></textarea>
            </div>

            <div class="col-12">
                <div class="d-flex flex-wrap gap-4 border rounded p-3 bg-light">
                    <div class="form-check">
                        <input class="form-check-input" type="checkbox" id="chkDuongDa" name="choPhepDuongDa" value="true"
                               ${empty drink or drink.choPhepDuongDa ? 'checked' : ''}>
                        <label class="form-check-label" for="chkDuongDa">Cho phép tùy chỉnh Đường / Đá</label>
                    </div>
                    <div class="form-check">
                        <input class="form-check-input" type="checkbox" id="chkTopping" name="choPhepTopping" value="true"
                               ${empty drink or drink.choPhepTopping ? 'checked' : ''}>
                        <label class="form-check-label" for="chkTopping">Cho phép thêm Topping</label>
                    </div>
                    <div class="form-check">
                        <input class="form-check-input" type="checkbox" id="chkBanChay" name="laMonBanChay" value="true"
                               ${drink.laMonBanChay ? 'checked' : ''}>
                        <label class="form-check-label" for="chkBanChay">Đánh dấu Món bán chạy</label>
                    </div>
                    <div class="form-check">
                        <input class="form-check-input" type="checkbox" id="chkMoi" name="laMonMoi" value="true"
                               ${drink.laMonMoi ? 'checked' : ''}>
                        <label class="form-check-label" for="chkMoi">Đánh dấu Món mới</label>
                    </div>
                </div>
            </div>
        </div>

        <div class="mt-4 d-flex gap-2">
            <button type="submit" class="btn btn-coffee">
                <i class="bi bi-save"></i> ${isEdit ? 'Lưu thay đổi' : 'Thêm đồ uống'}
            </button>
            <a href="${pageContext.request.contextPath}/manager/drinks" class="btn btn-outline-secondary">Hủy bỏ</a>
        </div>
    </form>
</div>

<script>
function previewDrinkImg(input) {
    if (!input || !input.files || !input.files[0]) return;
    const reader = new FileReader();
    reader.onload = function (ev) {
        const img = document.getElementById('drinkPreviewImg');
        if (img && ev.target && ev.target.result) {
            img.src = ev.target.result;
        }
    };
    reader.readAsDataURL(input.files[0]);
}
</script>

<jsp:include page="/views/layout/footer.jsp"/>
