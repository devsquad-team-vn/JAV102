<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="vi_VN"/>
<%-- @author Kiệt (Nhóm PolyCoffee - JAV102) --%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="icon" type="image/svg+xml" href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 32 32'%3E%3Crect width='32' height='32' rx='8' fill='%23092620'/%3E%3Ctext x='16' y='22' font-size='18' text-anchor='middle'%3E☕%3C/text%3E%3C/svg%3E">
    <title>POS Bán hàng Tại Quầy — PolyCoffee</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700;800&family=JetBrains+Mono:wght@500;600&family=Playfair+Display:wght@600;700;800&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="${ctx}/assets/css/global.css?v=202619" rel="stylesheet">
    <link href="${ctx}/assets/css/pos.css?v=202621" rel="stylesheet">
</head>
<c:set var="posTotalCups" value="0"/>
<c:forEach items="${billDetails}" var="ctItem">
    <c:set var="posTotalCups" value="${posTotalCups + ctItem.soLuong}"/>
</c:forEach>
<body class="pos-body pos-mobile-view-menu">

<!-- POS TOPBAR 62px -->
<header class="pos-topbar">
    <div class="d-flex align-items-center gap-2 gap-sm-3">
        <a href="${ctx}/employee/pos" class="text-white text-decoration-none d-flex align-items-center gap-2 fw-bold fs-5">
            <span class="rounded-3 d-inline-flex align-items-center justify-content-center"
                  style="width:34px;height:34px;background:var(--pc-caramel);color:#fff;">
                <i class="bi bi-cup-hot-fill"></i>
            </span>
            <span class="font-display d-none d-sm-inline">PolyCoffee POS</span>
        </a>
        <div class="pos-mode-switch">
            <a href="${ctx}/employee/pos" class="pos-mode-btn active">TẠI QUẦY</a>
            <a href="${ctx}/employee/pos/online-orders" class="pos-mode-btn">
                ĐƠN ONLINE
                <c:if test="${onlineBadgeCount > 0}">
                    <span class="badge text-bg-danger ms-1 pc-num">${onlineBadgeCount}</span>
                </c:if>
            </a>
        </div>
        <span class="badge bg-dark border border-secondary d-none d-xl-inline-flex align-items-center gap-2 px-2.5 py-1.5" id="wsBadge">
            <span class="rounded-circle bg-secondary d-inline-block" id="wsDot" style="width:8px;height:8px;"></span>
            <span id="wsLabel">WebSocket</span>
        </span>
    </div>

    <div class="d-flex align-items-center gap-1 gap-sm-2 flex-shrink-0">
        <c:choose>
            <c:when test="${not empty openShift and openShiftOverdue}">
                <a href="${ctx}/employee/shift" class="btn btn-sm btn-warning text-dark fw-bold rounded-pill px-2 px-lg-3 d-inline-flex align-items-center gap-1.5 text-nowrap"
                   title="Ca làm việc này mở từ ngày hôm trước chưa chốt">
                    <i class="bi bi-exclamation-triangle-fill"></i>
                    <span>Ca: <c:out value="${openShift.maCaLam}"/> (Qua ngày!)</span>
                </a>
            </c:when>
            <c:when test="${not empty openShift}">
                <a href="${ctx}/employee/shift" class="pos-shift-pill d-none d-lg-inline-flex align-items-center gap-1.5 text-nowrap">
                    <i class="bi bi-clock-history"></i>
                    <span>Ca: <c:out value="${openShift.maCaLam}"/></span>
                </a>
            </c:when>
            <c:otherwise>
                <a href="${ctx}/employee/shift?returnTo=pos" class="btn btn-sm btn-danger rounded-pill px-2 px-sm-3 text-nowrap">
                    <i class="bi bi-exclamation-triangle"></i><span class="d-none d-lg-inline ms-1">Chưa mở ca!</span>
                </a>
            </c:otherwise>
        </c:choose>
        <button type="button" class="btn btn-sm btn-outline-light rounded-pill px-2 px-lg-3 d-inline-flex align-items-center gap-1.5 text-nowrap" data-bs-toggle="modal" data-bs-target="#stockToggleModal" title="Báo hết món">
            <i class="bi bi-slash-circle text-warning"></i><span class="d-none d-lg-inline">Báo hết món</span>
        </button>
        <button type="button" class="btn btn-sm btn-outline-light rounded-pill px-3 d-none d-lg-inline-flex align-items-center gap-1.5 text-nowrap" data-bs-toggle="modal" data-bs-target="#shortcutModal" title="Phím tắt (F1)">
            <i class="bi bi-keyboard"></i><span>F1</span>
        </button>
        <span class="small fw-semibold px-2 d-none d-xl-inline font-monospace pc-num opacity-75" id="posClock"></span>
        <div class="dropdown">
            <button class="btn btn-sm btn-light fw-semibold rounded-pill px-2 px-lg-3 dropdown-toggle text-nowrap" data-bs-toggle="dropdown">
                <i class="bi bi-person-circle text-coffee"></i><span class="d-none d-lg-inline ms-1"><c:out value="${sessionScope.user.hoTen}"/></span>
            </button>
            <ul class="dropdown-menu dropdown-menu-end shadow border-0 rounded-4 mt-2">
                <li><a class="dropdown-item py-2" href="${ctx}/employee/my-bills"><i class="bi bi-receipt me-2"></i>Đơn hàng của tôi</a></li>
                <li><a class="dropdown-item py-2" href="${ctx}/employee/shift"><i class="bi bi-clock-history me-2"></i>Ca làm việc</a></li>
                <c:if test="${sessionScope.user.vaiTro eq 'ADMIN'}">
                    <li><a class="dropdown-item py-2" href="${ctx}/manager/statistics"><i class="bi bi-speedometer2 me-2"></i>Quản trị Backoffice</a></li>
                </c:if>
                <li><hr class="dropdown-divider"></li>
                <li><a class="dropdown-item py-2 text-danger" href="${ctx}/dang-xuat"><i class="bi bi-box-arrow-right me-2"></i>Đăng xuất</a></li>
            </ul>
        </div>
    </div>
