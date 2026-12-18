<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%-- @author Khoa (Nhóm PolyCoffee - JAV102) --%>
<jsp:useBean id="nowDate" class="java.util.Date"/>
<fmt:formatDate value="${nowDate}" pattern="yyyy" var="curYear"/>
<jsp:include page="/views/layout/header.jsp"/>

<c:set var="isEdit" value="${not empty voucher and not empty voucher.idKhuyenMai}"/>

<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="fw-bold text-dark mb-0">
        <i class="bi bi-ticket-detailed text-warning"></i> ${isEdit ? 'Cập nhật Voucher' : 'Tạo Voucher mới'}
    </h4>
    <a href="${pageContext.request.contextPath}/manager/vouchers" class="btn btn-outline-secondary btn-sm">
        <i class="bi bi-arrow-left"></i> Quay lại danh sách
    </a>
</div>

<c:if test="${not empty error}">
    <div class="alert alert-danger alert-dismissible fade show"><c:out value="${error}"/><button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>

<div class="card card-poly p-4 bg-white">
    <form method="post" action="${pageContext.request.contextPath}${isEdit ? '/manager/vouchers/edit' : '/manager/vouchers/add'}">
        <input type="hidden" name="idKhuyenMai" value="${voucher.idKhuyenMai}">

        <div class="row g-3">
            <div class="col-md-4">
                <label class="form-label fw-semibold">Mã Code KM <span class="text-danger">*</span></label>
                <input type="text" class="form-control text-uppercase" name="maCodeKm" required placeholder="VD: POLY20"
                       value="<c:out value='${voucher.maCodeKm}'/>" ${isEdit ? 'readonly' : ''}>
            </div>
            <div class="col-md-8">
                <label class="form-label fw-semibold">Tên chương trình <span class="text-danger">*</span></label>
                <input type="text" class="form-control" name="tenKhuyenMai" required placeholder="VD: Giảm 20% cuối tuần"
                       value="<c:out value='${voucher.tenKhuyenMai}'/>">
            </div>

            <div class="col-12">
                <label class="form-label fw-semibold">Mô tả chi tiết</label>
                <textarea class="form-control" name="moTa" rows="2"><c:out value="${voucher.moTa}"/></textarea>
            </div>

            <div class="col-md-3">
                <label class="form-label fw-semibold">Loại giảm giá</label>
                <select class="form-select" name="loaiGiamGia" id="voucherDiscountType" onchange="toggleVoucherType()">
                    <option value="FIXED_AMOUNT" ${voucher.loaiGiamGia eq 'FIXED_AMOUNT' or empty voucher ? 'selected' : ''}>Số tiền cố định (VNĐ)</option>
                    <option value="PERCENT" ${voucher.loaiGiamGia eq 'PERCENT' ? 'selected' : ''}>Phần trăm (%)</option>
                </select>
            </div>
            <div class="col-md-3">
                <label class="form-label fw-semibold" id="voucherValueLabel">Giá trị giảm (VNĐ)</label>
                <input type="number" class="form-control" name="giaTriGiam" id="voucherValueInput" min="1"
                       value="${empty voucher ? 15000 : voucher.giaTriGiam}">
            </div>
            <div class="col-md-3">
                <label class="form-label fw-semibold">Giảm tối đa (nếu %)</label>
                <input type="number" class="form-control" name="giamToiDa" id="voucherMaxDiscountInput" min="0"
                       value="${empty voucher.giamToiDa ? 0 : voucher.giamToiDa}">
            </div>
            <div class="col-md-3">
                <label class="form-label fw-semibold">Đơn tối thiểu (VNĐ)</label>
                <input type="number" class="form-control" name="donToiThieu" min="0" value="${empty voucher ? 0 : voucher.donToiThieu}">
            </div>

            <div class="col-md-4">
                <label class="form-label fw-semibold">Phạm vi &amp; Cách phát hành</label>
                <select class="form-select" name="phamViApDung" id="voucherScopeSelect" onchange="toggleVoucherScope()">
                    <option value="ALL" ${voucher.phamViApDung eq 'ALL' or empty voucher ? 'selected' : ''}>Tất cả kênh (Công khai)</option>
                    <option value="POS" ${voucher.phamViApDung eq 'POS' ? 'selected' : ''}>Chỉ tại quầy (POS)</option>
                    <option value="WEB" ${voucher.phamViApDung eq 'WEB' ? 'selected' : ''}>Chỉ đặt Online (WEB)</option>
                    <option value="PUBLIC" ${voucher.phamViApDung eq 'PUBLIC' ? 'selected' : ''}>Hiển thị công khai (Ví &amp; Trang chủ)</option>
                    <option value="PRIVATE" ${voucher.phamViApDung eq 'PRIVATE' ? 'selected' : ''}>Mã nhập riêng tư (Không hiện công khai)</option>
                    <option value="REDEEM_POINTS" ${voucher.phamViApDung eq 'REDEEM_POINTS' ? 'selected' : ''}>Đổi bằng điểm tích lũy</option>
                    <option value="TIER_REWARD" ${voucher.phamViApDung eq 'TIER_REWARD' ? 'selected' : ''}>Quà ưu đãi theo hạng thành viên</option>
                </select>
            </div>
            <div class="col-md-4">
                <label class="form-label fw-semibold">Hạng thành viên tối thiểu</label>
                <select class="form-select" name="hangToiThieu">
                    <option value="">-- Không giới hạn --</option>
                    <option value="Đồng" ${voucher.hangToiThieu eq 'Đồng' ? 'selected' : ''}>Đồng</option>
                    <option value="Bạc" ${voucher.hangToiThieu eq 'Bạc' ? 'selected' : ''}>Bạc</option>
                    <option value="Vàng" ${voucher.hangToiThieu eq 'Vàng' ? 'selected' : ''}>Vàng</option>
                    <option value="Kim Cương" ${voucher.hangToiThieu eq 'Kim Cương' ? 'selected' : ''}>Kim Cương</option>
                </select>
            </div>
            <div class="col-md-4" id="voucherPointsCol">
                <label class="form-label fw-semibold">Số điểm cần để đổi mã</label>
                <input type="number" class="form-control" name="diemCanDoi" id="voucherPointsInput" min="0" value="${empty voucher ? 0 : voucher.diemCanDoi}">
            </div>

            <div class="col-md-3">
                <label class="form-label fw-semibold">Tổng lượt phát hành</label>
                <input type="number" class="form-control" name="tongLuotPhatHanh" id="voucherTotalQuotaInput" min="1" value="${empty voucher ? 100 : voucher.tongLuotPhatHanh}" oninput="syncVoucherConstraints()">
            </div>
            <div class="col-md-3">
                <label class="form-label fw-semibold">Giới hạn mỗi khách</label>
                <input type="number" class="form-control" name="gioiHanMoiKhach" id="voucherPerCustLimitInput" min="1" value="${empty voucher ? 1 : voucher.gioiHanMoiKhach}">
            </div>
            <div class="col-md-3">
                <label class="form-label fw-semibold">Ngày bắt đầu</label>
                <fmt:formatDate value="${voucher.ngayBatDau}" pattern="yyyy-MM-dd" var="startFmt"/>
                <input type="date" class="form-control" name="ngayBatDau" id="voucherStartDate" value="${startFmt}"
                       min="2020-01-01" max="${curYear + 5}-12-31" onchange="syncVoucherConstraints()">
            </div>
            <div class="col-md-3">
                <label class="form-label fw-semibold">Ngày kết thúc</label>
                <fmt:formatDate value="${voucher.ngayKetThuc}" pattern="yyyy-MM-dd" var="endFmt"/>
                <input type="date" class="form-control" name="ngayKetThuc" id="voucherEndDate" value="${endFmt}"
                       min="2020-01-01" max="${curYear + 5}-12-31" onchange="syncVoucherConstraints()">
            </div>

            <div class="col-md-4">
                <label class="form-label fw-semibold">Thứ tự hiển thị</label>
                <input type="number" class="form-control" name="thuTuHienThi" min="0"
                       value="${empty voucher or empty voucher.thuTuHienThi ? 1 : voucher.thuTuHienThi}">
                <div class="form-text">Số nhỏ hiển thị trước trên Trang chủ &amp; Ví Voucher</div>
            </div>
            <div class="col-md-4">
                <label class="form-label fw-semibold">Trạng thái</label>
                <select class="form-select" name="trangThai">
                    <option value="ACTIVE" ${voucher.trangThai eq 'ACTIVE' or empty voucher ? 'selected' : ''}>Đang hoạt động</option>
                    <option value="INACTIVE" ${voucher.trangThai eq 'INACTIVE' ? 'selected' : ''}>Tạm ngưng</option>
                    <c:if test="${isEdit}">
                        <option value="EXPIRED" ${voucher.trangThai eq 'EXPIRED' ? 'selected' : ''}>Đã hết hạn</option>
                    </c:if>
                </select>
            </div>
        </div>

        <div class="mt-4 d-flex gap-2">
            <button type="submit" class="btn btn-coffee"><i class="bi bi-save"></i> Lưu khuyến mãi</button>
            <a href="${pageContext.request.contextPath}/manager/vouchers" class="btn btn-outline-secondary">Hủy bỏ</a>
        </div>
    </form>
