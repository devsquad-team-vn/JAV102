<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%-- @author Nam (Nhóm PolyCoffee - JAV102) --%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/views/layout/header_portal.jsp"/>

<div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
    <div>
        <h3 class="fw-bold text-espresso mb-0 font-display"><i class="bi bi-wallet2 text-caramel me-2"></i>Ví Voucher &amp; Hạng Thành Viên</h3>
        <div class="small text-muted">Thu thập mã giảm giá, đổi điểm tích lũy &amp; theo dõi lịch sử đơn hàng</div>
    </div>
    <c:if test="${not empty customer}">
        <a href="${ctx}/khach-hang/menu" class="btn btn-sm btn-coffee rounded-pill px-3"><i class="bi bi-bag-heart me-1"></i>Đặt món ngay</a>
    </c:if>
</div>

<!-- Flash Alerts -->
<c:choose>
    <c:when test="${param.msg eq 'redeemed'}"><div class="alert alert-success py-2 small">Đã lưu Voucher vào Ví thành công!</div></c:when>
    <c:when test="${param.msg eq 'low_points'}"><div class="alert alert-danger py-2 small">Điểm khả dụng của bạn chưa đủ để đổi mã này.</div></c:when>
    <c:when test="${param.msg eq 'tier_low'}"><div class="alert alert-warning py-2 small">Hạng thành viên hiện tại chưa đạt mức tối thiểu của ưu đãi này.</div></c:when>
    <c:when test="${param.msg eq 'limit_reached'}"><div class="alert alert-warning py-2 small">Bạn đã thu thập tối đa lượt cho phép của mã này.</div></c:when>
</c:choose>

<c:if test="${empty customer}">
    <div class="card-poly p-4 mb-4 text-center">
        <i class="bi bi-shield-lock fs-1 text-coffee opacity-75"></i>
        <h5 class="fw-bold mt-2 text-espresso">Đăng nhập Thành viên để mở Ví Voucher &amp; Điểm</h5>
        <p class="small text-muted mb-3">Để bảo vệ điểm thưởng và lịch sử đơn hàng cá nhân, vui lòng đăng nhập bằng tài khoản thành viên hoặc kích hoạt mã PIN trên bill quầy.</p>
        <div class="d-flex justify-content-center gap-2">
            <a href="${ctx}/khach-hang/dang-nhap" class="btn btn-coffee btn-sm">Đăng nhập Thành viên</a>
            <a href="${ctx}/khach-hang/kich-hoat-tai-khoan" class="btn btn-caramel btn-sm">Kích hoạt PIN Bill</a>
        </div>
    </div>
</c:if>

<c:if test="${not empty customer}">
    <!-- MEMBER CARD + TIER PROGRESS BAR -->
    <div class="portal-hero p-4 mb-4">
        <div class="row align-items-center g-3">
            <div class="col-md-5">
                <span class="badge bg-warning text-dark fw-bold mb-1">HẠNG <c:out value="${customer.hangThanhVien}"/></span>
                <h4 class="fw-bold mb-1"><c:out value="${customer.hoTen}"/></h4>
                <div class="small opacity-75">
                    SĐT: ${customer.soDienThoai} • Mã KH: <span class="font-monospace"><c:out value="${customer.maKhachHang}"/></span>
                </div>
            </div>
            <div class="col-md-4">
                <div class="small opacity-75 mb-1">Tiến độ nâng hạng &rarr; <strong><c:out value="${tierNextName}"/></strong> <span class="pc-num">(${customer.tongDiemTichLuy}/${tierNextTarget} điểm)</span></div>
                <div class="progress bg-white bg-opacity-25" style="height:10px;">
                    <div class="progress-bar bg-warning" style="width:${tierProgressPct}%;"></div>
                </div>
                <div class="small opacity-75 mt-1" style="font-size:0.75rem;">Mốc: Bạc (100) • Vàng (400) • Kim Cương (1.000 điểm tích lũy)</div>
            </div>
            <div class="col-md-3 text-md-end">
                <div class="small opacity-75">Điểm khả dụng tiêu dùng</div>
                <div class="display-6 fw-bold text-warning lh-1 pc-num">${customer.diemKhaDung}</div>
                <div class="small opacity-75 pc-num">(= <fmt:formatNumber value="${customer.diemKhaDung * 1000}" type="number"/>đ quy đổi)</div>
            </div>
        </div>
    </div>
</c:if>

