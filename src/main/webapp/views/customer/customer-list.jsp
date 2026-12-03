<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- @author Kiệt (Nhóm PolyCoffee - JAV102) --%>
<jsp:include page="/views/layout/header.jsp"/>

<div class="d-flex flex-wrap justify-content-between align-items-center mb-3 gap-2">
    <div>
        <h4 class="fw-bold text-espresso mb-0 font-display"><i class="bi bi-person-hearts text-caramel me-2"></i>Quản lý Khách hàng &amp; Điểm thành viên</h4>
        <p class="text-muted small mb-0">Tra cứu hạng Đồng / Bạc / Vàng / Kim Cương, quản lý điểm tích lũy và khóa/mở tài khoản.</p>
    </div>
    <a href="${pageContext.request.contextPath}/manager/customers/add" class="btn btn-coffee rounded-pill px-4">
        <i class="bi bi-person-plus me-1"></i>Tạo khách hàng mới
    </a>
</div>

<c:if test="${param.msg eq 'created'}">
    <div class="alert alert-success alert-dismissible fade show">Tạo khách hàng mới thành công và đã sinh mã PIN kích hoạt!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${param.msg eq 'updated'}">
    <div class="alert alert-success alert-dismissible fade show">Cập nhật hồ sơ và điểm thành viên thành công!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${param.msg eq 'status_ok'}">
    <div class="alert alert-info alert-dismissible fade show">Đã cập nhật trạng thái hoạt động của khách hàng!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${param.msg eq 'notfound' or param.msg eq 'error'}">
    <div class="alert alert-danger alert-dismissible fade show">Không tìm thấy khách hàng hoặc thao tác thất bại!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>

<div class="card card-poly p-3 bg-white mb-3">
    <form method="get" action="${pageContext.request.contextPath}/manager/customers" class="row g-2 align-items-end">
        <div class="col-md-5">
            <label class="form-label small fw-semibold">Từ khóa (SĐT / Họ tên / Mã KH)</label>
            <input type="text" class="form-control" name="keyword" placeholder="Tìm SĐT, Họ tên hoặc Mã KH..."
                   value="<c:out value='${keyword}'/>">
        </div>
        <div class="col-md-3">
            <label class="form-label small fw-semibold">Hạng thành viên</label>
            <select class="form-select" name="tier">
                <option value="">-- Tất cả hạng --</option>
                <option value="Đồng" ${tier eq 'Đồng' ? 'selected' : ''}>Đồng</option>
                <option value="Bạc" ${tier eq 'Bạc' ? 'selected' : ''}>Bạc</option>
                <option value="Vàng" ${tier eq 'Vàng' ? 'selected' : ''}>Vàng</option>
                <option value="Kim Cương" ${tier eq 'Kim Cương' ? 'selected' : ''}>Kim Cương</option>
            </select>
        </div>
        <div class="col-md-2">
            <label class="form-label small fw-semibold">Trạng thái</label>
            <select class="form-select" name="status">
                <option value="">-- Tất cả --</option>
                <option value="1" ${status eq '1' ? 'selected' : ''}>Hoạt động</option>
                <option value="0" ${status eq '0' ? 'selected' : ''}>Đã khóa</option>
            </select>
        </div>
        <div class="col-md-2 d-flex gap-2">
            <button type="submit" class="btn btn-coffee flex-fill" style="min-height:40px;"><i class="bi bi-search me-1"></i>Tìm</button>
            <a href="${pageContext.request.contextPath}/manager/customers" class="btn btn-outline-secondary d-inline-flex align-items-center justify-content-center" style="min-height:40px;width:42px;" title="Đặt lại bộ lọc">
                <i class="bi bi-arrow-clockwise"></i>
            </a>
        </div>
    </form>
</div>

<div class="card card-poly p-3 bg-white">
    <div class="small text-muted mb-2">Tổng cộng: <strong class="text-espresso pc-num">${totalItems}</strong> khách hàng (Trang ${currentPage}/${totalPages})</div>
    <div class="table-responsive">
        <table class="table table-poly table-hover align-middle mb-0">
            <thead>
            <tr>
                <th>Mã KH</th>
                <th>Khách hàng &amp; Liên hệ</th>
                <th>Hạng</th>
                <th>Điểm (KD / Tổng)</th>
                <th>PIN</th>
                <th>Trạng thái</th>
                <th class="text-end">Hành động</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach items="${customers}" var="kh">
                <tr>
                    <td data-col-role="detail"><code><c:out value="${kh.maKhachHang}"/></code></td>
                    <td data-col-role="primary">
                        <div class="fw-semibold text-espresso"><c:out value="${kh.hoTen}"/></div>
                        <div class="small text-muted pc-num"><c:out value="${kh.soDienThoai}"/></div>
                        <c:if test="${not empty kh.email}">
                            <div class="small text-muted text-truncate" style="max-width:210px;"><c:out value="${kh.email}"/></div>
                        </c:if>
                    </td>
                    <td data-col-role="detail"><span class="badge bg-warning text-dark"><c:out value="${kh.hangThanhVien}"/></span></td>
                    <td class="pc-num text-nowrap" data-col-role="detail"><strong>${kh.diemKhaDung}</strong> / ${kh.tongDiemTichLuy}</td>
                    <td data-col-role="detail">
                        <c:choose>
                            <c:when test="${not empty kh.maPinKichHoat}">
                                <code title="Mã PIN kích hoạt đã được ẩn bảo mật">••••••</code>
                            </c:when>
                            <c:otherwise>
                                <span class="text-muted">—</span>
                            </c:otherwise>
                        </c:choose>
                    </td>
                    <td data-col-role="meta">
                        <span class="badge ${kh.dangHoatDong ? 'bg-success' : 'bg-secondary'}">
                            ${kh.dangHoatDong ? 'Hoạt động' : 'Đã khóa'}
                        </span>
                    </td>
                    <td class="text-end" data-col-role="actions">
                        <div class="action-group">
                            <a href="${pageContext.request.contextPath}/manager/customers/edit?id=${kh.idKhachHang}"
                               class="btn btn-outline-coffee btn-sm">
                                <i class="bi bi-pencil-square"></i><span>Sửa</span>
                            </a>
                            <form method="post" action="${pageContext.request.contextPath}/manager/customers/toggle-status"
                                  onsubmit="return confirm('Xác nhận ${kh.dangHoatDong ? 'khóa' : 'mở khóa'} tài khoản khách hàng này?');">
                                <input type="hidden" name="idKhachHang" value="${kh.idKhachHang}">
                                <input type="hidden" name="active" value="${kh.dangHoatDong ? 'false' : 'true'}">
                                <button type="submit" class="btn btn-sm ${kh.dangHoatDong ? 'btn-outline-warning' : 'btn-outline-success'}">
                                    <i class="bi ${kh.dangHoatDong ? 'bi-lock' : 'bi-unlock'}"></i><span>${kh.dangHoatDong ? 'Khóa' : 'Mở'}</span>
                                </button>
                            </form>
                        </div>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty customers}">
                <tr><td colspan="7" class="text-center text-muted py-4">Không tìm thấy khách hàng nào phù hợp.</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
    <c:if test="${totalPages > 1}">
        <nav class="mt-3">
            <ul class="pagination pagination-sm justify-content-center mb-0">
                <c:forEach begin="1" end="${totalPages}" var="p">
                    <c:url var="pageUrl" value="/manager/customers">
                        <c:param name="page" value="${p}"/>
                        <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
                        <c:if test="${not empty tier}"><c:param name="tier" value="${tier}"/></c:if>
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
