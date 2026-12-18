<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%-- @author Khoa (Nhóm PolyCoffee - JAV102) --%>
<jsp:include page="/views/layout/header.jsp"/>

<div class="d-flex flex-wrap justify-content-between align-items-center mb-3 gap-2">
    <div>
        <h4 class="fw-bold text-espresso mb-0 font-display"><i class="bi bi-cup-hot-fill text-caramel me-2"></i>Quản lý Đồ uống</h4>
        <p class="text-muted small mb-0">Quản lý thực đơn, danh mục, giá bán theo kích cỡ và trạng thái kinh doanh.</p>
    </div>
    <a href="${pageContext.request.contextPath}/manager/drinks/add" class="btn btn-coffee rounded-pill px-4">
        <i class="bi bi-plus-circle me-1"></i>Thêm đồ uống mới
    </a>
</div>

<c:if test="${param.msg eq 'created'}">
    <div class="alert alert-success alert-dismissible fade show">Thêm đồ uống mới thành công!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${param.msg eq 'updated'}">
    <div class="alert alert-success alert-dismissible fade show">Cập nhật thông tin đồ uống thành công!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${param.msg eq 'deleted'}">
    <div class="alert alert-success alert-dismissible fade show">Đã xóa đồ uống khỏi hệ thống!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${param.msg eq 'discontinued'}">
    <div class="alert alert-warning alert-dismissible fade show">Đồ uống đã có trong hóa đơn nên được chuyển sang trạng thái <strong>Ngừng bán</strong>!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${param.msg eq 'error' or param.msg eq 'notfound'}">
    <div class="alert alert-danger alert-dismissible fade show">Thao tác thất bại hoặc không tìm thấy đồ uống!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>

<div class="card card-poly p-3 bg-white mb-3">
    <form method="get" action="${pageContext.request.contextPath}/manager/drinks" class="row g-2 align-items-end">
        <div class="col-md-4">
            <label class="form-label small fw-semibold">Từ khóa (Mã / Tên món)</label>
            <input type="text" class="form-control" name="keyword" placeholder="Nhập tên hoặc mã đồ uống..."
                   value="<c:out value='${keyword}'/>">
        </div>
        <div class="col-md-3">
            <label class="form-label small fw-semibold">Loại đồ uống</label>
            <select class="form-select" name="categoryId">
                <option value="0">-- Tất cả danh mục --</option>
                <c:forEach items="${categories}" var="cat">
                    <option value="${cat.idDanhMuc}" ${categoryId == cat.idDanhMuc ? 'selected' : ''}>
                        <c:out value="${cat.tenDanhMuc}"/>
                    </option>
                </c:forEach>
            </select>
        </div>
        <div class="col-md-3">
            <label class="form-label small fw-semibold">Trạng thái</label>
            <select class="form-select" name="status">
                <option value="">-- Tất cả trạng thái --</option>
                <option value="AVAILABLE" ${status eq 'AVAILABLE' ? 'selected' : ''}>Đang bán</option>
                <option value="OUT_OF_STOCK" ${status eq 'OUT_OF_STOCK' ? 'selected' : ''}>Tạm hết</option>
                <option value="DISCONTINUED" ${status eq 'DISCONTINUED' ? 'selected' : ''}>Ngừng bán</option>
            </select>
        </div>
        <div class="col-md-2 d-flex gap-2">
            <button type="submit" class="btn btn-coffee flex-fill" style="min-height:40px;"><i class="bi bi-search me-1"></i>Tìm</button>
            <a href="${pageContext.request.contextPath}/manager/drinks" class="btn btn-outline-secondary d-inline-flex align-items-center justify-content-center" style="min-height:40px;width:42px;" title="Xóa bộ lọc">
                <i class="bi bi-arrow-clockwise"></i>
            </a>
        </div>
    </form>
</div>

