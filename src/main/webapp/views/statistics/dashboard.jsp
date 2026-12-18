<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%-- @author Quý (Nhóm PolyCoffee - JAV102) --%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:useBean id="nowDate" class="java.util.Date"/>
<fmt:formatDate value="${nowDate}" pattern="yyyy-MM-dd" var="todayStr"/>
<jsp:include page="/views/layout/header.jsp"/>

<c:if test="${not empty dateWarning}">
    <div class="alert alert-warning alert-dismissible fade show py-2 small mb-3">
        <i class="bi bi-exclamation-triangle-fill me-1"></i><c:out value="${dateWarning}"/>
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
</c:if>

<!-- ROW 1: HERO BANNER + CALENDAR WEEK STRIP (Dashboard V22) -->
<div class="row g-3 mb-3 align-items-stretch">
    <div class="col-xl-8">
        <div class="v22-hero-banner v22-animate v22-d1">
            <div>
                <div class="d-flex flex-wrap align-items-center justify-content-between gap-2 mb-2">
                    <span class="badge rounded-pill px-3 py-1 fw-semibold" style="background:rgba(110,231,183,0.16);color:#7CE7C6;border:1px solid rgba(110,231,183,0.28);">
                        <i class="bi bi-stars me-1"></i> Dashboard Vận Hành • PolyCoffee
                    </span>
                    <div class="v22-avatar-stack">
                        <c:forEach items="${staffMembers}" var="nv" begin="0" end="3">
                            <span class="v22-avatar-circle" title="<c:out value='${nv.hoTen}'/> (${nv.vaiTro})">
                                <c:choose>
                                    <c:when test="${not empty nv.anhDaiDien and nv.anhDaiDien.startsWith('/')}">
                                        <img src="${ctx}${nv.anhDaiDien}" alt="<c:out value='${nv.hoTen}'/>"
                                             onerror="this.style.display='none';if(this.nextElementSibling)this.nextElementSibling.style.display='inline';">
                                        <span style="display:none;">${not empty nv.hoTen ? nv.hoTen.substring(0, 1) : 'P'}</span>
                                    </c:when>
                                    <c:when test="${not empty nv.anhDaiDien and nv.anhDaiDien.startsWith('http')}">
                                        <img src="${nv.anhDaiDien}" alt="<c:out value='${nv.hoTen}'/>"
                                             onerror="this.style.display='none';if(this.nextElementSibling)this.nextElementSibling.style.display='inline';">
                                        <span style="display:none;">${not empty nv.hoTen ? nv.hoTen.substring(0, 1) : 'P'}</span>
                                    </c:when>
                                    <c:otherwise>
                                        ${not empty nv.hoTen ? nv.hoTen.substring(0, 1) : 'P'}
                                    </c:otherwise>
                                </c:choose>
                            </span>
                        </c:forEach>
                        <c:if test="${not empty staffMembers and staffMembers.size() > 4}">
                            <span class="v22-avatar-circle">+${staffMembers.size() - 4}</span>
                        </c:if>
                    </div>
                </div>
                <h2 class="v22-hero-title mb-2">
                    Vận hành quán <em class="v22-italic">mượt mà</em> hơn mỗi ngày
                </h2>
                <p class="small mb-3" style="color:#C7DFD7;max-width:560px;">
                    Theo dõi doanh thu, điều phối đơn Click &amp; Collect và mở ca quầy thu ngân trong một bảng điều khiển trực quan.
                </p>
            </div>
            <div class="d-flex flex-wrap align-items-center gap-2">
                <a href="${ctx}/employee/pos" class="btn btn-caramel rounded-pill px-4 fw-bold">
                    <i class="bi bi-plus-circle me-1"></i> Mở quầy POS
                </a>
                <a href="${ctx}/employee/pos/online-orders" class="btn btn-sm rounded-pill px-3 text-white fw-semibold"
                   style="background:rgba(255,255,255,0.12);border:1px solid rgba(255,255,255,0.18);">
                    <i class="bi bi-bag-check me-1 text-warning"></i> Đơn Online (${pendingWebOrders + preparingOrders})
                </a>
                <a href="${ctx}/manager/staff" class="btn btn-sm rounded-pill px-3 text-white fw-semibold"
                   style="background:rgba(255,255,255,0.08);border:1px solid rgba(255,255,255,0.14);">
                    <i class="bi bi-people me-1"></i> Đội ngũ (${staffMembers.size()})
                </a>
            </div>
        </div>
    </div>

    <div class="col-xl-4">
        <div class="card-poly p-3 h-100 d-flex flex-column justify-content-between v22-animate v22-d2">
            <div>
                <div class="d-flex justify-content-between align-items-center mb-2">
                    <div class="fw-bold text-espresso" id="v22CalendarMonth">Lịch thống kê</div>
                    <div class="d-flex gap-1">
                        <a href="${ctx}/manager/statistics" class="btn btn-sm btn-outline-coffee rounded-pill px-2 py-0" style="font-size:0.72rem;">7 ngày</a>
                        <button type="button" class="btn btn-sm btn-outline-coffee rounded-pill px-2 py-0" style="font-size:0.72rem;" onclick="v22PickPreset(30)">30 ngày</button>
                    </div>
                </div>
                <div class="v22-calendar-grid mb-2" id="v22CalendarWeek"></div>
            </div>
            <div class="d-flex justify-content-between align-items-center pt-2 border-top small text-muted pc-num">
                <span>Kỳ đang xem:</span>
                <strong class="text-espresso">${fromDate} &rarr; ${toDate}</strong>
            </div>
        </div>
    </div>
