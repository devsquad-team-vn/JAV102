<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<fmt:setLocale value="vi_VN"/>
<%-- @author Kiệt (Nhóm PolyCoffee - JAV102) --%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:useBean id="nowDate" class="java.util.Date"/>
<fmt:formatDate value="${nowDate}" pattern="yyyy-MM-dd" var="todayStr"/>
<fmt:formatDate value="${nowDate}" pattern="yyyy-MM" var="currentMonthStr"/>
<c:url var="baseFilterUrl" value="/employee/pos/online-orders">
    <c:param name="dateField" value="${dateField}"/>
    <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
    <c:if test="${not empty fromDate}"><c:param name="fromDate" value="${fromDate}"/></c:if>
    <c:if test="${not empty toDate}"><c:param name="toDate" value="${toDate}"/></c:if>
    <c:if test="${not empty month}"><c:param name="month" value="${month}"/></c:if>
    <c:if test="${dayOfWeek gt 0}"><c:param name="dayOfWeek" value="${dayOfWeek}"/></c:if>
</c:url>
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
    <link href="${ctx}/assets/css/global.css?v=202619" rel="stylesheet">
    <link href="${ctx}/assets/css/pos.css?v=202619" rel="stylesheet">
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
        <c:choose>
            <c:when test="${not empty openShift and openShiftOverdue}">
                <a href="${ctx}/employee/shift?returnTo=online" class="btn btn-sm btn-warning text-dark fw-bold rounded-pill px-2 px-lg-3 d-inline-flex align-items-center gap-1.5 text-nowrap"
                   title="Ca làm việc này mở từ ngày hôm trước chưa chốt">
                    <i class="bi bi-exclamation-triangle-fill"></i>
                    <span>Ca: <c:out value="${openShift.maCaLam}"/> (Qua ngày!)</span>
                </a>
            </c:when>
            <c:when test="${not empty openShift}">
                <a href="${ctx}/employee/shift?returnTo=online" class="pos-shift-pill d-none d-lg-inline-flex align-items-center gap-1.5 text-nowrap">
                    <i class="bi bi-clock-history"></i>
                    <span>Ca: <c:out value="${openShift.maCaLam}"/></span>
                </a>
            </c:when>
            <c:otherwise>
                <a href="${ctx}/employee/shift?returnTo=online" class="btn btn-sm btn-danger rounded-pill px-2 px-sm-3 text-nowrap">
                    <i class="bi bi-exclamation-triangle"></i><span class="d-none d-lg-inline ms-1">Chưa mở ca!</span>
                </a>
            </c:otherwise>
        </c:choose>
        <span class="badge bg-dark border border-secondary d-none d-lg-inline-flex align-items-center gap-1" id="wsBadgeOnline">Realtime</span>
        <a href="${baseFilterUrl}&status=${statusFilter}&page=${currentPage}" class="btn btn-sm btn-outline-light rounded-pill text-nowrap" title="Làm mới">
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
    <c:if test="${param.msg eq 'shift_opened'}">
        <div class="alert alert-success alert-dismissible fade show">Đã mở ca làm việc thành công — Bạn đã có thể nhận đơn và giao hàng Online!<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
    </c:if>
    <c:if test="${empty openShift or param.msg eq 'no_shift'}">
        <div class="alert alert-danger d-flex flex-wrap justify-content-between align-items-center gap-2">
            <span><i class="bi bi-lock-fill me-1"></i><strong>Chưa mở ca làm việc:</strong> Nhân viên phải mở ca trước khi nhận đơn, pha chế, giao hàng hoặc đánh dấu hủy đơn Online.</span>
            <a href="${ctx}/employee/shift?returnTo=online" class="btn btn-sm btn-danger fw-bold rounded-pill px-3 text-nowrap">
                <i class="bi bi-play-circle me-1"></i>Mở ca ngay &rarr;
            </a>
        </div>
    </c:if>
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
    <c:if test="${not empty dateWarning}">
        <div class="alert alert-warning alert-dismissible fade show">
            <i class="bi bi-exclamation-triangle me-1"></i><c:out value="${dateWarning}"/>
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div>
            <h4 class="fw-bold text-espresso mb-0">Bảng Điều Phối Đơn Online</h4>
            <div class="small text-muted">Quy trình xử lý đơn đặt trước: Chờ xác nhận &rarr; Đang pha chế &rarr; Chờ lấy hàng &rarr; Hoàn tất</div>
        </div>
        <div class="d-flex flex-wrap gap-2">
            <a href="${baseFilterUrl}&status=ALL"
               class="btn btn-sm ${statusFilter eq 'ALL' ? 'btn-coffee' : 'btn-outline-coffee'}">Tất cả (${totalFilteredAllStatus})</a>
            <a href="${baseFilterUrl}&status=PENDING_CONFIRM"
               class="btn btn-sm ${statusFilter eq 'PENDING_CONFIRM' ? 'btn-warning fw-bold' : 'btn-outline-warning'}">
                Chờ xác nhận (${cntPending})
            </a>
            <a href="${baseFilterUrl}&status=PREPARING"
               class="btn btn-sm ${statusFilter eq 'PREPARING' ? 'btn-info fw-bold' : 'btn-outline-info'}">
                Đang pha chế (${cntPreparing})
            </a>
            <a href="${baseFilterUrl}&status=READY"
               class="btn btn-sm ${statusFilter eq 'READY' ? 'btn-primary fw-bold' : 'btn-outline-primary'}">
                Chờ lấy hàng (${cntReady})
            </a>
            <a href="${baseFilterUrl}&status=COMPLETED"
               class="btn btn-sm ${statusFilter eq 'COMPLETED' ? 'btn-success' : 'btn-outline-success'}">
                Hoàn tất (${cntCompleted})
            </a>
            <a href="${baseFilterUrl}&status=CANCELLED"
               class="btn btn-sm ${statusFilter eq 'CANCELLED' ? 'btn-danger' : 'btn-outline-danger'}">
                Đã hủy (${cntCancelled})
            </a>
        </div>
    </div>

    <c:set var="hasAdvOnlineFilter" value="${not empty fromDate or not empty toDate or not empty month or dayOfWeek gt 0 or dateField eq 'gio_hen_lay'}"/>
    <form id="onlineFilterForm" method="get" action="${ctx}/employee/pos/online-orders" class="card-poly bg-white p-3 mb-3">
        <input type="hidden" name="status" value="${statusFilter}">
        <div class="row g-2 align-items-center">
            <div class="col-12 col-md-5 col-xl-4">
                <input type="text" name="keyword" class="form-control form-control-sm"
                       value="<c:out value='${keyword}'/>" placeholder="Tìm nhanh mã đơn, mã nhận đồ, tên hoặc SĐT khách...">
            </div>
            <div class="col-12 col-md-7 col-xl-8 d-flex flex-wrap justify-content-between align-items-center gap-2">
                <div class="d-flex flex-wrap align-items-center gap-1">
                    <span class="small text-muted me-1">Nhanh:</span>
                    <button type="button" class="btn btn-outline-secondary btn-sm py-0 px-2" onclick="applyQuickDate('today')">Hôm nay</button>
                    <button type="button" class="btn btn-outline-secondary btn-sm py-0 px-2" onclick="applyQuickDate('7days')">7 ngày</button>
                    <button type="button" class="btn btn-outline-secondary btn-sm py-0 px-2" onclick="applyQuickDate('month')">Tháng này</button>
                    <span class="small text-muted ms-2 pc-num">
                        <strong>${onlineOrders.size()}</strong> / <strong>${totalItems}</strong> đơn (Trang ${currentPage}/${totalPages})
                    </span>
                </div>
                <div class="d-flex flex-wrap gap-2">
                    <button type="button" class="btn btn-sm btn-outline-secondary" data-bs-toggle="collapse" data-bs-target="#onlineAdvFilter"
                            aria-expanded="${hasAdvOnlineFilter ? 'true' : 'false'}">
                        <i class="bi bi-sliders me-1"></i>Lọc nâng cao
                    </button>
                    <a href="${ctx}/employee/pos/online-orders?status=${statusFilter}" class="btn btn-sm btn-outline-secondary">
                        <i class="bi bi-x-circle me-1"></i>Xóa lọc
                    </a>
                    <button type="submit" class="btn btn-sm btn-coffee fw-semibold px-3">
                        <i class="bi bi-funnel me-1"></i>Lọc đơn
                    </button>
                </div>
            </div>
        </div>
        <div class="collapse ${hasAdvOnlineFilter ? 'show' : ''}" id="onlineAdvFilter">
            <div class="row g-2 align-items-end mt-2 pt-2 border-top">
                <div class="col-6 col-md-4 col-xl-2">
                    <label class="form-label small fw-semibold mb-1">Lọc theo mốc</label>
                    <select name="dateField" class="form-select form-select-sm">
                        <option value="ngay_tao" ${dateField eq 'ngay_tao' ? 'selected' : ''}>Ngày đặt đơn</option>
                        <option value="gio_hen_lay" ${dateField eq 'gio_hen_lay' ? 'selected' : ''}>Giờ hẹn lấy</option>
                    </select>
                </div>
                <div class="col-6 col-md-4 col-xl-3">
                    <label class="form-label small fw-semibold mb-1">Từ ngày</label>
                    <input type="date" name="fromDate" id="filterFromDate" class="form-control form-control-sm"
                           value="<c:out value='${fromDate}'/>" min="2020-01-01" max="${todayStr}" onchange="clearMonthFilter(); syncOnlineDateRange('from');">
                </div>
                <div class="col-6 col-md-4 col-xl-3">
                    <label class="form-label small fw-semibold mb-1">Đến ngày</label>
                    <input type="date" name="toDate" id="filterToDate" class="form-control form-control-sm"
                           value="<c:out value='${toDate}'/>" min="2020-01-01" max="${todayStr}" onchange="clearMonthFilter(); syncOnlineDateRange('to');">
                </div>
                <div class="col-6 col-md-4 col-xl-2">
                    <label class="form-label small fw-semibold mb-1">Theo tháng</label>
                    <input type="month" name="month" id="filterMonth" class="form-control form-control-sm"
                           value="<c:out value='${month}'/>" min="2020-01" max="${currentMonthStr}" onchange="clearDateRangeFilter(); syncOnlineDateRange(null);">
                </div>
                <div class="col-12 col-md-4 col-xl-2">
                    <label class="form-label small fw-semibold mb-1">Thứ trong tuần</label>
                    <select name="dayOfWeek" class="form-select form-select-sm">
                        <option value="0" ${dayOfWeek eq 0 ? 'selected' : ''}>Tất cả</option>
                        <option value="2" ${dayOfWeek eq 2 ? 'selected' : ''}>Thứ 2</option>
                        <option value="3" ${dayOfWeek eq 3 ? 'selected' : ''}>Thứ 3</option>
                        <option value="4" ${dayOfWeek eq 4 ? 'selected' : ''}>Thứ 4</option>
                        <option value="5" ${dayOfWeek eq 5 ? 'selected' : ''}>Thứ 5</option>
                        <option value="6" ${dayOfWeek eq 6 ? 'selected' : ''}>Thứ 6</option>
                        <option value="7" ${dayOfWeek eq 7 ? 'selected' : ''}>Thứ 7</option>
                        <option value="1" ${dayOfWeek eq 1 ? 'selected' : ''}>Chủ nhật</option>
                    </select>
                </div>
            </div>
        </div>
    </form>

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
                                    Đặt: <strong><fmt:formatDate value="${o.ngayTao}" pattern="E, HH:mm dd/MM/yyyy"/></strong><br>
                                    Hẹn lấy: <strong><fmt:formatDate value="${o.gioHenLay}" pattern="HH:mm dd/MM/yyyy"/></strong> •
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
                                <c:choose>
                                    <c:when test="${o.trangThaiDon eq 'PENDING_CONFIRM'}">Chờ xác nhận</c:when>
                                    <c:when test="${o.trangThaiDon eq 'PREPARING'}">Đang pha chế</c:when>
                                    <c:when test="${o.trangThaiDon eq 'READY'}">Chờ lấy hàng</c:when>
                                    <c:when test="${o.trangThaiDon eq 'COMPLETED'}">Hoàn tất</c:when>
                                    <c:when test="${o.trangThaiDon eq 'CANCELLED'}">Đã hủy</c:when>
                                    <c:otherwise><c:out value="${o.trangThaiDon}"/></c:otherwise>
                                </c:choose>
                            </span>
                        </div>

                        <div class="p-2 rounded-3 bg-cream small mb-2 d-flex flex-wrap justify-content-between align-items-center gap-2">
                            <span class="min-w-0">
                                <i class="bi bi-person"></i>
                                <strong><c:out value="${not empty cust ? cust.hoTen : 'Khách Online'}"/></strong>
                                <c:if test="${not empty cust}"> <span class="text-muted pc-num">(${cust.soDienThoai})</span></c:if>
                            </span>
                            <c:set var="isOnlineRefundPending" value="${o.trangThaiDon eq 'CANCELLED' and o.trangThaiTt eq 'PAID' and o.tongThanhToan gt 0}"/>
                            <span class="badge align-self-center flex-shrink-0 ${isOnlineRefundPending ? 'text-bg-warning' : (o.trangThaiTt eq 'PAID' ? 'text-bg-success' : (o.trangThaiTt eq 'REFUNDED' ? 'text-bg-info' : 'text-bg-warning'))}">
                                ${o.phuongThucTt eq 'QR_TRANSFER' ? 'VietQR' : (o.phuongThucTt eq 'CASH' ? 'Tiền mặt' : o.phuongThucTt)} •
                                <c:choose>
                                    <c:when test="${isOnlineRefundPending}">Chờ hoàn tiền</c:when>
                                    <c:when test="${o.trangThaiTt eq 'PAID'}">Đã thanh toán</c:when>
                                    <c:when test="${o.trangThaiTt eq 'REFUNDED'}">Đã hoàn tiền</c:when>
                                    <c:otherwise>Chưa thanh toán</c:otherwise>
                                </c:choose>
                            </span>
                        </div>

                        <div class="border-top border-bottom py-2 my-2" style="max-height:150px;overflow-y:auto;">
                            <c:forEach items="${lines}" var="ct">
                                <c:set var="kc" value="${sizeDetailMap[ct.idKichCoSp]}"/>
                                <c:set var="tpList" value="${ctToppingMap[ct.idCtDonHang]}"/>
                                <c:set var="allowSugarIce" value="${drinkAllowSugarIceMap[kc.idSanPham]}"/>
                                <div class="d-flex justify-content-between small mb-1">
                                    <div>
                                        <strong>x${ct.soLuong}</strong> <c:out value="${drinkNameMap[kc.idSanPham]}"/> (${kc.tenKichCo})
                                        <c:set var="showSugarIceLine" value="${allowSugarIce and not empty ct.mucDuong and ct.mucDuong ne 'Không áp dụng'}"/>
                                        <c:if test="${showSugarIceLine or not empty tpList}">
                                            <div class="text-muted" style="font-size:0.74rem;">
                                                <c:if test="${showSugarIceLine}">
                                                    Đường ${ct.mucDuong} • Đá ${ct.mucDa}
                                                </c:if>
                                                <c:if test="${not empty tpList}">
                                                    <c:if test="${showSugarIceLine}"> • </c:if>+<c:forEach items="${tpList}" var="tp" varStatus="st"><c:out value="${toppingNameMap[tp.idTopping]}"/><c:if test="${!st.last}">, </c:if></c:forEach>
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
                            <c:set var="cleanReason" value="${fn:replace(o.lyDoHuy, 'NO_SHOW: ', '')}"/>
                            <div class="alert alert-danger py-1 px-2 small mb-2">
                                <strong>Lý do:</strong> <c:out value="${cleanReason}"/>
                                <c:if test="${not empty o.ghiChuHoanTien}">
                                    <c:set var="cleanRefund" value="${fn:replace(fn:replace(o.ghiChuHoanTien, 'REFUND_PENDING: ', 'Chờ hoàn tiền: '), 'NO_SHOW', 'Khách không đến')}"/>
                                    <div class="text-dark"><strong>Hoàn tiền:</strong> <c:out value="${cleanRefund}"/></div>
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
                                <button type="submit" class="btn btn-sm btn-coffee w-100 fw-bold" ${empty openShift ? 'disabled' : ''}>
                                    <i class="bi bi-check-lg"></i> Nhận &amp; Pha chế
                                </button>
                            </form>
                            <button type="button" class="btn btn-sm btn-outline-danger" ${empty openShift ? 'disabled' : ''}
                                    onclick="openOnlineCancel(${o.idDonHang}, '${o.maDonHang}')">Hủy đơn</button>
                        </c:if>

                        <c:if test="${o.trangThaiDon eq 'PREPARING'}">
                            <form action="${ctx}/employee/pos/mark-ready" method="post" class="flex-grow-1">
                                <input type="hidden" name="billId" value="${o.idDonHang}">
                                <button type="submit" class="btn btn-sm btn-primary w-100 fw-bold" ${empty openShift ? 'disabled' : ''}>
                                    <i class="bi bi-cup-straw"></i> Đã pha xong (Chờ lấy)
                                </button>
                            </form>
                            <button type="button" class="btn btn-sm btn-outline-danger" ${empty openShift ? 'disabled' : ''}
                                    onclick="openOnlineCancel(${o.idDonHang}, '${o.maDonHang}')">Hủy</button>
                        </c:if>

                        <c:if test="${o.trangThaiDon eq 'READY'}">
                            <form action="${ctx}/employee/pos/complete-online" method="post" class="flex-grow-1 d-flex gap-1 align-items-center">
                                <input type="hidden" name="billId" value="${o.idDonHang}">
                                <div class="input-group input-group-sm" style="max-width:136px;">
                                    <span class="input-group-text font-monospace fw-bold px-2">PC-</span>
                                    <input type="text" name="maNhanDo" class="form-control font-monospace text-uppercase"
                                           placeholder="004" maxlength="10" required ${empty openShift ? 'disabled' : ''}>
                                </div>
                                <button type="submit" class="btn btn-sm btn-success flex-grow-1 fw-bold text-nowrap" ${empty openShift ? 'disabled' : ''}>
                                    <i class="bi bi-bag-check-fill"></i> Giao hàng
                                </button>
                            </form>
                            <form action="${ctx}/employee/pos/no-show" method="post"
                                  onsubmit="return confirm('Xác nhận khách KHÔNG ĐẾN LẤY cho đơn ${o.maDonHang}?');">
                                <input type="hidden" name="billId" value="${o.idDonHang}">
                                <button type="submit" class="btn btn-sm btn-outline-danger text-nowrap" ${empty openShift ? 'disabled' : ''}>Khách không đến</button>
                            </form>
                            <button type="button" class="btn btn-sm btn-outline-coffee text-nowrap"
                                    onclick="openOnlineReceipt(${o.idDonHang}, false)">
                                <i class="bi bi-printer"></i> In hóa đơn
                            </button>
                        </c:if>

                        <c:if test="${o.trangThaiDon eq 'COMPLETED'}">
                            <button type="button" class="btn btn-sm btn-outline-coffee w-100 fw-semibold"
                                    onclick="openOnlineReceipt(${o.idDonHang}, true)">
                                <i class="bi bi-printer me-1"></i> In lại hóa đơn 80mm
                            </button>
                        </c:if>
                    </div>
                </div>
                <c:if test="${o.trangThaiDon eq 'READY' or o.trangThaiDon eq 'COMPLETED'}">
                    <c:set var="maskedCustPhone" value="${customerMaskedPhoneMap[o.idKhachHang]}"/>
                    <div class="d-none" id="onlineReceiptTpl_${o.idDonHang}">
                        <div class="text-center fw-bold fs-6">POLYCOFFEE ARTISAN</div>
                        <div class="text-center">120 Nguyễn Văn Linh, Q.7, TP.HCM</div>
                        <div class="text-center">Hotline: 1900 8868</div>
                        <c:if test="${o.trangThaiDon eq 'COMPLETED'}">
                            <div class="text-center fw-bold mt-1" style="font-size:11px;">[BẢN IN LẠI HÓA ĐƠN]</div>
                        </c:if>
                        <div class="thermal-divider"></div>
                        <div>Mã Bill: <strong><c:out value="${o.maDonHang}"/></strong></div>
                        <div>Kênh: WEB (Nhận tại quầy)</div>
                        <c:if test="${not empty o.maNhanDo}">
                            <div>Mã nhận đồ: <strong><c:out value="${o.maNhanDo}"/></strong></div>
                        </c:if>
                        <div>Ngày: <fmt:formatDate value="${o.ngayTao}" pattern="dd/MM/yyyy HH:mm"/></div>
                        <c:if test="${not empty cust}">
                            <div>Khách hàng: <c:out value="${cust.hoTen}"/> (${empty maskedCustPhone ? '***' : maskedCustPhone})</div>
                            <div>Hạng: <strong><c:out value="${cust.hangThanhVien}"/></strong> • Điểm khả dụng: ${cust.diemKhaDung}đ</div>
                        </c:if>
                        <div class="thermal-divider"></div>
                        <table class="w-100" style="font-size:11px;">
                            <thead>
                            <tr><th>Món</th><th class="text-center">SL</th><th class="text-end">T.Tiền</th></tr>
                            </thead>
                            <tbody>
                            <c:forEach items="${lines}" var="ct">
                                <c:set var="kc" value="${sizeDetailMap[ct.idKichCoSp]}"/>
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
                        <div class="d-flex justify-content-between"><span>Tổng tiền món:</span><span><fmt:formatNumber value="${o.tongTienMon}" type="number"/>đ</span></div>
                        <c:if test="${o.tienGiamVoucher > 0}">
                            <div class="d-flex justify-content-between"><span>Giảm Voucher:</span><span>-<fmt:formatNumber value="${o.tienGiamVoucher}" type="number"/>đ</span></div>
                        </c:if>
                        <c:if test="${o.tienGiamDiem > 0}">
                            <div class="d-flex justify-content-between"><span>Đổi ${o.diemSuDung} điểm:</span><span>-<fmt:formatNumber value="${o.tienGiamDiem}" type="number"/>đ</span></div>
                        </c:if>
                        <div class="d-flex justify-content-between fw-bold fs-6 mt-1">
                            <span>THANH TOÁN (${o.phuongThucTt}):</span>
                            <span><fmt:formatNumber value="${o.tongThanhToan}" type="number"/>đ</span>
                        </div>
                        <c:if test="${not empty cust and not cust.daKichHoat and not empty cust.maPinKichHoat}">
                            <div class="thermal-pin-box">
                                <div style="font-size:10px;">KÍCH HOẠT TÀI KHOẢN THÀNH VIÊN</div>
                                <div style="font-size:16px;font-weight:bold;letter-spacing:3px;"><c:out value="${cust.maPinKichHoat}"/></div>
                                <div style="font-size:10px;">Dùng SĐT + PIN + OTP Gmail tại /khach-hang/kich-hoat-tai-khoan</div>
                            </div>
                        </c:if>
                        <div class="thermal-divider"></div>
                        <div class="text-center">Cảm ơn Quý khách — Hẹn gặp lại!</div>
                    </div>
                </c:if>
            </div>
        </c:forEach>
        <c:if test="${empty onlineOrders}">
            <div class="col-12">
                <div class="card-poly p-5 text-center text-muted">
                    Không có đơn hàng Online nào phù hợp điều kiện lọc đang chọn.
                </div>
            </div>
        </c:if>
    </div>

    <c:if test="${totalPages gt 1}">
        <nav class="mt-4 d-flex justify-content-center" aria-label="Phân trang đơn online">
            <ul class="pagination pagination-sm mb-0">
                <li class="page-item ${currentPage le 1 ? 'disabled' : ''}">
                    <a class="page-link" href="${baseFilterUrl}&status=${statusFilter}&page=${currentPage - 1}">&laquo; Trước</a>
                </li>
                <c:forEach begin="1" end="${totalPages}" var="p">
                    <li class="page-item ${p eq currentPage ? 'active' : ''}">
                        <a class="page-link" href="${baseFilterUrl}&status=${statusFilter}&page=${p}">${p}</a>
                    </li>
                </c:forEach>
                <li class="page-item ${currentPage ge totalPages ? 'disabled' : ''}">
                    <a class="page-link" href="${baseFilterUrl}&status=${statusFilter}&page=${currentPage + 1}">Sau &raquo;</a>
                </li>
            </ul>
        </nav>
    </c:if>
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