</div>

<script>
function toggleVoucherType() {
    const typeEl = document.getElementById('voucherDiscountType');
    const lblEl = document.getElementById('voucherValueLabel');
    const valEl = document.getElementById('voucherValueInput');
    const maxEl = document.getElementById('voucherMaxDiscountInput');
    if (!typeEl || !maxEl) return;
    const isPercent = typeEl.value === 'PERCENT';
    maxEl.disabled = !isPercent;
    if (!isPercent) {
        maxEl.value = 0;
        if (lblEl) lblEl.textContent = 'Giá trị giảm (VNĐ)';
        if (valEl) valEl.removeAttribute('max');
    } else {
        if (lblEl) lblEl.textContent = 'Mức giảm (%)';
        if (valEl) valEl.setAttribute('max', '100');
    }
}
function toggleVoucherScope() {
    const scopeEl = document.getElementById('voucherScopeSelect');
    const colEl = document.getElementById('voucherPointsCol');
    const inpEl = document.getElementById('voucherPointsInput');
    if (!scopeEl || !colEl) return;
    const isRedeem = scopeEl.value === 'REDEEM_POINTS';
    colEl.style.display = isRedeem ? '' : 'none';
    if (!isRedeem && inpEl) {
        inpEl.value = 0;
    }
}
function syncVoucherConstraints() {
    const startEl = document.getElementById('voucherStartDate');
    const endEl = document.getElementById('voucherEndDate');
    if (startEl && endEl) {
        const minBase = '2020-01-01';
        endEl.min = startEl.value && startEl.value > minBase ? startEl.value : minBase;
        if (startEl.value && endEl.value && endEl.value < startEl.value) {
            endEl.value = startEl.value;
        }
    }
    const totalEl = document.getElementById('voucherTotalQuotaInput');
    const perEl = document.getElementById('voucherPerCustLimitInput');
    if (totalEl && perEl) {
        const cap = Math.max(1, parseInt(totalEl.value || '1', 10) || 1);
        perEl.max = String(cap);
        if ((parseInt(perEl.value || '0', 10) || 0) > cap) {
            perEl.value = String(cap);
        }
    }
}
toggleVoucherType();
toggleVoucherScope();
syncVoucherConstraints();
</script>

<jsp:include page="/views/layout/footer.jsp"/>