</div>

<!-- ROW 2: ASYMMETRIC BENTO GRID (LEFT 8 COL + RIGHT 4 COL) -->
<div class="row g-3 mb-4">
    <!-- LEFT 8 COLS -->
    <div class="col-xl-8">
        <div class="row g-3 mb-3">
            <!-- MEMBERS CARD -->
            <div class="col-md-5">
                <div class="card-poly p-3 h-100 d-flex flex-column justify-content-between v22-animate v22-d2">
                    <div>
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <h6 class="fw-bold text-espresso mb-0">Đội ngũ quầy</h6>
                            <a href="${ctx}/manager/staff" class="small fw-semibold text-decoration-none" style="color:#0D9488;">Quản lý &rarr;</a>
                        </div>
                        <div class="row g-2 text-center">
                            <c:forEach items="${staffMembers}" var="nv" begin="0" end="2">
                                <div class="col-4">
                                    <div class="v22-staff-avatar mx-auto mb-1">
                                        <c:choose>
                                            <c:when test="${not empty nv.anhDaiDien and nv.anhDaiDien.startsWith('/')}">
                                                <img src="${ctx}${nv.anhDaiDien}" alt="<c:out value='${nv.hoTen}'/>"
                                                     onerror="this.style.display='none';if(this.nextElementSibling)this.nextElementSibling.style.display='inline';">
                                                <span style="display:none;">${not empty nv.hoTen ? nv.hoTen.substring(0, 1) : 'P'}</span>
                                            </c:when>
                                            <c:when test="${not empty nv.anhDaiDien and nv.anhDaiDien.startsWith('http')}">
                                                <img src="${nv.anhDaiDien}" alt="<c:out value='${nv.hoTen}'/>"
                                                     onerror="this.style.display='none';if(this.nextElementSibling)this.nextElementSibling.style.display='inline';">
                                                <span style="display:none;">${not empty nv.hoTen ? nv.hoTen.substring(0, 1) : 'P'}</span>
                                            </c:when>
                                            <c:otherwise>
                                                ${not empty nv.hoTen ? nv.hoTen.substring(0, 1) : 'P'}
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                    <div class="fw-semibold text-espresso text-truncate" style="font-size:0.78rem;" title="<c:out value='${nv.hoTen}'/>"><c:out value="${nv.hoTen}"/></div>
                                    <div class="text-muted text-truncate" style="font-size:0.68rem;">${nv.vaiTro eq 'ADMIN' ? 'Quản lý' : 'Thu ngân'}</div>
                                </div>
                            </c:forEach>
                            <c:if test="${empty staffMembers}">
                                <div class="col-12 small text-muted py-3">Chưa có nhân sự hoạt động.</div>
                            </c:if>
                        </div>
                    </div>
                    <div class="pt-2 mt-2 border-top d-flex justify-content-between align-items-center small">
                        <span class="text-muted"><span class="pc-live-dot me-1"></span>Đang hoạt động</span>
                        <span class="fw-bold text-espresso pc-num">${staffMembers.size()} nhân sự</span>
                    </div>
                </div>
            </div>

            <!-- REVENUE PILL-BAR CARD -->
            <div class="col-md-7">
                <div class="card-poly p-3 h-100 v22-animate v22-d3">
                    <div class="d-flex justify-content-between align-items-start gap-2 mb-2">
                        <div>
                            <div class="small text-muted fw-semibold">Doanh thu kỳ lọc</div>
                            <div class="fs-3 fw-bold text-espresso lh-sm pc-num" data-count-to="${totalRevenue}" data-count-fmt="vnd">
                                <fmt:formatNumber value="${totalRevenue}" type="number"/>đ
                            </div>
                        </div>
                        <span class="badge bg-mint-soft text-espresso border border-success-subtle px-2.5 py-1">
                            <i class="bi bi-graph-up-arrow me-1" style="color:#0D9488;"></i>Theo ngày
                        </span>
                    </div>
                    <div style="height:168px;position:relative;">
                        <canvas id="revenueChart"></canvas>
                    </div>
                    <c:if test="${empty revenues}">
                        <div class="text-center text-muted small mt-2">Chưa có đơn hoàn tất trong khoảng ngày này.</div>
                    </c:if>
                </div>
            </div>
        </div>

        <div class="row g-3">
            <!-- STATISTICS SEGMENTED BENTO CARD -->
            <div class="col-md-7">
                <div class="card-poly p-3 h-100 v22-animate v22-d4">
                    <div class="d-flex justify-content-between align-items-center mb-2">
                        <h6 class="fw-bold text-espresso mb-0">Hiệu suất phục vụ</h6>
                        <span class="badge bg-sand-soft text-espresso border">Kỳ đã chọn</span>
                    </div>
                    <div class="d-flex align-items-end gap-4 mb-2">
                        <div>
                            <div class="fs-2 fw-bold text-espresso lh-1 pc-num" data-count-to="${totalCompletedOrders}" data-count-fmt="int">${totalCompletedOrders}</div>
                            <div class="small text-muted mt-1">Đơn hoàn tất</div>
                        </div>
                        <div>
                            <div class="fs-2 fw-bold lh-1 pc-num" style="color:var(--pc-teal);" data-count-to="${totalCupsSold}" data-count-fmt="int">${totalCupsSold}</div>
                            <div class="small text-muted mt-1">Ly Top 5 bán ra</div>
                        </div>
                    </div>

                    <c:set var="totalFlow" value="${totalCompletedOrders + preparingOrders + pendingWebOrders + 1}"/>
                    <c:set var="pctDone" value="${(totalCompletedOrders * 100) / totalFlow}"/>
                    <c:set var="pctPrep" value="${((preparingOrders + readyOrders) * 100) / totalFlow}"/>
                    <c:set var="pctWait" value="${(pendingWebOrders * 100) / totalFlow}"/>
                    <div class="v22-segmented-bar mb-3" title="Tỷ trọng đơn Hoàn tất / Đang pha / Chờ duyệt">
                        <div class="v22-seg v22-seg-emerald" style="width:${pctDone > 12 ? pctDone : 28}%;"></div>
                        <div class="v22-seg v22-seg-teal" style="width:${pctPrep > 6 ? pctPrep : 12}%;"></div>
                        <div class="v22-seg v22-seg-coral" style="width:${pctWait > 4 ? pctWait : 8}%;"></div>
                    </div>

                    <div class="row g-2">
                        <div class="col-6">
                            <div class="v22-substat">
                                <div class="d-flex justify-content-between align-items-center mb-1">
                                    <span class="small fw-semibold text-muted">Online chờ duyệt</span>
                                    <i class="bi bi-bell-fill" style="color:var(--pc-caramel);"></i>
                                </div>
                                <div class="fs-4 fw-bold text-espresso pc-num" data-count-to="${pendingWebOrders}" data-count-fmt="int">${pendingWebOrders}</div>
                                <a href="${ctx}/employee/pos/online-orders?status=PENDING_CONFIRM" class="small fw-semibold text-decoration-none" style="color:var(--pc-caramel);font-size:0.74rem;">Điều phối &rarr;</a>
                            </div>
                        </div>
                        <div class="col-6">
                            <div class="v22-substat">
                                <div class="d-flex justify-content-between align-items-center mb-1">
                                    <span class="small fw-semibold text-muted">Đang pha / Chờ lấy</span>
                                    <i class="bi bi-cup-hot-fill" style="color:var(--pc-teal);"></i>
                                </div>
                                <div class="fs-4 fw-bold text-espresso pc-num" data-count-to="${preparingOrders + readyOrders}" data-count-fmt="int">${preparingOrders + readyOrders}</div>
                                <span class="small text-muted" style="font-size:0.74rem;">Pha: ${preparingOrders} • Sẵn: ${readyOrders}</span>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- SOFT MINT FILTER & EXPORT ACTION CARD -->
            <div class="col-md-5">
                <div class="v22-card-mint p-3 h-100 d-flex flex-column justify-content-between v22-animate v22-d5">
                    <div>
                        <span class="badge bg-espresso rounded-pill px-2.5 py-1 mb-2">Bộ lọc nhanh</span>
                        <h6 class="fw-bold text-espresso mb-2">Tùy chỉnh khoảng ngày</h6>
                        <form method="get" action="${ctx}/manager/statistics" id="statsFilterForm" class="d-flex flex-column gap-2">
                            <div>
                                <label class="form-label small mb-0 fw-semibold text-espresso">Từ ngày</label>
                                <input type="date" class="form-control form-control-sm" id="statsFromDate" name="fromDate"
                                       value="${fromDate}" min="2020-01-01" max="${todayStr}">
                            </div>
                            <div>
                                <label class="form-label small mb-0 fw-semibold text-espresso">Đến ngày</label>
                                <input type="date" class="form-control form-control-sm" id="statsToDate" name="toDate"
                                       value="${toDate}" min="2020-01-01" max="${todayStr}">
                            </div>
                            <button type="submit" class="btn btn-coffee btn-sm rounded-pill fw-bold mt-1">
                                <i class="bi bi-funnel me-1"></i> Áp dụng bộ lọc
                            </button>
                        </form>
                    </div>
                    <div class="d-flex gap-2 mt-3 pt-2 border-top border-success-subtle">
                        <button type="button" class="btn btn-sm btn-outline-coffee rounded-pill flex-fill" onclick="exportStatsCsv()">
                            <i class="bi bi-download me-1"></i>CSV
                        </button>
                        <button type="button" class="btn btn-sm btn-outline-coffee rounded-pill flex-fill" onclick="window.print()">
                            <i class="bi bi-printer me-1"></i>In
                        </button>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- RIGHT 4 COLS: TOP 3 STUDIO PHOTO CARDS + SAND RECENT ACTIVITY FEED -->
    <div class="col-xl-4 d-flex flex-column gap-3">
        <!-- TOP DRINKS SHOWCASE (3 cards mirroring V22 Last videos) -->
        <div class="card-poly p-3 v22-animate v22-d3">
            <div class="d-flex justify-content-between align-items-center mb-2">
                <h6 class="fw-bold text-espresso mb-0">Món bán chạy nổi bật</h6>
                <a href="${ctx}/manager/drinks" class="small fw-semibold text-decoration-none" style="color:var(--pc-teal);">Thực đơn &rarr;</a>
            </div>
            <div class="row g-2">
                <c:forEach items="${bestSellers}" var="b" begin="0" end="2">
                    <c:set var="imgPath" value="${drinkImgMap[b.idSanPham]}"/>
                    <div class="col-4">
                        <div class="v22-drink-mini-card">
                            <div class="v22-drink-mini-thumb">
                                <c:choose>
                                    <c:when test="${not empty imgPath and imgPath.startsWith('http')}">
                                        <img src="${imgPath}" alt="<c:out value='${b.tenSanPham}'/>" onerror="this.src='${ctx}/assets/img/no-image.svg'">
                                    </c:when>
                                    <c:when test="${not empty imgPath and imgPath.startsWith('/')}">
                                        <img src="${ctx}${imgPath}" alt="<c:out value='${b.tenSanPham}'/>" onerror="this.src='${ctx}/assets/img/no-image.svg'">
                                    </c:when>
                                    <c:otherwise>
                                        <img src="${ctx}/assets/img/no-image.svg" alt="<c:out value='${b.tenSanPham}'/>">
                                    </c:otherwise>
                                </c:choose>
                                <span class="v22-drink-mini-badge pc-num">${b.tongLyBanRa} ly</span>
                            </div>
                            <div class="fw-bold text-espresso text-truncate" style="font-size:0.76rem;" title="<c:out value='${b.tenSanPham}'/>"><c:out value="${b.tenSanPham}"/></div>
                            <div class="small fw-semibold pc-num" style="color:var(--pc-caramel);font-size:0.72rem;"><fmt:formatNumber value="${b.doanhSoMon / 1000}" maxFractionDigits="0"/>K</div>
                        </div>
                    </div>
                </c:forEach>
                <c:if test="${empty bestSellers}">
                    <div class="col-12 small text-muted text-center py-3">Chưa có dữ liệu món bán chạy.</div>
                </c:if>
            </div>
        </div>

        <!-- RECENT ORDERS FEED (Sand card mirroring V22 Notifications) -->
        <div class="v22-card-sand p-3 flex-grow-1 v22-animate v22-d5">
            <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-2">
                <h6 class="fw-bold text-espresso mb-0">Đơn hàng mới nhất</h6>
                <div class="v22-pill-switch">
                    <button type="button" class="v22-pill-tab active" onclick="v22FilterFeed('ALL', this)">Tất cả</button>
                    <button type="button" class="v22-pill-tab" onclick="v22FilterFeed('WEB', this)">Online</button>
                    <button type="button" class="v22-pill-tab" onclick="v22FilterFeed('POS', this)">Quầy</button>
                </div>
            </div>
            <div class="d-flex flex-column gap-2" id="v22FeedList">
                <c:forEach items="${recentOrders}" var="dh" begin="0" end="4">
                    <a href="${ctx}/manager/bills?keyword=${dh.maDonHang}" class="v22-feed-item" data-channel="${dh.kenhBan}">
                        <div class="min-w-0">
                            <div class="fw-bold font-monospace text-espresso text-truncate" style="font-size:0.8rem;"><c:out value="${dh.maDonHang}"/></div>
                            <div class="small text-muted pc-num" style="font-size:0.72rem;">
                                ${dh.kenhBan eq 'WEB' ? 'Đặt Online' : 'Tại quầy POS'} • <fmt:formatDate value="${dh.ngayTao}" pattern="dd/MM HH:mm"/>
                            </div>
                        </div>
                        <div class="text-end flex-shrink-0">
                            <div class="fw-bold text-espresso pc-num" style="font-size:0.82rem;"><fmt:formatNumber value="${dh.tongThanhToan}" type="number"/>đ</div>
                            <span class="badge ${dh.trangThaiDon eq 'COMPLETED' ? 'bg-success-subtle text-success' : (dh.trangThaiDon eq 'CANCELLED' ? 'bg-danger-subtle text-danger' : 'bg-warning-subtle text-dark')}" style="font-size:0.66rem;">
                                <c:choose>
                                    <c:when test="${dh.trangThaiDon eq 'COMPLETED'}">Hoàn tất</c:when>
                                    <c:when test="${dh.trangThaiDon eq 'PREPARING'}">Đang pha</c:when>
                                    <c:when test="${dh.trangThaiDon eq 'READY'}">Chờ lấy</c:when>
                                    <c:when test="${dh.trangThaiDon eq 'PENDING_CONFIRM'}">Chờ duyệt</c:when>
                                    <c:when test="${dh.trangThaiDon eq 'CANCELLED'}">Đã hủy</c:when>
                                    <c:otherwise><c:out value="${dh.trangThaiDon}"/></c:otherwise>
                                </c:choose>
                            </span>
                        </div>
                    </a>
                </c:forEach>
                <c:if test="${empty recentOrders}">
                    <div class="text-center text-muted small py-3">Chưa có đơn hàng nào gần đây.</div>
                </c:if>
            </div>
        </div>
    </div>