<div class="card card-poly p-3 bg-white">
    <div class="d-flex justify-content-between align-items-center mb-2">
        <span class="small text-muted">Tổng cộng: <strong class="text-espresso pc-num">${totalItems}</strong> đồ uống (Trang ${currentPage}/${totalPages})</span>
    </div>
    <div class="table-responsive">
        <table class="table table-poly table-hover align-middle">
            <thead>
            <tr>
                <th>STT</th>
                <th>Ảnh</th>
                <th>Mã SP</th>
                <th>Tên đồ uống</th>
                <th>Loại</th>
                <th>Giá mặc định</th>
                <th class="text-center">Thứ tự</th>
                <th>Trạng thái</th>
                <th class="text-end">Hành động</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach items="${drinks}" var="item" varStatus="st">
                <tr>
                    <td class="pc-num">${(currentPage - 1) * 10 + st.index + 1}</td>
                    <td>
                        <c:choose>
                            <c:when test="${not empty item.hinhAnh and item.hinhAnh.startsWith('/')}">
                                <img src="${pageContext.request.contextPath}${item.hinhAnh}" alt="<c:out value='${item.tenSanPham}'/>" width="46" height="46"
                                     class="rounded-3 object-fit-cover border" onerror="this.src='${pageContext.request.contextPath}/assets/img/no-image.svg'">
                            </c:when>
                            <c:otherwise>
                                <img src="${pageContext.request.contextPath}/assets/img/no-image.svg" alt="Drink" width="46" height="46"
                                     class="rounded-3 object-fit-cover border">
                            </c:otherwise>
                        </c:choose>
                    </td>
                    <td data-col-role="detail"><code><c:out value="${item.maSanPham}"/></code></td>
                    <td data-col-role="primary">
                        <div class="fw-semibold text-espresso"><c:out value="${item.tenSanPham}"/></div>
                        <div class="small mt-1 d-flex gap-1">
                            <c:if test="${item.laMonBanChay}"><span class="badge bg-danger">Bán chạy</span></c:if>
                            <c:if test="${item.laMonMoi}"><span class="badge bg-info">Mới</span></c:if>
                        </div>
                    </td>
                    <td>
                        <div><c:out value="${catNameMap[item.idDanhMuc]}"/></div>
                        <c:if test="${catStatusMap[item.idDanhMuc] ne 'ACTIVE'}">
                            <span class="badge bg-secondary-subtle text-secondary border mt-1">Danh mục đang ẩn</span>
                        </c:if>
                    </td>
                    <td class="fw-bold text-espresso pc-num text-nowrap" data-col-role="meta">
                        <fmt:formatNumber value="${priceMap[item.idSanPham]}" type="number" groupingUsed="true"/>đ
                    </td>
                    <td class="text-center pc-num">${item.thuTuHienThi}</td>
                    <td>
                        <span class="badge ${item.trangThai eq 'AVAILABLE' ? 'bg-success' : (item.trangThai eq 'OUT_OF_STOCK' ? 'bg-warning' : 'bg-secondary')}">
                            <c:choose>
                                <c:when test="${item.trangThai eq 'AVAILABLE'}">Đang bán</c:when>
                                <c:when test="${item.trangThai eq 'OUT_OF_STOCK'}">Tạm hết</c:when>
                                <c:otherwise>Ngừng bán</c:otherwise>
                            </c:choose>
                        </span>
                    </td>
                    <td class="text-end">
                        <div class="action-group">
                            <a href="${pageContext.request.contextPath}/manager/drinks/edit?id=${item.idSanPham}"
                               class="btn btn-outline-coffee btn-sm">
                                <i class="bi bi-pencil-square"></i><span>Sửa</span>
                            </a>
                            <form method="post" action="${pageContext.request.contextPath}/manager/drinks/delete"
                                  onsubmit="return confirm('Xác nhận xóa hoặc ngừng kinh doanh món này?');">
                                <input type="hidden" name="drinkId" value="${item.idSanPham}">
                                <button type="submit" class="btn btn-outline-danger btn-sm">
                                    <i class="bi bi-trash"></i><span>Xóa</span>
                                </button>
                            </form>
                        </div>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty drinks}">
                <tr>
                    <td colspan="9" class="text-center text-muted py-4">Không tìm thấy đồ uống nào phù hợp.</td>
                </tr>
            </c:if>
            </tbody>
        </table>
    </div>

    <c:if test="${totalPages > 1}">
        <nav class="mt-3">
            <ul class="pagination pagination-sm justify-content-center mb-0">
                <c:forEach begin="1" end="${totalPages}" var="p">
                    <c:url var="pageUrl" value="/manager/drinks">
                        <c:param name="page" value="${p}"/>
                        <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
                        <c:if test="${categoryId > 0}"><c:param name="categoryId" value="${categoryId}"/></c:if>
                        <c:if test="${not empty status}"><c:param name="status" value="${status}"/></c:if>
                    </c:url>
                    <li class="page-item ${p == currentPage ? 'active' : ''}">
                        <a class="page-link" href="${pageUrl}">${p}</a>
                    </li>
                </c:forEach>
            </ul>
        </nav>
    </c:if>
</div>

<jsp:include page="/views/layout/footer.jsp"/>
