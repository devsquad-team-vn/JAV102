<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%-- @author Khoa (Nhóm PolyCoffee - JAV102) --%>
<jsp:include page="/views/layout/header.jsp"/>

<div class="d-flex flex-wrap justify-content-between align-items-center mb-3 gap-2">
    <div>
        <h4 class="fw-bold text-espresso mb-0 font-display"><i class="bi bi-ticket-perforated-fill text-caramel me-2"></i>Quản lý Khuyến mãi &amp; Voucher</h4>
        <p class="text-muted small mb-0">Thiết lập mã giảm giá theo %, tiền mặt, điểm đổi quà và hạng thành viên.</p>
    </div>
    <a href="${pageContext.request.contextPath}/manager/vouchers/add" class="btn btn-coffee rounded-pill px-4">
        <i class="bi bi-plus-circle me-1"></i>Tạo Voucher mới
    </a>
</div>

<c:if test="${param.msg eq 'ok'}">
    <div class="alert alert-success alert-dismissible fade show">Lưu chương trình khuyến mãi thành công!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${param.msg eq 'deleted'}">
    <div class="alert alert-info alert-dismissible fade show">Đã xóa hoặc ngừng kích hoạt Voucher!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${param.msg eq 'error' or param.msg eq 'notfound'}">
    <div class="alert alert-danger alert-dismissible fade show">Không tìm thấy Voucher hoặc thao tác thất bại!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>

<div class="card card-poly p-3 bg-white mb-3">
    <form method="get" action="${pageContext.request.contextPath}/manager/vouchers" class="row g-2 align-items-end">
        <div class="col-md-6">
            <label class="form-label small fw-semibold">Từ khóa (Mã Code / Tên chương trình)</label>
            <input type="text" class="form-control" name="keyword" placeholder="Nhập mã code hoặc tên Voucher..."
                   value="<c:out value='${keyword}'/>">
        </div>
        <div class="col-md-4">
            <label class="form-label small fw-semibold">Trạng thái</label>
            <select class="form-select" name="status">
                <option value="">-- Tất cả trạng thái --</option>
                <option value="ACTIVE" ${status eq 'ACTIVE' ? 'selected' : ''}>Đang kích hoạt</option>
                <option value="INACTIVE" ${status eq 'INACTIVE' ? 'selected' : ''}>Ngừng kích hoạt</option>
                <option value="EXPIRED" ${status eq 'EXPIRED' ? 'selected' : ''}>Hết hạn</option>
            </select>
        </div>
        <div class="col-md-2 d-flex gap-2">
            <button type="submit" class="btn btn-coffee flex-fill" style="min-height:40px;"><i class="bi bi-search me-1"></i>Tìm</button>
            <a href="${pageContext.request.contextPath}/manager/vouchers" class="btn btn-outline-secondary d-inline-flex align-items-center justify-content-center" style="min-height:40px;width:42px;" title="Đặt lại bộ lọc">
                <i class="bi bi-arrow-clockwise"></i>
            </a>
        </div>
    </form>
</div>

