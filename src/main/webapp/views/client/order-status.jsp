<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%-- @author Nam (Nhóm PolyCoffee - JAV102) --%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/views/layout/header_portal.jsp"/>

<div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
    <div>
        <h3 class="fw-bold text-espresso mb-0 font-display"><i class="bi bi-box-seam-fill text-caramel me-2"></i>Theo Dõi Đơn Mua &amp; Trạng Thái</h3>
        <div class="small text-muted">Cập nhật tiến trình pha chế tại quầy theo thời gian thực</div>
    </div>
    <div class="d-flex align-items-center gap-2">
        <span class="badge bg-cream text-coffee border px-3 py-2">
            <span class="rounded-circle bg-success d-inline-block me-1" id="statusWsDot" style="width:8px;height:8px;"></span>
            <span id="statusWsTxt">Realtime Đơn hàng</span>
        </span>
        <a href="${ctx}/khach-hang/menu" class="btn btn-sm btn-coffee rounded-pill px-3">
            <i class="bi bi-plus-circle me-1"></i>Đặt thêm món
        </a>
    </div>
</div>

<!-- Flash Alerts -->
<c:choose>
    <c:when test="${param.msg eq 'ordered'}"><div class="alert alert-success py-2 small">Đặt Click &amp; Collect thành công! Vui lòng quét VietQR bên dưới để quầy tiến hành pha chế.</div></c:when>
    <c:when test="${param.msg eq 'qr_confirmed'}"><div class="alert alert-success py-2 small">Đã xác nhận thanh toán VietQR! Quầy POS đã nhận thông báo pha chế.</div></c:when>
    <c:when test="${param.msg eq 'cancelled_ok'}"><div class="alert alert-info py-2 small">Đã hủy đơn trước pha chế. Điểm thưởng &amp; Voucher (nếu có) đã được hoàn trả!</div></c:when>
    <c:when test="${param.msg eq 'cannot_cancel'}"><div class="alert alert-warning py-2 small">Đơn hàng đã vào khâu pha chế hoặc hoàn tất nên không thể tự hủy.</div></c:when>
    <c:when test="${param.msg eq 'rated'}"><div class="alert alert-success py-2 small">Cảm ơn bạn đã đánh giá chất lượng phục vụ PolyCoffee!</div></c:when>
    <c:when test="${param.msg eq 'not_paid'}"><div class="alert alert-danger py-2 small">SePay chưa ghi nhận giao dịch chuyển khoản cho đơn hàng này!</div></c:when>
    <c:when test="${param.msg eq 'unauthorized'}"><div class="alert alert-danger py-2 small">Bạn không có quyền truy cập đơn hàng này.</div></c:when>
</c:choose>