<!-- TABS: VÍ CỦA TÔI / KHO VOUCHER / LỊCH SỬ ĐƠN -->
<ul class="nav nav-tabs mb-3" role="tablist">
    <li class="nav-item">
        <button class="nav-link active fw-semibold" data-bs-toggle="tab" data-bs-target="#tabMyWallet" type="button">
            <i class="bi bi-wallet2 me-1"></i>Ví của tôi (${not empty walletItems ? walletItems.size() : 0})
        </button>
    </li>
    <li class="nav-item">
        <button class="nav-link fw-semibold" data-bs-toggle="tab" data-bs-target="#tabCatalog" type="button">
            <i class="bi bi-ticket-perforated me-1"></i>Kho Voucher &amp; Đổi điểm (${activeVouchers.size()})
        </button>
    </li>
    <li class="nav-item">
        <button class="nav-link fw-semibold" data-bs-toggle="tab" data-bs-target="#tabHistory" type="button">
            <i class="bi bi-clock-history me-1"></i>Lịch sử đơn hàng (${not empty orderHistory ? orderHistory.size() : 0})
        </button>
    </li>
</ul>

<div class="tab-content">
    <!-- TAB 1: VÍ VOUCHER ĐÃ LƯU -->
    <div class="tab-pane fade show active" id="tabMyWallet">
        <div class="row g-3 pt-2">
            <c:forEach items="${walletGroups}" var="grp">
                <c:set var="w" value="${grp.sample}"/>
                <c:set var="km" value="${voucherMap[w.idKhuyenMai]}"/>
                <c:set var="isStacked" value="${grp.quantity > 1}"/>
                <c:set var="isTriple" value="${grp.quantity >= 3}"/>
                <div class="col-md-6 col-lg-4">
                    <div class="voucher-stack-wrap ${isStacked ? 'is-stacked' : ''} ${isTriple ? 'is-triple' : ''}">
                        <c:if test="${isStacked}">
                            <span class="voucher-qty-badge pc-num" title="Bạn đang có ${grp.quantity} voucher giống nhau">
                                <i class="bi bi-layers-fill"></i>×${grp.quantity}
                            </span>
                        </c:if>
                        <div class="voucher-ticket ${w.trangThai ne 'UNUSED' ? 'is-muted' : ''}">
                            <div class="voucher-ticket-stub">
                                <div class="fs-5 fw-bold pc-num">
                                    <c:choose>
                                        <c:when test="${km.loaiGiamGia eq 'PERCENT'}">-${km.giaTriGiam}%</c:when>
                                        <c:otherwise>-<fmt:formatNumber value="${km.giaTriGiam / 1000}" type="number"/>K</c:otherwise>
                                    </c:choose>
                                </div>
                                <span class="badge bg-light text-dark mt-1">
                                    <c:choose>
                                        <c:when test="${w.nguonNhan eq 'COLLECT'}">Thu thập</c:when>
                                        <c:when test="${w.nguonNhan eq 'TIER_REWARD'}">Ưu đãi Hạng</c:when>
                                        <c:when test="${w.nguonNhan eq 'REDEEM_POINTS'}">Đổi điểm</c:when>
                                        <c:otherwise><c:out value="${w.nguonNhan}"/></c:otherwise>
                                    </c:choose>
                                </span>
                            </div>
                            <div class="voucher-ticket-body">
                                <div>
                                    <div class="d-flex justify-content-between align-items-center mb-1">
                                        <span class="fw-bold text-espresso small font-monospace"><c:out value="${km.maCodeKm}"/></span>
                                        <c:choose>
                                            <c:when test="${w.trangThai eq 'UNUSED'}">
                                                <span class="badge bg-success-subtle text-success border border-success-subtle">Sẵn dùng</span>
                                            </c:when>
                                            <c:when test="${w.trangThai eq 'USED'}">
                                                <span class="badge bg-secondary-subtle text-secondary border">Đã dùng</span>
                                            </c:when>
                                            <c:when test="${w.trangThai eq 'EXPIRED'}">
                                                <span class="badge bg-danger-subtle text-danger border border-danger-subtle">Hết hạn</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-secondary-subtle text-secondary"><c:out value="${w.trangThai}"/></span>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                    <div class="small fw-semibold"><c:out value="${km.tenKhuyenMai}"/></div>
                                    <div class="text-muted pc-num" style="font-size:0.75rem;">
                                        HSD: <fmt:formatDate value="${grp.earliestExpiry}" pattern="dd/MM/yyyy"/>
                                    </div>
                                </div>
                                <c:if test="${w.trangThai eq 'UNUSED'}">
                                    <a href="${ctx}/khach-hang/menu" class="btn btn-sm btn-coffee rounded-pill mt-2">Dùng đặt món &rarr;</a>
                                </c:if>
                            </div>
                        </div>
                    </div>
                </div>
            </c:forEach>
            <c:if test="${empty walletGroups}">
                <div class="col-12"><div class="card-poly p-4 text-center text-muted small">Ví chưa có voucher nào. Chuyển sang tab Kho Voucher để thu thập!</div></div>
            </c:if>
        </div>
    </div>

    <!-- TAB 2: KHO VOUCHER THU THẬP & ĐỔI ĐIỂM -->
    <div class="tab-pane fade" id="tabCatalog">
        <c:set var="custRank" value="1"/>
        <c:if test="${not empty customer}">
            <c:choose>
                <c:when test="${customer.hangThanhVien eq 'Kim Cương'}"><c:set var="custRank" value="4"/></c:when>
                <c:when test="${customer.hangThanhVien eq 'Vàng'}"><c:set var="custRank" value="3"/></c:when>
                <c:when test="${customer.hangThanhVien eq 'Bạc'}"><c:set var="custRank" value="2"/></c:when>
            </c:choose>
        </c:if>
        <div class="row g-3">
            <c:forEach items="${activeVouchers}" var="km">
                <c:set var="reqRank" value="1"/>
                <c:choose>
                    <c:when test="${km.hangToiThieu eq 'Kim Cương'}"><c:set var="reqRank" value="4"/></c:when>
                    <c:when test="${km.hangToiThieu eq 'Vàng'}"><c:set var="reqRank" value="3"/></c:when>
                    <c:when test="${km.hangToiThieu eq 'Bạc'}"><c:set var="reqRank" value="2"/></c:when>
                </c:choose>
                <c:set var="tierBlocked" value="${not empty customer and not empty km.hangToiThieu and custRank < reqRank}"/>
                <div class="col-md-6 col-lg-4">
                    <div class="voucher-ticket">
                        <div class="voucher-ticket-stub">
                            <div class="fs-5 fw-bold pc-num">
                                <c:choose>
                                    <c:when test="${km.loaiGiamGia eq 'PERCENT'}">-${km.giaTriGiam}%</c:when>
                                    <c:otherwise>-<fmt:formatNumber value="${km.giaTriGiam / 1000}" type="number"/>K</c:otherwise>
                                </c:choose>
                            </div>
                            <span class="badge bg-warning text-dark mt-1">
                                <c:choose>
                                    <c:when test="${km.phamViApDung eq 'ALL'}">Mọi đơn</c:when>
                                    <c:when test="${km.phamViApDung eq 'WEB'}">Đặt Online</c:when>
                                    <c:when test="${km.phamViApDung eq 'POS'}">Tại quầy</c:when>
                                    <c:when test="${km.phamViApDung eq 'REDEEM_POINTS'}">Đổi điểm</c:when>
                                    <c:when test="${km.phamViApDung eq 'TIER_REWARD'}">Ưu đãi Hạng</c:when>
                                    <c:otherwise><c:out value="${km.phamViApDung}"/></c:otherwise>
                                </c:choose>
                            </span>
                        </div>
                        <div class="voucher-ticket-body">
                            <div>
                                <div class="fw-bold text-espresso small"><span class="font-monospace"><c:out value="${km.maCodeKm}"/></span> — <c:out value="${km.tenKhuyenMai}"/></div>
                                <div class="small text-muted" style="font-size:0.76rem;"><c:out value="${km.moTa}"/></div>
                                <div class="small mt-1 pc-num">
                                    Đơn tối thiểu: <strong><fmt:formatNumber value="${km.donToiThieu}" type="number"/>đ</strong>
                                    <c:if test="${not empty km.hangToiThieu}"> • Từ hạng <strong><c:out value="${km.hangToiThieu}"/></strong></c:if>
                                </div>
                            </div>
                            <c:if test="${not empty customer}">
                                <c:set var="ptsShort" value="${km.diemCanDoi > 0 and customer.diemKhaDung < km.diemCanDoi}"/>
                                <form action="${ctx}/khach-hang/doi-voucher" method="post" class="mt-2">
                                    <input type="hidden" name="soDienThoai" value="${customer.soDienThoai}">
                                    <input type="hidden" name="idKhuyenMai" value="${km.idKhuyenMai}">
                                    <button type="submit"
                                            class="btn btn-sm ${(tierBlocked or ptsShort) ? 'btn-secondary' : 'btn-caramel'} w-100 rounded-pill fw-bold"
                                            <c:if test="${tierBlocked or ptsShort}">disabled</c:if>>
                                        <c:choose>
                                            <c:when test="${tierBlocked}">Yêu cầu hạng <c:out value="${km.hangToiThieu}"/></c:when>
                                            <c:when test="${ptsShort}">Thiếu ${km.diemCanDoi - customer.diemKhaDung} điểm</c:when>
                                            <c:when test="${km.diemCanDoi > 0}">Đổi bằng ${km.diemCanDoi} điểm</c:when>
                                            <c:otherwise>Lưu vào Ví miễn phí</c:otherwise>
                                        </c:choose>
                                    </button>
                                </form>
                            </c:if>
                        </div>
                    </div>
                </div>
            </c:forEach>
            <c:if test="${empty activeVouchers}">
                <div class="col-12">
                    <div class="card-poly p-4 text-center text-muted small">
                        <i class="bi bi-check-circle-fill text-success fs-4 d-block mb-1"></i>
                        Bạn đã thu thập toàn bộ ưu đãi khả dụng vào Ví của mình!
                    </div>
                </div>
            </c:if>
        </div>
    </div>

    <!-- TAB 3: LỊCH SỬ ĐƠN HÀNG -->
    <div class="tab-pane fade" id="tabHistory">
        <div class="card-poly overflow-hidden">
            <div class="table-responsive">
                <table class="table table-poly table-hover align-middle">
                    <thead>
                    <tr>
                        <th data-col-role="primary">Mã đơn</th>
                        <th>Kênh / PIN</th>
                        <th>Ngày đặt</th>
                        <th class="text-end" data-col-role="meta">Tổng tiền</th>
                        <th>Thanh toán</th>
                        <th>Trạng thái</th>
                        <th data-col-role="actions">Thao tác</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${orderHistory}" var="dh">
                        <tr>
                            <td class="fw-bold font-monospace"><c:out value="${dh.maDonHang}"/></td>
                            <td>
                                <span class="badge bg-cream text-coffee border">${dh.kenhBan eq 'WEB' ? 'Online' : (dh.kenhBan eq 'POS' ? 'Tại quầy' : dh.kenhBan)}</span>
                                <c:if test="${not empty dh.maNhanDo}">
                                    <span class="badge text-bg-dark font-monospace">PIN ${dh.maNhanDo}</span>
                                </c:if>
                            </td>
                            <td class="small pc-num"><fmt:formatDate value="${dh.ngayTao}" pattern="dd/MM/yyyy HH:mm"/></td>
                            <td class="text-end fw-bold text-espresso pc-num"><fmt:formatNumber value="${dh.tongThanhToan}" type="number"/>đ</td>
                            <td class="small">
                                ${dh.phuongThucTt eq 'QR_TRANSFER' ? 'VietQR' : (dh.phuongThucTt eq 'CASH' ? 'Tiền mặt' : dh.phuongThucTt)}
                                (${dh.trangThaiTt eq 'PAID' ? 'Đã TT' : (dh.trangThaiTt eq 'REFUNDED' ? 'Đã hoàn' : (dh.trangThaiTt eq 'UNPAID' ? 'Chưa TT' : dh.trangThaiTt))})
                            </td>
                            <td>
                                <span class="badge ${dh.trangThaiDon eq 'COMPLETED' ? 'bg-success' : (dh.trangThaiDon eq 'CANCELLED' ? 'bg-danger' : (dh.trangThaiDon eq 'READY' ? 'bg-primary' : 'bg-warning'))}">
                                    <c:choose>
                                        <c:when test="${dh.trangThaiDon eq 'PENDING_CONFIRM'}">Chờ xác nhận</c:when>
                                        <c:when test="${dh.trangThaiDon eq 'PREPARING'}">Đang pha chế</c:when>
                                        <c:when test="${dh.trangThaiDon eq 'READY'}">Chờ lấy hàng</c:when>
                                        <c:when test="${dh.trangThaiDon eq 'COMPLETED'}">Hoàn tất</c:when>
                                        <c:when test="${dh.trangThaiDon eq 'CANCELLED'}">Đã hủy</c:when>
                                        <c:otherwise><c:out value="${dh.trangThaiDon}"/></c:otherwise>
                                    </c:choose>
                                </span>
                            </td>
                            <td>
                                <div class="action-group d-flex flex-wrap gap-1">
                                    <a href="${ctx}/khach-hang/don-hang?id=${dh.idDonHang}" class="btn btn-sm btn-caramel">Xem tiến trình</a>
                                    <form action="${ctx}/khach-hang/dat-lai" method="post" class="m-0">
                                        <input type="hidden" name="idDonHang" value="${dh.idDonHang}">
                                        <button type="submit" class="btn btn-sm btn-outline-coffee">Đặt lại</button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty orderHistory}">
                        <tr><td colspan="7" class="text-center text-muted py-4 small">Chưa có lịch sử đơn hàng nào.</td></tr>
                    </c:if>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/views/layout/footer_portal.jsp"/>