</header>

<!-- MOBILE 2-TAB SWITCHER (< 1100px) -->
<div class="pos-mobile-tabs" role="tablist" aria-label="Chuyển màn hình POS">
    <button type="button" class="pos-mobile-tab-btn active" id="posMobTabMenu" onclick="setPosMobileView('menu')">
        <i class="bi bi-grid-fill"></i>
        <span>Thực đơn</span>
    </button>
    <button type="button" class="pos-mobile-tab-btn" id="posMobTabOrder" onclick="setPosMobileView('order')">
        <i class="bi bi-receipt-cutoff"></i>
        <span>Đơn hàng</span>
        <span class="badge rounded-pill text-bg-warning pc-num" id="posMobCupCount">0 ly</span>
    </button>
</div>

<div class="pos-workspace">
    <!-- COLUMN 1: DANH MỤC ĐỒ UỐNG -->
    <aside class="pos-categories">
        <div class="small fw-bold text-uppercase text-muted px-2 mb-1 pos-cat-heading" style="letter-spacing:0.06em;">Danh mục</div>
        <a href="${ctx}/employee/pos${currentBill != null ? '?billId='.concat(currentBill.idDonHang) : ''}"
           class="pos-cat-btn ${categoryId == 0 ? 'active' : ''}">
            <span><i class="bi bi-grid me-1"></i>Tất cả</span>
        </a>
        <c:forEach items="${categories}" var="cat">
            <a href="${ctx}/employee/pos?categoryId=${cat.idDanhMuc}${currentBill != null ? '&billId='.concat(currentBill.idDonHang) : ''}"
               class="pos-cat-btn ${categoryId == cat.idDanhMuc ? 'active' : ''}">
                <span><c:out value="${cat.tenDanhMuc}"/></span>
                <i class="bi bi-chevron-right small opacity-50 pos-cat-arrow"></i>
            </a>
        </c:forEach>

        <c:if test="${not empty pendingWebBills}">
            <div class="mt-auto pt-3 border-top pos-cat-web-alert">
                <div class="alert alert-warning p-2.5 mb-0 small rounded-4 position-relative">
                    <div class="fw-bold"><i class="bi bi-bell-fill me-1"></i>${pendingWebBills.size()} đơn Web mới</div>
                    <a href="${ctx}/employee/pos/online-orders?status=PENDING_CONFIRM" class="stretched-link text-decoration-none fw-semibold text-espresso">
                        Nhận đơn ngay &rarr;
                    </a>
                </div>
            </div>
        </c:if>
    </aside>

    <!-- COLUMN 2: TÌM KIẾM + LỌC NHANH + LƯỚI MÓN CẢM ỨNG 3 CỘT -->
    <section class="pos-menu-panel">
        <c:if test="${not empty pendingWebBills}">
            <div class="pos-mobile-web-alert">
                <span class="fw-bold"><i class="bi bi-bell-fill me-1 text-warning"></i>${pendingWebBills.size()} đơn Web mới chờ nhận</span>
                <a href="${ctx}/employee/pos/online-orders?status=PENDING_CONFIRM" class="btn btn-sm btn-caramel rounded-pill px-3 py-1 fw-bold text-nowrap">
                    Nhận đơn &rarr;
                </a>
            </div>
        </c:if>
        <div class="d-flex flex-wrap gap-2 align-items-center mb-3">
            <div class="input-group flex-grow-1" style="min-width:240px;">
                <span class="input-group-text bg-white border-end-0 rounded-start-4"><i class="bi bi-search text-coffee"></i></span>
                <input type="text" id="posSearchInput" class="form-control border-start-0 rounded-end-4"
                       placeholder="Tìm nhanh tên món (nhấn phím /)..." value="<c:out value='${keyword}'/>"
                       oninput="filterPosCatalog()">
                <c:if test="${not empty keyword}">
                    <a href="${ctx}/employee/pos${currentBill != null ? '?billId='.concat(currentBill.idDonHang) : ''}" class="btn btn-outline-secondary ms-1">Xóa</a>
                </c:if>
            </div>

            <!-- Tag Filter Tabs (inspired by hetcuu ban_hang.jsp) -->
            <div class="pos-badge-filter" role="group" aria-label="Lọc nhanh">
                <button type="button" class="pos-badge-tab active" data-tag="all" onclick="setPosTagFilter('all', this)">Tất cả</button>
                <button type="button" class="pos-badge-tab" data-tag="hot" onclick="setPosTagFilter('hot', this)"><i class="bi bi-fire text-danger me-1"></i>Bán chạy</button>
                <button type="button" class="pos-badge-tab" data-tag="new" onclick="setPosTagFilter('new', this)"><i class="bi bi-stars text-success me-1"></i>Mới</button>
            </div>
        </div>

        <c:if test="${empty openShift}">
            <div class="alert alert-danger py-2 px-3 small mb-2 d-flex flex-wrap justify-content-between align-items-center gap-2">
                <span><i class="bi bi-lock-fill me-1"></i><strong>Chưa mở ca làm việc:</strong> Bạn cần mở ca để kiểm két đầu ngày trước khi thêm món hoặc thanh toán POS.</span>
                <a href="${ctx}/employee/shift?returnTo=pos" class="btn btn-sm btn-danger fw-bold rounded-pill px-3 text-nowrap">
                    <i class="bi bi-play-circle me-1"></i>Mở ca ngay &rarr;
                </a>
            </div>
        </c:if>
        <c:if test="${param.error eq '403'}">
            <div class="alert alert-danger py-2 px-3 small mb-2">
                <i class="bi bi-shield-exclamation me-1"></i>Bạn không có quyền Quản lý (403) để truy cập chức năng vừa rồi!
            </div>
        </c:if>
        <c:if test="${not empty param.msg}">
            <div class="mb-2 d-flex flex-wrap gap-2">
                <c:choose>
                    <c:when test="${param.msg eq 'paid'}"><span class="badge text-bg-success py-2 px-3">Đã thanh toán bill ${param.paidBill}</span></c:when>
                    <c:when test="${param.msg eq 'shift_opened'}"><span class="badge text-bg-success py-2 px-3">Đã mở ca làm việc thành công — Sẵn sàng bán hàng!</span></c:when>
                    <c:when test="${param.msg eq 'no_shift'}"><span class="badge text-bg-danger py-2 px-3">Bạn chưa mở ca làm việc! Vui lòng mở ca trước khi thao tác POS.</span></c:when>
                    <c:when test="${param.msg eq 'qr_not_paid'}"><span class="badge text-bg-danger py-2 px-3">SePay chưa nhận được chuyển khoản QR!</span></c:when>
                    <c:when test="${param.msg eq 'stock_ok'}"><span class="badge text-bg-info py-2 px-3">Đã cập nhật trạng thái món</span></c:when>
                    <c:when test="${param.msg eq 'cleared'}"><span class="badge text-bg-info py-2 px-3">Đã xóa tất cả món trong đơn</span></c:when>
                    <c:when test="${param.msg eq 'info_ok'}"><span class="badge text-bg-info py-2 px-3">Đã cập nhật bàn / phục vụ</span></c:when>
                    <c:when test="${param.msg eq 'verified_ok'}"><span class="badge text-bg-success py-2 px-3">Đã xác thực khách hàng</span></c:when>
                    <c:when test="${param.msg eq 'verify_failed'}"><span class="badge text-bg-danger py-2 px-3">Sai mã PIN / 4 số cuối SĐT</span></c:when>
                    <c:when test="${param.msg eq 'verify_required'}"><span class="badge text-bg-warning py-2 px-3">Cần xác thực PIN/SĐT trước khi đổi điểm</span></c:when>
                    <c:when test="${param.msg eq 'voucher_ok'}"><span class="badge text-bg-success py-2 px-3">Đã áp mã giảm giá</span></c:when>
                    <c:when test="${param.msg eq 'voucher_invalid'}"><span class="badge text-bg-danger py-2 px-3">Mã khuyến mãi không hợp lệ</span></c:when>
                    <c:when test="${param.msg eq 'voucher_expired'}"><span class="badge text-bg-danger py-2 px-3">Voucher đã hết hạn áp dụng</span></c:when>
                    <c:when test="${param.msg eq 'voucher_quota'}"><span class="badge text-bg-danger py-2 px-3">Voucher đã hết lượt phát hành</span></c:when>
                    <c:when test="${param.msg eq 'voucher_scope'}"><span class="badge text-bg-warning py-2 px-3">Voucher chỉ áp dụng kênh Online (WEB)</span></c:when>
                    <c:when test="${param.msg eq 'voucher_tier'}"><span class="badge text-bg-warning py-2 px-3">Khách chưa đạt hạng thành viên tối thiểu</span></c:when>
                    <c:when test="${param.msg eq 'voucher_min'}"><span class="badge text-bg-warning py-2 px-3">Chưa đạt giá trị đơn tối thiểu</span></c:when>
                    <c:when test="${param.msg eq 'points_insufficient'}"><span class="badge text-bg-danger py-2 px-3">Điểm khách hàng không đủ</span></c:when>
                    <c:when test="${param.msg eq 'cash_insufficient'}"><span class="badge text-bg-danger py-2 px-3">Tiền khách đưa chưa đủ hoặc không hợp lệ!</span></c:when>
                    <c:when test="${param.msg eq 'reason_required'}"><span class="badge text-bg-warning py-2 px-3">Vui lòng nhập lý do hủy đơn!</span></c:when>
                    <c:when test="${param.msg eq 'cannot_cancel'}"><span class="badge text-bg-danger py-2 px-3">Không thể hủy đơn đã hoàn tất hoặc đã hủy!</span></c:when>
                    <c:when test="${param.msg eq 'customer_notfound'}"><span class="badge text-bg-warning py-2 px-3">Không tìm thấy SĐT thành viên</span></c:when>
                </c:choose>
            </div>
        </c:if>

        <div class="pos-drink-grid">
            <div class="row" id="posDrinkGridRow">
                <c:forEach items="${menuDrinks}" var="sp">
                    <c:set var="spSizes" value="${sizeMap[sp.idSanPham]}"/>
                    <c:if test="${not empty spSizes}">
                        <c:set var="resolvedImg" value="${ctx}/assets/img/no-image.svg"/>
                        <c:if test="${not empty sp.hinhAnh and sp.hinhAnh.startsWith('http')}"><c:set var="resolvedImg" value="${sp.hinhAnh}"/></c:if>
                        <c:if test="${not empty sp.hinhAnh and sp.hinhAnh.startsWith('/')}"><c:set var="resolvedImg" value="${ctx}${sp.hinhAnh}"/></c:if>
                        <div class="col-6 col-md-4 pos-drink-col"
                             data-name="${sp.tenSanPham}"
                             data-hot="${sp.laMonBanChay}"
                             data-new="${sp.laMonMoi}">
                            <div class="pos-drink-card"
                                 data-id="${sp.idSanPham}"
                                 data-name="<c:out value='${sp.tenSanPham}'/>"
                                 data-thumb="${resolvedImg}"
                                 data-first-size-id="${spSizes[0].idKichCoSp}"
                                 data-first-size-name="<c:out value='${spSizes[0].tenKichCo}'/>"
                                 data-first-size-price="${spSizes[0].giaBan}"
                                 data-sugar="${sp.choPhepDuongDa}"
                                 data-topping="${sp.choPhepTopping}"
                                 onclick="openPosCustomizeModal(this)">
                                <div>
                                    <div class="pos-drink-img">
                                        <img src="${resolvedImg}" alt="<c:out value='${sp.tenSanPham}'/>"
                                             onerror="this.src='${ctx}/assets/img/no-image.svg'">
                                        <c:if test="${sp.laMonBanChay or sp.laMonMoi}">
                                            <div class="position-absolute top-0 start-0 end-0 p-2 d-flex flex-wrap gap-1" style="pointer-events:none;z-index:2;">
                                                <c:if test="${sp.laMonBanChay}">
                                                    <span class="badge bg-dark bg-opacity-75 text-warning" style="font-size:0.68rem;">
                                                        <i class="bi bi-fire me-1"></i>HOT
                                                    </span>
                                                </c:if>
                                                <c:if test="${sp.laMonMoi}">
                                                    <span class="badge bg-success bg-opacity-90 text-white" style="font-size:0.68rem;">
                                                        <i class="bi bi-stars me-1"></i>MỚI
                                                    </span>
                                                </c:if>
                                            </div>
                                        </c:if>
                                    </div>
                                    <div class="pos-drink-title mb-1"><c:out value="${sp.tenSanPham}"/></div>
                                </div>
                                <div class="d-flex justify-content-between align-items-center mt-2 pt-2 border-top">
                                    <div>
                                        <div class="fw-bold text-caramel pc-num">
                                            <fmt:formatNumber value="${spSizes[0].giaBan}" type="number"/>đ
                                        </div>
                                        <c:if test="${spSizes.size() gt 1}">
                                            <div class="text-muted" style="font-size:0.7rem;">${spSizes.size()} size</div>
                                        </c:if>
                                    </div>
                                    <button type="button" class="pos-quick-add-btn"
                                            title="Thêm nhanh 1 ly mặc định"
                                            aria-label="Thêm nhanh ${sp.tenSanPham}"
                                            onclick="quickAddPosDrink(event, this.closest('.pos-drink-card'))">
                                        <i class="bi bi-plus-lg"></i>
                                    </button>
                                </div>
                                <div class="d-none size-options">
                                    <c:forEach items="${spSizes}" var="kc">
                                        <input type="hidden" class="size-opt"
                                               data-size-id="${kc.idKichCoSp}"
                                               data-size-name="<c:out value='${kc.tenKichCo}'/>"
                                               data-price="${kc.giaBan}">
                                    </c:forEach>
                                </div>
                            </div>
                        </div>
                    </c:if>
                </c:forEach>
                <c:if test="${empty menuDrinks}">
                    <div class="col-12 text-center py-5 text-muted">Không có món phù hợp.</div>
                </c:if>
            </div>
        </div>
    </section>

    <!-- COLUMN 3: ĐƠN NHÁP LOCALSTORAGE & THANH TOÁN -->
    <aside class="pos-order-panel">
        <div class="pos-order-tabs" id="posDraftTabs"></div>
        <div id="posDraftPanelBody" class="d-flex flex-column flex-grow-1 min-h-0"></div>
        <form action="${ctx}/employee/pos/checkout-draft" method="post" id="posDraftCheckoutForm" class="d-none"></form>
    </aside>