<!-- Modal In Hóa Đơn Nhiệt 80mm cho Đơn Online -->
<c:if test="${not empty sessionScope.lastReceiptBill and param.msg eq 'completed'}">
    <c:set var="lrb" value="${sessionScope.lastReceiptBill}"/>
    <c:set var="lrc" value="${sessionScope.lastReceiptCustomer}"/>
    <div class="d-none" id="onlineLastCompletedTpl">
        <div class="text-center fw-bold fs-6">POLYCOFFEE ARTISAN</div>
        <div class="text-center">120 Nguyễn Văn Linh, Q.7, TP.HCM</div>
        <div class="text-center">Hotline: 1900 8868</div>
        <div class="thermal-divider"></div>
        <div>Mã Bill: <strong><c:out value="${lrb.maDonHang}"/></strong></div>
        <div>Kênh: WEB (Nhận tại quầy)</div>
        <c:if test="${not empty lrb.maNhanDo}">
            <div>Mã nhận đồ: <strong><c:out value="${lrb.maNhanDo}"/></strong></div>
        </c:if>
        <div>Ngày: <fmt:formatDate value="${lrb.ngayTao}" pattern="dd/MM/yyyy HH:mm"/></div>
        <c:if test="${not empty lrc}">
            <c:set var="lrMasked" value="${not empty sessionScope.lastReceiptCustomerMaskedPhone ? sessionScope.lastReceiptCustomerMaskedPhone : '***'}"/>
            <div>Khách hàng: <c:out value="${lrc.hoTen}"/> (<c:out value="${lrMasked}"/>)</div>
            <div>Hạng: <strong><c:out value="${lrc.hangThanhVien}"/></strong> • Điểm khả dụng: ${lrc.diemKhaDung}đ</div>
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
        <div class="d-flex justify-content-between"><span>Tổng tiền món:</span><span><fmt:formatNumber value="${lrb.tongTienMon}" type="number"/>đ</span></div>
        <c:if test="${lrb.tienGiamVoucher > 0}">
            <div class="d-flex justify-content-between"><span>Giảm Voucher:</span><span>-<fmt:formatNumber value="${lrb.tienGiamVoucher}" type="number"/>đ</span></div>
        </c:if>
        <c:if test="${lrb.tienGiamDiem > 0}">
            <div class="d-flex justify-content-between"><span>Đổi ${lrb.diemSuDung} điểm:</span><span>-<fmt:formatNumber value="${lrb.tienGiamDiem}" type="number"/>đ</span></div>
        </c:if>
        <div class="d-flex justify-content-between fw-bold fs-6 mt-1">
            <span>THANH TOÁN (${lrb.phuongThucTt}):</span>
            <span><fmt:formatNumber value="${lrb.tongThanhToan}" type="number"/>đ</span>
        </div>
        <c:if test="${not empty lrc and not lrc.daKichHoat and not empty lrc.maPinKichHoat}">
            <div class="thermal-pin-box">
                <div style="font-size:10px;">KÍCH HOẠT TÀI KHOẢN THÀNH VIÊN</div>
                <div style="font-size:16px;font-weight:bold;letter-spacing:3px;"><c:out value="${lrc.maPinKichHoat}"/></div>
                <div style="font-size:10px;">Dùng SĐT + PIN + OTP Gmail tại /khach-hang/kich-hoat-tai-khoan</div>
            </div>
        </c:if>
        <div class="thermal-divider"></div>
        <div class="text-center">Cảm ơn Quý khách — Hẹn gặp lại!</div>
    </div>
