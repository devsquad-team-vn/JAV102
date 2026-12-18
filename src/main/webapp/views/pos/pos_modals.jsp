<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<fmt:setLocale value="vi_VN"/>
<%-- @author Kiệt (Nhóm PolyCoffee - JAV102) --%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<!-- Quick-Add Hidden Form (1-tap Default Size) -->
<form action="${ctx}/employee/pos/add-item" method="post" id="posQuickAddForm" class="d-none">
    <input type="hidden" name="billId" value="${currentBill != null ? currentBill.idDonHang : 0}">
    <input type="hidden" name="idKichCoSp" id="posQuickSizeId" value="">
    <input type="hidden" name="mucDuong" id="posQuickSugar" value="100%">
    <input type="hidden" name="mucDa" id="posQuickIce" value="100%">
    <input type="hidden" name="quantity" value="1">
</form>

<!-- 1. Modal Tùy biến Đồ uống (2 cột gọn gàng vừa màn hình 1280x800, Sticky Footer) -->
<div class="modal fade" id="customizeDrinkModal" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered modal-dialog-scrollable modal-lg pos-customize-dialog" style="max-width:780px;">
        <div class="modal-content border-0 shadow-lg rounded-4 overflow-hidden">
            <form action="${ctx}/employee/pos/add-item" method="post" id="posAddItemForm" onsubmit="return submitCustomizeToDraft(event)" class="d-flex flex-column" style="max-height:90vh;">
                <input type="hidden" name="billId" value="${currentBill != null ? currentBill.idDonHang : 0}">
                <div class="modal-header bg-cream border-bottom align-items-center gap-3 py-2 px-3 flex-shrink-0">
                    <img id="custDrinkThumb" src="${ctx}/assets/img/no-image.svg" alt=""
                         class="rounded-3 object-fit-cover border flex-shrink-0" style="width:48px;height:48px;">
                    <div class="flex-grow-1 min-w-0">
                        <h5 class="modal-title fw-bold text-espresso text-truncate mb-0" id="custDrinkTitle">Tùy biến món</h5>
                        <div class="small text-muted">Chọn kích cỡ, đường đá và topping thêm</div>
                    </div>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button>
                </div>
                <div class="modal-body p-3 overflow-y-auto">
                    <div class="row g-3">
                        <div class="col-md-6">
                            <div class="mb-3">
                                <label class="form-label fw-bold small text-espresso mb-1">1. Kích cỡ (Size)</label>
                                <div id="custSizeGroup" class="d-flex flex-wrap gap-2"></div>
                            </div>

                            <div id="custSugarIceBox">
                                <div class="mb-2">
                                    <label class="form-label fw-bold small text-espresso mb-1">2. Mức Đường</label>
                                    <div class="option-pill-group">
                                        <c:forTokens items="100%,70%,50%,30%,0%" delims="," var="sg" varStatus="st">
                                            <input type="radio" class="btn-check pos-sugar-rad" name="mucDuong" id="posSg_${st.index}" value="${sg}" ${st.first ? 'checked' : ''}>
                                            <label class="btn btn-sm" for="posSg_${st.index}">${sg}</label>
                                        </c:forTokens>
                                    </div>
                                </div>
                                <div>
                                    <label class="form-label fw-bold small text-espresso mb-1">3. Mức Đá</label>
                                    <div class="option-pill-group">
                                        <c:forTokens items="100%,70%,50%,0%,Đá riêng" delims="," var="ic" varStatus="st">
                                            <input type="radio" class="btn-check pos-ice-rad" name="mucDa" id="posIc_${st.index}" value="${ic}" ${st.first ? 'checked' : ''}>
                                            <label class="btn btn-sm" for="posIc_${st.index}">${ic}</label>
                                        </c:forTokens>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="col-md-6">
                            <div id="custToppingBox" class="mb-2">
                                <label class="form-label fw-bold small text-espresso mb-1">4. Topping thêm</label>
                                <div class="row g-1" style="max-height:190px;overflow-y:auto;padding-right:4px;">
                                    <c:forEach items="${availableToppings}" var="tp">
                                        <div class="col-12">
                                            <label class="topping-tile py-1 px-2">
                                                <span class="d-flex align-items-center gap-2 min-w-0">
                                                    <input type="checkbox" class="form-check-input m-0 flex-shrink-0 pos-topping-cb"
                                                           name="toppingIds" value="${tp.idTopping}"
                                                           data-name="<c:out value='${tp.tenTopping}'/>"
                                                           data-price="${tp.giaTopping}" onchange="recalcCustModal()">
                                                    <span class="fw-semibold text-espresso small"><c:out value="${tp.tenTopping}"/></span>
                                                </span>
                                                <span class="fw-bold text-caramel text-nowrap pc-num small">+<fmt:formatNumber value="${tp.giaTopping}" type="number"/>đ</span>
                                            </label>
                                        </div>
                                    </c:forEach>
                                    <c:if test="${empty availableToppings}">
                                        <div class="col-12 small text-muted">Hiện chưa có topping khả dụng.</div>
                                    </c:if>
                                </div>
                            </div>

                            <div class="row g-2 align-items-end pt-1">
                                <div class="col-5">
                                    <label class="form-label fw-bold small text-espresso mb-1">Số lượng</label>
                                    <div class="input-group input-group-sm">
                                        <button type="button" class="btn btn-outline-secondary px-2 fw-bold" onclick="stepCustQty(-1)">-</button>
                                        <input type="number" name="quantity" id="custQty" class="form-control text-center fw-bold pc-num" value="1" min="1" max="99" onchange="recalcCustModal()">
                                        <button type="button" class="btn btn-outline-secondary px-2 fw-bold" onclick="stepCustQty(1)">+</button>
                                    </div>
                                </div>
                                <div class="col-7">
                                    <label class="form-label fw-bold small text-espresso mb-1">Ghi chú pha chế</label>
                                    <input type="text" name="ghiChuPhaChe" id="custNote" class="form-control form-control-sm" placeholder="Ít sữa đặc, ly giấy...">
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="modal-footer bg-cream justify-content-between py-2 px-3 flex-shrink-0 border-top">
                    <div>
                        <span class="small text-muted">Tạm tính món:</span>
                        <span class="fs-5 fw-bold text-caramel pc-num ms-1" id="custTotalPreview">0đ</span>
                    </div>
                    <button type="submit" class="btn btn-caramel rounded-pill px-4 py-2 fw-bold">
                        <i class="bi bi-plus-circle me-1"></i>Thêm vào đơn hàng
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- 3. Modal Tạo nhanh Khách hàng POS -> Sinh PIN 6 số in Bill -->
<div class="modal fade" id="quickCustomerModal" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered modal-sm">
        <div class="modal-content border-0 shadow rounded-4">
            <form onsubmit="return submitQuickCustomerToDraft(event)">
                <input type="hidden" name="billId" value="${currentBill != null ? currentBill.idDonHang : 0}">
                <div class="modal-header bg-cream">
                    <h6 class="modal-title fw-bold text-espresso"><i class="bi bi-person-plus me-1"></i>Tạo nhanh Thành viên</h6>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <p class="small text-muted">Hệ thống tự cấp Mã PIN 6 số trên hóa đơn in 80mm để khách kích hoạt Web sau này.</p>
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Số điện thoại (10 số)</label>
                        <input type="text" name="soDienThoai" class="form-control" required pattern="0[0-9]{9}" placeholder="09xxxxxxxx">
                    </div>
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Họ tên khách hàng</label>
                        <input type="text" name="hoTen" class="form-control" required placeholder="Nguyễn Văn A">
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="submit" class="btn btn-caramel w-100 fw-bold">Tạo &amp; Gắn vào Bill</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- 4. Modal Báo hết món nhanh tại quầy (POS chỉ toggling AVAILABLE <-> OUT_OF_STOCK) -->
<div class="modal fade" id="stockToggleModal" tabindex="-1">
    <div class="modal-dialog modal-lg modal-dialog-centered modal-dialog-scrollable">
        <div class="modal-content border-0 shadow rounded-4">
            <div class="modal-header bg-cream">
                <div>
                    <h5 class="modal-title fw-bold text-espresso"><i class="bi bi-exclamation-octagon text-warning me-1"></i>Quản lý Hết món / Tạm ngưng Nguyên liệu</h5>
                    <div class="small text-muted">Thu ngân chỉ bật/tắt Hết hàng tạm thời (Không xóa/ngưng bán vĩnh viễn)</div>
                </div>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <div class="mb-3">
                    <input type="search" id="stockSearchInput" class="form-control form-control-sm"
                           placeholder="Tìm nhanh đồ uống hoặc topping..." oninput="filterStockModal()">
                </div>
                <h6 class="fw-bold text-coffee mb-2">Đồ uống</h6>
                <div class="row g-2 mb-4">
                    <c:forEach items="${stockToggleDrinks}" var="sd">
                        <div class="col-md-6 stock-toggle-item" data-name="<c:out value='${sd.tenSanPham}'/>">
                            <div class="d-flex justify-content-between align-items-center p-2 border rounded-3 bg-white">
                                <div>
                                    <div class="fw-semibold small"><c:out value="${sd.tenSanPham}"/></div>
                                    <span class="badge ${sd.trangThai eq 'AVAILABLE' ? 'text-bg-success' : 'text-bg-secondary'}">
                                        ${sd.trangThai eq 'AVAILABLE' ? 'Đang bán' : 'Tạm hết hàng'}
                                    </span>
                                </div>
                                <form action="${ctx}/employee/pos/stock-toggle" method="post" class="m-0">
                                    <input type="hidden" name="billId" value="${currentBill != null ? currentBill.idDonHang : 0}">
                                    <input type="hidden" name="targetType" value="DRINK">
                                    <input type="hidden" name="targetId" value="${sd.idSanPham}">
                                    <button type="submit" class="btn btn-sm ${sd.trangThai eq 'AVAILABLE' ? 'btn-outline-danger' : 'btn-outline-success'}">
                                        ${sd.trangThai eq 'AVAILABLE' ? 'Báo hết' : 'Mở bán lại'}
                                    </button>
                                </form>
                            </div>
                        </div>
                    </c:forEach>
                </div>

                <h6 class="fw-bold text-coffee mb-2">Topping</h6>
                <div class="row g-2">
                    <c:forEach items="${allToppings}" var="tp">
                        <div class="col-md-6 stock-toggle-item" data-name="<c:out value='${tp.tenTopping}'/>">
                            <div class="d-flex justify-content-between align-items-center p-2 border rounded-3 bg-white">
                                <div>
                                    <div class="fw-semibold small"><c:out value="${tp.tenTopping}"/></div>
                                    <span class="badge ${tp.trangThai eq 'AVAILABLE' ? 'text-bg-success' : 'text-bg-secondary'}">
                                        ${tp.trangThai eq 'AVAILABLE' ? 'Còn hàng' : 'Hết hàng'}
                                    </span>
                                </div>
                                <form action="${ctx}/employee/pos/stock-toggle" method="post" class="m-0">
                                    <input type="hidden" name="billId" value="${currentBill != null ? currentBill.idDonHang : 0}">
                                    <input type="hidden" name="targetType" value="TOPPING">
                                    <input type="hidden" name="targetId" value="${tp.idTopping}">
                                    <button type="submit" class="btn btn-sm ${tp.trangThai eq 'AVAILABLE' ? 'btn-outline-danger' : 'btn-outline-success'}">
                                        ${tp.trangThai eq 'AVAILABLE' ? 'Báo hết' : 'Mở lại'}
                                    </button>
                                </form>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </div>
        </div>
    </div>
