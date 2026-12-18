<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%-- @author Quang (Nhóm PolyCoffee - JAV102) --%>
<jsp:include page="/views/layout/header.jsp"/>

<div class="d-flex justify-content-between align-items-center mb-3">
    <div>
        <h4 class="fw-bold text-dark mb-0">
            <i class="bi bi-receipt text-warning"></i> Chi tiết Hóa đơn <code><c:out value="${bill.maDonHang}"/></code>
        </h4>
    </div>
    <div class="d-flex flex-wrap gap-2">
        <button type="button" class="btn btn-coffee btn-sm" data-bs-toggle="modal" data-bs-target="#billThermalReceiptModal">
            <i class="bi bi-printer me-1"></i> In / In lại hóa đơn 80mm
        </button>
        <a href="${not empty backUrl ? backUrl : pageContext.request.contextPath.concat('/manager/bills')}" class="btn btn-outline-secondary btn-sm">
            <i class="bi bi-arrow-left"></i> Quay lại danh sách
        </a>
    </div>
</div>

<c:if test="${param.msg eq 'cancelled'}">
    <div class="alert alert-info alert-dismissible fade show">Đã hủy hóa đơn và ghi nhận Nhật ký hệ thống!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${param.msg eq 'status_ok'}">
    <div class="alert alert-success alert-dismissible fade show">Đã cập nhật trạng thái đơn hàng!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${param.msg eq 'refund_ok'}">
    <div class="alert alert-success alert-dismissible fade show">Đã xác nhận hoàn tiền thành công (REFUNDED)!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
</c:if>
<c:if test="${param.msg eq 'invalid_status' or param.msg eq 'reason_required'}">
    <div class="alert alert-danger alert-dismissible fade show">
        <c:choose>
            <c:when test="${param.msg eq 'reason_required'}">Vui lòng nhập lý do hủy đơn hợp lệ!</c:when>
            <c:otherwise>Trạng thái đơn hàng không hợp lệ!</c:otherwise>
        </c:choose>
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
</c:if>

