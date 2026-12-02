<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="icon" type="image/svg+xml" href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 32 32'%3E%3Crect width='32' height='32' rx='8' fill='%23092620'/%3E%3Ctext x='16' y='22' font-size='18' text-anchor='middle'%3E☕%3C/text%3E%3C/svg%3E">
    <title>Điều phối Đơn Online — PolyCoffee POS</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700;800&family=JetBrains+Mono:wght@500;600&family=Playfair+Display:wght@600;700;800&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="${ctx}/assets/css/global.css?v=202612" rel="stylesheet">
    <link href="${ctx}/assets/css/pos.css?v=202612" rel="stylesheet">
</head>
<body class="bg-cream" style="min-height:100vh;overflow-x:hidden;">

<header class="pos-topbar sticky-top">
    <div class="d-flex align-items-center gap-2 min-w-0">
        <a href="${ctx}/employee/pos" class="text-white text-decoration-none d-flex align-items-center gap-2 fw-bold fs-5 flex-shrink-0">
            <span class="rounded-2 d-inline-flex align-items-center justify-content-center"
                  style="width:32px;height:32px;background:var(--pc-caramel);color:#fff;">
                <i class="bi bi-cup-hot-fill"></i>
            </span>
            <span class="d-none d-md-inline">PolyCoffee POS</span>
        </a>
        <div class="pos-mode-switch flex-shrink-0">
            <a href="${ctx}/employee/pos" class="pos-mode-btn">TẠI QUẦY</a>
            <a href="${ctx}/employee/pos/online-orders" class="pos-mode-btn active">
                ĐƠN ONLINE <span class="badge text-bg-dark ms-1 pc-num">${onlineBadgeCount}</span>
            </a>
        </div>
    </div>
    <div class="d-flex align-items-center gap-1 gap-sm-2 flex-shrink-0">
        <span class="badge bg-dark border border-secondary d-none d-lg-inline-flex align-items-center gap-1" id="wsBadgeOnline">Realtime</span>
        <a href="${ctx}/employee/pos/online-orders?status=${statusFilter}" class="btn btn-sm btn-outline-light rounded-pill text-nowrap" title="Làm mới">
            <i class="bi bi-arrow-clockwise"></i><span class="d-none d-sm-inline ms-1">Làm mới</span>
        </a>
        <div class="dropdown">
            <button class="btn btn-sm btn-light fw-semibold rounded-pill px-2 px-md-3 dropdown-toggle text-nowrap" data-bs-toggle="dropdown">
                <i class="bi bi-person-circle text-coffee"></i><span class="d-none d-md-inline ms-1"><c:out value="${sessionScope.user.hoTen}"/></span>
            </button>
            <ul class="dropdown-menu dropdown-menu-end shadow-sm">
                <li><a class="dropdown-item" href="${ctx}/employee/my-bills"><i class="bi bi-receipt me-2"></i>Đơn hàng của tôi</a></li>
                <li><a class="dropdown-item" href="${ctx}/employee/shift"><i class="bi bi-clock-history me-2"></i>Ca làm việc</a></li>
                <c:if test="${sessionScope.user.vaiTro eq 'ADMIN'}">
                    <li><a class="dropdown-item" href="${ctx}/manager/statistics"><i class="bi bi-speedometer2 me-2"></i>Quản trị Backoffice</a></li>
                </c:if>
                <li><hr class="dropdown-divider"></li>
                <li><a class="dropdown-item text-danger" href="${ctx}/dang-xuat"><i class="bi bi-box-arrow-right me-2"></i>Đăng xuất</a></li>
            </ul>
        </div>
    </div>
</header>

