<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%-- @author Quý (Nhóm PolyCoffee - JAV102) --%>
<jsp:include page="/views/layout/header.jsp"/>

<div class="d-flex flex-wrap justify-content-between align-items-center mb-3 gap-2">
    <div>
        <h4 class="fw-bold text-espresso mb-0 font-display"><i class="bi bi-clock-history text-caramel me-2"></i>Phiên Ca làm việc &amp; Đối soát két tiền</h4>
        <p class="text-muted small mb-0">Mở ca đầu ngày, theo dõi doanh thu tiền mặt/QR hệ thống và chốt ca đối soát thực tế.</p>
    </div>
    <c:if test="${not empty openShift}">
        <a href="${pageContext.request.contextPath}/employee/pos" class="btn btn-coffee rounded-pill px-4">
            <i class="bi bi-display me-1"></i>Vào màn hình Bán hàng POS
        </a>
    </c:if>
</div>

<c:if test="${param.msg eq 'opened'}">
    <div class="alert alert-success alert-dismissible fade show">Đã mở ca làm việc mới thành công!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${param.msg eq 'closed'}">
    <div class="alert alert-info alert-dismissible fade show">Đã chốt ca làm việc và lưu biên bản đối soát két tiền!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${param.msg eq 'already_open' or param.msg eq 'notfound'}">
    <div class="alert alert-warning alert-dismissible fade show">Hiện đang có ca mở hoặc không tìm thấy ca hợp lệ.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${param.msg eq 'invalid_amount'}">
    <div class="alert alert-danger alert-dismissible fade show">Số tiền két ca không được âm!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>