</c:if>

<div class="modal fade" id="onlineThermalReceiptModal" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow-lg rounded-4">
            <div class="modal-header bg-cream">
                <h6 class="modal-title fw-bold text-success" id="onlineReceiptModalTitle"><i class="bi bi-printer-fill me-1"></i>Hóa đơn đơn Online 80mm</h6>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body bg-light">
                <div class="thermal-bill" id="thermalBillPrintArea"></div>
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

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="${ctx}/assets/js/polycoffee.js?v=202618"></script>
<script>
function openOnlineReceipt(orderId, isReprint) {
    const tpl = document.getElementById('onlineReceiptTpl_' + orderId);
    const area = document.getElementById('thermalBillPrintArea');
    const title = document.getElementById('onlineReceiptModalTitle');
    if (!tpl || !area) return;
    area.innerHTML = tpl.innerHTML;
    if (title) {
        title.innerHTML = isReprint
            ? '<i class="bi bi-printer-fill me-1"></i>In lại hóa đơn 80mm'
            : '<i class="bi bi-printer-fill me-1"></i>Hóa đơn đơn Online 80mm';
    }
    bootstrap.Modal.getOrCreateInstance(document.getElementById('onlineThermalReceiptModal')).show();
}

<c:if test="${not empty sessionScope.lastReceiptBill and param.msg eq 'completed'}">
window.addEventListener('DOMContentLoaded', function () {
    const tpl = document.getElementById('onlineLastCompletedTpl');
    const area = document.getElementById('thermalBillPrintArea');
    const title = document.getElementById('onlineReceiptModalTitle');
    const modalEl = document.getElementById('onlineThermalReceiptModal');
    if (tpl && area && modalEl) {
        area.innerHTML = tpl.innerHTML;
        if (title) {
            title.innerHTML = '<i class="bi bi-printer-fill me-1"></i>Giao hàng thành công — Hóa đơn 80mm';
        }
        if ('${param.autoPrint}' === '1') {
            modalEl.addEventListener('shown.bs.modal', function () {
                setTimeout(function () { window.print(); }, 350);
            }, { once: true });
        }
        bootstrap.Modal.getOrCreateInstance(modalEl).show();
    }
});
</c:if>