<div class="container-fluid px-4 py-4">
    <c:if test="${param.msg eq 'wrong_pin'}">
        <div class="alert alert-danger alert-dismissible fade show">Sai mã PIN nhận đồ! Vui lòng đối chiếu đúng mã nhận đồ (VD: PC-001) của khách hàng.<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
    </c:if>
    <c:if test="${param.msg eq 'invalid_status' or param.msg eq 'notfound' or param.msg eq 'reason_required'}">
        <div class="alert alert-warning alert-dismissible fade show">
            <c:choose>
                <c:when test="${param.msg eq 'notfound'}">Không tìm thấy đơn hàng Online hợp lệ.</c:when>
                <c:when test="${param.msg eq 'reason_required'}">Vui lòng nhập lý do hủy đơn hợp lệ.</c:when>
                <c:otherwise>Trạng thái đơn hàng không hợp lệ cho thao tác này.</c:otherwise>
            </c:choose>
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div>
            <h4 class="fw-bold text-espresso mb-0">Bảng Điều Phối Đơn Click &amp; Collect</h4>
            <div class="small text-muted">Xử lý luồng nhận đơn Online: Chờ xác nhận &rarr; Đang pha chế &rarr; Chờ lấy hàng (READY) &rarr; Hoàn tất / NO_SHOW</div>
        </div>
        <div class="d-flex flex-wrap gap-2">
            <a href="${ctx}/employee/pos/online-orders?status=ALL"
               class="btn btn-sm ${statusFilter eq 'ALL' ? 'btn-coffee' : 'btn-outline-coffee'}">Tất cả</a>
            <a href="${ctx}/employee/pos/online-orders?status=PENDING_CONFIRM"
               class="btn btn-sm ${statusFilter eq 'PENDING_CONFIRM' ? 'btn-warning fw-bold' : 'btn-outline-warning'}">
                Chờ xác nhận (${cntPending})
            </a>
            <a href="${ctx}/employee/pos/online-orders?status=PREPARING"
               class="btn btn-sm ${statusFilter eq 'PREPARING' ? 'btn-info fw-bold' : 'btn-outline-info'}">
                Đang pha chế (${cntPreparing})
            </a>
            <a href="${ctx}/employee/pos/online-orders?status=READY"
               class="btn btn-sm ${statusFilter eq 'READY' ? 'btn-primary fw-bold' : 'btn-outline-primary'}">
                Chờ lấy hàng (${cntReady})
            </a>
            <a href="${ctx}/employee/pos/online-orders?status=COMPLETED"
               class="btn btn-sm ${statusFilter eq 'COMPLETED' ? 'btn-success' : 'btn-outline-success'}">
                Hoàn tất (${cntCompleted})
            </a>
            <a href="${ctx}/employee/pos/online-orders?status=CANCELLED"
               class="btn btn-sm ${statusFilter eq 'CANCELLED' ? 'btn-danger' : 'btn-outline-danger'}">
                Đã hủy / No-show (${cntCancelled})
            </a>
        </div>
    </div>

    <div class="row g-3">
        <c:forEach items="${onlineOrders}" var="o">
            <c:set var="cust" value="${customerMap[o.idKhachHang]}"/>
            <c:set var="lines" value="${detailsMap[o.idDonHang]}"/>
            <div class="col-md-6 col-xl-4">
                <div class="card-poly online-order-card p-3 h-100 d-flex flex-column justify-content-between" data-status="${o.trangThaiDon}">
                    <div>
                        <div class="d-flex justify-content-between align-items-start mb-2">
                            <div>
                                <div class="fw-bold fs-6 text-espresso"><c:out value="${o.maDonHang}"/></div>
                                <div class="small text-muted">
                                    Hẹn lấy: <strong><fmt:formatDate value="${o.gioHenLay}" pattern="HH:mm dd/MM"/></strong> •
                                    PIN nhận đồ:
                                    <c:choose>
                                        <c:when test="${o.trangThaiDon eq 'COMPLETED'}">
                                            <span class="badge text-bg-dark font-monospace fs-6"><c:out value="${o.maNhanDo}"/></span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge text-bg-secondary font-monospace" title="Khách đọc mã PIN khi nhận đồ">PC-••••</span>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </div>
                            <span class="badge ${o.trangThaiDon eq 'PENDING_CONFIRM' ? 'text-bg-warning' : (o.trangThaiDon eq 'PREPARING' ? 'text-bg-info' : (o.trangThaiDon eq 'READY' ? 'text-bg-primary' : (o.trangThaiDon eq 'COMPLETED' ? 'text-bg-success' : 'text-bg-danger')))}">
                                ${o.trangThaiDon eq 'READY' ? 'CHỜ LẤY HÀNG' : o.trangThaiDon}
                            </span>
                        </div>

                        <div class="p-2 rounded-3 bg-cream small mb-2 d-flex justify-content-between align-items-center gap-2">
                            <span class="min-w-0 text-truncate">
                                <i class="bi bi-person"></i>
                                <c:out value="${not empty cust ? cust.hoTen : 'Khách Online'}"/>
                                <c:if test="${not empty cust}">(${cust.soDienThoai})</c:if>
                            </span>
                            <span class="badge align-self-center flex-shrink-0 ${o.trangThaiTt eq 'PAID' ? 'text-bg-success' : (o.trangThaiTt eq 'REFUNDED' ? 'text-bg-secondary' : 'text-bg-warning')}">
                                ${o.phuongThucTt} • ${o.trangThaiTt}
                            </span>
                        </div>

                        <div class="border-top border-bottom py-2 my-2" style="max-height:150px;overflow-y:auto;">
                            <c:forEach items="${lines}" var="ct">
                                <c:set var="kc" value="${sizeDetailMap[ct.idKichCoSp]}"/>
                                <c:set var="tpList" value="${ctToppingMap[ct.idCtDonHang]}"/>
                                <div class="d-flex justify-content-between small mb-1">
                                    <div>
                                        <strong>x${ct.soLuong}</strong> <c:out value="${drinkNameMap[kc.idSanPham]}"/> (${kc.tenKichCo})
                                        <c:if test="${ct.mucDuong ne 'Không áp dụng' or not empty tpList}">
                                            <div class="text-muted" style="font-size:0.74rem;">
                                                <c:if test="${ct.mucDuong ne 'Không áp dụng'}">
                                                    Đường ${ct.mucDuong} • Đá ${ct.mucDa}
                                                </c:if>
                                                <c:if test="${not empty tpList}">
                                                    <c:if test="${ct.mucDuong ne 'Không áp dụng'}"> • </c:if>+<c:forEach items="${tpList}" var="tp" varStatus="st"><c:out value="${toppingNameMap[tp.idTopping]}"/><c:if test="${!st.last}">, </c:if></c:forEach>
                                                </c:if>
                                            </div>
                                        </c:if>
                                    </div>
                                    <span class="fw-semibold"><fmt:formatNumber value="${ct.soLuong * (ct.donGiaChot + ct.tongTienTopping)}" type="number"/>đ</span>
                                </div>
                            </c:forEach>
                        </div>

                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span class="small text-muted">Tổng thanh toán:</span>
                            <span class="fw-bold fs-5 text-caramel"><fmt:formatNumber value="${o.tongThanhToan}" type="number"/>đ</span>
                        </div>

                        <c:if test="${not empty o.lyDoHuy}">
                            <div class="alert alert-danger py-1 px-2 small mb-2">
                                <strong>Lý do:</strong> <c:out value="${o.lyDoHuy}"/>
                                <c:if test="${not empty o.ghiChuHoanTien}">
                                    <div class="text-dark"><strong>Hoàn tiền:</strong> <c:out value="${o.ghiChuHoanTien}"/></div>
                                </c:if>
                            </div>
                        </c:if>
                    </div>

                    <!-- Action Buttons per Status -->
                    <div class="d-flex flex-wrap gap-2 pt-2 border-top">
                        <c:if test="${o.trangThaiDon eq 'PENDING_CONFIRM'}">
                            <form action="${ctx}/employee/pos/confirm-web" method="post" class="flex-grow-1">
                                <input type="hidden" name="billId" value="${o.idDonHang}">
                                <input type="hidden" name="fromOnline" value="1">
                                <button type="submit" class="btn btn-sm btn-coffee w-100 fw-bold">
                                    <i class="bi bi-check-lg"></i> Nhận &amp; Pha chế
                                </button>
                            </form>
                            <button type="button" class="btn btn-sm btn-outline-danger"
                                    onclick="openOnlineCancel(${o.idDonHang}, '${o.maDonHang}')">Hủy đơn</button>
                        </c:if>

                        <c:if test="${o.trangThaiDon eq 'PREPARING'}">
                            <form action="${ctx}/employee/pos/mark-ready" method="post" class="flex-grow-1">
                                <input type="hidden" name="billId" value="${o.idDonHang}">
                                <button type="submit" class="btn btn-sm btn-primary w-100 fw-bold">
                                    <i class="bi bi-cup-straw"></i> Đã pha xong (Chờ lấy)
                                </button>
                            </form>
                            <button type="button" class="btn btn-sm btn-outline-danger"
                                    onclick="openOnlineCancel(${o.idDonHang}, '${o.maDonHang}')">Hủy</button>
                        </c:if>

                        <c:if test="${o.trangThaiDon eq 'READY'}">
                            <form action="${ctx}/employee/pos/complete-online" method="post" class="flex-grow-1 d-flex gap-1 align-items-center">
                                <input type="hidden" name="billId" value="${o.idDonHang}">
                                <input type="text" name="maNhanDo" class="form-control form-control-sm font-monospace text-uppercase"
                                       style="max-width:118px;" placeholder="Nhập mã PIN" required>
                                <button type="submit" class="btn btn-sm btn-success flex-grow-1 fw-bold text-nowrap">
                                    <i class="bi bi-bag-check-fill"></i> Giao hàng
                                </button>
                            </form>
                            <form action="${ctx}/employee/pos/no-show" method="post"
                                  onsubmit="return confirm('Xác nhận khách KHÔNG ĐẾN LẤY (NO_SHOW) cho đơn ${o.maDonHang}?');">
                                <input type="hidden" name="billId" value="${o.idDonHang}">
                                <button type="submit" class="btn btn-sm btn-outline-danger">NO_SHOW</button>
                            </form>
                        </c:if>
                    </div>
                </div>
            </div>
        </c:forEach>
        <c:if test="${empty onlineOrders}">
            <div class="col-12">
                <div class="card-poly p-5 text-center text-muted">
                    Không có đơn hàng Online nào trong trạng thái đang chọn.
                </div>
            </div>
        </c:if>
    </div>