</div>
<script>
function filterStockModal() {
    const inp = document.getElementById('stockSearchInput');
    const q = inp ? inp.value.trim().toLowerCase() : '';
    document.querySelectorAll('#stockToggleModal .stock-toggle-item').forEach(function (el) {
        const name = (el.dataset.name || '').toLowerCase();
        el.style.display = (!q || name.includes(q)) ? '' : 'none';
    });
}
</script>

<!-- 5. Modal Chọn Voucher nhanh -->
<div class="modal fade" id="voucherPickerModal" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow rounded-4">
            <div class="modal-header bg-cream">
                <h6 class="modal-title fw-bold text-espresso"><i class="bi bi-ticket-perforated me-1"></i>Chọn Khuyến mãi đang hoạt động</h6>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body d-flex flex-column gap-2">
                <c:forEach items="${activeVouchers}" var="km">
                    <div class="border rounded-3 p-2 d-flex justify-content-between align-items-center bg-white">
                        <div>
                            <div class="fw-bold text-coffee"><c:out value="${km.maCodeKm}"/> — <c:out value="${km.tenKhuyenMai}"/></div>
                            <div class="small text-muted">
                                Đơn tối thiểu: <fmt:formatNumber value="${km.donToiThieu}" type="number"/>đ •
                                Giảm: <fmt:formatNumber value="${km.giaTriGiam}" type="number"/>${km.loaiGiamGia eq 'PERCENT' ? '%' : 'đ'}
                            </div>
                        </div>
                        <button type="button" class="btn btn-sm btn-caramel pos-voucher-pick-btn text-nowrap" data-min="${km.donToiThieu}" onclick="pickDraftVoucher('<c:out value="${km.maCodeKm}"/>')">Áp dụng</button>
                    </div>
                </c:forEach>
                <c:if test="${empty activeVouchers}">
                    <div class="text-muted small text-center py-3">Không có khuyến mãi hoạt động.</div>
                </c:if>
            </div>
        </div>
    </div>
