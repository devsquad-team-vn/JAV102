<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%-- @author Quang (Nhóm PolyCoffee - JAV102) --%>
<jsp:include page="/views/layout/header.jsp"/>

<div class="d-flex flex-wrap justify-content-between align-items-center mb-3 gap-2">
    <div>
        <h4 class="fw-bold text-espresso mb-0 font-display"><i class="bi bi-receipt-cutoff text-caramel me-2"></i>Quản lý Hóa đơn toàn quán</h4>
        <p class="text-muted small mb-0">Theo dõi đơn tại quầy (POS) &amp; đơn Online (WEB), xem chi tiết và xử lý hủy đơn có lý do.</p>
    </div>
</div>

<c:if test="${param.msg eq 'cancelled'}">
    <div class="alert alert-info alert-dismissible fade show">Đã hủy hóa đơn và ghi nhận Nhật ký hệ thống!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${param.msg eq 'notfound'}">
    <div class="alert alert-danger alert-dismissible fade show">Không tìm thấy hóa đơn yêu cầu!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>

<div class="card card-poly p-3 bg-white mb-3">
    <form method="get" action="${pageContext.request.contextPath}/manager/bills" class="row g-2 align-items-end">
        <div class="col-md-4">
            <label class="form-label small fw-semibold">Mã đơn hàng</label>
            <input type="text" class="form-control" name="keyword" placeholder="VD: DH2026..."
                   value="<c:out value='${keyword}'/>">
        </div>
        <div class="col-md-3">
            <label class="form-label small fw-semibold">Kênh bán</label>
            <select class="form-select" name="channel">
                <option value="">-- Tất cả kênh --</option>
                <option value="POS" ${channel eq 'POS' ? 'selected' : ''}>Tại quầy (POS)</option>
                <option value="WEB" ${channel eq 'WEB' ? 'selected' : ''}>Online (WEB)</option>
            </select>
        </div>
        <div class="col-md-3">
            <label class="form-label small fw-semibold">Trạng thái đơn</label>
            <select class="form-select" name="status">
                <option value="">-- Tất cả trạng thái --</option>
                <option value="PENDING_CONFIRM" ${status eq 'PENDING_CONFIRM' ? 'selected' : ''}>Chờ duyệt Online</option>
                <option value="PREPARING" ${status eq 'PREPARING' ? 'selected' : ''}>Đang pha chế</option>
                <option value="READY" ${status eq 'READY' ? 'selected' : ''}>Sẵn sàng giao</option>
                <option value="COMPLETED" ${status eq 'COMPLETED' ? 'selected' : ''}>Hoàn tất</option>
                <option value="CANCELLED" ${status eq 'CANCELLED' ? 'selected' : ''}>Đã hủy</option>
            </select>
        </div>
        <div class="col-md-2 d-flex gap-2">
            <button type="submit" class="btn btn-coffee flex-fill" style="min-height:40px;"><i class="bi bi-search me-1"></i>Tìm</button>
            <a href="${pageContext.request.contextPath}/manager/bills" class="btn btn-outline-secondary d-inline-flex align-items-center justify-content-center" style="min-height:40px;width:42px;" title="Đặt lại bộ lọc">
                <i class="bi bi-arrow-clockwise"></i>
            </a>
        </div>
    </form>
</div>

