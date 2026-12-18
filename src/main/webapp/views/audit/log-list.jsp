<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%-- @author Nam (Nhóm PolyCoffee - JAV102) --%>
<jsp:include page="/views/layout/header.jsp"/>

<div class="d-flex flex-wrap justify-content-between align-items-center mb-3 gap-2">
    <div>
        <h4 class="fw-bold text-espresso mb-0 font-display"><i class="bi bi-journal-text text-caramel me-2"></i>Nhật ký Hệ thống (Audit Log)</h4>
        <p class="text-muted small mb-0">Theo dõi lịch sử thao tác quan trọng của nhân viên và quản lý trên toàn hệ thống.</p>
    </div>
    <form method="get" action="${pageContext.request.contextPath}/manager/audit-logs" class="d-flex flex-wrap gap-2 align-items-center">
        <select class="form-select form-select-sm" name="bangTacDong" style="width:auto;">
            <option value="">-- Tất cả đối tượng --</option>
            <option value="DON_HANG" ${bangTacDong eq 'DON_HANG' ? 'selected' : ''}>Đơn hàng</option>
            <option value="DANH_MUC" ${bangTacDong eq 'DANH_MUC' ? 'selected' : ''}>Danh mục</option>
            <option value="SAN_PHAM" ${bangTacDong eq 'SAN_PHAM' ? 'selected' : ''}>Sản phẩm</option>
            <option value="TOPPING" ${bangTacDong eq 'TOPPING' ? 'selected' : ''}>Topping</option>
            <option value="KHUYEN_MAI" ${bangTacDong eq 'KHUYEN_MAI' ? 'selected' : ''}>Khuyến mãi</option>
            <option value="KHACH_HANG" ${bangTacDong eq 'KHACH_HANG' ? 'selected' : ''}>Khách hàng</option>
            <option value="NHAN_VIEN" ${bangTacDong eq 'NHAN_VIEN' ? 'selected' : ''}>Nhân viên</option>
            <option value="PHIEN_CA_LAM_VIEC" ${bangTacDong eq 'PHIEN_CA_LAM_VIEC' ? 'selected' : ''}>Ca làm việc</option>
        </select>
        <input type="text" class="form-control form-control-sm" name="loaiHanhDong" placeholder="Loại hành động..."
               value="<c:out value='${loaiHanhDong}'/>" style="width:170px;">
        <button type="submit" class="btn btn-coffee btn-sm"><i class="bi bi-search me-1"></i>Tìm</button>
        <a href="${pageContext.request.contextPath}/manager/audit-logs" class="btn btn-outline-secondary btn-sm" title="Đặt lại bộ lọc">
            <i class="bi bi-arrow-clockwise"></i>
        </a>
    </form>
</div>