function openOnlineCancel(id, code) {
    document.getElementById('cancelOnlineId').value = id;
    document.getElementById('cancelOnlineCode').textContent = code;
    new bootstrap.Modal(document.getElementById('onlineCancelModal')).show();
}

function clearMonthFilter() {
    const m = document.getElementById('filterMonth');
    if (m) m.value = '';
}

function clearDateRangeFilter() {
    const f = document.getElementById('filterFromDate');
    const t = document.getElementById('filterToDate');
    if (f) f.value = '';
    if (t) t.value = '';
}

function syncOnlineDateRange(side) {
    const f = document.getElementById('filterFromDate');
    const t = document.getElementById('filterToDate');
    if (!f || !t) return;
    const minBase = '2020-01-01';
    const maxBase = '${todayStr}';
    t.min = f.value && f.value > minBase ? f.value : minBase;
    f.max = t.value && t.value < maxBase ? t.value : maxBase;
    if (f.value && t.value && f.value > t.value) {
        if (side === 'from') { t.value = f.value; f.max = t.value; }
        else { f.value = t.value; t.min = f.value; }
    }
}
syncOnlineDateRange(null);

function fmtLocalDate(d) {
    const y = d.getFullYear();
    const m = String(d.getMonth() + 1).padStart(2, '0');
    const day = String(d.getDate()).padStart(2, '0');
    return y + '-' + m + '-' + day;
}

function applyQuickDate(preset) {
    const now = new Date();
    const f = document.getElementById('filterFromDate');
    const t = document.getElementById('filterToDate');
    const m = document.getElementById('filterMonth');
    if (preset === 'today') {
        const s = fmtLocalDate(now);
        if (f) f.value = s;
        if (t) t.value = s;
        if (m) m.value = '';
    } else if (preset === '7days') {
        const start = new Date(now);
        start.setDate(start.getDate() - 6);
        if (f) f.value = fmtLocalDate(start);
        if (t) t.value = fmtLocalDate(now);
        if (m) m.value = '';
    } else if (preset === 'month') {
        if (f) f.value = '';
        if (t) t.value = '';
        if (m) m.value = now.getFullYear() + '-' + String(now.getMonth() + 1).padStart(2, '0');
    }
    document.getElementById('onlineFilterForm').submit();
}

PolyCoffee.connectOrderSocket('${ctx}', function (ev) {
    if (ev && ev.event === 'ACCOUNT_LOCKED' && String(ev.maDonHang) === '${sessionScope.user.idNhanVien}') {
        window.location.href = '${ctx}/dang-nhap?msg=account_locked';
        return;
    }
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