<div class="card card-poly p-3 bg-white">
    <div class="small text-muted mb-2">Tổng cộng: <strong class="text-espresso pc-num">${totalItems}</strong> hóa đơn (Trang ${currentPage}/${totalPages})</div>
    <div class="table-responsive">
        <table class="table table-poly table-hover align-middle mb-0 small">
            <thead>
            <tr>
                <th>Mã đơn &amp; Thời gian</th>
                <th>Kênh / Phục vụ</th>
                <th>Nhân viên</th>
                <th>Khách hàng</th>
                <th class="text-end">Tổng thanh toán</th>
                <th>Thanh toán</th>
                <th>Trạng thái</th>
                <th class="text-end">Thao tác</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach items="${bills}" var="b">
                <tr>
                    <td data-col-role="primary">
                        <code><c:out value="${b.maDonHang}"/></code>
                        <div class="text-muted mt-1 pc-num" style="font-size:0.74rem;">
                            <fmt:formatDate value="${b.ngayTao}" pattern="dd/MM/yy HH:mm"/>
                        </div>
                    </td>
                    <td data-col-role="detail">
                        <span class="badge ${b.kenhBan eq 'WEB' ? 'bg-info' : 'bg-secondary'}"><c:out value="${b.kenhBan}"/></span>
                        <small class="text-muted d-block mt-1">
                            <c:choose>
                                <c:when test="${b.hinhThucPhucVu eq 'DINE_IN'}">Tại quán</c:when>
                                <c:when test="${b.hinhThucPhucVu eq 'TAKE_AWAY'}">Mang đi</c:when>
                                <c:otherwise>Nhận tại quầy</c:otherwise>
                            </c:choose>
                        </small>
                    </td>
                    <td data-col-role="detail"><c:out value="${empty b.idNhanVien ? '(Đơn Web)' : staffMap[b.idNhanVien]}"/></td>
                    <td data-col-role="detail"><c:out value="${empty b.idKhachHang ? 'Khách vãng lai' : customerMap[b.idKhachHang]}"/></td>
                    <td class="text-end fw-bold text-espresso pc-num text-nowrap" data-col-role="meta">
                        <fmt:formatNumber value="${b.tongThanhToan}" type="number"/>đ
                    </td>
                    <td data-col-role="detail">
                        <span class="badge ${b.trangThaiTt eq 'PAID' ? 'bg-success' : (b.trangThaiTt eq 'REFUNDED' ? 'bg-warning' : 'bg-secondary')}">
                            <c:choose>
                                <c:when test="${b.trangThaiTt eq 'PAID'}">Đã TT</c:when>
                                <c:when test="${b.trangThaiTt eq 'REFUNDED'}">Hoàn tiền</c:when>
                                <c:otherwise>Chưa TT</c:otherwise>
                            </c:choose>
                        </span>
                    </td>
                    <td data-col-role="detail">
                        <span class="badge ${b.trangThaiDon eq 'COMPLETED' ? 'bg-success' : (b.trangThaiDon eq 'CANCELLED' ? 'bg-danger' : (b.trangThaiDon eq 'READY' ? 'bg-primary' : 'bg-warning'))}">
                            <c:choose>
                                <c:when test="${b.trangThaiDon eq 'COMPLETED'}">Hoàn tất</c:when>
                                <c:when test="${b.trangThaiDon eq 'CANCELLED'}">Đã hủy</c:when>
                                <c:when test="${b.trangThaiDon eq 'READY'}">Chờ lấy</c:when>
                                <c:when test="${b.trangThaiDon eq 'PREPARING'}">Pha chế</c:when>
                                <c:when test="${b.trangThaiDon eq 'PENDING_CONFIRM'}">Chờ duyệt</c:when>
                                <c:otherwise><c:out value="${b.trangThaiDon}"/></c:otherwise>
                            </c:choose>
                        </span>
                    </td>
                    <td class="text-end" data-col-role="actions">
                        <div class="action-group">
                            <a href="${pageContext.request.contextPath}/manager/bills/detail?id=${b.idDonHang}"
                               class="btn btn-outline-coffee btn-sm"><i class="bi bi-eye"></i><span>Chi tiết</span></a>
                        </div>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty bills}">
                <tr><td colspan="8" class="text-center text-muted py-4">Không có hóa đơn nào phù hợp.</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>

    <c:if test="${totalPages > 1}">
        <nav class="mt-3">
            <ul class="pagination pagination-sm justify-content-center mb-0">
                <c:forEach begin="1" end="${totalPages}" var="p">
                    <c:url var="pageUrl" value="/manager/bills">
                        <c:param name="page" value="${p}"/>
                        <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
                        <c:if test="${not empty channel}"><c:param name="channel" value="${channel}"/></c:if>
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