<div class="card card-poly p-3 bg-white">
    <div class="table-responsive">
        <table class="table table-poly table-hover align-middle mb-0 small">
            <thead>
            <tr>
                <th>Thời gian</th>
                <th>Người thực hiện</th>
                <th>Hành động</th>
                <th>Đối tượng &amp; IP</th>
                <th class="text-end">Dữ liệu thay đổi</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach items="${logs}" var="l">
                <tr>
                    <td class="pc-num" data-col-role="detail">
                        <div><fmt:formatDate value="${l.thoiGian}" pattern="dd/MM/yy"/></div>
                        <small class="text-muted"><fmt:formatDate value="${l.thoiGian}" pattern="HH:mm:ss"/></small>
                    </td>
                    <td class="fw-semibold text-espresso" data-col-role="primary">
                        <div><c:out value="${staffMap[l.idNhanVien]}"/></div>
                        <small class="text-muted d-lg-none pc-num"><fmt:formatDate value="${l.thoiGian}" pattern="dd/MM HH:mm"/></small>
                    </td>
                    <td data-col-role="meta">
                        <span class="badge bg-primary text-start" title="<c:out value='${l.loaiHanhDong}'/>" style="white-space:normal;">
                            <c:choose>
                                <c:when test="${l.loaiHanhDong eq 'CHECKOUT_POS_BILL'}">Thanh toán POS</c:when>
                                <c:when test="${l.loaiHanhDong eq 'CONFIRM_WEB_ORDER'}">Nhận đơn Online</c:when>
                                <c:when test="${l.loaiHanhDong eq 'READY_WEB_ORDER'}">Pha xong chờ lấy</c:when>
                                <c:when test="${l.loaiHanhDong eq 'COMPLETE_WEB_ORDER'}">Giao đơn Online</c:when>
                                <c:when test="${l.loaiHanhDong eq 'CANCEL_WEB_ORDER'}">Hủy đơn Online</c:when>
                                <c:when test="${l.loaiHanhDong eq 'NO_SHOW_WEB_ORDER'}">Khách không đến</c:when>
                                <c:when test="${l.loaiHanhDong eq 'ADMIN_CANCEL_BILL'}">Quản lý hủy đơn</c:when>
                                <c:when test="${l.loaiHanhDong eq 'UPDATE_ORDER_STATUS'}">Cập nhật trạng thái đơn</c:when>
                                <c:when test="${l.loaiHanhDong eq 'CONFIRM_REFUND'}">Xác nhận hoàn tiền</c:when>
                                <c:when test="${l.loaiHanhDong eq 'OPEN_SHIFT'}">Mở ca làm việc</c:when>
                                <c:when test="${l.loaiHanhDong eq 'CLOSE_SHIFT'}">Chốt ca làm việc</c:when>
                                <c:when test="${l.loaiHanhDong eq 'TOGGLE_STOCK'}">Bật/tắt hết món</c:when>
                                <c:when test="${l.loaiHanhDong eq 'QUICK_CREATE_CUSTOMER'}">Tạo nhanh KH POS</c:when>
                                <c:when test="${l.loaiHanhDong eq 'CREATE_TOPPING'}">Thêm Topping</c:when>
                                <c:when test="${l.loaiHanhDong eq 'UPDATE_TOPPING'}">Cập nhật Topping</c:when>
                                <c:when test="${l.loaiHanhDong eq 'DELETE_TOPPING'}">Xóa Topping</c:when>
                                <c:when test="${l.loaiHanhDong eq 'CREATE_CATEGORY'}">Thêm Danh mục</c:when>
                                <c:when test="${l.loaiHanhDong eq 'UPDATE_CATEGORY'}">Cập nhật Danh mục</c:when>
                                <c:when test="${l.loaiHanhDong eq 'DELETE_CATEGORY'}">Xóa Danh mục</c:when>
                                <c:when test="${l.loaiHanhDong eq 'CREATE_DRINK'}">Thêm Sản phẩm</c:when>
                                <c:when test="${l.loaiHanhDong eq 'UPDATE_DRINK'}">Cập nhật Sản phẩm</c:when>
                                <c:when test="${l.loaiHanhDong eq 'DELETE_DRINK'}">Xóa Sản phẩm</c:when>
                                <c:when test="${l.loaiHanhDong eq 'CREATE_STAFF'}">Thêm Nhân viên</c:when>
                                <c:when test="${l.loaiHanhDong eq 'UPDATE_STAFF'}">Cập nhật Nhân viên</c:when>
                                <c:when test="${l.loaiHanhDong eq 'LOCK_STAFF' or l.loaiHanhDong eq 'UNLOCK_STAFF' or l.loaiHanhDong eq 'TOGGLE_STAFF'}">Khóa/mở Nhân viên</c:when>
                                <c:when test="${l.loaiHanhDong eq 'RESET_PASSWORD' or l.loaiHanhDong eq 'SELF_RESET_PASSWORD' or l.loaiHanhDong eq 'REQUEST_RESET_OTP'}">Đặt lại mật khẩu</c:when>
                                <c:when test="${l.loaiHanhDong eq 'CREATE_VOUCHER'}">Thêm Khuyến mãi</c:when>
                                <c:when test="${l.loaiHanhDong eq 'UPDATE_VOUCHER'}">Cập nhật Khuyến mãi</c:when>
                                <c:when test="${l.loaiHanhDong eq 'DELETE_VOUCHER'}">Xóa Khuyến mãi</c:when>
                                <c:when test="${l.loaiHanhDong eq 'CREATE_CUSTOMER'}">Thêm Khách hàng</c:when>
                                <c:when test="${l.loaiHanhDong eq 'UPDATE_CUSTOMER'}">Cập nhật Khách hàng</c:when>
                                <c:when test="${l.loaiHanhDong eq 'LOGIN'}">Đăng nhập</c:when>
                                <c:when test="${l.loaiHanhDong eq 'LOGOUT'}">Đăng xuất</c:when>
                                <c:otherwise><c:out value="${l.loaiHanhDong}"/></c:otherwise>
                            </c:choose>
                        </span>
                    </td>
                    <td data-col-role="detail">
                        <span class="fw-semibold text-espresso">
                            <c:choose>
                                <c:when test="${l.bangTacDong eq 'DON_HANG'}">Đơn hàng</c:when>
                                <c:when test="${l.bangTacDong eq 'PHIEN_CA_LAM_VIEC'}">Ca làm việc</c:when>
                                <c:when test="${l.bangTacDong eq 'KHACH_HANG'}">Khách hàng</c:when>
                                <c:when test="${l.bangTacDong eq 'NHAN_VIEN'}">Nhân viên</c:when>
                                <c:when test="${l.bangTacDong eq 'SAN_PHAM'}">Sản phẩm</c:when>
                                <c:when test="${l.bangTacDong eq 'DANH_MUC'}">Danh mục</c:when>
                                <c:when test="${l.bangTacDong eq 'TOPPING'}">Topping</c:when>
                                <c:when test="${l.bangTacDong eq 'KHUYEN_MAI'}">Khuyến mãi</c:when>
                                <c:otherwise><c:out value="${l.bangTacDong}"/></c:otherwise>
                            </c:choose>
                        </span>
                        <code class="ms-1 text-nowrap">#<c:out value="${l.maBanGhi}"/></code>
                        <div class="small text-muted pc-num mt-1">IP: <c:out value="${l.diaChiIp}"/></div>
                    </td>
                    <td class="text-end" data-col-role="actions">
                        <div class="action-group">
                            <button type="button" class="btn btn-sm btn-outline-coffee text-nowrap"
                                    data-action="<c:out value='${l.loaiHanhDong}'/>"
                                    data-target="<c:out value='${l.bangTacDong}#${l.maBanGhi}'/>"
                                    data-old="<c:out value='${l.duLieuCu}'/>"
                                    data-new="<c:out value='${l.duLieuMoi}'/>"
                                    onclick="openAuditDiff(this)">
                                <i class="bi bi-eye"></i><span>Chi tiết</span>
                            </button>
                        </div>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty logs}">
                <tr><td colspan="5" class="text-center text-muted py-4">Chưa có nhật ký thao tác nào.</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
    <c:if test="${totalPages > 1}">
        <div class="d-flex flex-wrap justify-content-between align-items-center mt-3 gap-2">
            <span class="small text-muted">Tổng: <strong class="text-espresso pc-num">${totalItems}</strong> nhật ký (Trang ${currentPage}/${totalPages})</span>
            <nav>
                <ul class="pagination pagination-sm mb-0">
                    <c:forEach begin="1" end="${totalPages}" var="p">
                        <c:url var="pageUrl" value="/manager/audit-logs">
                            <c:param name="page" value="${p}"/>
                            <c:if test="${not empty bangTacDong}"><c:param name="bangTacDong" value="${bangTacDong}"/></c:if>
                            <c:if test="${not empty loaiHanhDong}"><c:param name="loaiHanhDong" value="${loaiHanhDong}"/></c:if>
                        </c:url>
                        <li class="page-item ${p == currentPage ? 'active' : ''}">
                            <a class="page-link" href="${pageUrl}">${p}</a>
                        </li>
                    </c:forEach>
                </ul>
            </nav>
        </div>
    </c:if>