</div>

<!-- STICKY MOBILE BOTTOM CHECKOUT BAR (< 1100px when on Menu tab) -->
<div class="pos-mobile-bottom-bar">
    <div class="min-w-0">
        <div class="small opacity-75 text-truncate" id="posMobBarDraftLabel">
            Bill 1 • 0 ly
        </div>
        <div class="fw-bold fs-5 lh-sm pc-num" id="posMobBarTotal">0đ</div>
    </div>
    <button type="button" id="posMobBarViewBtn" class="btn btn-caramel rounded-pill px-3 py-2 fw-bold text-nowrap flex-shrink-0" onclick="setPosMobileView('order')">
        Xem đơn (0) <i class="bi bi-arrow-right ms-1"></i>
    </button>
</div>

<jsp:include page="/views/pos/pos_modals.jsp"/>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="${ctx}/assets/js/polycoffee.js?v=202618"></script>
<script src="${ctx}/assets/js/pos-drafts.js?v=202622"></script>
<script>
// Live Clock
function updatePosClock() {
    const el = document.getElementById('posClock');
    if (el) el.textContent = new Date().toLocaleTimeString('vi-VN');
}
setInterval(updatePosClock, 1000);
updatePosClock();

// Keyboard Shortcuts
document.addEventListener('keydown', function (e) {
    if (e.key === 'F1') {
        e.preventDefault();
        new bootstrap.Modal(document.getElementById('shortcutModal')).show();
    } else if (e.key === 'F8') {
        e.preventDefault();
        new bootstrap.Modal(document.getElementById('stockToggleModal')).show();
    } else if (e.key === '/' && document.activeElement.tagName !== 'INPUT') {
        e.preventDefault();
        const s = document.getElementById('posSearchInput');
        if (s) s.focus();
    }
});

