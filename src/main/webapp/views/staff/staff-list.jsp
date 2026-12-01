<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- @author Nam (Nhóm PolyCoffee - JAV102) --%>
<jsp:include page="/views/layout/header.jsp"/>

<div class="d-flex flex-wrap justify-content-between align-items-center mb-3 gap-2">
    <div>
        <h4 class="fw-bold text-espresso mb-0 font-display"><i class="bi bi-people-fill text-caramel me-2"></i>Quản lý Nhân viên</h4>
        <p class="text-muted small mb-0">Tìm kiếm nhân viên, khóa/mở khóa tài khoản và cấp lại mật khẩu qua Email.</p>
    </div>
    <a href="${pageContext.request.contextPath}/manager/staff/add" class="btn btn-coffee rounded-pill px-4">
        <i class="bi bi-person-plus me-1"></i>Thêm nhân viên
    </a>
</div>

<c:if test="${not empty message}">
    <div class="alert alert-success alert-dismissible fade show"><c:out value="${message}"/><button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${not empty error}">
    <div class="alert alert-danger alert-dismissible fade show"><c:out value="${error}"/><button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${param.msg eq 'created'}">
    <div class="alert alert-success alert-dismissible fade show">Thêm tài khoản nhân viên mới thành công!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${param.msg eq 'updated'}">
    <div class="alert alert-success alert-dismissible fade show">Cập nhật thông tin nhân viên thành công!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${param.msg eq 'status_ok'}">
    <div class="alert alert-info alert-dismissible fade show">Đã cập nhật trạng thái hoạt động của nhân viên!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${param.msg eq 'self_lock_blocked' or param.msg eq 'self_guard'}">
    <div class="alert alert-warning alert-dismissible fade show">Không thể tự khóa tài khoản Quản trị đang đăng nhập hoặc tự hạ quyền ADMIN của chính mình!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${param.msg eq 'last_admin_blocked'}">
    <div class="alert alert-warning alert-dismissible fade show">Không thể khóa, hạ quyền hoặc xóa tài khoản Quản trị (ADMIN) hoạt động cuối cùng của hệ thống!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${param.msg eq 'deleted'}">
    <div class="alert alert-success alert-dismissible fade show">Đã xóa vĩnh viễn nhân viên thành công!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${param.msg eq 'soft_deleted'}">
    <div class="alert alert-info alert-dismissible fade show">Nhân viên đã phát sinh ca làm việc / hóa đơn / nhật ký nên hệ thống đã chuyển sang ngừng hoạt động để bảo toàn dữ liệu!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${param.msg eq 'self_delete_blocked'}">
    <div class="alert alert-warning alert-dismissible fade show">Không thể xóa tài khoản Quản trị đang đăng nhập!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${param.msg eq 'error'}">
    <div class="alert alert-danger alert-dismissible fade show">Thao tác thất bại, vui lòng thử lại!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>

<div class="card card-poly p-3 bg-white mb-3">
    <form method="get" action="${pageContext.request.contextPath}/manager/staff" class="row g-2 align-items-end">
        <div class="col-md-4">
            <label class="form-label small fw-semibold">Họ tên</label>
            <input type="text" class="form-control" name="hoTen" placeholder="Tìm theo họ tên..." value="<c:out value='${hoTen}'/>">
        </div>
        <div class="col-md-4">
            <label class="form-label small fw-semibold">Email</label>
            <input type="text" class="form-control" name="email" placeholder="Tìm theo email..." value="<c:out value='${email}'/>">
        </div>
        <div class="col-md-2">
            <label class="form-label small fw-semibold">Trạng thái</label>
            <select class="form-select" name="trangThai">
                <option value="">-- Tất cả --</option>
                <option value="1" ${trangThai eq '1' ? 'selected' : ''}>Hoạt động</option>
                <option value="0" ${trangThai eq '0' ? 'selected' : ''}>Đã khóa</option>
            </select>
        </div>
        <div class="col-md-2 d-flex gap-2">
            <button type="submit" class="btn btn-coffee flex-fill" style="min-height:40px;"><i class="bi bi-search me-1"></i>Tìm</button>
            <a href="${pageContext.request.contextPath}/manager/staff" class="btn btn-outline-secondary d-inline-flex align-items-center justify-content-center" style="min-height:40px;width:42px;" title="Đặt lại bộ lọc"><i class="bi bi-arrow-clockwise"></i></a>
        </div>
    </form>
</div>

