<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- @author Quang (Nhóm PolyCoffee - JAV102) --%>
<jsp:include page="/views/layout/header.jsp"/>

<div class="d-flex flex-wrap justify-content-between align-items-center mb-3 gap-2">
    <div>
        <h4 class="fw-bold text-dark mb-1"><i class="bi bi-tags-fill text-caramel me-2"></i>Quản lý Loại đồ uống (Danh mục)</h4>
        <p class="text-muted small mb-0">Thêm mới, cập nhật hoặc ẩn/xóa thông minh loại đồ uống trong hệ thống.</p>
    </div>
    <a href="${pageContext.request.contextPath}/manager/categories/add" class="btn btn-coffee">
        <i class="bi bi-plus-circle"></i> Thêm danh mục mới
    </a>
</div>

<c:if test="${not empty message}">
    <div class="alert alert-success alert-dismissible fade show">
        <c:out value="${message}"/>
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
</c:if>
<c:if test="${not empty error}">
    <div class="alert alert-danger alert-dismissible fade show">
        <c:out value="${error}"/>
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
</c:if>

<div class="card card-poly p-3 bg-white mb-3">
    <form method="get" action="${pageContext.request.contextPath}/manager/categories" class="row g-2 align-items-end">
        <div class="col-md-6">
            <label class="form-label small fw-semibold">Từ khóa (Mã / Tên danh mục)</label>
            <input type="text" class="form-control" name="keyword" placeholder="Nhập mã hoặc tên loại đồ uống..."
                   value="<c:out value='${keyword}'/>">
        </div>
        <div class="col-md-4">
            <label class="form-label small fw-semibold">Trạng thái</label>
            <select class="form-select" name="status">
                <option value="">-- Tất cả trạng thái --</option>
                <option value="ACTIVE" ${status eq 'ACTIVE' ? 'selected' : ''}>ACTIVE (Đang hoạt động)</option>
                <option value="INACTIVE" ${status eq 'INACTIVE' ? 'selected' : ''}>INACTIVE (Đang ẩn)</option>
            </select>
        </div>
        <div class="col-md-2 d-flex gap-2">
            <button type="submit" class="btn btn-coffee flex-fill"><i class="bi bi-search"></i> Tìm</button>
            <a href="${pageContext.request.contextPath}/manager/categories" class="btn btn-outline-secondary" title="Đặt lại bộ lọc">
                <i class="bi bi-arrow-clockwise"></i>
            </a>
        </div>
    </form>
</div>

<div class="card card-poly p-3 bg-white">
    <div class="small text-muted mb-2">Tổng cộng: <strong>${list.size()}</strong> danh mục</div>
    <div class="table-responsive">
        <table class="table table-poly table-hover align-middle mb-0">
            <thead>
            <tr>
                <th>STT</th>
                <th>Ảnh</th>
                <th>Mã</th>
                <th>Tên loại &amp; Mô tả</th>
                <th class="text-center">Số món</th>
                <th class="text-center">Thứ tự</th>
                <th>Trạng thái</th>
                <th class="text-end">Hành động</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach items="${list}" var="item" varStatus="st">
                <tr>
                    <td>${st.index + 1}</td>
                    <td>
                        <c:choose>
                            <c:when test="${not empty item.hinhAnh and item.hinhAnh.startsWith('http')}">
                                <img src="${item.hinhAnh}" alt="<c:out value='${item.tenDanhMuc}'/>" width="44" height="44"
                                     class="rounded-3 object-fit-cover border" onerror="this.src='${pageContext.request.contextPath}/assets/img/no-image.svg'">
                            </c:when>
                            <c:when test="${not empty item.hinhAnh and item.hinhAnh.startsWith('/')}">
                                <img src="${pageContext.request.contextPath}${item.hinhAnh}" alt="<c:out value='${item.tenDanhMuc}'/>" width="44" height="44"
                                     class="rounded-3 object-fit-cover border" onerror="this.src='${pageContext.request.contextPath}/assets/img/no-image.svg'">
                            </c:when>
                            <c:otherwise>
                                <img src="${pageContext.request.contextPath}/assets/img/no-image.svg" alt="Category" width="44" height="44"
                                     class="rounded-3 object-fit-cover border">
                            </c:otherwise>
                        </c:choose>
                    </td>
                    <td data-col-role="detail"><code><c:out value="${item.maDanhMuc}"/></code></td>
                    <td data-col-role="primary">
                        <div class="fw-semibold text-espresso"><c:out value="${item.tenDanhMuc}"/></div>
                        <c:if test="${not empty item.moTa}">
                            <small class="text-muted"><c:out value="${item.moTa}"/></small>
                        </c:if>
                    </td>
                    <td class="text-center"><span class="badge bg-light text-dark border">${drinkCounts[item.idDanhMuc]}</span></td>
                    <td class="text-center">${item.thuTuHienThi}</td>
                    <td>
                        <span class="badge ${item.trangThai eq 'ACTIVE' ? 'bg-success' : 'bg-secondary'}">
                            ${item.trangThai eq 'ACTIVE' ? 'Hoạt động' : 'Đang ẩn'}
                        </span>
                    </td>
                    <td class="text-end">
                        <div class="action-group">
                            <a class="btn btn-sm btn-outline-primary"
                               href="${pageContext.request.contextPath}/manager/categories/edit?id=${item.idDanhMuc}">
                                <i class="bi bi-pencil-square"></i> Sửa
                            </a>
                            <form method="post" action="${pageContext.request.contextPath}/manager/categories/delete"
                                  onsubmit="return confirm('Xác nhận xóa hoặc ẩn danh mục này?');">
                                <input type="hidden" name="idDanhMuc" value="${item.idDanhMuc}">
                                <button type="submit" class="btn btn-sm btn-outline-danger">
                                    <i class="bi bi-trash"></i> Xóa
                                </button>
                            </form>
                        </div>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty list}">
                <tr><td colspan="8" class="text-center text-muted py-4">Không tìm thấy danh mục nào phù hợp.</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/views/layout/footer.jsp"/>