// Combined Search + Tag Filter
let posActiveTag = 'all';
function setPosTagFilter(tag, btn) {
    posActiveTag = tag || 'all';
    document.querySelectorAll('.pos-badge-tab').forEach(b => b.classList.remove('active'));
    if (btn) btn.classList.add('active');
    filterPosCatalog();
}
function filterPosCatalog() {
    const q = (document.getElementById('posSearchInput') ? document.getElementById('posSearchInput').value : '').trim().toLowerCase();
    document.querySelectorAll('.pos-drink-col').forEach(function (col) {
        const name = (col.dataset.name || '').toLowerCase();
        const isHot = col.dataset.hot === 'true';
        const isNew = col.dataset.new === 'true';
        const matchesQuery = !q || name.includes(q);
        const matchesTag = posActiveTag === 'all' || (posActiveTag === 'hot' && isHot) || (posActiveTag === 'new' && isNew);
        col.style.display = (matchesQuery && matchesTag) ? '' : 'none';
    });
}

// WebSocket Realtime Notifications
PolyCoffee.connectOrderSocket('${ctx}', function (ev) {
    if (ev && ev.event === 'ACCOUNT_LOCKED' && String(ev.maDonHang) === '${sessionScope.user.idNhanVien}') {
        window.location.href = '${ctx}/dang-nhap?msg=account_locked';
        return;
    }
    if (ev && (ev.event === 'NEW_WEB_ORDER' || ev.event === 'QR_PAID')) {
        PolyCoffee.playChime();
        PolyCoffee.showToast('Đơn Online mới!', ev.message || ('Đơn ' + ev.maDonHang), 'warning');
    }
}, function (connected) {
    const dot = document.getElementById('wsDot');
    const lbl = document.getElementById('wsLabel');
    if (dot) dot.className = 'rounded-circle d-inline-block ' + (connected ? 'bg-success' : 'bg-danger');
    if (lbl) lbl.textContent = connected ? 'Realtime OK' : 'Mất kết nối';
});