<div class="card card-poly p-3 bg-white">
    <div class="small text-muted mb-2">Tổng cộng: <strong class="text-espresso pc-num">${totalItems}</strong> nhân viên (Trang ${currentPage}/${totalPages})</div>
    <div class="table-responsive">
        <table class="table table-poly table-hover align-middle mb-0">
            <thead>
            <tr>
                <th>Nhân viên &amp; Mã NV</th>
                <th>Email / SĐT</th>
                <th>Vai trò</th>
                <th>Trạng thái</th>
                <th class="text-end">Hành động</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach items="${staffList}" var="item">
                <c:set var="isSelf" value="${sessionScope.user.idNhanVien == item.idNhanVien}"/>
                <tr>
                    <td data-col-role="primary">
                        <div class="d-flex flex-wrap align-items-center gap-1 fw-semibold text-espresso">
                            <span><c:out value="${item.hoTen}"/></span>
                            <c:if test="${isSelf}">
                                <span class="badge bg-warning text-dark">Bạn</span>
                            </c:if>
                        </div>
                        <div class="small text-muted mt-1">
                            <code><c:out value="${item.maNhanVien}"/></code> &bull; @<c:out value="${item.tenDangNhap}"/>
                        </div>
                    </td>
                    <td data-col-role="detail">
                        <div class="small"><c:out value="${item.email}"/></div>
                        <small class="text-muted pc-num"><c:out value="${item.soDienThoai}"/></small>
                    </td>
                    <td data-col-role="detail">
                        <span class="badge ${item.vaiTro eq 'ADMIN' ? 'bg-danger' : 'bg-primary'}">
                            <c:out value="${item.vaiTro}"/>
                        </span>
                    </td>
                    <td data-col-role="meta">
                        <span class="badge ${item.dangHoatDong ? 'bg-success' : 'bg-secondary'}">
                            ${item.dangHoatDong ? 'Hoạt động' : 'Đã khóa'}
                        </span>
                    </td>
                    <td class="text-end" data-col-role="actions">
                        <div class="action-group">
                            <a href="${pageContext.request.contextPath}/manager/staff/edit?id=${item.idNhanVien}"
                               class="btn btn-outline-coffee btn-sm"><i class="bi bi-pencil"></i><span>Sửa</span></a>

                            <form method="post" action="${pageContext.request.contextPath}/manager/staff/update-status">
                                <input type="hidden" name="userId" value="${item.idNhanVien}">
                                <input type="hidden" name="status" value="${item.dangHoatDong ? 0 : 1}">
                                <button type="submit" class="btn btn-sm ${item.dangHoatDong ? 'btn-outline-warning' : 'btn-outline-success'}"
                                        ${isSelf and item.dangHoatDong ? 'disabled title="Không thể tự khóa tài khoản đang đăng nhập"' : ''}
                                        onclick="return confirm('Xác nhận đổi trạng thái tài khoản này?');">
                                    <i class="bi ${item.dangHoatDong ? 'bi-lock' : 'bi-unlock'}"></i><span>${item.dangHoatDong ? 'Khóa' : 'Mở'}</span>
                                </button>
                            </form>

                            <form method="post" action="${pageContext.request.contextPath}/manager/staff/reset-password">
                                <input type="hidden" name="userId" value="${item.idNhanVien}">
                                <button type="submit" class="btn btn-outline-dark btn-sm" title="Cấp lại mật khẩu gửi qua Email"
                                        onclick="return confirm('Hệ thống sẽ sinh mật khẩu mới và gửi trực tiếp qua Email của nhân viên. Tiếp tục?');">
                                    <i class="bi bi-key"></i><span>Cấp MK</span>
                                </button>
                            </form>

                            <form method="post" action="${pageContext.request.contextPath}/manager/staff/delete">
                                <input type="hidden" name="userId" value="${item.idNhanVien}">
                                <button type="submit" class="btn btn-outline-danger btn-sm"
                                        ${isSelf ? 'disabled title="Không thể tự xóa tài khoản đang đăng nhập"' : ''}
                                        onclick="return confirm('Xác nhận xóa nhân viên này? (Nếu đã có lịch sử giao dịch/ca làm sẽ tự chuyển sang ngừng hoạt động)');">
                                    <i class="bi bi-trash"></i><span>Xóa</span>
                                </button>
                            </form>
                        </div>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty staffList}">
                <tr><td colspan="5" class="text-center text-muted py-4">Không có nhân viên nào phù hợp.</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>

    <c:if test="${totalPages > 1}">
        <nav class="mt-3">
            <ul class="pagination pagination-sm justify-content-center mb-0">
                <c:forEach begin="1" end="${totalPages}" var="p">
                    <c:url var="pageUrl" value="/manager/staff">
                        <c:param name="page" value="${p}"/>
                        <c:if test="${not empty hoTen}"><c:param name="hoTen" value="${hoTen}"/></c:if>
                        <c:if test="${not empty email}"><c:param name="email" value="${email}"/></c:if>
                        <c:if test="${not empty trangThai}"><c:param name="trangThai" value="${trangThai}"/></c:if>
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