<!-- ORDER STATUS FILTER TABS -->
<div class="card-poly p-2 mb-4">
    <div class="nav nav-pills nav-fill flex-nowrap overflow-auto gap-1 small">
        <a href="${ctx}/khach-hang/don-hang?status=ALL"
           class="nav-link rounded-pill text-nowrap ${statusFilter eq 'ALL' ? 'active bg-espresso text-white fw-bold' : 'text-espresso'}">
            Tất cả <span class="badge rounded-pill pc-num ${statusFilter eq 'ALL' ? 'bg-warning text-dark' : 'bg-cream text-espresso border'} ms-1">${cntAll}</span>
        </a>
        <a href="${ctx}/khach-hang/don-hang?status=PENDING_CONFIRM"
           class="nav-link rounded-pill text-nowrap ${statusFilter eq 'PENDING_CONFIRM' ? 'active bg-espresso text-white fw-bold' : 'text-espresso'}">
            Chờ xác nhận <span class="badge rounded-pill pc-num ${statusFilter eq 'PENDING_CONFIRM' ? 'bg-warning text-dark' : 'bg-cream text-espresso border'} ms-1">${cntPending}</span>
        </a>
        <a href="${ctx}/khach-hang/don-hang?status=PREPARING"
           class="nav-link rounded-pill text-nowrap ${statusFilter eq 'PREPARING' ? 'active bg-espresso text-white fw-bold' : 'text-espresso'}">
            Đang pha chế <span class="badge rounded-pill pc-num ${statusFilter eq 'PREPARING' ? 'bg-warning text-dark' : 'bg-cream text-espresso border'} ms-1">${cntPreparing}</span>
        </a>
        <a href="${ctx}/khach-hang/don-hang?status=READY"
           class="nav-link rounded-pill text-nowrap ${statusFilter eq 'READY' ? 'active bg-espresso text-white fw-bold' : 'text-espresso'}">
            Chờ lấy hàng <span class="badge rounded-pill pc-num ${statusFilter eq 'READY' ? 'bg-warning text-dark' : 'bg-cream text-espresso border'} ms-1">${cntReady}</span>
        </a>
        <a href="${ctx}/khach-hang/don-hang?status=COMPLETED"
           class="nav-link rounded-pill text-nowrap ${statusFilter eq 'COMPLETED' ? 'active bg-espresso text-white fw-bold' : 'text-espresso'}">
            Hoàn tất <span class="badge rounded-pill pc-num ${statusFilter eq 'COMPLETED' ? 'bg-warning text-dark' : 'bg-cream text-espresso border'} ms-1">${cntCompleted}</span>
        </a>
        <a href="${ctx}/khach-hang/don-hang?status=CANCELLED"
           class="nav-link rounded-pill text-nowrap ${statusFilter eq 'CANCELLED' ? 'active bg-espresso text-white fw-bold' : 'text-espresso'}">
            Đã hủy <span class="badge rounded-pill pc-num ${statusFilter eq 'CANCELLED' ? 'bg-warning text-dark' : 'bg-cream text-espresso border'} ms-1">${cntCancelled}</span>
        </a>
    </div>
</div>

<c:if test="${empty selectedOrder and empty orders}">
    <div class="card-poly p-5 text-center">
        <i class="bi bi-receipt fs-1 text-coffee opacity-50 d-block mb-2"></i>
        <h5 class="fw-bold text-espresso">Chưa có đơn hàng nào để theo dõi</h5>
        <p class="small text-muted mb-3">
            Hãy đặt món Online hoặc đăng nhập tài khoản Thành viên để xem toàn bộ lịch sử đơn hàng của bạn.
        </p>
        <div class="d-flex justify-content-center gap-2">
            <a href="${ctx}/khach-hang/menu" class="btn btn-caramel rounded-pill px-4 fw-bold">Đặt món ngay</a>
            <c:if test="${empty sessionScope.customer}">
                <a href="${ctx}/khach-hang/dang-nhap" class="btn btn-outline-coffee rounded-pill px-4">Đăng nhập Thành viên</a>
            </c:if>
        </div>
    </div>
</c:if>