</div>

<!-- Modal So sánh Diff Dữ liệu Cũ vs Mới -->
<div class="modal fade" id="auditDiffModal" tabindex="-1">
    <div class="modal-dialog modal-lg modal-dialog-centered">
        <div class="modal-content border-0 shadow rounded-4">
            <div class="modal-header bg-cream">
                <h6 class="modal-title fw-bold text-espresso" id="auditDiffTitle">Chi tiết thay đổi JSON</h6>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <div class="row g-3">
                    <div class="col-md-6">
                        <div class="small fw-bold text-danger mb-1">Dữ liệu cũ (Trước sửa)</div>
                        <pre class="p-3 rounded-3 bg-light border small mb-0" id="auditDiffOld" style="white-space:pre-wrap;min-height:110px;"></pre>
                    </div>
                    <div class="col-md-6">
                        <div class="small fw-bold text-success mb-1">Dữ liệu mới (Sau sửa)</div>
                        <pre class="p-3 rounded-3 bg-light border small mb-0" id="auditDiffNew" style="white-space:pre-wrap;min-height:110px;"></pre>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
<script>
function formatAuditJson(raw) {
    if (!raw || !raw.trim()) return '(Không có dữ liệu)';
    try {
        return JSON.stringify(JSON.parse(raw), null, 2);
    } catch (e) {
        return raw;
    }
}
function openAuditDiff(btn) {
    document.getElementById('auditDiffTitle').textContent = btn.dataset.action + ' • ' + btn.dataset.target;
    document.getElementById('auditDiffOld').textContent = formatAuditJson(btn.dataset.old);
    document.getElementById('auditDiffNew').textContent = formatAuditJson(btn.dataset.new);
    const modalEl = document.getElementById('auditDiffModal');
    if (modalEl && modalEl.parentElement !== document.body) {
        document.body.appendChild(modalEl);
    }
    new bootstrap.Modal(modalEl).show();
}
</script>

<jsp:include page="/views/layout/footer.jsp"/>
