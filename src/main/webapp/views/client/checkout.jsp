<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%-- @author Nam (Nhóm PolyCoffee - JAV102) --%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/views/layout/header_portal.jsp"/>

<style>
.co-voucher-trigger {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 8px;
    max-width: 100%;
    overflow: hidden;
    padding: 12px 14px;
    border: 1px solid var(--pc-border-strong, #dee2e6);
    border-radius: 14px;
    background: #fff;
    cursor: pointer;
    transition: border-color 0.16s ease, box-shadow 0.16s ease, background 0.16s ease;
}
.co-voucher-trigger:hover {
    border-color: #E07A3D;
    box-shadow: 0 4px 14px rgba(224, 122, 61, 0.10);
}
.co-voucher-trigger.active {
    border-color: #E07A3D;
    background: #fffaf6;
}
.co-v-ticket {
    display: flex;
    align-items: stretch;
    background: #fff;
    border: 1px solid var(--pc-border-strong, #e5e7eb);
    border-radius: 14px;
    overflow: hidden;
    cursor: pointer;
    position: relative;
    transition: border-color 0.15s ease, box-shadow 0.15s ease, transform 0.15s ease;
}
.co-v-ticket:hover:not(.disabled) {
    border-color: #E07A3D;
    transform: translateY(-1px);
    box-shadow: 0 4px 12px rgba(9, 38, 32, 0.08);
}
.co-v-ticket.selected {
    border: 1.5px solid #E07A3D;
    background: #fff9f4;
    box-shadow: 0 4px 14px rgba(224, 122, 61, 0.14);
}
.co-v-ticket.disabled {
    cursor: not-allowed;
    background: #f8f9fa;
}
.co-v-stub {
    width: 88px;
    min-width: 88px;
    background: linear-gradient(160deg, #092620 0%, #146353 58%, #E07A3D 100%);
    color: #fff;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    padding: 10px 6px;
    text-align: center;
    border-right: 2px dashed rgba(255, 255, 255, 0.55);
    position: relative;
}
.co-v-stub::before,
.co-v-stub::after {
    content: "";
    position: absolute;
    right: -6px;
    width: 10px;
    height: 10px;
    border-radius: 50%;
    background: #fff;
    z-index: 2;
}
.co-v-stub::before { top: -5px; }
.co-v-stub::after { bottom: -5px; }
.co-v-ticket.selected .co-v-stub::before,
.co-v-ticket.selected .co-v-stub::after {
    background: #fff9f4;
}
.co-v-ticket.disabled .co-v-stub {
    background: linear-gradient(160deg, #6c757d 0%, #9ca3af 100%);
}
.co-v-ticket.disabled .co-v-stub::before,
.co-v-ticket.disabled .co-v-stub::after {
    background: #f8f9fa;
}
.co-v-body {
    flex: 1;
    min-width: 0;
    padding: 10px 12px;
    display: flex;
    flex-direction: column;
    justify-content: center;
    gap: 3px;
}
.co-v-ticket.disabled .co-v-body {
    opacity: 0.72;
}
.co-v-radio-wrap {
    display: flex;
    align-items: center;
    padding: 0 14px 0 6px;
}
.co-v-radio {
    width: 22px;
    height: 22px;
    border-radius: 50%;
    border: 2px solid #cbd5e1;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    font-size: 0.78rem;
    color: #fff;
    flex-shrink: 0;
    transition: all 0.15s ease;
}
.co-v-ticket.selected .co-v-radio {
    background: #E07A3D;
    border-color: #E07A3D;
}
.co-v-ticket.disabled .co-v-radio {
    background: #e9ecef;
    border-color: #dee2e6;
}
</style>

<div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
    <div>
        <div class="d-flex align-items-center gap-2">
            <h3 class="fw-bold text-espresso mb-0 font-display"><i class="bi bi-credit-card-2-front-fill text-caramel me-2"></i>Thanh Toán Click &amp; Collect</h3>
            <span class="badge ${sessionScope.checkoutMode eq 'BUY_NOW' ? 'bg-warning text-dark' : 'bg-cream text-coffee border'}">
                ${sessionScope.checkoutMode eq 'BUY_NOW' ? 'Mua ngay trực tiếp' : 'Thanh toán từ Giỏ hàng'}
            </span>
        </div>
        <div class="small text-muted">Kiểm tra sản phẩm, áp Voucher / đổi điểm và tiến hành thanh toán VietQR (Không COD)</div>
    </div>
    <div class="d-flex gap-2">
        <a href="${ctx}/khach-hang/gio-hang" class="btn btn-sm btn-outline-coffee rounded-pill px-3">
            &larr; Quay lại Giỏ hàng
        </a>
        <a href="${ctx}/khach-hang/menu" class="btn btn-sm btn-light border rounded-pill px-3">
            Xem Thực đơn
        </a>
    </div>
</div>

<c:if test="${priceUpdatedNotice or param.msg eq 'price_changed'}">
    <div class="alert alert-warning py-2 small mb-3">
        <i class="bi bi-exclamation-triangle-fill me-1"></i>Giá bán hoặc trạng thái món trong đơn vừa được cập nhật theo thực đơn mới nhất của quán. Vui lòng kiểm tra lại tổng tiền trước khi thanh toán.
    </div>
</c:if>
<c:choose>
    <c:when test="${param.msg eq 'outside_hours'}">
        <div class="alert alert-danger py-2 small mb-3">
            Giờ hẹn nhận món phải nằm trong khung phục vụ <strong>07:00 – 22:00</strong>.
        </div>
    </c:when>
    <c:when test="${param.msg eq 'past_pickup_time'}">
        <div class="alert alert-warning py-2 small mb-3">
            Giờ hẹn nhận món không thể nằm trong quá khứ. Vui lòng chọn khung giờ tiếp theo trong ngày hoặc bỏ trống để hệ thống tự hẹn sau 20 phút.
        </div>
    </c:when>
    <c:when test="${param.msg eq 'phone_required'}">
        <div class="alert alert-danger py-2 small mb-3">
            Vui lòng nhập số điện thoại liên hệ (10 số bắt đầu bằng 0) để quán liên hệ khi có thay đổi / hoàn tiền.
        </div>
    </c:when>
    <c:when test="${param.msg eq 'invalid_phone'}">
        <div class="alert alert-danger py-2 small mb-3">
            Số điện thoại liên hệ không hợp lệ (cần đủ 10 chữ số bắt đầu bằng 0).
        </div>
    </c:when>
    <c:when test="${param.msg eq 'low_points'}">
        <div class="alert alert-warning py-2 small mb-3">
            Số điểm khả dụng của bạn đã thay đổi và không đủ cho giao dịch vừa rồi. Vui lòng kiểm tra lại!
        </div>
    </c:when>
</c:choose>

<form action="${ctx}/khach-hang/thanh-toan" method="post">
    <div class="row g-4">
        <!-- Cột trái: Danh sách món & Thông tin nhận đồ -->
        <div class="col-lg-7">
            <div class="card-poly p-4 mb-4">
                <h5 class="fw-bold text-espresso pb-2 mb-3 border-bottom">
                    Sản phẩm thanh toán (${checkoutTotalQty} ly)
                </h5>
                <div class="d-flex flex-column gap-3">
                    <c:forEach items="${checkoutItems}" var="item">
                        <c:set var="d" value="${item.detail}"/>
                        <c:set var="kc" value="${sizeDetailMap[d.idKichCoSp]}"/>
                        <c:set var="imgPath" value="${drinkImageMap[kc.idSanPham]}"/>
                        <div class="d-flex align-items-center justify-content-between gap-3 pb-2 border-bottom">
                            <div class="d-flex align-items-center gap-3">
                                <img src="${not empty imgPath and imgPath.startsWith('/') ? ctx.concat(imgPath) : ctx.concat('/assets/img/no-image.svg')}"
                                     alt="" class="rounded-3 border object-fit-cover" style="width:56px;height:56px;"
                                     onerror="this.src='${ctx}/assets/img/no-image.svg'">
                                <div>
                                    <div class="fw-bold text-espresso small">
                                        x${d.soLuong} <c:out value="${drinkNameMap[kc.idSanPham]}"/>
                                        <span class="badge bg-caramel-soft text-espresso border ms-1">${kc.tenKichCo}</span>
                                    </div>
                                    <div class="text-muted" style="font-size:0.78rem;">
                                        Đường: ${d.mucDuong} • Đá: ${d.mucDa}
                                    </div>
                                    <c:if test="${not empty item.toppings}">
                                        <div class="text-coffee" style="font-size:0.76rem;">
                                            + Topping:
                                            <c:forEach items="${item.toppings}" var="tp" varStatus="ts">
                                                <c:out value="${tp.tenTopping}"/><c:if test="${!ts.last}">, </c:if>
                                            </c:forEach>
                                        </div>
                                    </c:if>
                                    <c:if test="${not empty d.ghiChuPhaChe}">
                                        <div class="text-muted fst-italic" style="font-size:0.75rem;">Ghi chú: <c:out value="${d.ghiChuPhaChe}"/></div>
                                    </c:if>
                                </div>
                            </div>
                            <div class="fw-bold text-espresso text-nowrap">
                                <fmt:formatNumber value="${d.soLuong * (d.donGiaChot + d.tongTienTopping)}" type="number"/>đ
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </div>

            <div class="card-poly p-4">
                <h5 class="fw-bold text-espresso pb-2 mb-3 border-bottom">Thông tin Hẹn lấy &amp; Thanh toán Online</h5>
                <div class="row g-3">
                    <div class="col-md-6">
                        <label class="form-label small fw-bold">Số điện thoại liên hệ &amp; nhận đơn <span class="text-danger">*</span></label>
                        <input type="text" name="soDienThoai" class="form-control" required pattern="0[0-9]{9}" maxlength="10"
                               value="<c:out value='${not empty sessionScope.customer ? sessionScope.customer.soDienThoai : ""}'/>"
                               placeholder="0912345678">
                        <div class="small text-muted mt-1">Bắt buộc để quán liên hệ khi cần hỗ trợ / hoàn tiền và cấp mã PIN kích hoạt trên hóa đơn.</div>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label small fw-bold">Giờ hẹn nhận tại quầy (07:00 – 22:00)</label>
                        <input type="time" name="gioHenLay" min="07:00" max="22:00" class="form-control">
                        <div class="small text-muted mt-1">Bỏ trống hệ thống tự hẹn sau 20 phút</div>
                    </div>
                    <div class="col-12">
                        <label class="form-label small fw-bold">Hình thức thanh toán</label>
                        <input type="hidden" name="phuongThucTt" value="QR_TRANSFER">
                        <div class="border rounded-3 p-3 d-flex align-items-center gap-3 bg-cream">
                            <span class="rounded-3 d-inline-flex align-items-center justify-content-center bg-white border text-caramel flex-shrink-0" style="width:40px;height:40px;">
                                <i class="bi bi-qr-code fs-5"></i>
                            </span>
                            <div>
                                <div class="fw-bold small text-espresso">Chuyển khoản VietQR 24/7 (Không áp dụng COD)</div>
                                <div class="text-muted" style="font-size:0.75rem;">Quét mã tự động đối soát giao dịch qua SePay</div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Cột phải: Voucher, Điểm thưởng & Xác nhận sang cổng QR -->
        <div class="col-lg-5">
            <div class="card-poly p-3 p-md-4 sticky-top" style="top:84px;">
                <h5 class="fw-bold text-espresso pb-2 mb-3 border-bottom">Ưu đãi &amp; Chi tiết Thanh toán</h5>

                <div class="mb-3">
                    <label class="form-label small fw-bold">1. Mã giảm giá (PolyCoffee Voucher)</label>
                    <input type="hidden" name="voucherCode" id="coVoucherInput" value="">
                    <div id="coVoucherTrigger" class="co-voucher-trigger" role="button" tabindex="0"
                         onclick="openVoucherModal()"
                         onkeydown="if(event.key==='Enter'||event.key===' '){event.preventDefault();openVoucherModal();}">
                        <div class="d-flex align-items-center gap-2 min-w-0 flex-grow-1">
                            <span class="rounded-3 d-inline-flex align-items-center justify-content-center flex-shrink-0"
                                  style="width:36px;height:36px;background:rgba(224,122,61,0.12);color:#E07A3D;">
                                <i class="bi bi-ticket-perforated-fill fs-5"></i>
                            </span>
                            <div class="min-w-0 flex-grow-1">
                                <div class="fw-semibold text-espresso small lh-sm">PolyCoffee Voucher</div>
                                <div id="coVoucherTriggerSub" class="small text-muted text-truncate">Đang kiểm tra ưu đãi...</div>
                            </div>
                        </div>
                        <div class="d-flex align-items-center gap-1 flex-shrink-0 ms-1">
                            <button type="button" id="coTriggerClearBtn"
                                    class="btn btn-sm btn-light border rounded-circle p-0 d-none align-items-center justify-content-center"
                                    style="width:24px;height:24px;"
                                    title="Bỏ chọn Voucher"
                                    onclick="clearCheckoutVoucher(event)">
                                <i class="bi bi-x" style="font-size:1rem;"></i>
                            </button>
                            <span id="coTriggerActionLabel" class="small fw-semibold text-caramel text-nowrap">Chọn mã</span>
                            <i class="bi bi-chevron-right text-muted small"></i>
                        </div>
                    </div>

                    <div id="coVoucherCatalogData" class="d-none"
                         data-cust-tier="<c:out value='${not empty sessionScope.customer ? sessionScope.customer.hangThanhVien : ""}'/>"
                         data-logged-in="${not empty sessionScope.customer ? 'true' : 'false'}"
                         data-wallet-url="${ctx}/khach-hang/vi-voucher">
                        <c:forEach items="${checkoutVouchers}" var="km">
                            <span data-source="picker"
                                  data-id="${km.idKhuyenMai}"
                                  data-code="${km.maCodeKm}"
                                  data-name="<c:out value='${km.tenKhuyenMai}'/>"
                                  data-type="${km.loaiGiamGia}"
                                  data-val="${km.giaTriGiam}"
                                  data-max="${empty km.giamToiDa ? 0 : km.giamToiDa}"
                                  data-min="${empty km.donToiThieu ? 0 : km.donToiThieu}"
                                  data-tier="<c:out value='${empty km.hangToiThieu ? "" : km.hangToiThieu}'/>"
                                  data-scope="<c:out value='${empty km.phamViApDung ? "ALL" : km.phamViApDung}'/>"
                                  data-in-wallet="${not empty walletKmIds and walletKmIds.contains(km.idKhuyenMai) ? 'true' : 'false'}"
                                  data-wallet-qty="${empty walletQtyMap[km.idKhuyenMai] ? 0 : walletQtyMap[km.idKhuyenMai]}"
                                  data-points="${empty km.diemCanDoi ? 0 : km.diemCanDoi}"
                                  data-expiry="<c:if test='${not empty km.ngayKetThuc}'><fmt:formatDate value='${km.ngayKetThuc}' pattern='dd/MM/yyyy'/></c:if>"></span>
                        </c:forEach>
                        <c:forEach items="${manualVoucherCatalog}" var="km">
                            <span data-source="manual"
                                  data-id="${km.idKhuyenMai}"
                                  data-code="${km.maCodeKm}"
                                  data-name="<c:out value='${km.tenKhuyenMai}'/>"
                                  data-type="${km.loaiGiamGia}"
                                  data-val="${km.giaTriGiam}"
                                  data-max="${empty km.giamToiDa ? 0 : km.giamToiDa}"
                                  data-min="${empty km.donToiThieu ? 0 : km.donToiThieu}"
                                  data-tier="<c:out value='${empty km.hangToiThieu ? "" : km.hangToiThieu}'/>"
                                  data-scope="<c:out value='${empty km.phamViApDung ? "ALL" : km.phamViApDung}'/>"
                                  data-in-wallet="${not empty walletKmIds and walletKmIds.contains(km.idKhuyenMai) ? 'true' : 'false'}"
                                  data-wallet-qty="${empty walletQtyMap[km.idKhuyenMai] ? 0 : walletQtyMap[km.idKhuyenMai]}"
                                  data-points="${empty km.diemCanDoi ? 0 : km.diemCanDoi}"
                                  data-expiry="<c:if test='${not empty km.ngayKetThuc}'><fmt:formatDate value='${km.ngayKetThuc}' pattern='dd/MM/yyyy'/></c:if>"></span>
                        </c:forEach>
                    </div>
                </div>

                <div class="mb-3">
                    <label class="form-label small fw-bold">2. Đổi điểm tích lũy (1 điểm = 1.000đ • Tối đa 50% sau Voucher)</label>
                    <c:choose>
                        <c:when test="${not empty sessionScope.customer}">
                            <div class="input-group">
                                <input type="number" name="diemSuDung" id="coPointsInput" min="0"
                                       data-avail="${sessionScope.customer.diemKhaDung}"
                                       max="${sessionScope.customer.diemKhaDung}" value="0" class="form-control pc-num"
                                       oninput="recalcCheckoutPreview()">
                                <button type="button" class="btn btn-outline-coffee btn-sm fw-semibold text-nowrap"
                                        onclick="applyMaxCheckoutPoints()">Tối đa 50%</button>
                            </div>
                            <div class="small text-muted mt-1" id="coMaxPtsHint">
                                Bạn có <strong>${sessionScope.customer.diemKhaDung}</strong> điểm khả dụng &bull;
                                Đơn này đổi tối đa <strong class="text-caramel pc-num" id="coMaxPtsText">0</strong> điểm (50% sau mã giảm)
                            </div>
                        </c:when>
                        <c:otherwise>
                            <input type="number" name="diemSuDung" id="coPointsInput" value="0" data-avail="0" readonly class="form-control">
                            <div class="small text-muted mt-1">
                                <a href="${ctx}/khach-hang/dang-nhap" class="text-caramel fw-semibold text-decoration-none">Đăng nhập Thành viên</a> để đổi điểm tích lũy
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>

                <div class="p-3 rounded-4 bg-cream border mb-3 small">
                    <div class="d-flex justify-content-between mb-1">
                        <span>Tổng tiền món:</span>
                        <strong id="coSubtotal" data-val="${checkoutSubtotal}"><fmt:formatNumber value="${checkoutSubtotal}" type="number"/>đ</strong>
                    </div>
                    <div class="d-flex justify-content-between text-success mb-1">
                        <span>1. Giảm Voucher:</span>
                        <strong id="coVoucherDisc">-0đ</strong>
                    </div>
                    <div class="d-flex justify-content-between text-muted mb-1 d-none" id="coAfterVoucherRow">
                        <span>Sau giảm Voucher:</span>
                        <strong id="coAfterVoucher"><fmt:formatNumber value="${checkoutSubtotal}" type="number"/>đ</strong>
                    </div>
                    <div class="d-flex justify-content-between text-success mb-2">
                        <span>2. Đổi điểm (<span id="coUsedPtsLabel" class="pc-num">0</span> điểm):</span>
                        <strong id="coPointDisc">-0đ</strong>
                    </div>
                    <div class="d-flex justify-content-between fs-5 fw-bold text-espresso pt-2 border-top">
                        <span>Tổng thanh toán:</span>
                        <span class="text-caramel" id="coFinalTotal"><fmt:formatNumber value="${checkoutSubtotal}" type="number"/>đ</span>
                    </div>
                </div>

                <div class="alert alert-info py-2 small mb-3">
                    <i class="bi bi-shield-check me-1"></i>
                    Đơn chỉ gửi lên quầy pha chế sau khi hoàn tất quét mã QR.
                </div>

                <button type="submit" class="btn btn-caramel w-100 py-2.5 fw-bold fs-6 rounded-pill shadow-sm">
                    TIẾN HÀNH THANH TOÁN QR &rarr;
                </button>
            </div>
        </div>
    </div>
</form>

<!-- Modal Chọn PolyCoffee Voucher (Chuẩn Shopee) -->
<div class="modal fade" id="voucherPickerModal" tabindex="-1" aria-labelledby="voucherPickerModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-dialog-scrollable" style="max-width: 560px;">
        <div class="modal-content border-0 shadow-lg rounded-4 overflow-hidden">
            <div class="modal-header border-bottom bg-white py-3 px-4">
                <h5 class="modal-title fw-bold text-espresso d-flex align-items-center gap-2 mb-0" id="voucherPickerModalLabel">
                    <i class="bi bi-ticket-perforated-fill text-caramel"></i>
                    <span>Chọn PolyCoffee Voucher</span>
                </h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button>
            </div>
            <div class="px-4 py-3 bg-light border-bottom">
                <div class="input-group">
                    <input type="text" id="coModalCodeInput" class="form-control text-uppercase"
                           placeholder="Nhập mã PolyCoffee Voucher (VD: POLY10)..."
                           onkeydown="if(event.key==='Enter'){event.preventDefault();applyManualCodeInModal();}">
                    <button type="button" class="btn btn-caramel fw-semibold px-3" onclick="applyManualCodeInModal()">Áp dụng</button>
                </div>
                <div id="coModalFeedback" class="small mt-2 d-none"></div>
            </div>
            <div class="modal-body px-4 py-3" style="background:#fcfbfa;">
                <div id="coModalVoucherList"></div>
            </div>
            <div class="modal-footer justify-content-between bg-white border-top px-4 py-3">
                <div id="coModalFooterSummary" class="small text-muted">Chưa chọn Voucher</div>
                <div class="d-flex gap-2">
                    <button type="button" class="btn btn-outline-secondary rounded-pill px-3" data-bs-dismiss="modal">Trở lại</button>
                    <button type="button" class="btn btn-caramel rounded-pill px-4 fw-semibold" onclick="confirmVoucherModal()">Đồng ý</button>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
const VOUCHER_META_EL = document.getElementById('coVoucherCatalogData');
const CURRENT_CUST_TIER = (VOUCHER_META_EL?.dataset.custTier || '').trim();
const WALLET_URL = VOUCHER_META_EL?.dataset.walletUrl || '';

const PICKER_VOUCHERS = [];
const MANUAL_CATALOG = {};

function parseVoucherDataset(el) {
    return {
        id: Number(el.dataset.id || 0),
        code: (el.dataset.code || '').trim().toUpperCase(),
        name: el.dataset.name || '',
        type: el.dataset.type || 'FIXED_AMOUNT',
        val: Number(el.dataset.val || 0),
        max: Number(el.dataset.max || 0),
        min: Number(el.dataset.min || 0),
        tier: (el.dataset.tier || '').trim(),
        scope: (el.dataset.scope || 'ALL').trim().toUpperCase(),
        inWallet: el.dataset.inWallet === 'true',
        walletQty: Number(el.dataset.walletQty || 0),
        points: Number(el.dataset.points || 0),
        expiry: (el.dataset.expiry || '').trim()
    };
}

document.querySelectorAll('#coVoucherCatalogData [data-source="picker"]').forEach(el => {
    const km = parseVoucherDataset(el);
    if (km.code) PICKER_VOUCHERS.push(km);
});

document.querySelectorAll('#coVoucherCatalogData [data-source="manual"]').forEach(el => {
    const km = parseVoucherDataset(el);
    if (km.code) MANUAL_CATALOG[km.code] = km;
});

let appliedCode = '';
let draftCode = '';
let manualUnlockedVoucher = null;

function escHtml(str) {
    return String(str == null ? '' : str)
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;')
        .replace(/'/g, '&#39;');
}

function formatCompactMoney(amount) {
    const n = Number(amount || 0);
    if (n >= 1000 && n % 1000 === 0) {
        return (n / 1000) + 'K';
    }
    return PolyCoffee.formatVnd(n);
}

function getScopeLabel(km) {
    if (km.inWallet) return km.walletQty > 1 ? ('Từ Ví ×' + km.walletQty) : 'Từ Ví';
    switch (km.scope) {
        case 'WEB': return 'Online';
        case 'TIER_REWARD': return km.tier ? ('Hạng ' + km.tier) : 'Quà hạng';
        case 'REDEEM_POINTS': return 'Đổi điểm';
        case 'PRIVATE': return 'Mã riêng tư';
        case 'PUBLIC': return 'Công khai';
        case 'POS': return 'Tại quầy';
        default: return 'Mọi đơn';
    }
}

function voucherTierRank(tier) {
    if (!tier) return 0;
    const t = tier.trim().toLowerCase();
    if (t === 'kim cương' || t === 'kim cuong') return 4;
    if (t === 'vàng' || t === 'vang') return 3;
    if (t === 'bạc' || t === 'bac') return 2;
    if (t === 'đồng' || t === 'dong') return 1;
    return 0;
}

function evaluateVoucher(km, subtotal) {
    if (!km) {
        return { eligible: false, discount: 0, shortfall: 0, reason: 'Mã không hợp lệ hoặc đã hết hạn.' };
    }
    if (km.scope === 'POS') {
        return { eligible: false, discount: 0, shortfall: 0, reason: 'Chỉ áp dụng khi thanh toán tại quầy POS.' };
    }
    if (km.scope === 'REDEEM_POINTS' && !km.inWallet) {
        const ptText = km.points > 0 ? (km.points + ' điểm ') : 'điểm ';
        return {
            eligible: false,
            discount: 0,
            shortfall: 0,
            needsRedeem: true,
            reason: 'Cần đổi bằng ' + ptText + 'tại Ví Voucher trước khi áp dụng.'
        };
    }
    if (km.tier && voucherTierRank(CURRENT_CUST_TIER) < voucherTierRank(km.tier)) {
        const msg = CURRENT_CUST_TIER
            ? ('Dành cho hạng ' + km.tier + ' trở lên (hạng hiện tại: ' + CURRENT_CUST_TIER + ').')
            : ('Dành cho thành viên hạng ' + km.tier + ' trở lên.');
        return { eligible: false, discount: 0, shortfall: 0, reason: msg };
    }
    if (km.min > 0 && subtotal < km.min) {
        const shortfall = km.min - subtotal;
        return {
            eligible: false,
            discount: 0,
            shortfall: shortfall,
            reason: 'Mua thêm ' + PolyCoffee.formatVnd(shortfall) + ' để sử dụng'
        };
    }
    let discount = 0;
    if (km.type === 'PERCENT') {
        discount = Math.floor((subtotal * km.val) / 100);
        if (km.max > 0 && discount > km.max) {
            discount = km.max;
        }
    } else {
        discount = km.val;
    }
    discount = Math.min(subtotal, Math.max(0, discount));
    return { eligible: true, discount: discount, shortfall: 0, reason: '' };
}

function setModalFeedback(htmlMessage, tone) {
    const fb = document.getElementById('coModalFeedback');
    if (!fb) return;
    if (!htmlMessage) {
        fb.innerHTML = '';
        fb.className = 'small mt-2 d-none';
        return;
    }
    const toneClass = tone === 'success'
        ? 'text-success bg-success-subtle border border-success-subtle rounded-3 px-2 py-1'
        : (tone === 'warning'
            ? 'text-warning-emphasis bg-warning-subtle border border-warning-subtle rounded-3 px-2 py-1'
            : 'text-danger bg-danger-subtle border border-danger-subtle rounded-3 px-2 py-1');
    fb.innerHTML = htmlMessage;
    fb.className = 'small mt-2 ' + toneClass;
}

function getCombinedPickerList() {
    const items = PICKER_VOUCHERS.slice();
    if (manualUnlockedVoucher && !items.some(x => x.code === manualUnlockedVoucher.code)) {
        items.unshift(manualUnlockedVoucher);
    }
    return items;
}

function buildTicketHtml(entry, isBest) {
    const km = entry.km;
    const ev = entry.eval;
    const isSelected = ev.eligible && draftCode === km.code;
    const cls = ['co-v-ticket', ev.eligible ? '' : 'disabled', isSelected ? 'selected' : ''].filter(Boolean).join(' ');
    const stubVal = km.type === 'PERCENT' ? ('-' + km.val + '%') : ('-' + formatCompactMoney(km.val));
    const minText = km.min > 0 ? ('Đơn tối thiểu ' + PolyCoffee.formatVnd(km.min)) : 'Không giới hạn đơn';
    const maxText = (km.type === 'PERCENT' && km.max > 0) ? (' • Tối đa ' + PolyCoffee.formatVnd(km.max)) : '';
    const expText = km.expiry ? ('HSD: ' + km.expiry) : '';

    let badges = '';
    if (isBest && ev.eligible) {
        badges += '<span class="badge bg-success-subtle text-success border border-success-subtle" style="font-size:0.68rem;">Tốt nhất</span>';
    }
    if (km.inWallet) {
        badges += '<span class="badge bg-warning-subtle text-warning-emphasis border border-warning-subtle" style="font-size:0.68rem;">Từ Ví</span>';
    }
    if (km.scope === 'PRIVATE') {
        badges += '<span class="badge bg-info-subtle text-info-emphasis border border-info-subtle" style="font-size:0.68rem;">Mã riêng tư</span>';
    }

    const clickAttr = ev.eligible ? (' onclick="selectDraftVoucher(\'' + escHtml(km.code) + '\')"') : '';
    const radioIcon = isSelected ? '<i class="bi bi-check-lg"></i>' : '';

    return ''
        + '<div class="' + cls + '"' + clickAttr + '>'
        +   '<div class="co-v-stub">'
        +     '<div class="fw-bold fs-5 lh-1 pc-num">' + escHtml(stubVal) + '</div>'
        +     '<span class="badge bg-light text-dark mt-1" style="font-size:0.65rem;">' + escHtml(getScopeLabel(km)) + '</span>'
        +   '</div>'
        +   '<div class="co-v-body">'
        +     '<div class="d-flex flex-wrap align-items-center gap-1">'
        +       '<span class="fw-bold text-espresso small">' + escHtml(km.name || km.code) + '</span>'
        +       badges
        +     '</div>'
        +     '<div class="text-muted" style="font-size:0.78rem;">'
        +       '<span class="font-monospace fw-semibold text-dark">' + escHtml(km.code) + '</span>'
        +       ' • ' + escHtml(minText + maxText)
        +     '</div>'
        +     (ev.eligible
                ? '<div class="d-flex flex-wrap justify-content-between align-items-center gap-1" style="font-size:0.75rem;">'
                    + '<span class="text-success fw-semibold">Tiết kiệm ' + escHtml(PolyCoffee.formatVnd(ev.discount)) + '</span>'
                    + (expText ? '<span class="text-muted">' + escHtml(expText) + '</span>' : '')
                  + '</div>'
                : '<div class="text-warning-emphasis bg-warning-subtle rounded-2 px-2 py-1 mt-1" style="font-size:0.74rem;">'
                    + '<i class="bi bi-exclamation-circle me-1"></i>' + escHtml(ev.reason)
                  + '</div>')
        +   '</div>'
        +   '<div class="co-v-radio-wrap">'
        +     '<span class="co-v-radio">' + radioIcon + '</span>'
        +   '</div>'
        + '</div>';
}

function updateModalFooterSummary(subtotal) {
    const summaryEl = document.getElementById('coModalFooterSummary');
    if (!summaryEl) return;
    if (!draftCode) {
        summaryEl.innerHTML = '<span class="text-muted">Chưa chọn Voucher</span>';
        return;
    }
    const km = MANUAL_CATALOG[draftCode] || getCombinedPickerList().find(x => x.code === draftCode);
    const ev = evaluateVoucher(km, subtotal);
    if (km && ev.eligible) {
        summaryEl.innerHTML = 'Đã chọn <strong class="font-monospace text-espresso">' + escHtml(km.code)
            + '</strong> • <span class="text-success fw-bold">Tiết kiệm ' + escHtml(PolyCoffee.formatVnd(ev.discount)) + '</span>';
    } else {
        summaryEl.innerHTML = '<span class="text-muted">Chưa chọn Voucher</span>';
    }
}

function renderVoucherModalList() {
    const container = document.getElementById('coModalVoucherList');
    if (!container) return;
    const subtotal = Number(document.getElementById('coSubtotal').dataset.val || 0);
    const allItems = getCombinedPickerList().map(km => ({ km: km, eval: evaluateVoucher(km, subtotal) }));

    const eligible = allItems.filter(x => x.eval.eligible).sort((a, b) => {
        if (b.eval.discount !== a.eval.discount) return b.eval.discount - a.eval.discount;
        if (b.km.inWallet !== a.km.inWallet) return (b.km.inWallet ? 1 : 0) - (a.km.inWallet ? 1 : 0);
        return a.km.min - b.km.min;
    });

    const ineligible = allItems.filter(x => !x.eval.eligible).sort((a, b) => {
        const sa = a.eval.shortfall > 0 ? a.eval.shortfall : Number.MAX_SAFE_INTEGER;
        const sb = b.eval.shortfall > 0 ? b.eval.shortfall : Number.MAX_SAFE_INTEGER;
        if (sa !== sb) return sa - sb;
        return a.km.min - b.km.min;
    });

    if (draftCode && !eligible.some(x => x.km.code === draftCode)) {
        draftCode = '';
    }

    let html = '';
    if (eligible.length > 0) {
        html += '<div class="small fw-bold text-espresso mb-2">Có thể áp dụng (' + eligible.length + ')</div>';
        html += '<div class="d-flex flex-column gap-2 mb-3">';
        eligible.forEach((entry, idx) => {
            html += buildTicketHtml(entry, idx === 0);
        });
        html += '</div>';
    }

    if (ineligible.length > 0) {
        html += '<div class="small fw-bold text-muted mb-2">Chưa đủ điều kiện (' + ineligible.length + ')</div>';
        html += '<div class="d-flex flex-column gap-2">';
        ineligible.forEach(entry => {
            html += buildTicketHtml(entry, false);
        });
        html += '</div>';
    }

    if (eligible.length === 0 && ineligible.length === 0) {
        html = '<div class="text-center py-4 text-muted">'
            + '<i class="bi bi-ticket-perforated fs-2 d-block mb-2 opacity-50"></i>'
            + '<div class="small mb-2">Hiện chưa có Voucher phù hợp cho đơn hàng này.</div>'
            + '<a href="' + escHtml(WALLET_URL) + '" class="btn btn-sm btn-outline-coffee rounded-pill px-3">Khám phá Ví Voucher</a>'
            + '</div>';
    }

    container.innerHTML = html;
    updateModalFooterSummary(subtotal);
}

function selectDraftVoucher(code) {
    draftCode = (draftCode === code) ? '' : code;
    renderVoucherModalList();
}

function openVoucherModal() {
    draftCode = appliedCode;
    const codeInput = document.getElementById('coModalCodeInput');
    if (codeInput) codeInput.value = '';
    setModalFeedback('', '');
    renderVoucherModalList();
    const modalEl = document.getElementById('voucherPickerModal');
    if (modalEl && typeof bootstrap !== 'undefined') {
        bootstrap.Modal.getOrCreateInstance(modalEl).show();
    }
}

function applyManualCodeInModal() {
    const codeInput = document.getElementById('coModalCodeInput');
    const code = (codeInput?.value || '').trim().toUpperCase();
    if (!code) {
        setModalFeedback('Vui lòng nhập mã Voucher trước khi áp dụng.', 'warning');
        return;
    }
    const km = MANUAL_CATALOG[code];
    if (!km) {
        setModalFeedback('Mã <strong>' + escHtml(code) + '</strong> không hợp lệ, đã hết hạn hoặc hết lượt sử dụng.', 'danger');
        return;
    }
    const subtotal = Number(document.getElementById('coSubtotal').dataset.val || 0);
    const ev = evaluateVoucher(km, subtotal);
    if (!ev.eligible) {
        let msg = 'Mã <strong>' + escHtml(code) + '</strong>: ' + escHtml(ev.reason);
        if (ev.needsRedeem && WALLET_URL) {
            msg += ' <a href="' + escHtml(WALLET_URL) + '" class="fw-semibold text-decoration-underline ms-1">Đổi ngay tại Ví Voucher &rarr;</a>';
        }
        setModalFeedback(msg, 'warning');
        return;
    }

    if (!PICKER_VOUCHERS.some(x => x.code === km.code)) {
        manualUnlockedVoucher = km;
    }
    draftCode = km.code;
    renderVoucherModalList();
    setModalFeedback('<i class="bi bi-check-circle-fill me-1"></i>Đã chọn mã <strong>' + escHtml(km.code)
        + '</strong> — Tiết kiệm <strong>' + escHtml(PolyCoffee.formatVnd(ev.discount)) + '</strong>. Nhấn <strong>Đồng ý</strong> để xác nhận.', 'success');
}

function confirmVoucherModal() {
    appliedCode = draftCode;
    document.getElementById('coVoucherInput').value = appliedCode;
    recalcCheckoutPreview();
    const modalEl = document.getElementById('voucherPickerModal');
    if (modalEl && typeof bootstrap !== 'undefined') {
        bootstrap.Modal.getOrCreateInstance(modalEl).hide();
    }
}

function clearCheckoutVoucher(evt) {
    if (evt) evt.stopPropagation();
    appliedCode = '';
    draftCode = '';
    document.getElementById('coVoucherInput').value = '';
    recalcCheckoutPreview();
}

function recalcCheckoutPreview() {
    const subtotal = Number(document.getElementById('coSubtotal').dataset.val || 0);
    const code = (document.getElementById('coVoucherInput').value || '').trim().toUpperCase();
    const km = code ? (MANUAL_CATALOG[code] || getCombinedPickerList().find(x => x.code === code)) : null;
    const ev = km ? evaluateVoucher(km, subtotal) : { eligible: false, discount: 0 };
    const vDisc = ev.eligible ? ev.discount : 0;

    if (code && !ev.eligible) {
        appliedCode = '';
        document.getElementById('coVoucherInput').value = '';
    } else {
        appliedCode = code;
    }

    const eligibleCount = getCombinedPickerList().filter(item => evaluateVoucher(item, subtotal).eligible).length;
    const triggerEl = document.getElementById('coVoucherTrigger');
    const subEl = document.getElementById('coVoucherTriggerSub');
    const clearBtn = document.getElementById('coTriggerClearBtn');
    const actionLabel = document.getElementById('coTriggerActionLabel');

    if (appliedCode && vDisc > 0) {
        if (triggerEl) triggerEl.classList.add('active');
        if (subEl) {
            subEl.innerHTML = '<span class="text-success fw-semibold"><i class="bi bi-check-circle-fill me-1"></i>'
                + escHtml(appliedCode) + ' • Giảm ' + escHtml(PolyCoffee.formatVnd(vDisc)) + '</span>';
        }
        if (clearBtn) {
            clearBtn.classList.remove('d-none');
            clearBtn.classList.add('d-inline-flex');
        }
        if (actionLabel) actionLabel.textContent = 'Đổi mã';
    } else {
        if (triggerEl) triggerEl.classList.remove('active');
        if (subEl) {
            subEl.textContent = eligibleCount > 0
                ? ('Có ' + eligibleCount + ' mã áp dụng được')
                : 'Nhấn để chọn hoặc nhập mã ưu đãi';
        }
        if (clearBtn) {
            clearBtn.classList.add('d-none');
            clearBtn.classList.remove('d-inline-flex');
        }
        if (actionLabel) actionLabel.textContent = 'Chọn mã';
    }

    const ptsInput = document.getElementById('coPointsInput');
    const custAvailPts = ptsInput ? Math.max(0, Number(ptsInput.dataset.avail || ptsInput.max || 0)) : 0;
    const afterVoucher = Math.max(0, subtotal - vDisc);
    const maxOrderPts = Math.floor(afterVoucher / 2000);
    const maxAllowedPts = Math.min(custAvailPts, maxOrderPts);

    if (ptsInput && !ptsInput.readOnly) {
        ptsInput.max = maxAllowedPts;
    }
    const maxPtsTextEl = document.getElementById('coMaxPtsText');
    if (maxPtsTextEl) {
        maxPtsTextEl.textContent = String(maxAllowedPts);
    }

    const reqPts = ptsInput ? Math.max(0, Math.floor(Number(ptsInput.value || 0))) : 0;
    const usablePts = Math.min(reqPts, maxAllowedPts);
    if (ptsInput && !ptsInput.readOnly && Number(ptsInput.value || 0) !== usablePts && ptsInput.value !== '') {
        ptsInput.value = usablePts;
    }
    const pDisc = usablePts * 1000;
    const finalTotal = Math.max(0, afterVoucher - pDisc);

    document.getElementById('coVoucherDisc').textContent = '-' + PolyCoffee.formatVnd(vDisc);
    const afterRow = document.getElementById('coAfterVoucherRow');
    const afterVal = document.getElementById('coAfterVoucher');
    if (afterRow && afterVal) {
        afterVal.textContent = PolyCoffee.formatVnd(afterVoucher);
        afterRow.classList.toggle('d-none', vDisc <= 0);
    }
    const usedPtsLabel = document.getElementById('coUsedPtsLabel');
    if (usedPtsLabel) usedPtsLabel.textContent = String(usablePts);
    document.getElementById('coPointDisc').textContent = '-' + PolyCoffee.formatVnd(pDisc);
    document.getElementById('coFinalTotal').textContent = PolyCoffee.formatVnd(finalTotal);
}

function applyMaxCheckoutPoints() {
    const ptsInput = document.getElementById('coPointsInput');
    if (!ptsInput || ptsInput.readOnly) return;
    recalcCheckoutPreview();
    ptsInput.value = ptsInput.max || '0';
    recalcCheckoutPreview();
}

window.addEventListener('DOMContentLoaded', recalcCheckoutPreview);
</script>

<jsp:include page="/views/layout/footer_portal.jsp"/>