</div>

<!-- 6. Modal Hủy Hóa Đơn Có Lý Do -->
<div class="modal fade" id="cancelPosBillModal" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered modal-sm">
        <div class="modal-content border-0 shadow rounded-4">
            <form action="${ctx}/employee/pos/cancel" method="post">
                <input type="hidden" name="billId" value="${currentBill != null ? currentBill.idDonHang : 0}">
                <div class="modal-header bg-danger-subtle">
                    <h6 class="modal-title fw-bold text-danger">Hủy hóa đơn tại quầy</h6>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <label class="form-label small fw-semibold">Lý do hủy đơn</label>
                    <input type="text" name="lyDoHuy" class="form-control" required value="Khách thay đổi ý tại quầy">
                </div>
                <div class="modal-footer">
                    <button type="submit" class="btn btn-danger w-100">Xác nhận Hủy Bill</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- 7. Modal Phím tắt (F1) -->
<div class="modal fade" id="shortcutModal" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered modal-sm">
        <div class="modal-content border-0 shadow rounded-4">
            <div class="modal-header bg-cream">
                <h6 class="modal-title fw-bold text-espresso"><i class="bi bi-keyboard me-1"></i>Phím tắt POS</h6>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body small">
                <div class="d-flex justify-content-between py-1 border-bottom"><span>Bảng phím tắt</span><kbd>F1</kbd></div>
                <div class="d-flex justify-content-between py-1 border-bottom"><span>Tìm nhanh đồ uống</span><kbd>/</kbd></div>
                <div class="d-flex justify-content-between py-1"><span>Mở báo hết món</span><kbd>F8</kbd></div>
            </div>
        </div>
    </div>