</div>

<!-- ROW 3: DETAILED TOP 5 & DAILY REVENUE BREAKDOWN TABLES -->
<div class="row g-3 v22-animate v22-d6">
    <div class="col-lg-6">
        <div class="card-poly p-3 bg-white h-100">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <h5 class="fw-bold mb-0 text-espresso font-display"><i class="bi bi-trophy-fill text-caramel me-2"></i>Top 5 Đồ uống Bán chạy nhất</h5>
                <span class="small text-muted">Theo kỳ lọc</span>
            </div>
            <div class="table-responsive">
                <table class="table table-poly table-hover align-middle mb-0 small">
                    <thead>
                    <tr>
                        <th>#</th>
                        <th>Tên món</th>
                        <th class="text-end text-nowrap">Số ly</th>
                        <th class="text-end text-nowrap">Doanh số</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${bestSellers}" var="b" varStatus="st">
                        <tr>
                            <td><span class="badge ${st.index == 0 ? 'bg-espresso text-white' : 'bg-mint-soft text-espresso'}">#${st.index + 1}</span></td>
                            <td>
                                <div class="fw-semibold text-espresso"><c:out value="${b.tenSanPham}"/></div>
                                <small class="text-muted"><code><c:out value="${b.maSanPham}"/></code></small>
                            </td>
                            <td class="text-end fw-bold text-nowrap pc-num">${b.tongLyBanRa}</td>
                            <td class="text-end fw-semibold text-nowrap pc-num" style="color:var(--pc-success);"><fmt:formatNumber value="${b.doanhSoMon}" type="number"/>đ</td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty bestSellers}">
                        <tr><td colspan="4" class="text-center text-muted py-4">Chưa có dữ liệu bán hàng hoàn tất.</td></tr>
                    </c:if>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <div class="col-lg-6">
        <div class="card-poly p-3 bg-white h-100">
            <h5 class="fw-bold mb-3 text-espresso font-display"><i class="bi bi-calendar3 text-caramel me-2"></i>Bảng chi tiết doanh thu từng ngày</h5>
            <div class="table-responsive">
                <table class="table table-poly table-sm table-hover align-middle mb-0">
                    <thead>
                    <tr>
                        <th>Ngày</th>
                        <th class="text-center">Số đơn hoàn tất</th>
                        <th class="text-end">Doanh thu (VNĐ)</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${revenues}" var="r">
                        <tr>
                            <td class="pc-num"><fmt:formatDate value="${r.ngay}" pattern="dd/MM/yyyy"/></td>
                            <td class="text-center fw-semibold pc-num">${r.soDonHoanTat}</td>
                            <td class="text-end fw-bold text-espresso pc-num"><fmt:formatNumber value="${r.doanhThu}" type="number"/>đ</td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty revenues}">
                        <tr><td colspan="3" class="text-center text-muted py-3">Không có dữ liệu.</td></tr>
                    </c:if>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>
