<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%-- @author Quý (Nhóm PolyCoffee - JAV102) --%>
<jsp:include page="/views/layout/header.jsp"/>

<div class="d-flex flex-wrap justify-content-between align-items-center mb-3 gap-2">
    <div>
        <h4 class="fw-bold text-dark mb-1"><i class="bi bi-cup-straw text-caramel me-2"></i>Quản lý Topping</h4>
        <p class="text-muted small mb-0">Thêm mới, cập nhật giá và bật/tắt nhanh trạng thái còn hàng của các loại Topping.</p>
    </div>
    <a href="${pageContext.request.contextPath}/manager/toppings/add" class="btn btn-coffee">
        <i class="bi bi-plus-circle"></i> Thêm Topping mới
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
    <form method="get" action="${pageContext.request.contextPath}/manager/toppings" class="row g-2 align-items-end">
        <div class="col-md-6">
            <label class="form-label small fw-semibold">Từ khóa (Mã / Tên Topping)</label>
            <input type="text" class="form-control" name="keyword" placeholder="Nhập mã hoặc tên Topping..."
                   value="<c:out value='${keyword}'/>">
        </div>
        <div class="col-md-4">
            <label class="form-label small fw-semibold">Trạng thái</label>
            <select class="form-select" name="status">
                <option value="">-- Tất cả trạng thái --</option>
                <option value="AVAILABLE" ${status eq 'AVAILABLE' ? 'selected' : ''}>Còn hàng (AVAILABLE)</option>
                <option value="OUT_OF_STOCK" ${status eq 'OUT_OF_STOCK' ? 'selected' : ''}>Tạm hết (OUT_OF_STOCK)</option>
                <option value="INACTIVE" ${status eq 'INACTIVE' ? 'selected' : ''}>Ngừng bán (INACTIVE)</option>
            </select>
        </div>
        <div class="col-md-2 d-flex gap-2">
            <button type="submit" class="btn btn-coffee flex-fill"><i class="bi bi-search"></i> Tìm</button>
            <a href="${pageContext.request.contextPath}/manager/toppings" class="btn btn-outline-secondary" title="Đặt lại bộ lọc">
                <i class="bi bi-arrow-clockwise"></i>
            </a>
        </div>
    </form>
</div>

<div class="card card-poly p-3 bg-white">
    <div class="small text-muted mb-2">Tổng cộng: <strong>${list.size()}</strong> Topping</div>
    <div class="table-responsive">
        <table class="table table-poly table-hover align-middle mb-0">
            <thead>
            <tr>
                <th>STT</th>
                <th>Mã</th>
                <th>Tên Topping</th>
                <th class="text-end">Giá bán thêm</th>
                <th class="text-center">Thứ tự</th>
                <th>Trạng thái</th>
                <th class="text-end">Hành động</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach items="${list}" var="tp" varStatus="st">
                <tr>
                    <td>${st.index + 1}</td>
                    <td data-col-role="detail"><code><c:out value="${tp.maTopping}"/></code></td>
                    <td class="fw-semibold text-espresso" data-col-role="primary"><c:out value="${tp.tenTopping}"/></td>
                    <td class="text-end fw-bold text-espresso pc-num text-nowrap"><fmt:formatNumber value="${tp.giaTopping}" pattern="#,##0"/> đ</td>
                    <td class="text-center pc-num">${tp.thuTuHienThi}</td>
                    <td>
                        <span class="badge ${tp.trangThai eq 'AVAILABLE' ? 'bg-success' : (tp.trangThai eq 'OUT_OF_STOCK' ? 'bg-warning text-dark' : 'bg-secondary')}">
                            ${tp.trangThai eq 'AVAILABLE' ? 'Còn hàng' : (tp.trangThai eq 'OUT_OF_STOCK' ? 'Tạm hết' : 'Ngừng bán')}
                        </span>
                    </td>
                    <td class="text-end">
                        <div class="action-group">
                            <a class="btn btn-sm btn-outline-primary"
                               href="${pageContext.request.contextPath}/manager/toppings/edit?id=${tp.idTopping}">
                                <i class="bi bi-pencil-square"></i> Sửa
                            </a>
                            <c:if test="${tp.trangThai ne 'INACTIVE'}">
                                <form method="post" action="${pageContext.request.contextPath}/manager/toppings/toggle-status">
                                    <input type="hidden" name="idTopping" value="${tp.idTopping}">
                                    <input type="hidden" name="trangThai" value="${tp.trangThai eq 'AVAILABLE' ? 'OUT_OF_STOCK' : 'AVAILABLE'}">
                                    <button type="submit" class="btn btn-sm ${tp.trangThai eq 'AVAILABLE' ? 'btn-outline-warning' : 'btn-outline-success'}"
                                            title="${tp.trangThai eq 'AVAILABLE' ? 'Đánh dấu tạm hết hàng' : 'Mở bán lại'}">
                                        <i class="bi ${tp.trangThai eq 'AVAILABLE' ? 'bi-pause-circle' : 'bi-play-circle'}"></i>
                                        ${tp.trangThai eq 'AVAILABLE' ? 'Tạm hết' : 'Mở bán'}
                                    </button>
                                </form>
                            </c:if>
                            <form method="post" action="${pageContext.request.contextPath}/manager/toppings/delete"
                                  onsubmit="return confirm('Xác nhận xóa hoặc ngừng kinh doanh Topping này?');">
                                <input type="hidden" name="idTopping" value="${tp.idTopping}">
                                <button type="submit" class="btn btn-sm btn-outline-danger">
                                    <i class="bi bi-trash"></i> Xóa
                                </button>
                            </form>
                        </div>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty list}">
                <tr><td colspan="7" class="text-center text-muted py-4">Không tìm thấy Topping nào phù hợp.</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/views/layout/footer.jsp"/>
