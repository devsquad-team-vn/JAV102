<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%-- @author Nam (Nhóm PolyCoffee - JAV102) --%>
<jsp:include page="/views/layout/header.jsp"/>

<div class="d-flex flex-wrap justify-content-between align-items-center mb-3 gap-2">
    <div>
        <h4 class="fw-bold text-dark mb-1"><i class="bi bi-receipt text-warning"></i> Hóa đơn cá nhân của tôi</h4>
        <p class="text-muted small mb-0">Danh sách các hóa đơn do nhân viên đang đăng nhập trực tiếp tạo và xử lý.</p>
    </div>
    <div class="d-flex gap-3">
        <div class="badge bg-primary fs-6">Đơn hoàn tất: ${completedCount}</div>
        <div class="badge bg-success fs-6">Doanh số: <fmt:formatNumber value="${myCompletedRevenue}" type="number"/> đ</div>
    </div>
</div>

<div class="card card-poly p-3 bg-white mb-3">
    <form method="get" action="${pageContext.request.contextPath}/employee/my-bills" class="row g-2 align-items-end">
        <div class="col-md-5">
            <label class="form-label small fw-semibold">Mã đơn / Bàn / Thẻ</label>
            <input type="text" class="form-control" name="keyword" placeholder="VD: DH2026... hoặc Bàn 05"
                   value="<c:out value='${keyword}'/>">
        </div>
        <div class="col-md-5">
            <label class="form-label small fw-semibold">Trạng thái đơn</label>
            <select class="form-select" name="status">
                <option value="">-- Tất cả trạng thái --</option>
                <option value="PREPARING" ${status eq 'PREPARING' ? 'selected' : ''}>Đang pha chế</option>
                <option value="READY" ${status eq 'READY' ? 'selected' : ''}>Chờ lấy hàng</option>
                <option value="COMPLETED" ${status eq 'COMPLETED' ? 'selected' : ''}>Hoàn tất</option>
                <option value="CANCELLED" ${status eq 'CANCELLED' ? 'selected' : ''}>Đã hủy</option>
            </select>
        </div>
        <div class="col-md-2 d-flex gap-2">
            <button type="submit" class="btn btn-coffee flex-fill" style="min-height:40px;"><i class="bi bi-search me-1"></i>Lọc</button>
            <a href="${pageContext.request.contextPath}/employee/my-bills" class="btn btn-outline-secondary d-inline-flex align-items-center justify-content-center" style="min-height:40px;width:42px;" title="Đặt lại">
                <i class="bi bi-arrow-clockwise"></i>
            </a>
        </div>
    </form>
</div>

