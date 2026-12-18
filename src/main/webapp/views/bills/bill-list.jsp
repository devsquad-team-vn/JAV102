<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%-- @author Quang (Nhóm PolyCoffee - JAV102) --%>
<jsp:useBean id="nowDate" class="java.util.Date"/>
<fmt:formatDate value="${nowDate}" pattern="yyyy-MM-dd" var="todayStr"/>
<jsp:include page="/views/layout/header.jsp"/>

<div class="d-flex flex-wrap justify-content-between align-items-center mb-3 gap-2">
    <div>
        <h4 class="fw-bold text-espresso mb-0 font-display"><i class="bi bi-receipt-cutoff text-caramel me-2"></i>Quản lý Hóa đơn toàn quán</h4>
        <p class="text-muted small mb-0">Theo dõi 100% đơn tại quầy (POS) &amp; đơn Online (WEB), tra cứu theo ca, nhân viên, hủy đơn và hoàn tiền.</p>
    </div>
    <div class="d-flex flex-wrap align-items-center gap-2">
        <span class="badge bg-cream text-espresso border px-3 py-2">
            Toàn quán: <strong class="pc-num">${totalAllOrders}</strong> đơn
        </span>
        <span class="badge bg-success-subtle text-success border border-success-subtle px-3 py-2">
            Doanh thu lọc (${filteredCompletedCount} đơn): <strong class="pc-num"><fmt:formatNumber value="${filteredCompletedRevenue}" type="number"/>đ</strong>
        </span>
        <c:choose>
            <c:when test="${pendingRefundCount gt 0}">
                <a href="${pageContext.request.contextPath}/manager/bills?payStatus=REFUND_PENDING"
                   class="btn btn-warning btn-sm fw-semibold rounded-pill px-3 text-dark">
                    <i class="bi bi-arrow-counterclockwise me-1"></i>Chờ hoàn tiền (<span class="pc-num">${pendingRefundCount}</span>)
                </a>
            </c:when>
            <c:otherwise>
                <span class="badge bg-light text-muted border px-3 py-2">Chờ hoàn tiền: 0</span>
            </c:otherwise>
        </c:choose>
    </div>
</div>

<c:if test="${param.msg eq 'cancelled'}">
    <div class="alert alert-info alert-dismissible fade show">Đã hủy hóa đơn và ghi nhận Nhật ký hệ thống!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${param.msg eq 'notfound'}">
    <div class="alert alert-danger alert-dismissible fade show">Không tìm thấy hóa đơn yêu cầu!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>