// Mobile POS 2-Tab State (Menu vs Order)
function setPosMobileView(view) {
    const mode = (view === 'order') ? 'order' : 'menu';
    document.body.classList.toggle('pos-mobile-view-order', mode === 'order');
    document.body.classList.toggle('pos-mobile-view-menu', mode === 'menu');
    const menuBtn = document.getElementById('posMobTabMenu');
    const orderBtn = document.getElementById('posMobTabOrder');
    if (menuBtn) menuBtn.classList.toggle('active', mode === 'menu');
    if (orderBtn) orderBtn.classList.toggle('active', mode === 'order');
    try { sessionStorage.setItem('posMobileTab', mode); } catch (_) {}
    if (window.innerWidth < 1100) {
        window.scrollTo({ top: 0, behavior: 'instant' });
    }
}

(function initPosMobileView() {
    const msg = '${param.msg}';
    let initial = 'menu';
    try {
        const saved = sessionStorage.getItem('posMobileTab');
        if (saved === 'order') initial = 'order';
    } catch (_) {}
    if (msg === 'paid') {
        initial = 'menu';
    }
    setPosMobileView(initial);
})();

initPosDrafts('${ctx}', '<c:out value="${param.clearedDraft}"/>', ${not empty openShift});

// Auto Open 80mm Receipt Modal & Auto Print after QR Transfer (or autoPrint=1)
<c:if test="${not empty sessionScope.lastReceiptBill and param.msg eq 'paid'}">
window.addEventListener('DOMContentLoaded', function () {
    const modalEl = document.getElementById('thermalReceiptModal');
    if (modalEl) {
        if ('${param.autoPrint}' === '1') {
            modalEl.addEventListener('shown.bs.modal', function () {
                setTimeout(function () { window.print(); }, 350);
            }, { once: true });
        }
        new bootstrap.Modal(modalEl).show();
    }
});
</c:if>
</script>
</body>
</html>