</div>

<!-- 8. Modal In Hóa Đơn Nhiệt 80mm + Mã PIN 6 số -->
<c:if test="${not empty sessionScope.lastReceiptBill}">
<div class="modal fade" id="thermalReceiptModal" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow-lg rounded-4">
            <div class="modal-header bg-cream">
                <h6 class="modal-title fw-bold text-success"><i class="bi bi-printer-fill me-1"></i>Thanh toán thành công — Hóa đơn 80mm</h6>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body bg-light">
                <c:set var="rb" value="${sessionScope.lastReceiptBill}"/>
                <c:set var="rc" value="${sessionScope.lastReceiptCustomer}"/>
                <div class="thermal-bill" id="thermalBillPrintArea">
                    <div class="text-center fw-bold fs-6">POLYCOFFEE ARTISAN</div>
                    <div class="text-center">120 Nguyễn Văn Linh, Q.7, TP.HCM</div>
                    <div class="text-center">Hotline: 1900 8868</div>
                    <div class="thermal-divider"></div>
                    <div>Mã Bill: <strong><c:out value="${rb.maDonHang}"/></strong></div>
                    <div>Kênh: ${rb.kenhBan} (${rb.hinhThucPhucVu}) ${not empty rb.soBanTheRung ? '- '.concat(rb.soBanTheRung) : ''}</div>
                    <div>Ngày: <fmt:formatDate value="${rb.ngayTao}" pattern="dd/MM/yyyy HH:mm"/></div>
                    <c:if test="${not empty rc}">
                        <c:set var="maskedReceiptPhone" value="${not empty sessionScope.lastReceiptCustomerMaskedPhone ? sessionScope.lastReceiptCustomerMaskedPhone : (fn:length(rc.soDienThoai) ge 7 ? fn:substring(rc.soDienThoai,0,3).concat('****').concat(fn:substring(rc.soDienThoai, fn:length(rc.soDienThoai)-3, fn:length(rc.soDienThoai))) : '***')}"/>
                        <div>Khách hàng: <c:out value="${rc.hoTen}"/> (<c:out value="${maskedReceiptPhone}"/>)</div>
                        <div>Hạng: <strong><c:out value="${rc.hangThanhVien}"/></strong> • Điểm khả dụng: ${rc.diemKhaDung}đ</div>
                    </c:if>
                    <div class="thermal-divider"></div>
                    <table class="w-100" style="font-size:11px;">
                        <thead>
                        <tr><th>Món</th><th class="text-center">SL</th><th class="text-end">T.Tiền</th></tr>
                        </thead>
                        <tbody>
                        <c:forEach items="${sessionScope.lastReceiptDetails}" var="ct">
                            <c:set var="kc" value="${sizeDetailMap[ct.idKichCoSp]}"/>
                            <c:set var="tpList" value="${sessionScope.lastReceiptToppingMap[ct.idCtDonHang]}"/>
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
                    <div class="d-flex justify-content-between"><span>Tổng tiền món:</span><span><fmt:formatNumber value="${rb.tongTienMon}" type="number"/>đ</span></div>
                    <c:if test="${rb.tienGiamVoucher > 0}">
                        <div class="d-flex justify-content-between"><span>Giảm Voucher:</span><span>-<fmt:formatNumber value="${rb.tienGiamVoucher}" type="number"/>đ</span></div>
                    </c:if>
                    <c:if test="${rb.tienGiamDiem > 0}">
                        <div class="d-flex justify-content-between"><span>Đổi ${rb.diemSuDung} điểm:</span><span>-<fmt:formatNumber value="${rb.tienGiamDiem}" type="number"/>đ</span></div>
                    </c:if>
                    <div class="d-flex justify-content-between fw-bold fs-6 mt-1">
                        <span>THANH TOÁN (${rb.phuongThucTt}):</span>
                        <span><fmt:formatNumber value="${rb.tongThanhToan}" type="number"/>đ</span>
                    </div>
                    <c:if test="${rb.phuongThucTt eq 'CASH'}">
                        <div class="d-flex justify-content-between"><span>Tiền khách đưa:</span><span><fmt:formatNumber value="${rb.tienKhachDua}" type="number"/>đ</span></div>
                        <div class="d-flex justify-content-between fw-bold"><span>Tiền thối lại:</span><span><fmt:formatNumber value="${rb.tienThoiLai}" type="number"/>đ</span></div>
                    </c:if>

                    <c:if test="${not empty rc and not rc.daKichHoat and not empty rc.maPinKichHoat}">
                        <div class="thermal-pin-box">
                            <div style="font-size:10px;">KÍCH HOẠT TÀI KHOẢN THÀNH VIÊN</div>
                            <div style="font-size:16px;font-weight:bold;letter-spacing:3px;"><c:out value="${rc.maPinKichHoat}"/></div>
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
</c:if>