<script>
    (function () {
        // 1. Render V22 Interactive Calendar Week Strip around ${toDate}
        const toDateStr = '${toDate}';
        const calHost = document.getElementById('v22CalendarWeek');
        const monthTitle = document.getElementById('v22CalendarMonth');
        if (calHost && toDateStr) {
            const parts = toDateStr.split('-').map(Number);
            const anchor = parts.length === 3 ? new Date(parts[0], parts[1] - 1, parts[2]) : new Date();
            const wkNames = ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'];
            if (monthTitle) {
                monthTitle.textContent = 'Tháng ' + (anchor.getMonth() + 1) + ', ' + anchor.getFullYear();
            }
            let html = '';
            for (let i = 6; i >= 0; i--) {
                const d = new Date(anchor);
                d.setDate(anchor.getDate() - i);
                const yyyy = d.getFullYear();
                const mm = String(d.getMonth() + 1).padStart(2, '0');
                const dd = String(d.getDate()).padStart(2, '0');
                const iso = yyyy + '-' + mm + '-' + dd;
                const active = (iso === toDateStr) ? ' active' : '';
                html += '<a class="v22-cal-day' + active + '" href="${ctx}/manager/statistics?fromDate=' + iso + '&toDate=' + iso + '" title="Xem ngày ' + dd + '/' + mm + '/' + yyyy + '">'
                      + '<span class="v22-cal-wk">' + wkNames[d.getDay()] + '</span>'
                      + '<span class="v22-cal-num">' + dd + '</span>'
                      + '</a>';
            }
            calHost.innerHTML = html;
        }

        // 2. Render V22 Rounded-Pill Emerald/Coral Bar Chart
        const labels = [
            <c:forEach items="${revenues}" var="r" varStatus="st">
            "<fmt:formatDate value='${r.ngay}' pattern='dd/MM'/>"${!st.last ? ',' : ''}
            </c:forEach>
        ];
        const revenueData = [
            <c:forEach items="${revenues}" var="r" varStatus="st">
            ${empty r.doanhThu ? 0 : r.doanhThu}${!st.last ? ',' : ''}
            </c:forEach>
        ];
        const barColors = revenueData.map(function (_, i) {
            return i % 3 === 1 ? '#E07A3D' : (i % 2 === 0 ? '#10B981' : '#0D9488');
        });
        const ctxEl = document.getElementById('revenueChart');
        if (ctxEl && labels.length > 0) {
            new Chart(ctxEl.getContext('2d'), {
                type: 'bar',
                data: {
                    labels: labels,
                    datasets: [{
                        label: 'Doanh thu (VNĐ)',
                        data: revenueData,
                        backgroundColor: barColors,
                        borderRadius: 10,
                        borderSkipped: false,
                        barPercentage: 0.56,
                        categoryPercentage: 0.78
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: { display: false },
                        tooltip: {
                            callbacks: {
                                label: function (ctx) { return Number(ctx.raw).toLocaleString('vi-VN') + 'đ'; }
                            }
                        }
                    },
                    scales: {
                        x: {
                            grid: { display: false },
                            border: { display: false },
                            ticks: { color: '#556B64', font: { size: 11, weight: '600' } }
                        },
                        y: {
                            beginAtZero: true,
                            grid: { color: 'rgba(9, 38, 32, 0.06)' },
                            border: { display: false },
                            ticks: {
                                color: '#556B64',
                                font: { size: 11 },
                                callback: function (v) {
                                    if (v >= 1000000) return (v / 1000000).toFixed(1) + 'M';
                                    if (v >= 1000) return Math.round(v / 1000) + 'K';
                                    return v;
                                }
                            }
                        }
                    }
                }
            });
        }
    })();

    function v22PickPreset(days) {
        const toEl = document.getElementById('statsToDate');
        const fromEl = document.getElementById('statsFromDate');
        if (!toEl || !fromEl) return;
        const end = new Date();
        const start = new Date();
        start.setDate(end.getDate() - (days - 1));
        const fmt = function (d) {
            return d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0') + '-' + String(d.getDate()).padStart(2, '0');
        };
        fromEl.value = fmt(start);
        toEl.value = fmt(end);
        document.getElementById('statsFilterForm').submit();
    }

    function v22FilterFeed(channel, btn) {
        document.querySelectorAll('.v22-pill-tab').forEach(function (b) { b.classList.remove('active'); });
        if (btn) btn.classList.add('active');
        document.querySelectorAll('#v22FeedList .v22-feed-item').forEach(function (item) {
            const ch = item.dataset.channel || '';
            item.style.display = (channel === 'ALL' || ch === channel) ? 'flex' : 'none';
        });
    }

    function exportStatsCsv() {
        const rows = [['Ngay', 'So don hoan tat', 'Doanh thu VND']];
        <c:forEach items="${revenues}" var="r">
        rows.push(["<fmt:formatDate value='${r.ngay}' pattern='yyyy-MM-dd'/>", "${r.soDonHoanTat}", "${r.doanhThu}"]);
        </c:forEach>
        const csv = rows.map(r => r.join(',')).join('\n');
        const blob = new Blob(['\uFEFF' + csv], { type: 'text/csv;charset=utf-8;' });
        const link = document.createElement('a');
        link.href = URL.createObjectURL(blob);
        link.download = 'polycoffee-doanh-thu-${fromDate}-${toDate}.csv';
        link.click();
    }

    (function () {
        const f = document.getElementById('statsFromDate');
        const t = document.getElementById('statsToDate');
        if (!f || !t) return;
        const minBase = '2020-01-01';
        const maxBase = '${todayStr}';
        function sync(changed) {
            t.min = f.value && f.value > minBase ? f.value : minBase;
            f.max = t.value && t.value < maxBase ? t.value : maxBase;
            if (f.value && t.value && f.value > t.value) {
                if (changed === f) { t.value = f.value; f.max = t.value; }
                else { f.value = t.value; t.min = f.value; }
            }
        }
        f.addEventListener('change', function () { sync(f); });
        t.addEventListener('change', function () { sync(t); });
        sync(null);
    })();
</script>

<jsp:include page="/views/layout/footer.jsp"/>