<c:set var="hasAdvBillFilter" value="${staffId gt 0 or shiftId gt 0 or not empty fromDate or not empty toDate}"/>
<div class="card card-poly p-3 bg-white mb-3">
    <form method="get" action="${pageContext.request.contextPath}/manager/bills" class="row g-2 align-items-end">
        <div class="col-md-3">
            <label class="form-label small fw-semibold mb-1">Từ khóa tìm kiếm</label>
            <input type="text" class="form-control form-control-sm" name="keyword" placeholder="Mã đơn, nhận đồ, tên / SĐT..."
                   value="<c:out value='${keyword}'/>">
        </div>
        <div class="col-6 col-md-2">
            <label class="form-label small fw-semibold mb-1">Kênh bán</label>
            <select class="form-select form-select-sm" name="channel">
                <option value="">-- Tất cả --</option>
                <option value="POS" ${channel eq 'POS' ? 'selected' : ''}>Tại quầy (POS)</option>
                <option value="WEB" ${channel eq 'WEB' ? 'selected' : ''}>Online (WEB)</option>
            </select>
        </div>
        <div class="col-6 col-md-2">
            <label class="form-label small fw-semibold mb-1">Trạng thái đơn</label>
            <select class="form-select form-select-sm" name="status">
                <option value="">-- Tất cả --</option>
                <option value="PENDING_CONFIRM" ${status eq 'PENDING_CONFIRM' ? 'selected' : ''}>Chờ duyệt Online</option>
                <option value="PREPARING" ${status eq 'PREPARING' ? 'selected' : ''}>Đang pha chế</option>
                <option value="READY" ${status eq 'READY' ? 'selected' : ''}>Sẵn sàng giao</option>
                <option value="COMPLETED" ${status eq 'COMPLETED' ? 'selected' : ''}>Hoàn tất</option>
                <option value="CANCELLED" ${status eq 'CANCELLED' ? 'selected' : ''}>Đã hủy</option>
            </select>
        </div>
        <div class="col-6 col-md-2">
            <label class="form-label small fw-semibold mb-1">Thanh toán</label>
            <select class="form-select form-select-sm" name="payStatus">
                <option value="">-- Tất cả --</option>
                <option value="PAID" ${payStatus eq 'PAID' ? 'selected' : ''}>Đã thanh toán</option>
                <option value="REFUND_PENDING" ${payStatus eq 'REFUND_PENDING' ? 'selected' : ''}>Chờ hoàn tiền</option>
                <option value="REFUNDED" ${payStatus eq 'REFUNDED' ? 'selected' : ''}>Đã hoàn tiền</option>
                <option value="UNPAID" ${payStatus eq 'UNPAID' ? 'selected' : ''}>Chưa thanh toán</option>
            </select>
        </div>
        <div class="col-6 col-md-3 d-flex gap-1 align-items-center">
            <button type="submit" class="btn btn-coffee btn-sm flex-fill" style="min-height:34px;"><i class="bi bi-search me-1"></i>Lọc</button>
            <button type="button" class="btn btn-outline-secondary btn-sm text-nowrap" style="min-height:34px;"
                    data-bs-toggle="collapse" data-bs-target="#billAdvFilter" aria-expanded="${hasAdvBillFilter ? 'true' : 'false'}"
                    title="Lọc nâng cao theo nhân viên, ca, ngày">
                <i class="bi bi-sliders"></i><span class="d-none d-xl-inline ms-1">Nâng cao</span>
            </button>
            <a href="${pageContext.request.contextPath}/manager/bills" class="btn btn-outline-secondary btn-sm d-inline-flex align-items-center justify-content-center" style="min-height:34px;width:36px;" title="Đặt lại bộ lọc">
                <i class="bi bi-arrow-clockwise"></i>
            </a>
        </div>
        <div class="col-12 collapse ${hasAdvBillFilter ? 'show' : ''}" id="billAdvFilter">
            <div class="row g-2 pt-2 mt-1 border-top">
                <div class="col-6 col-md-3">
                    <label class="form-label small fw-semibold mb-1">Nhân viên xử lý / hủy</label>
                    <select class="form-select form-select-sm" name="staffId">
                        <option value="0">-- Tất cả nhân viên --</option>
                        <c:forEach items="${staffList}" var="nv">
                            <option value="${nv.idNhanVien}" ${staffId == nv.idNhanVien ? 'selected' : ''}>
                                <c:out value="${nv.hoTen}"/> (<c:out value="${nv.maNhanVien}"/>)
                            </option>
                        </c:forEach>
                    </select>
                </div>
                <div class="col-6 col-md-3">
                    <label class="form-label small fw-semibold mb-1">Ca làm việc</label>
                    <select class="form-select form-select-sm" name="shiftId">
                        <option value="0">-- Tất cả ca --</option>
                        <c:forEach items="${shiftList}" var="ca">
                            <option value="${ca.idCaLam}" ${shiftId == ca.idCaLam ? 'selected' : ''}>
                                <c:out value="${ca.maCaLam}"/> (${ca.trangThai eq 'OPEN' ? 'Đang mở' : 'Đã chốt'})
                            </option>
                        </c:forEach>
                    </select>
                </div>
                <div class="col-6 col-md-3">
                    <label class="form-label small fw-semibold mb-1">Từ ngày</label>
                    <input type="date" class="form-control form-control-sm" id="billFromDate" name="fromDate"
                           value="<c:out value='${fromDate}'/>" min="2020-01-01" max="${todayStr}">
                </div>
                <div class="col-6 col-md-3">
                    <label class="form-label small fw-semibold mb-1">Đến ngày</label>
                    <input type="date" class="form-control form-control-sm" id="billToDate" name="toDate"
                           value="<c:out value='${toDate}'/>" min="2020-01-01" max="${todayStr}">
                </div>
            </div>
        </div>
    </form>
</div>