<!-- 9. Modal Quét Mã Chuyển Khoản SePay Tại Quầy POS (Tự động đối soát & In Bill) -->
<div class="modal fade" id="posQrModal" tabindex="-1" data-bs-backdrop="static" data-bs-keyboard="false" style="z-index:1065;">
    <div class="modal-dialog modal-dialog-centered modal-sm" style="max-width:360px;">
        <div class="modal-content border-0 shadow-lg rounded-4 overflow-hidden">
            <div class="modal-header bg-dark text-white py-2.5">
                <h6 class="modal-title fw-bold m-0">
                    <i class="bi bi-qr-code-scan me-2 text-warning"></i>QUÉT MÃ CHUYỂN KHOẢN (SEPAY)
                </h6>
                <button type="button" class="btn-close btn-close-white" onclick="cancelPosQrPayment()"></button>
            </div>
            <div class="modal-body text-center bg-white p-4">
                <h3 class="text-danger fw-bold mb-1" id="posQrAmount">0đ</h3>
                <div class="small text-muted mb-1" id="posQrBankInfo">TPB • 0346406405</div>
                <div class="small text-muted mb-3">
                    Nội dung CK: <span class="fw-bold text-espresso font-monospace" id="posQrCodeDisplay"></span>
                </div>

                <div class="position-relative d-inline-block p-2 border rounded-4 bg-white shadow-sm mb-3" style="width:236px;height:236px;">
                    <img id="posQrImage" src="" alt="SePay VietQR" class="img-fluid rounded" style="width:220px;height:220px;object-fit:contain;">
                    <div id="posQrSuccessOverlay"
                         class="d-none position-absolute top-0 start-0 w-100 h-100 bg-white bg-opacity-95 d-flex flex-column justify-content-center align-items-center rounded-4 p-3">
                        <i class="bi bi-check-circle-fill text-success fs-1 mb-2"></i>
                        <div class="fw-bold text-success">ĐÃ NHẬN CHUYỂN KHOẢN!</div>
                        <div class="small text-muted mt-1">Đang hoàn tất &amp; in hóa đơn 80mm...</div>
                    </div>
                    <div id="posQrExpiredOverlay"
                         class="d-none position-absolute top-0 start-0 w-100 h-100 bg-white bg-opacity-95 d-flex flex-column justify-content-center align-items-center rounded-4 p-3">
                        <i class="bi bi-hourglass-bottom text-danger fs-1 mb-2"></i>
                        <div class="fw-bold text-danger">Hết thời gian chờ (120s)</div>
                        <button type="button" class="btn btn-sm btn-coffee rounded-pill mt-2 px-3" onclick="restartPosQrTimer()">Thử lại</button>
                    </div>
                </div>

                <div class="small text-danger fw-semibold mb-1">
                    <i class="bi bi-clock-history me-1"></i>Có hiệu lực trong <span id="posQrCountdownText" class="fs-6 font-monospace">120</span> giây
                </div>
                <div id="posQrLoadingStatus" class="text-success fw-semibold small d-flex align-items-center justify-content-center gap-2">
                    <span class="spinner-border spinner-border-sm"></span>
                    <span>Đang chờ SePay xác nhận tiền về...</span>
                </div>
                <div id="posQrCheckFeedback" class="small text-muted mt-2"></div>
            </div>
            <div class="modal-footer border-0 p-2.5 bg-light d-flex justify-content-between">
                <button type="button" class="btn btn-sm btn-outline-danger fw-bold rounded-pill px-3" onclick="cancelPosQrPayment()">Hủy bỏ</button>
                <button type="button" class="btn btn-sm btn-coffee fw-bold rounded-pill px-3" onclick="checkPosQrNow()">
                    <i class="bi bi-arrow-repeat me-1"></i>Kiểm tra ngay
                </button>
            </div>
        </div>
    </div>
</div>