</div>

<!-- Modal Hủy Đơn Online từ Quầy -->
<div class="modal fade" id="onlineCancelModal" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered modal-sm">
        <div class="modal-content border-0 shadow rounded-4">
            <form action="${ctx}/employee/pos/cancel" method="post">
                <input type="hidden" name="billId" id="cancelOnlineId">
                <input type="hidden" name="fromOnline" value="1">
                <div class="modal-header bg-danger-subtle">
                    <h6 class="modal-title fw-bold text-danger">Hủy đơn <span id="cancelOnlineCode"></span></h6>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <label class="form-label small fw-semibold">Lý do hủy (Sẽ ghi nhận hoàn tiền nếu đã thanh toán)</label>
                    <input type="text" name="lyDoHuy" class="form-control" required value="Quầy hết nguyên liệu phục vụ món">
                </div>
                <div class="modal-footer">
                    <button type="submit" class="btn btn-danger w-100">Xác nhận Hủy đơn</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="${ctx}/assets/js/polycoffee.js?v=202612"></script>
<script>
function openOnlineCancel(id, code) {
    document.getElementById('cancelOnlineId').value = id;
    document.getElementById('cancelOnlineCode').textContent = code;
    new bootstrap.Modal(document.getElementById('onlineCancelModal')).show();
}

PolyCoffee.connectOrderSocket('${ctx}', function (ev) {
    if (ev && (ev.event === 'NEW_WEB_ORDER' || ev.event === 'QR_PAID' || ev.event === 'ORDER_CANCELLED')) {
        PolyCoffee.playChime();
        PolyCoffee.showToast('Cập nhật Đơn Online', ev.message || ev.maDonHang, 'info');
    }
}, function (connected) {
    const badge = document.getElementById('wsBadgeOnline');
    if (badge) {
        badge.className = 'badge d-none d-lg-inline-flex align-items-center gap-1 ' + (connected ? 'text-bg-success' : 'text-bg-danger');
        badge.textContent = connected ? 'Realtime OK' : 'Mất kết nối';
    }
});
</script>
</body>
</html>