<div class="card card-poly p-3 bg-white">
    <div class="small text-muted mb-2">Kết quả lọc: <strong class="text-espresso pc-num">${totalItems}</strong> hóa đơn (Trang ${currentPage}/${totalPages})</div>
    <div class="table-responsive">
        <table class="table table-poly table-hover align-middle mb-0 small">
            <thead>
            <tr>
                <th>Mã đơn &amp; Thời gian</th>
                <th>Kênh / Phục vụ</th>
                <th>Nhân viên &amp; Ca</th>
                <th>Khách hàng</th>
                <th class="text-end">Tổng thanh toán</th>
                <th>Thanh toán</th>
                <th>Trạng thái</th>
                <th class="text-end">Thao tác</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach items="${bills}" var="b">
                <c:set var="isRefundPending" value="${b.trangThaiDon eq 'CANCELLED' and b.trangThaiTt eq 'PAID' and b.tongThanhToan gt 0}"/>
                <tr>
                    <td data-col-role="primary">
                        <code class="text-nowrap"><c:out value="${b.maDonHang}"/></code>
                        <c:if test="${not empty b.maNhanDo}">
                            <span class="badge bg-dark-subtle text-dark ms-1 pc-num"><c:out value="${b.maNhanDo}"/></span>
                        </c:if>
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
                    <td data-col-role="detail">
                        <div>
                            <c:choose>
                                <c:when test="${not empty b.idNhanVien}">
                                    <c:out value="${staffMap[b.idNhanVien]}"/>
                                </c:when>
                                <c:when test="${not empty cancelActorMap[b.maDonHang]}">
                                    <c:out value="${cancelActorMap[b.maDonHang]}"/>
                                </c:when>
                                <c:otherwise>(Đơn Web)</c:otherwise>
                            </c:choose>
                        </div>
                        <div class="text-muted mt-1 pc-num text-nowrap" style="font-size:0.74rem;">
                            Ca: <c:out value="${not empty b.idCaLam ? shiftMap[b.idCaLam] : '—'}"/>
                        </div>
                        <c:if test="${b.trangThaiDon eq 'CANCELLED' and not empty cancelActorMap[b.maDonHang]}">
                            <div class="text-danger mt-1" style="font-size:0.73rem;">
                                Hủy: <c:out value="${cancelActorMap[b.maDonHang]}"/>
                            </div>
                        </c:if>
                    </td>
                    <td data-col-role="detail"><c:out value="${empty b.idKhachHang ? 'Khách vãng lai' : customerMap[b.idKhachHang]}"/></td>
                    <td class="text-end fw-bold text-espresso pc-num text-nowrap" data-col-role="meta">
                        <fmt:formatNumber value="${b.tongThanhToan}" type="number"/>đ
                    </td>
                    <td data-col-role="detail">
                        <span class="badge ${isRefundPending ? 'bg-warning text-dark' : (b.trangThaiTt eq 'PAID' ? 'bg-success' : (b.trangThaiTt eq 'REFUNDED' ? 'bg-info text-dark' : 'bg-secondary'))}">
                            <c:choose>
                                <c:when test="${isRefundPending}">Chờ hoàn tiền</c:when>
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
                            <a href="${pageContext.request.contextPath}/manager/bills/detail?id=${b.idDonHang}&print=1"
                               class="btn btn-outline-secondary btn-sm" title="In hóa đơn 80mm"><i class="bi bi-printer"></i><span>In bill</span></a>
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
                        <c:if test="${not empty payStatus}"><c:param name="payStatus" value="${payStatus}"/></c:if>
                        <c:if test="${staffId gt 0}"><c:param name="staffId" value="${staffId}"/></c:if>
                        <c:if test="${shiftId gt 0}"><c:param name="shiftId" value="${shiftId}"/></c:if>
                        <c:if test="${not empty fromDate}"><c:param name="fromDate" value="${fromDate}"/></c:if>
                        <c:if test="${not empty toDate}"><c:param name="toDate" value="${toDate}"/></c:if>
                    </c:url>
                    <li class="page-item ${p == currentPage ? 'active' : ''}">
                        <a class="page-link" href="${pageUrl}">${p}</a>
                    </li>
                </c:forEach>
            </ul>
        </nav>
    </c:if>
</div>

<script>
(function () {
    const f = document.getElementById('billFromDate');
    const t = document.getElementById('billToDate');
    if (!f || !t) return;
    const minBase = '2020-01-01';
    const maxBase = '${todayStr}';
    function sync(changed) {
        t.min = f.value && f.value > minBase ? f.value : minBase;
        f.max = t.value && t.value < maxBase ? t.value : maxBase;
        if (f.value && t.value && f.value > t.value) {
            if (changed === f) { t.value = f.value; f.max = t.value; }
            else { f.value = t.value; t.min = f.value; }
        }
    }
    f.addEventListener('change', function () { sync(f); });
    t.addEventListener('change', function () { sync(t); });
    sync(null);
})();
</script>
<jsp:include page="/views/layout/footer.jsp"/>