<div class="row g-4">
    <!-- CHI TIẾT TIẾN TRÌNH ĐƠN HÀNG ĐANG CHỌN -->
    <c:if test="${not empty selectedOrder}">
    <div class="col-lg-8">
        <div class="card-poly p-4 mb-4">
            <div class="d-flex flex-wrap justify-content-between align-items-start gap-2 pb-3 mb-3 border-bottom">
                <div>
                    <div class="d-flex align-items-center gap-2 mb-1">
                        <span class="badge bg-caramel-soft text-espresso border">${selectedOrder.kenhBan eq 'WEB' ? 'Đặt Online' : (selectedOrder.kenhBan eq 'POS' ? 'Tại quầy' : selectedOrder.kenhBan)}</span>
                        <h5 class="fw-bold text-espresso mb-0 font-monospace"><c:out value="${selectedOrder.maDonHang}"/></h5>
                    </div>
                    <div class="small text-muted pc-num">
                        Đặt lúc: <fmt:formatDate value="${selectedOrder.ngayTao}" pattern="dd/MM/yyyy HH:mm"/>
                        <c:if test="${not empty selectedOrder.gioHenLay}">
                            • Hẹn lấy: <strong><fmt:formatDate value="${selectedOrder.gioHenLay}" pattern="HH:mm dd/MM"/></strong>
                        </c:if>
                    </div>
                </div>
                <div class="text-end">
                    <c:if test="${not empty selectedOrder.maNhanDo}">
                        <div class="small text-muted">Mã PIN nhận đồ tại quầy</div>
                        <span class="badge text-bg-dark fs-5 font-monospace px-3 py-2 pc-num"><c:out value="${selectedOrder.maNhanDo}"/></span>
                    </c:if>
                </div>
            </div>

            <!-- Tiến trình 4 Bước -->
            <c:choose>
                <c:when test="${selectedOrder.trangThaiDon eq 'CANCELLED'}">
                    <c:set var="cleanOrderReason" value="${fn:replace(selectedOrder.lyDoHuy, 'NO_SHOW: ', '')}"/>
                    <div class="alert alert-danger py-2 small mb-3">
                        <i class="bi bi-x-circle-fill me-1"></i>
                        <strong>Đơn hàng đã bị hủy:</strong> <c:out value="${cleanOrderReason}"/>
                        <c:if test="${not empty selectedOrder.ghiChuHoanTien}">
                            <c:set var="cleanOrderRefund" value="${fn:replace(fn:replace(selectedOrder.ghiChuHoanTien, 'REFUND_PENDING: ', 'Chờ hoàn tiền: '), 'NO_SHOW', 'Khách không đến')}"/>
                            <div class="mt-1"><strong>Hoàn tiền:</strong> <c:out value="${cleanOrderRefund}"/> (${selectedOrder.trangThaiTt eq 'REFUNDED' ? 'Đã hoàn tiền' : (selectedOrder.trangThaiTt eq 'PAID' ? 'Chờ hoàn tiền' : (selectedOrder.trangThaiTt eq 'UNPAID' ? 'Chưa thanh toán' : selectedOrder.trangThaiTt))})</div>
                        </c:if>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="order-timeline my-4">
                        <div class="order-step ${selectedOrder.trangThaiDon eq 'PENDING_CONFIRM' ? 'active' : 'done'}">
                            <span class="order-step-dot"><i class="bi bi-hourglass-split"></i></span>
                            <span class="order-step-label">1. Chờ xác nhận</span>
                        </div>
                        <div class="order-step ${selectedOrder.trangThaiDon eq 'PREPARING' ? 'active' : (selectedOrder.trangThaiDon eq 'READY' or selectedOrder.trangThaiDon eq 'COMPLETED' ? 'done' : '')}">
                            <span class="order-step-dot"><i class="bi bi-cup-hot"></i></span>
                            <span class="order-step-label">2. Đang pha chế</span>
                        </div>
                        <div class="order-step ${selectedOrder.trangThaiDon eq 'READY' ? 'active' : (selectedOrder.trangThaiDon eq 'COMPLETED' ? 'done' : '')}">
                            <span class="order-step-dot"><i class="bi bi-bell-fill"></i></span>
                            <span class="order-step-label">3. Chờ lấy tại quầy</span>
                        </div>
                        <div class="order-step ${selectedOrder.trangThaiDon eq 'COMPLETED' ? 'done' : ''}">
                            <span class="order-step-dot"><i class="bi bi-check-lg"></i></span>
                            <span class="order-step-label">4. Hoàn tất</span>
                        </div>
                    </div>
                </c:otherwise>
            </c:choose>

            <!-- Chi tiết món trong đơn -->
            <h6 class="fw-bold text-espresso mb-2">Chi tiết món đã đặt (${orderDetails.size()} dòng)</h6>
            <div class="border rounded-4 overflow-hidden mb-3">
                <c:forEach items="${orderDetails}" var="ct" varStatus="st">
                    <c:set var="kc" value="${sizeDetailMap[ct.idKichCoSp]}"/>
                    <c:set var="tpList" value="${ctToppingMap[ct.idCtDonHang]}"/>
                    <c:set var="imgPath" value="${drinkImageMap[kc.idSanPham]}"/>
                    <div class="p-3 d-flex align-items-center justify-content-between gap-3 ${!st.last ? 'border-bottom' : ''} bg-white">
                        <div class="d-flex align-items-center gap-3">
                            <img src="${not empty imgPath and imgPath.startsWith('/') ? ctx.concat(imgPath) : ctx.concat('/assets/img/no-image.svg')}"
                                 alt="" class="rounded-3 border object-fit-cover" style="width:54px;height:54px;"
                                 onerror="this.src='${ctx}/assets/img/no-image.svg'">
                            <div>
                                <div class="fw-bold text-espresso small">
                                    x${ct.soLuong} <c:out value="${drinkNameMap[kc.idSanPham]}"/>
                                    <span class="badge bg-cream text-coffee border ms-1">${kc.tenKichCo}</span>
                                </div>
                                <c:if test="${not empty ct.mucDuong or not empty ct.mucDa or not empty ct.ghiChuPhaChe}">
                                    <div class="text-muted" style="font-size:0.78rem;">
                                        <c:if test="${not empty ct.mucDuong}">Đường: ${ct.mucDuong}</c:if>
                                        <c:if test="${not empty ct.mucDuong and not empty ct.mucDa}"> • </c:if>
                                        <c:if test="${not empty ct.mucDa}">Đá: ${ct.mucDa}</c:if>
                                        <c:if test="${not empty ct.ghiChuPhaChe}">
                                            <c:if test="${not empty ct.mucDuong or not empty ct.mucDa}"> • </c:if>
                                            <em><c:out value="${ct.ghiChuPhaChe}"/></em>
                                        </c:if>
                                    </div>
                                </c:if>
                                <c:if test="${not empty tpList}">
                                    <div class="text-coffee" style="font-size:0.76rem;">
                                        + Topping:
                                        <c:forEach items="${tpList}" var="tp" varStatus="ts">
                                            <c:out value="${toppingNameMap[tp.idTopping]}"/><c:if test="${!ts.last}">, </c:if>
                                        </c:forEach>
                                    </div>
                                </c:if>
                            </div>
                        </div>
                        <div class="fw-bold text-espresso text-nowrap">
                            <fmt:formatNumber value="${ct.soLuong * (ct.donGiaChot + ct.tongTienTopping)}" type="number"/>đ
                        </div>
                    </div>
                </c:forEach>
            </div>

            <!-- Tổng kết tiền & Hành động -->
            <div class="row g-3 align-items-end">
                <div class="col-md-6 small">
                    <div class="d-flex justify-content-between"><span>Tổng tiền món:</span><span><fmt:formatNumber value="${selectedOrder.tongTienMon}" type="number"/>đ</span></div>
                    <c:if test="${selectedOrder.tienGiamVoucher > 0}">
                        <div class="d-flex justify-content-between text-success"><span>Giảm Voucher:</span><span>-<fmt:formatNumber value="${selectedOrder.tienGiamVoucher}" type="number"/>đ</span></div>
                    </c:if>
                    <c:if test="${selectedOrder.tienGiamDiem > 0}">
                        <div class="d-flex justify-content-between text-success"><span>Đổi điểm (${selectedOrder.diemSuDung} điểm):</span><span>-<fmt:formatNumber value="${selectedOrder.tienGiamDiem}" type="number"/>đ</span></div>
                    </c:if>
                    <div class="d-flex justify-content-between fw-bold fs-5 text-espresso pt-1 border-top mt-1">
                        <span>Thành tiền:</span>
                        <span class="text-caramel"><fmt:formatNumber value="${selectedOrder.tongThanhToan}" type="number"/>đ</span>
                    </div>
                </div>
                <div class="col-md-6 d-flex flex-wrap justify-content-md-end gap-2">
                    <c:if test="${selectedOrder.trangThaiDon eq 'PENDING_CONFIRM'}">
                        <form action="${ctx}/khach-hang/huy-don" method="post"
                              onsubmit="return confirm('Hủy đơn ${selectedOrder.maDonHang}? Điểm & Voucher sẽ được hoàn trả.');">
                            <input type="hidden" name="idDonHang" value="${selectedOrder.idDonHang}">
                            <button type="submit" class="btn btn-sm btn-outline-danger rounded-pill px-3">
                                <i class="bi bi-x-circle"></i> Hủy đơn
                            </button>
                        </form>
                    </c:if>
                    <form action="${ctx}/khach-hang/dat-lai" method="post">
                        <input type="hidden" name="idDonHang" value="${selectedOrder.idDonHang}">
                        <button type="submit" class="btn btn-sm btn-coffee rounded-pill px-3">
                            <i class="bi bi-arrow-repeat"></i> Mua lại đơn này
                        </button>
                    </form>
                </div>
            </div>

            <!-- VietQR nếu UNPAID hoặc Đánh giá nếu COMPLETED -->
            <c:if test="${selectedOrder.trangThaiTt eq 'UNPAID' and selectedOrder.trangThaiDon ne 'CANCELLED'}">
                <div class="mt-4 p-3 rounded-4 bg-cream border text-center">
                    <div class="fw-bold text-espresso mb-2"><i class="bi bi-qr-code me-1 text-caramel"></i>Quét mã VietQR để thanh toán đơn hàng</div>
                    <c:choose>
                        <c:when test="${sepayConfigured and not empty qrImageUrl}">
                            <img src="${qrImageUrl}" alt="SePay VietQR" class="img-fluid rounded border mb-2" style="max-height:190px;">
                            <div class="small text-muted mb-2">
                                Ngân hàng: <strong><c:out value="${sepayBank.bankCode}"/></strong> •
                                STK: <strong class="font-monospace"><c:out value="${sepayBank.accountNumber}"/></strong> •
                                Nội dung CK: <strong class="font-monospace text-danger"><c:out value="${selectedOrder.maDonHang}"/></strong>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="alert alert-danger small mb-2">Chưa lấy được thông tin ngân hàng từ SePay API!</div>
                        </c:otherwise>
                    </c:choose>
                    <form action="${ctx}/khach-hang/xac-nhan-qr" method="post" class="d-inline-block me-2 mb-2">
                        <input type="hidden" name="idDonHang" value="${selectedOrder.idDonHang}">
                        <button type="submit" class="btn btn-caramel fw-bold px-4 rounded-pill">
                            <i class="bi bi-check2-circle me-1"></i> Tôi đã chuyển khoản xong
                        </button>
                    </form>
                    <form action="${ctx}/khach-hang/thanh-toan-qr" method="post" class="d-inline-block mb-2">
                        <input type="hidden" name="idDonHang" value="${selectedOrder.idDonHang}">
                        <input type="hidden" name="action" value="cancel">
                        <button type="submit" class="btn btn-outline-danger fw-bold px-4 rounded-pill">
                            <i class="bi bi-x-circle me-1"></i> Chưa nhận được tiền / Hủy &amp; Quay về Giỏ hàng
                        </button>
                    </form>
                </div>
            </c:if>

            <c:if test="${selectedOrder.trangThaiDon eq 'COMPLETED'}">
                <div class="mt-4 p-3 rounded-4 bg-light border">
                    <c:choose>
                        <c:when test="${empty selectedOrder.soSaoDanhGia}">
                            <form action="${ctx}/khach-hang/danh-gia" method="post" class="row g-2 align-items-end">
                                <input type="hidden" name="idDonHang" value="${selectedOrder.idDonHang}">
                                <div class="col-md-4">
                                    <label class="form-label small fw-bold mb-1">Đánh giá sao</label>
                                    <select name="soSaoDanhGia" class="form-select form-select-sm">
                                        <option value="5">5 sao — Tuyệt vời</option>
                                        <option value="4">4 sao — Hài lòng</option>
                                        <option value="3">3 sao — Tạm ổn</option>
                                        <option value="2">2 sao — Cần cải thiện</option>
                                        <option value="1">1 sao — Chưa đạt</option>
                                    </select>
                                </div>
                                <div class="col-md-5">
                                    <label class="form-label small fw-bold mb-1">Nhận xét của bạn</label>
                                    <input type="text" name="noiDungDanhGia" class="form-control form-control-sm" placeholder="Đồ uống ngon, phục vụ nhanh...">
                                </div>
                                <div class="col-md-3">
                                    <button type="submit" class="btn btn-sm btn-coffee w-100">Gửi đánh giá</button>
                                </div>
                            </form>
                        </c:when>
                        <c:otherwise>
                            <div class="small">
                                <span class="fw-bold text-warning">Đánh giá của bạn: ${selectedOrder.soSaoDanhGia}/5 ★</span> —
                                <em>“<c:out value="${selectedOrder.noiDungDanhGia}"/>”</em>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </c:if>
        </div>
    </div>
    </c:if>

    <!-- DANH SÁCH ĐƠN HÀNG ĐỂ CHUYỂN XEM -->
    <c:if test="${not empty orders or not empty selectedOrder}">
    <div class="${not empty selectedOrder ? 'col-lg-4' : 'col-12'}">
        <div class="card-poly p-3">
            <h6 class="fw-bold text-espresso pb-2 mb-3 border-bottom">
                Danh sách đơn (${orders.size()})
            </h6>
            <div class="d-flex flex-column gap-2" style="max-height:560px;overflow-y:auto;">
                <c:forEach items="${orders}" var="dh">
                    <a href="${ctx}/khach-hang/don-hang?status=${statusFilter}&id=${dh.idDonHang}"
                       class="text-decoration-none p-3 rounded-3 border ${selectedOrder != null and selectedOrder.idDonHang == dh.idDonHang ? 'border-warning bg-caramel-soft' : 'bg-white'}">
                        <div class="d-flex justify-content-between align-items-center mb-1">
                            <strong class="font-monospace text-espresso small"><c:out value="${dh.maDonHang}"/></strong>
                            <span class="badge rounded-pill ${dh.trangThaiDon eq 'COMPLETED' ? 'bg-success-subtle text-success border border-success-subtle' : (dh.trangThaiDon eq 'CANCELLED' ? 'bg-danger-subtle text-danger border border-danger-subtle' : (dh.trangThaiDon eq 'READY' ? 'bg-primary-subtle text-primary border border-primary-subtle' : 'bg-warning-subtle text-dark border border-warning-subtle'))}">
                                <c:choose>
                                    <c:when test="${dh.trangThaiDon eq 'PENDING_CONFIRM'}">Chờ xác nhận</c:when>
                                    <c:when test="${dh.trangThaiDon eq 'PREPARING'}">Đang pha chế</c:when>
                                    <c:when test="${dh.trangThaiDon eq 'READY'}">Chờ lấy hàng</c:when>
                                    <c:when test="${dh.trangThaiDon eq 'COMPLETED'}">Hoàn tất</c:when>
                                    <c:when test="${dh.trangThaiDon eq 'CANCELLED'}">Đã hủy</c:when>
                                    <c:otherwise><c:out value="${dh.trangThaiDon}"/></c:otherwise>
                                </c:choose>
                            </span>
                        </div>
                        <div class="d-flex justify-content-between small text-muted pc-num">
                            <span><fmt:formatDate value="${dh.ngayTao}" pattern="dd/MM HH:mm"/></span>
                            <strong class="text-caramel"><fmt:formatNumber value="${dh.tongThanhToan}" type="number"/>đ</strong>
                        </div>
                    </a>
                </c:forEach>
                <c:if test="${empty orders}">
                    <div class="text-center text-muted small py-4">Không có đơn hàng nào ở trạng thái này.</div>
                </c:if>
            </div>
        </div>
    </div>
    </c:if>
</div>

<script>
window.addEventListener('DOMContentLoaded', function () {
    PolyCoffee.connectOrderSocket('${ctx}', function (ev) {
        if (ev && (ev.event === 'ORDER_STATUS_UPDATED' || ev.event === 'ORDER_COMPLETED' || ev.event === 'ORDER_CANCELLED')) {
            PolyCoffee.showToast('Cập nhật đơn hàng', ev.message || ev.status, 'info');
            setTimeout(function () { window.location.reload(); }, 1500);
        }
    }, function (ok) {
        const dot = document.getElementById('statusWsDot');
        if (dot) dot.className = 'rounded-circle d-inline-block me-1 ' + (ok ? 'bg-success' : 'bg-danger');
    });
});
</script>

<jsp:include page="/views/layout/footer_portal.jsp"/>