<div class="card card-poly p-3 bg-white">
    <div class="table-responsive">
        <table class="table table-poly table-hover align-middle mb-0 small">
            <thead>
            <tr>
                <th>Mã đơn</th>
                <th>Kênh / Hình thức</th>
                <th>Bàn / Thẻ</th>
                <th>Tổng thanh toán</th>
                <th>Phương thức TT</th>
                <th>Trạng thái</th>
                <th>Ngày tạo</th>
                <th class="text-end">Thao tác</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach items="${myBills}" var="b">
                <tr>
                    <td data-col-role="primary"><code class="text-nowrap"><c:out value="${b.maDonHang}"/></code></td>
                    <td data-col-role="detail">
                        <span class="badge ${b.kenhBan eq 'WEB' ? 'bg-info' : 'bg-secondary'}"><c:out value="${b.kenhBan}"/></span>
                        <span class="text-muted ms-1">
                            <c:choose>
                                <c:when test="${b.hinhThucPhucVu eq 'DINE_IN'}">Tại quán</c:when>
                                <c:when test="${b.hinhThucPhucVu eq 'TAKE_AWAY'}">Mang đi</c:when>
                                <c:otherwise>Nhận tại quầy</c:otherwise>
                            </c:choose>
                        </span>
                    </td>
                    <td data-col-role="detail"><c:out value="${empty b.soBanTheRung ? '—' : b.soBanTheRung}"/></td>
                    <td class="fw-bold text-espresso pc-num text-nowrap" data-col-role="meta"><fmt:formatNumber value="${b.tongThanhToan}" type="number"/>đ</td>
                    <td data-col-role="detail">
                        <c:set var="isMyRefundPending" value="${b.trangThaiDon eq 'CANCELLED' and b.trangThaiTt eq 'PAID' and b.tongThanhToan gt 0}"/>
                        ${b.phuongThucTt eq 'CASH' ? 'Tiền mặt' : (b.phuongThucTt eq 'QR_TRANSFER' ? 'VietQR' : b.phuongThucTt)}
                        (${isMyRefundPending ? 'Chờ hoàn tiền' : (b.trangThaiTt eq 'PAID' ? 'Đã TT' : (b.trangThaiTt eq 'REFUNDED' ? 'Hoàn tiền' : 'Chưa TT'))})
                    </td>
                    <td data-col-role="detail">
                        <span class="badge ${b.trangThaiDon eq 'COMPLETED' ? 'bg-success' : (b.trangThaiDon eq 'CANCELLED' ? 'bg-danger' : (b.trangThaiDon eq 'READY' ? 'bg-primary' : 'bg-warning'))}">
                            <c:choose>
                                <c:when test="${b.trangThaiDon eq 'COMPLETED'}">Hoàn tất</c:when>
                                <c:when test="${b.trangThaiDon eq 'CANCELLED'}">Đã hủy</c:when>
                                <c:when test="${b.trangThaiDon eq 'READY'}">Chờ lấy</c:when>
                                <c:when test="${b.trangThaiDon eq 'PREPARING'}">Pha chế</c:when>
                                <c:otherwise><c:out value="${b.trangThaiDon}"/></c:otherwise>
                            </c:choose>
                        </span>
                    </td>
                    <td class="pc-num" data-col-role="detail"><fmt:formatDate value="${b.ngayTao}" pattern="dd/MM/yyyy HH:mm"/></td>
                    <td class="text-end" data-col-role="actions">
                        <div class="action-group">
                            <a href="${pageContext.request.contextPath}/employee/my-bills/detail?id=${b.idDonHang}"
                               class="btn btn-outline-coffee btn-sm"><i class="bi bi-eye"></i><span>Chi tiết</span></a>
                            <a href="${pageContext.request.contextPath}/employee/my-bills/detail?id=${b.idDonHang}&print=1"
                               class="btn btn-outline-secondary btn-sm" title="In hóa đơn 80mm"><i class="bi bi-printer"></i><span>In bill</span></a>
                            <c:if test="${b.trangThaiDon eq 'PREPARING'}">
                                <c:choose>
                                    <c:when test="${b.kenhBan eq 'WEB'}">
                                        <a href="${pageContext.request.contextPath}/employee/pos/online-orders?keyword=${b.maDonHang}"
                                           class="btn btn-coffee btn-sm">Xem đơn Online</a>
                                    </c:when>
                                    <c:otherwise>
                                        <a href="${pageContext.request.contextPath}/employee/pos"
                                           class="btn btn-coffee btn-sm">Mở POS</a>
                                    </c:otherwise>
                                </c:choose>
                            </c:if>
                        </div>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty myBills}">
                <tr><td colspan="8" class="text-center text-muted py-4">Không có hóa đơn phù hợp.</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
    <c:if test="${totalPages > 1}">
        <div class="d-flex flex-wrap justify-content-between align-items-center mt-3 gap-2">
            <span class="small text-muted">Tổng: <strong class="text-espresso pc-num">${totalItems}</strong> hóa đơn (Trang ${currentPage}/${totalPages})</span>
            <nav>
                <ul class="pagination pagination-sm mb-0">
                    <c:forEach begin="1" end="${totalPages}" var="p">
                        <c:url var="myBillPageUrl" value="/employee/my-bills">
                            <c:param name="page" value="${p}"/>
                            <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
                            <c:if test="${not empty status}"><c:param name="status" value="${status}"/></c:if>
                        </c:url>
                        <li class="page-item ${p == currentPage ? 'active' : ''}">
                            <a class="page-link" href="${myBillPageUrl}">${p}</a>
                        </li>
                    </c:forEach>
                </ul>
            </nav>
        </div>
    </c:if>
</div>

<jsp:include page="/views/layout/footer.jsp"/>