<!-- KHU VỰC 1: CA LÀM VIỆC HIỆN TẠI (FULL-WIDTH) -->
<div class="mb-4">
    <c:choose>
        <c:when test="${not empty openShift}">
            <c:set var="expectedCash" value="${openShift.tienDauCa + openShift.tongTienMatHt}"/>
            <div class="card card-poly p-4 bg-white border-success">
                <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 pb-3 mb-3 border-bottom">
                    <div>
                        <h5 class="fw-bold text-success mb-1">
                            <i class="bi bi-broadcast me-1"></i> Ca đang mở: <code><c:out value="${openShift.maCaLam}"/></code>
                            <span class="badge bg-success ms-1">Đang mở</span>
                        </h5>
                        <div class="small text-muted">
                            Nhân viên trực ca: <strong><c:out value="${staffMap[openShift.idNhanVien]}"/></strong>
                            &nbsp;&bull;&nbsp;
                            Mở ca lúc: <strong><fmt:formatDate value="${openShift.thoiGianMoCa}" pattern="dd/MM/yyyy HH:mm"/></strong>
                        </div>
                    </div>
                </div>

                <div class="row g-3 mb-4">
                    <div class="col-sm-6 col-md-3">
                        <div class="p-3 rounded-3 bg-light border h-100">
                            <div class="small text-muted mb-1">Tiền đầu ca</div>
                            <div class="fs-5 fw-bold text-espresso pc-num"><fmt:formatNumber value="${openShift.tienDauCa}" type="number"/>đ</div>
                        </div>
                    </div>
                    <div class="col-sm-6 col-md-3">
                        <div class="p-3 rounded-3 bg-light border h-100">
                            <div class="small text-muted mb-1">Tiền mặt hệ thống</div>
                            <div class="fs-5 fw-bold text-espresso pc-num"><fmt:formatNumber value="${openShift.tongTienMatHt}" type="number"/>đ</div>
                        </div>
                    </div>
                    <div class="col-sm-6 col-md-3">
                        <div class="p-3 rounded-3 bg-light border h-100">
                            <div class="small text-muted mb-1">Tiền QR hệ thống</div>
                            <div class="fs-5 fw-bold text-info pc-num"><fmt:formatNumber value="${openShift.tongTienQrHt}" type="number"/>đ</div>
                        </div>
                    </div>
                    <div class="col-sm-6 col-md-3">
                        <div class="p-3 rounded-3 bg-caramel-soft border border-warning h-100">
                            <div class="small text-espresso fw-semibold mb-1">Tiền mặt dự kiến trong két</div>
                            <div class="fs-5 fw-bold text-caramel pc-num"><fmt:formatNumber value="${expectedCash}" type="number"/>đ</div>
                        </div>
                    </div>
                </div>

                <form method="post" action="${pageContext.request.contextPath}/employee/shift/close"
                      onsubmit="return confirm('Xác nhận chốt ca làm việc hiện tại?');">
                    <input type="hidden" name="idCaLam" value="${openShift.idCaLam}">
                    <div class="row g-3 align-items-end">
                        <div class="col-md-4">
                            <label class="form-label fw-semibold">Tiền mặt kiểm thực tế cuối ca (VNĐ) <span class="text-danger">*</span></label>
                            <input type="number" class="form-control pc-num" id="shiftActualCashInput" name="tienMatThucTe" min="0" required
                                   data-expected="${expectedCash}"
                                   value="" placeholder="Nhập tiền mặt thực đếm..." oninput="updateShiftVariance()">
                            <div class="small mt-1 fw-semibold text-muted" id="shiftVarianceText">Nhập số tiền mặt thực đếm trong két để đối soát</div>
                        </div>
                        <div class="col-md-5">
                            <label class="form-label fw-semibold">Ghi chú chênh lệch (nếu có)</label>
                            <input type="text" class="form-control" name="ghiChuChenhLech"
                                   placeholder="VD: Khớp két / thiếu / thừa tiền lẻ...">
                        </div>
                        <div class="col-md-3">
                            <button type="submit" class="btn btn-danger w-100 py-2 fw-bold">
                                <i class="bi bi-door-closed me-1"></i> Chốt ca &amp; Đối soát
                            </button>
                        </div>
                    </div>
                </form>
            </div>
        </c:when>
        <c:otherwise>
            <div class="card card-poly p-4 bg-white">
                <div class="row g-3 align-items-end">
                    <div class="col-lg-5">
                        <h5 class="fw-bold mb-1"><i class="bi bi-door-open text-caramel me-1"></i> Mở ca làm việc mới</h5>
                        <p class="small text-muted mb-0">Hiện chưa có ca nào đang mở. Nhập số tiền lẻ ban đầu trong két để mở ca.</p>
                    </div>
                    <div class="col-lg-7">
                        <form method="post" action="${pageContext.request.contextPath}/employee/shift/open" class="row g-2 align-items-end">
                            <div class="col-sm-7">
                                <label class="form-label small fw-semibold">Tiền mặt đầu ca (VNĐ) <span class="text-danger">*</span></label>
                                <input type="number" class="form-control pc-num" name="tienDauCa" min="0" step="10000" value="500000" required>
                            </div>
                            <div class="col-sm-5">
                                <button type="submit" class="btn btn-coffee w-100">
                                    <i class="bi bi-play-circle me-1"></i> Bắt đầu mở ca
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<!-- KHU VỰC 2: LỊCH SỬ CÁC CA LÀM VIỆC (FULL-WIDTH, 7 COMPACT COLUMNS) -->
<div class="card card-poly p-3 bg-white">
    <div class="d-flex justify-content-between align-items-center mb-3">
        <h5 class="fw-bold mb-0"><i class="bi bi-list-ul text-caramel me-1"></i> Lịch sử các ca làm việc (<span class="pc-num">${shifts.size()}</span>)</h5>
    </div>
    <div class="table-responsive">
        <table class="table table-poly table-hover align-middle mb-0 small">
            <thead>
            <tr>
                <th>Mã ca &amp; Nhân viên</th>
                <th>Mở / Kết ca</th>
                <th class="text-end">Đầu ca / TM HT</th>
                <th class="text-end">QR HT / Thực tế</th>
                <th class="text-center">Chênh lệch</th>
                <th>Ghi chú</th>
                <th>Trạng thái</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach items="${shifts}" var="s">
                <tr>
                    <td data-col-role="primary">
                        <div class="fw-semibold text-espresso"><c:out value="${staffMap[s.idNhanVien]}"/></div>
                        <div class="mt-1"><code><c:out value="${s.maCaLam}"/></code></div>
                    </td>
                    <td class="pc-num" data-col-role="detail">
                        <div><fmt:formatDate value="${s.thoiGianMoCa}" pattern="dd/MM/yy HH:mm"/></div>
                        <c:if test="${not empty s.thoiGianKetCa}">
                            <div class="text-muted">&rarr; <fmt:formatDate value="${s.thoiGianKetCa}" pattern="dd/MM/yy HH:mm"/></div>
                        </c:if>
                    </td>
                    <td class="text-end pc-num" data-col-role="detail">
                        <div>Đầu: <fmt:formatNumber value="${s.tienDauCa}" type="number"/>đ</div>
                        <div class="text-muted">TM: <fmt:formatNumber value="${s.tongTienMatHt}" type="number"/>đ</div>
                    </td>
                    <td class="text-end pc-num" data-col-role="detail">
                        <div class="text-info fw-semibold">QR: <fmt:formatNumber value="${s.tongTienQrHt}" type="number"/>đ</div>
                        <div class="fw-semibold text-espresso">
                            Thực: <c:choose><c:when test="${not empty s.tienMatThucTe}"><fmt:formatNumber value="${s.tienMatThucTe}" type="number"/>đ</c:when><c:otherwise>-</c:otherwise></c:choose>
                        </div>
                    </td>
                    <td class="text-center" data-col-role="detail">
                        <c:choose>
                            <c:when test="${s.trangThai eq 'CLOSED' and not empty s.tienMatThucTe}">
                                <c:set var="diff" value="${s.tienMatThucTe - (s.tienDauCa + s.tongTienMatHt)}"/>
                                <c:choose>
                                    <c:when test="${diff == 0}">
                                        <span class="badge bg-success">Khớp (0đ)</span>
                                    </c:when>
                                    <c:when test="${diff > 0}">
                                        <span class="badge bg-info">Thừa +<fmt:formatNumber value="${diff}" type="number"/>đ</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="badge bg-danger">Thiếu <fmt:formatNumber value="${diff}" type="number"/>đ</span>
                                    </c:otherwise>
                                </c:choose>
                            </c:when>
                            <c:otherwise><span class="text-muted">-</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td data-col-role="detail"><small class="text-muted"><c:out value="${empty s.ghiChuChenhLech ? '-' : s.ghiChuChenhLech}"/></small></td>
                    <td data-col-role="meta">
                        <span class="badge ${s.trangThai eq 'OPEN' ? 'bg-success' : 'bg-secondary'}">
                            ${s.trangThai eq 'OPEN' ? 'Đang mở' : 'Đã chốt'}
                        </span>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty shifts}">
                <tr><td colspan="7" class="text-center text-muted py-4">Chưa có lịch sử ca làm việc.</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
</div>

<script>
function updateShiftVariance() {
    const inp = document.getElementById('shiftActualCashInput');
    const out = document.getElementById('shiftVarianceText');
    if (!inp || !out) return;
    if (!inp.value || inp.value.trim() === '') {
        out.className = 'small mt-1 fw-semibold text-muted';
        out.textContent = 'Nhập số tiền mặt thực đếm trong két để đối soát';
        return;
    }
    const expected = Number(inp.dataset.expected || 0);
    const actual = Number(inp.value || 0);
    const diff = actual - expected;
    if (diff === 0) {
        out.className = 'small mt-1 fw-semibold text-success';
        out.textContent = 'Khớp két (0đ)';
    } else if (diff > 0) {
        out.className = 'small mt-1 fw-semibold text-info';
        out.textContent = 'Thừa +' + diff.toLocaleString('vi-VN') + 'đ';
    } else {
        out.className = 'small mt-1 fw-semibold text-danger';
        out.textContent = 'Thiếu ' + diff.toLocaleString('vi-VN') + 'đ';
    }
}
updateShiftVariance();
</script>

<jsp:include page="/views/layout/footer.jsp"/>