<div class="card card-poly p-3 bg-white">
    <div class="small text-muted mb-2">Tổng cộng: <strong class="text-espresso pc-num">${totalItems}</strong> chương trình khuyến mãi (Trang ${currentPage}/${totalPages})</div>
    <div class="table-responsive">
        <table class="table table-poly table-hover align-middle mb-0">
            <thead>
            <tr>
                <th>Mã &amp; Chương trình</th>
                <th>Mức giảm &amp; ĐK</th>
                <th>Phạm vi / Hạng</th>
                <th>Lượt dùng</th>
                <th>Hiệu lực</th>
                <th class="text-center">Thứ tự</th>
                <th>Trạng thái</th>
                <th class="text-end">Hành động</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach items="${vouchers}" var="v">
                <c:set var="scopeLabel" value="Tất cả"/>
                <c:choose>
                    <c:when test="${v.phamViApDung eq 'REDEEM_POINTS'}"><c:set var="scopeLabel" value="Đổi điểm"/></c:when>
                    <c:when test="${v.phamViApDung eq 'TIER_REWARD'}"><c:set var="scopeLabel" value="Hạng TV"/></c:when>
                    <c:when test="${v.phamViApDung eq 'WEB'}"><c:set var="scopeLabel" value="Online"/></c:when>
                    <c:when test="${v.phamViApDung eq 'POS'}"><c:set var="scopeLabel" value="Tại quầy"/></c:when>
                    <c:when test="${v.phamViApDung eq 'PRIVATE'}"><c:set var="scopeLabel" value="Riêng tư"/></c:when>
                    <c:when test="${v.phamViApDung eq 'PUBLIC'}"><c:set var="scopeLabel" value="Công khai"/></c:when>
                </c:choose>
                <tr>
                    <td data-col-role="primary">
                        <div class="fw-semibold text-espresso"><c:out value="${v.tenKhuyenMai}"/></div>
                        <div class="small mt-1"><code class="fw-bold"><c:out value="${v.maCodeKm}"/></code></div>
                    </td>
                    <td class="pc-num" data-col-role="detail">
                        <div class="fw-semibold text-caramel">
                            <c:choose>
                                <c:when test="${v.loaiGiamGia eq 'PERCENT'}">${v.giaTriGiam}% (tối đa <fmt:formatNumber value="${v.giamToiDa}" type="number"/>đ)</c:when>
                                <c:otherwise><fmt:formatNumber value="${v.giaTriGiam}" type="number"/>đ</c:otherwise>
                            </c:choose>
                        </div>
                        <small class="text-muted">Đơn từ <fmt:formatNumber value="${v.donToiThieu}" type="number"/>đ</small>
                    </td>
                    <td data-col-role="detail">
                        <span class="badge bg-secondary">${scopeLabel}</span>
                        <c:if test="${not empty v.hangToiThieu}"><span class="badge bg-warning text-dark mt-1"><c:out value="${v.hangToiThieu}"/></span></c:if>
                        <c:if test="${v.diemCanDoi > 0}"><div class="small text-caramel fw-semibold mt-1 pc-num">Đổi ${v.diemCanDoi} điểm</div></c:if>
                    </td>
                    <td class="pc-num text-nowrap" data-col-role="detail">${v.soLuotDaDung} / ${v.tongLuotPhatHanh}</td>
                    <td class="small pc-num" data-col-role="detail">
                        <div><fmt:formatDate value="${v.ngayBatDau}" pattern="dd/MM/yy"/></div>
                        <div class="text-muted">&rarr; <fmt:formatDate value="${v.ngayKetThuc}" pattern="dd/MM/yy"/></div>
                    </td>
                    <td class="text-center pc-num" data-col-role="detail">${v.thuTuHienThi}</td>
                    <td data-col-role="meta">
                        <span class="badge ${v.trangThai eq 'ACTIVE' ? 'bg-success' : (v.trangThai eq 'EXPIRED' ? 'bg-danger' : 'bg-secondary')}">
                            <c:choose>
                                <c:when test="${v.trangThai eq 'ACTIVE'}">Hoạt động</c:when>
                                <c:when test="${v.trangThai eq 'EXPIRED'}">Hết hạn</c:when>
                                <c:otherwise>Tạm ngừng</c:otherwise>
                            </c:choose>
                        </span>
                    </td>
                    <td class="text-end" data-col-role="actions">
                        <div class="action-group">
                            <a href="${pageContext.request.contextPath}/manager/vouchers/edit?id=${v.idKhuyenMai}"
                               class="btn btn-outline-coffee btn-sm"><i class="bi bi-pencil-square"></i><span>Sửa</span></a>
                            <form method="post" action="${pageContext.request.contextPath}/manager/vouchers/delete"
                                  onsubmit="return confirm('Xóa hoặc chuyển voucher sang ngừng kích hoạt?');">
                                <input type="hidden" name="id" value="${v.idKhuyenMai}">
                                <button type="submit" class="btn btn-outline-danger btn-sm"><i class="bi bi-trash"></i><span>Xóa</span></button>
                            </form>
                        </div>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty vouchers}">
                <tr><td colspan="8" class="text-center text-muted py-4">Không tìm thấy chương trình khuyến mãi nào phù hợp.</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
    <c:if test="${totalPages > 1}">
        <nav class="mt-3">
            <ul class="pagination pagination-sm justify-content-center mb-0">
                <c:forEach begin="1" end="${totalPages}" var="p">
                    <c:url var="pageUrl" value="/manager/vouchers">
                        <c:param name="page" value="${p}"/>
                        <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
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