<div class="row g-4">
    <div class="col-lg-5">
        <c:set var="isRefundPending" value="${bill.trangThaiDon eq 'CANCELLED' and bill.trangThaiTt eq 'PAID' and bill.tongThanhToan gt 0}"/>
        <div class="card card-poly p-3 bg-white mb-3">
            <h5 class="fw-bold mb-3">Thông tin chung</h5>
            <ul class="list-group list-group-flush small">
                <li class="list-group-item d-flex justify-content-between">
                    <span>Kênh / Hình thức:</span>
                    <strong>
                        ${bill.kenhBan eq 'WEB' ? 'Online (WEB)' : 'Tại quầy (POS)'} •
                        <c:choose>
                            <c:when test="${bill.hinhThucPhucVu eq 'DINE_IN'}">Tại quán</c:when>
                            <c:when test="${bill.hinhThucPhucVu eq 'TAKE_AWAY'}">Mang đi</c:when>
                            <c:otherwise>Nhận tại quầy</c:otherwise>
                        </c:choose>
                    </strong>
                </li>
                <li class="list-group-item d-flex justify-content-between"><span>Nhân viên:</span><strong><c:out value="${empty staff ? (empty cancelActorName ? 'Đơn Online' : cancelActorName) : staff.hoTen}"/></strong></li>
                <li class="list-group-item d-flex justify-content-between"><span>Ca làm việc:</span><strong><code><c:out value="${not empty shift ? shift.maCaLam : (not empty cancelShiftCode ? cancelShiftCode : 'Chưa gắn ca')}"/></code></strong></li>
                <li class="list-group-item d-flex justify-content-between align-items-start gap-2">
                    <span>Khách hàng:</span>
                    <strong class="text-end">
                        <c:choose>
                            <c:when test="${not empty customer}">
                                <c:out value="${customer.hoTen}"/>
                                <c:if test="${not empty customer.soDienThoai}">
                                    <span class="text-muted fw-normal pc-num">(<c:out value="${customer.soDienThoai}"/>)</span>
                                </c:if>
                                <c:if test="${not customer.daKichHoat}">
                                    <span class="badge bg-warning-subtle text-dark border ms-1">Chưa kích hoạt</span>
                                </c:if>
                            </c:when>
                            <c:otherwise>Khách vãng lai</c:otherwise>
                        </c:choose>
                    </strong>
                </li>
                <c:if test="${not empty bill.maNhanDo}">
                    <li class="list-group-item d-flex justify-content-between"><span>Mã nhận đồ:</span><strong class="text-danger fs-6"><c:out value="${bill.maNhanDo}"/></strong></li>
                </c:if>
                <c:if test="${not empty bill.gioHenLay}">
                    <li class="list-group-item d-flex justify-content-between"><span>Giờ hẹn lấy:</span><strong><fmt:formatDate value="${bill.gioHenLay}" pattern="dd/MM/yyyy HH:mm"/></strong></li>
                </c:if>
                <li class="list-group-item d-flex justify-content-between"><span>Ngày tạo:</span><strong><fmt:formatDate value="${bill.ngayTao}" pattern="dd/MM/yyyy HH:mm:ss"/></strong></li>
                <li class="list-group-item d-flex justify-content-between"><span>Tiền hàng:</span><strong><fmt:formatNumber value="${bill.tongTienMon}" type="number"/> đ</strong></li>
                <li class="list-group-item d-flex justify-content-between"><span>Giảm Voucher:</span><strong class="text-success">-<fmt:formatNumber value="${bill.tienGiamVoucher}" type="number"/> đ</strong></li>
                <c:if test="${bill.tienGiamDiem > 0}">
                    <li class="list-group-item d-flex justify-content-between"><span>Trừ điểm (${bill.diemSuDung} điểm):</span><strong class="text-success">-<fmt:formatNumber value="${bill.tienGiamDiem}" type="number"/> đ</strong></li>
                </c:if>
                <li class="list-group-item d-flex justify-content-between"><span>Tổng thanh toán:</span><strong class="text-danger fs-5"><fmt:formatNumber value="${bill.tongThanhToan}" type="number"/> đ</strong></li>
                <li class="list-group-item d-flex justify-content-between"><span>Trạng thái TT / Đơn:</span>
                    <span>
                        <span class="badge ${isRefundPending ? 'bg-warning text-dark' : (bill.trangThaiTt eq 'PAID' ? 'bg-success' : (bill.trangThaiTt eq 'REFUNDED' ? 'bg-info text-dark' : 'bg-secondary'))}">
                            <c:choose>
                                <c:when test="${isRefundPending}">Chờ hoàn tiền</c:when>
                                <c:when test="${bill.trangThaiTt eq 'PAID'}">Đã thanh toán</c:when>
                                <c:when test="${bill.trangThaiTt eq 'REFUNDED'}">Đã hoàn tiền</c:when>
                                <c:otherwise>Chưa thanh toán</c:otherwise>
                            </c:choose>
                        </span>
                        <span class="badge ${bill.trangThaiDon eq 'COMPLETED' ? 'bg-success' : (bill.trangThaiDon eq 'CANCELLED' ? 'bg-danger' : (bill.trangThaiDon eq 'READY' ? 'bg-primary' : 'bg-warning text-dark'))}">
                            <c:choose>
                                <c:when test="${bill.trangThaiDon eq 'COMPLETED'}">Hoàn tất</c:when>
                                <c:when test="${bill.trangThaiDon eq 'CANCELLED'}">Đã hủy</c:when>
                                <c:when test="${bill.trangThaiDon eq 'READY'}">Chờ lấy hàng</c:when>
                                <c:when test="${bill.trangThaiDon eq 'PREPARING'}">Đang pha chế</c:when>
                                <c:when test="${bill.trangThaiDon eq 'PENDING_CONFIRM'}">Chờ duyệt Online</c:when>
                                <c:otherwise><c:out value="${bill.trangThaiDon}"/></c:otherwise>
                            </c:choose>
                        </span>
                    </span>
                </li>
                <c:if test="${bill.trangThaiDon eq 'CANCELLED'}">
                    <li class="list-group-item bg-danger-subtle text-danger">
                        <div><strong>Lý do hủy:</strong> <c:out value="${empty bill.lyDoHuy ? '(Không ghi)' : bill.lyDoHuy}"/></div>
                        <c:if test="${not empty cancelActorName}">
                            <div class="small text-dark mt-1"><strong>Người hủy:</strong> <c:out value="${cancelActorName}"/></div>
                        </c:if>
                        <c:if test="${not empty cancelShiftCode}">
                            <div class="small text-dark"><strong>Ca hủy:</strong> <code><c:out value="${cancelShiftCode}"/></code></div>
                        </c:if>
                        <c:if test="${not empty cancelTime}">
                            <div class="small text-muted pc-num">Thời gian hủy: <fmt:formatDate value="${cancelTime}" pattern="dd/MM/yyyy HH:mm:ss"/></div>
                        </c:if>
                    </li>
                </c:if>
                <c:if test="${not empty bill.ghiChuHoanTien or bill.trangThaiTt eq 'REFUNDED' or not empty refundActorName}">
                    <li class="list-group-item bg-warning-subtle text-dark">
                        <div><strong>Ghi chú hoàn tiền:</strong> <c:out value="${empty bill.ghiChuHoanTien ? '—' : bill.ghiChuHoanTien}"/></div>
                        <c:if test="${not empty refundActorName}">
                            <div class="small mt-1"><strong>Người hoàn tiền:</strong> <c:out value="${refundActorName}"/></div>
                        </c:if>
                        <c:if test="${not empty refundShiftCode}">
                            <div class="small"><strong>Ca hoàn tiền:</strong> <code><c:out value="${refundShiftCode}"/></code></div>
                        </c:if>
                        <c:if test="${not empty refundTime}">
                            <div class="small text-muted pc-num">Thời gian hoàn: <fmt:formatDate value="${refundTime}" pattern="dd/MM/yyyy HH:mm:ss"/></div>
                        </c:if>
                    </li>
                </c:if>
                <c:if test="${not empty bill.soSaoDanhGia}">
                    <li class="list-group-item">
                        <div>Đánh giá khách hàng: <span class="text-warning fw-bold">${bill.soSaoDanhGia} / 5 ★</span></div>
                        <small class="text-muted"><c:out value="${bill.noiDungDanhGia}"/></small>
                    </li>
                </c:if>
            </ul>
        </div>

        <c:if test="${empty readOnlyStaffView and bill.trangThaiDon ne 'COMPLETED' and bill.trangThaiDon ne 'CANCELLED'}">
            <div class="card card-poly p-3 bg-white mb-3">
                <h6 class="fw-bold mb-2"><i class="bi bi-arrow-repeat text-primary me-1"></i> Cập nhật tiến độ bước kế tiếp</h6>
                <form method="post" action="${pageContext.request.contextPath}/manager/bills/update-status" class="d-flex gap-2">
                    <input type="hidden" name="billId" value="${bill.idDonHang}">
                    <select class="form-select form-select-sm" name="trangThaiDon">
                        <c:choose>
                            <c:when test="${bill.trangThaiDon eq 'PENDING_CONFIRM'}">
                                <option value="PREPARING">Đang pha chế (Nhận đơn)</option>
                            </c:when>
                            <c:when test="${bill.trangThaiDon eq 'PREPARING'}">
                                <option value="READY">Chờ lấy hàng (Đã pha xong)</option>
                            </c:when>
                            <c:when test="${bill.trangThaiDon eq 'READY'}">
                                <option value="COMPLETED">Hoàn tất &amp; Đã thu tiền</option>
                            </c:when>
                        </c:choose>
                    </select>
                    <button type="submit" class="btn btn-primary btn-sm text-nowrap">Cập nhật</button>
                </form>
            </div>
        </c:if>

        <c:if test="${empty readOnlyStaffView and bill.trangThaiDon ne 'CANCELLED'}">
            <div class="border border-danger-subtle rounded-3 p-3 bg-light mb-3">
                <h6 class="fw-bold text-danger mb-2"><i class="bi bi-x-circle me-1"></i> Hủy đơn hàng</h6>
                <c:if test="${bill.trangThaiDon eq 'COMPLETED'}">
                    <div class="alert alert-warning py-2 px-2 small mb-2">
                        <i class="bi bi-exclamation-triangle-fill me-1"></i>
                        Đơn đã hoàn tất/thanh toán — Chỉ Quản trị viên (Admin) được phép hủy và chuyển sang chờ hoàn tiền.
                    </div>
                </c:if>
                <form method="post" action="${pageContext.request.contextPath}/manager/bills/cancel"
                      onsubmit="return confirm('Xác nhận hủy đơn hàng này?');">
                    <input type="hidden" name="billId" value="${bill.idDonHang}">
                    <div class="mb-2">
                        <input type="text" class="form-control form-control-sm" name="lyDoHuy" required placeholder="Nhập lý do hủy đơn...">
                    </div>
                    <div class="mb-2">
                        <input type="text" class="form-control form-control-sm" name="ghiChuHoanTien"
                               placeholder="Ghi chú hoàn tiền QR (nếu đơn đã thanh toán)...">
                    </div>
                    <button type="submit" class="btn btn-danger btn-sm w-100">Xác nhận Hủy đơn</button>
                </form>
            </div>
        </c:if>

        <c:if test="${empty readOnlyStaffView and isRefundPending}">
            <div class="card card-poly p-3 bg-white">
                <h6 class="fw-bold text-espresso mb-2"><i class="bi bi-arrow-counterclockwise text-caramel me-1"></i> Xác nhận hoàn tiền</h6>
                <form method="post" action="${pageContext.request.contextPath}/manager/bills/confirm-refund"
                      onsubmit="return confirm('${bill.phuongThucTt eq 'CASH' ? 'Xác nhận đã hoàn tiền mặt cho khách hàng của hóa đơn này?' : 'Xác nhận đã chuyển khoản hoàn tiền QR cho khách hàng của hóa đơn này?'}');">
                    <input type="hidden" name="billId" value="${bill.idDonHang}">
                    <div class="mb-2">
                        <input type="text" class="form-control form-control-sm" name="ghiChuHoanTien"
                               placeholder="Ghi chú / Mã giao dịch hoàn tiền (tùy chọn)...">
                    </div>
                    <button type="submit" class="btn btn-caramel btn-sm w-100 fw-bold">
                        <i class="bi bi-arrow-counterclockwise me-1"></i> Xác nhận Đã hoàn tiền (REFUNDED)
                    </button>
                </form>
            </div>
        </c:if>
    </div>

    <div class="col-lg-7">
        <div class="card card-poly p-3 bg-white">
            <h5 class="fw-bold mb-3">Chi tiết món trong đơn (${details.size()})</h5>
            <div class="table-responsive">
                <table class="table table-poly table-hover align-middle mb-0 small">
                    <thead>
                    <tr>
                        <th>Đồ uống</th>
                        <th>Kích cỡ</th>
                        <th>Đường / Đá</th>
                        <th class="text-center">SL</th>
                        <th class="text-end">Đơn giá</th>
                        <th class="text-end">Thành tiền</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${details}" var="ct">
                        <c:set var="kc" value="${sizeMap[ct.idKichCoSp]}"/>
                        <tr>
                            <td class="fw-semibold">
                                <c:out value="${drinkNameMap[kc.idSanPham]}"/>
                                <c:forEach items="${ctToppingMap[ct.idCtDonHang]}" var="ctp">
                                    <div class="small text-primary">+ <c:out value="${toppingNameMap[ctp.idTopping]}"/> (<fmt:formatNumber value="${ctp.donGiaChot}" type="number"/>đ)</div>
                                </c:forEach>
                                <c:if test="${not empty ct.ghiChuPhaChe}">
                                    <div class="text-muted">Ghi chú: <c:out value="${ct.ghiChuPhaChe}"/></div>
                                </c:if>
                            </td>
                            <td><c:out value="${kc.tenKichCo}"/></td>
                            <td>${ct.mucDuong} / ${ct.mucDa}</td>
                            <td class="text-center">${ct.soLuong}</td>
                            <td class="text-end"><fmt:formatNumber value="${ct.donGiaChot + ct.tongTienTopping}" type="number"/> đ</td>
                            <td class="text-end fw-bold"><fmt:formatNumber value="${ct.soLuong * (ct.donGiaChot + ct.tongTienTopping)}" type="number"/> đ</td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<div class="modal fade" id="billThermalReceiptModal" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow-lg rounded-4">
            <div class="modal-header bg-cream">
                <h6 class="modal-title fw-bold text-espresso"><i class="bi bi-printer-fill me-1 text-caramel"></i>Hóa đơn nhiệt 80mm — Bản in lại</h6>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body bg-light">
                <div class="thermal-bill" id="thermalBillPrintArea">
                    <div class="text-center fw-bold fs-6">POLYCOFFEE ARTISAN</div>
                    <div class="text-center">120 Nguyễn Văn Linh, Q.7, TP.HCM</div>
                    <div class="text-center">Hotline: 1900 8868</div>
                    <div class="text-center fw-bold mt-1" style="font-size:11px;">[BẢN IN LẠI HÓA ĐƠN]</div>
                    <div class="thermal-divider"></div>
                    <div>Mã Bill: <strong><c:out value="${bill.maDonHang}"/></strong></div>
                    <div>Kênh: ${bill.kenhBan} (${bill.hinhThucPhucVu}) ${not empty bill.soBanTheRung ? '- '.concat(bill.soBanTheRung) : ''}</div>
                    <c:if test="${not empty bill.maNhanDo}">
                        <div>Mã nhận đồ: <strong><c:out value="${bill.maNhanDo}"/></strong></div>
                    </c:if>
                    <div>Ngày: <fmt:formatDate value="${bill.ngayTao}" pattern="dd/MM/yyyy HH:mm"/></div>
                    <c:if test="${not empty staff}">
                        <div>Thu ngân: <c:out value="${staff.hoTen}"/></div>
                    </c:if>
                    <c:if test="${not empty customer}">
                        <div>Khách hàng: <c:out value="${customer.hoTen}"/> (${empty maskedCustomerPhone ? '***' : maskedCustomerPhone})</div>
                        <div>Hạng: <strong><c:out value="${customer.hangThanhVien}"/></strong> • Điểm khả dụng: ${customer.diemKhaDung}đ</div>
                    </c:if>
                    <div class="thermal-divider"></div>
                    <table class="w-100" style="font-size:11px;">
                        <thead>
                        <tr><th>Món</th><th class="text-center">SL</th><th class="text-end">T.Tiền</th></tr>
                        </thead>
                        <tbody>
                        <c:forEach items="${details}" var="ct">
                            <c:set var="kc" value="${sizeMap[ct.idKichCoSp]}"/>
                            <c:set var="tpList" value="${ctToppingMap[ct.idCtDonHang]}"/>
                            <tr>
                                <td>
                                    <strong><c:out value="${drinkNameMap[kc.idSanPham]}"/></strong> (${kc.tenKichCo})
                                    <c:if test="${ct.mucDuong ne 'Không áp dụng'}">
                                        <div style="font-size:10px;color:#555;">Đường ${ct.mucDuong}, Đá ${ct.mucDa}</div>
                                    </c:if>
                                    <c:if test="${not empty tpList}">
                                        <div style="font-size:10px;color:#555;">
                                            + <c:forEach items="${tpList}" var="tp" varStatus="st"><c:out value="${toppingNameMap[tp.idTopping]}"/><c:if test="${!st.last}">, </c:if></c:forEach>
                                        </div>
                                    </c:if>
                                    <c:if test="${not empty ct.ghiChuPhaChe}">
                                        <div style="font-size:10px;color:#333;font-style:italic;">Ghi chú: <c:out value="${ct.ghiChuPhaChe}"/></div>
                                    </c:if>
                                </td>
                                <td class="text-center">x${ct.soLuong}</td>
                                <td class="text-end"><fmt:formatNumber value="${ct.soLuong * (ct.donGiaChot + ct.tongTienTopping)}" type="number"/>đ</td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                    <div class="thermal-divider"></div>
                    <div class="d-flex justify-content-between"><span>Tổng tiền món:</span><span><fmt:formatNumber value="${bill.tongTienMon}" type="number"/>đ</span></div>
                    <c:if test="${bill.tienGiamVoucher > 0}">
                        <div class="d-flex justify-content-between"><span>Giảm Voucher:</span><span>-<fmt:formatNumber value="${bill.tienGiamVoucher}" type="number"/>đ</span></div>
                    </c:if>
                    <c:if test="${bill.tienGiamDiem > 0}">
                        <div class="d-flex justify-content-between"><span>Đổi ${bill.diemSuDung} điểm:</span><span>-<fmt:formatNumber value="${bill.tienGiamDiem}" type="number"/>đ</span></div>
                    </c:if>
                    <div class="d-flex justify-content-between fw-bold fs-6 mt-1">
                        <span>THANH TOÁN (${bill.phuongThucTt}):</span>
                        <span><fmt:formatNumber value="${bill.tongThanhToan}" type="number"/>đ</span>
                    </div>
                    <c:if test="${bill.phuongThucTt eq 'CASH'}">
                        <div class="d-flex justify-content-between"><span>Tiền khách đưa:</span><span><fmt:formatNumber value="${bill.tienKhachDua}" type="number"/>đ</span></div>
                        <div class="d-flex justify-content-between fw-bold"><span>Tiền thối lại:</span><span><fmt:formatNumber value="${bill.tienThoiLai}" type="number"/>đ</span></div>
                    </c:if>
                    <c:if test="${not empty customer and not customer.daKichHoat and not empty customer.maPinKichHoat}">
                        <div class="thermal-pin-box">
                            <div style="font-size:10px;">KÍCH HOẠT TÀI KHOẢN THÀNH VIÊN</div>
                            <div style="font-size:16px;font-weight:bold;letter-spacing:3px;"><c:out value="${customer.maPinKichHoat}"/></div>
                            <div style="font-size:10px;">Dùng SĐT + PIN + OTP Gmail tại /khach-hang/kich-hoat-tai-khoan</div>
                        </div>
                    </c:if>
                    <div class="thermal-divider"></div>
                    <div class="text-center">Cảm ơn Quý khách — Hẹn gặp lại!</div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Đóng</button>
                <button type="button" class="btn btn-coffee" onclick="window.print()">
                    <i class="bi bi-printer me-1"></i> In hóa đơn 80mm
                </button>
            </div>
        </div>
    </div>
</div>
<c:if test="${param.print eq '1'}">
<script>
window.addEventListener('DOMContentLoaded', function () {
    const el = document.getElementById('billThermalReceiptModal');
    if (el && window.bootstrap) {
        new bootstrap.Modal(el).show();
    }
});
</script>
</c:if>

<jsp:include page="/views/layout/footer.jsp"/>
