/**
 * PolyCoffee POS 3-Bill Engine — giu san 3 bill cho (Bill 1 / Bill 2 / Bill 3) trong localStorage,
 * chuyen bill 1-click khi dong khach va chi tao hoa don SQL Server khi thanh toan hoan tat.
 */
(function (global) {
    'use strict';

    const STORAGE_KEY = 'polycoffee_pos_bills_v2';
    const FIXED_SLOTS = [
        { id: 'BILL_1', label: 'Bill 1' },
        { id: 'BILL_2', label: 'Bill 2' },
        { id: 'BILL_3', label: 'Bill 3' }
    ];

    let ctxPath = '';
    let hasOpenShift = true;
    let state = { activeId: 'BILL_1', drafts: [] };
    let currentCustomizeDrink = null;

    let qrPollTimer = null;
    let qrCountdownTimer = null;
    let qrVerifiedReady = false;
    let qrCurrentRef = '';
    let qrCurrentAmount = 0;

    function escHtml(str) {
        return String(str == null ? '' : str)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&#39;');
    }

    function fmtVnd(val) {
        if (global.PolyCoffee && typeof global.PolyCoffee.formatVnd === 'function') {
            return global.PolyCoffee.formatVnd(val);
        }
        return (Number(val) || 0).toLocaleString('en-US') + 'đ';
    }

    function showToast(title, msg, type) {
        if (global.PolyCoffee && typeof global.PolyCoffee.showToast === 'function') {
            global.PolyCoffee.showToast(title, msg, type || 'info');
        } else {
            alert((title ? title + ': ' : '') + msg);
        }
    }

    function createEmptySlot(slotDef) {
        return {
            id: slotDef.id,
            label: slotDef.label,
            hinhThuc: 'DINE_IN',
            soBan: '',
            customer: null,
            pointsUsed: 0,
            voucher: null,
            voucherDiscount: 0,
            payMethod: 'CASH',
            items: []
        };
    }

    function normalizeSlots(rawDrafts) {
        const byId = {};
        if (Array.isArray(rawDrafts)) {
            rawDrafts.forEach(d => {
                if (d && d.id) byId[d.id] = d;
            });
        }
        return FIXED_SLOTS.map(slotDef => {
            const existing = byId[slotDef.id];
            if (!existing) return createEmptySlot(slotDef);
            return {
                id: slotDef.id,
                label: slotDef.label,
                hinhThuc: existing.hinhThuc === 'TAKE_AWAY' ? 'TAKE_AWAY' : 'DINE_IN',
                soBan: existing.soBan || '',
                customer: existing.customer || null,
                pointsUsed: Number(existing.pointsUsed) || 0,
                voucher: existing.voucher || null,
                voucherDiscount: Number(existing.voucherDiscount) || 0,
                payMethod: existing.payMethod === 'QR_TRANSFER' ? 'QR_TRANSFER' : 'CASH',
                items: Array.isArray(existing.items) ? existing.items : []
            };
        });
    }

    function loadState() {
        try {
            const raw = localStorage.getItem(STORAGE_KEY);
            if (raw) {
                const parsed = JSON.parse(raw);
                if (parsed && Array.isArray(parsed.drafts)) {
                    const drafts = normalizeSlots(parsed.drafts);
                    const activeOk = FIXED_SLOTS.some(s => s.id === parsed.activeId);
                    state = {
                        activeId: activeOk ? parsed.activeId : FIXED_SLOTS[0].id,
                        drafts: drafts
                    };
                    return;
                }
            }
        } catch (_) {}
        state = { activeId: FIXED_SLOTS[0].id, drafts: normalizeSlots([]) };
    }

    function saveState() {
        try {
            localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
        } catch (_) {}
    }

    function getActiveDraft() {
        const found = state.drafts.find(d => d.id === state.activeId);
        return found || state.drafts[0] || null;
    }

    function buildToppingSig(toppings) {
        if (!Array.isArray(toppings) || !toppings.length) return '';
        return toppings.map(t => Number(t.id)).filter(n => n > 0).sort((a, b) => a - b).join(',');
    }

    function computeDraftTotals(draft) {
        if (!draft) {
            return { cups: 0, subtotal: 0, voucherDiscount: 0, voucherValid: true, pointsUsed: 0, pointDiscount: 0, total: 0 };
        }
        let cups = 0;
        let subtotal = 0;
        (draft.items || []).forEach(it => {
            const q = Math.max(1, Number(it.qty) || 1);
            const unit = (Number(it.basePrice) || 0) + (Number(it.toppingTotal) || 0);
            cups += q;
            subtotal += q * unit;
        });

        let voucherDiscount = 0;
        let voucherValid = true;
        if (draft.voucher && subtotal > 0) {
            const minOrder = Number(draft.voucher.donToiThieu) || 0;
            if (subtotal < minOrder) {
                voucherValid = false;
                voucherDiscount = 0;
            } else if (draft.voucher.loaiGiamGia === 'PERCENT') {
                voucherDiscount = Math.floor((subtotal * (Number(draft.voucher.giaTriGiam) || 0)) / 100);
                const maxCap = Number(draft.voucher.giamToiDa) || 0;
                if (maxCap > 0 && voucherDiscount > maxCap) voucherDiscount = maxCap;
            } else {
                voucherDiscount = Number(draft.voucher.giaTriGiam) || 0;
            }
            voucherDiscount = Math.min(voucherDiscount, subtotal);
        } else if (draft.voucher && subtotal <= 0) {
            voucherDiscount = 0;
            voucherValid = false;
        }

        const afterVoucher = Math.max(0, subtotal - voucherDiscount);
        const availPoints = (draft.customer && draft.customer.verified)
            ? Math.max(0, Number(draft.customer.diemKhaDung) || 0)
            : 0;
        const maxPointsByRule = Math.floor(afterVoucher / 2000);
        const maxUsablePoints = Math.min(availPoints, maxPointsByRule);

        let pointsUsed = 0;
        let pointDiscount = 0;
        if (draft.customer && draft.customer.verified && (Number(draft.pointsUsed) || 0) > 0 && maxUsablePoints > 0) {
            pointsUsed = Math.min(Math.floor(Number(draft.pointsUsed) || 0), maxUsablePoints);
            pointDiscount = pointsUsed * 1000;
        }

        const total = Math.max(0, afterVoucher - pointDiscount);
        return {
            cups,
            subtotal,
            voucherDiscount,
            voucherValid,
            afterVoucher,
            maxPointsByRule,
            maxUsablePoints,
            pointsUsed,
            pointDiscount,
            total
        };
    }

    function clampDraftPoints(draft) {
        if (!draft) return false;
        const before = Math.floor(Number(draft.pointsUsed) || 0);
        if (before <= 0) return false;
        const maxAllowed = computeDraftTotals(draft).maxUsablePoints;
        if (before > maxAllowed) {
            draft.pointsUsed = maxAllowed;
            return true;
        }
        return false;
    }

    function renderAll() {
        renderTabs();
        renderOrderPanel();
        renderMobileCounters();
    }

    function renderTabs() {
        const box = document.getElementById('posDraftTabs');
        if (!box) return;
        let html = '';
        state.drafts.forEach(d => {
            const isActive = d.id === state.activeId;
            const cups = (d.items || []).reduce((s, it) => s + (Number(it.qty) || 1), 0);
            const tbl = d.soBan ? (' • ' + escHtml(d.soBan)) : '';
            html += '<button type="button" class="btn btn-sm flex-fill text-nowrap '
                + (isActive ? 'btn-caramel text-white fw-bold' : 'btn-outline-secondary')
                + '" onclick="selectPosDraft(\'' + escHtml(d.id) + '\')">'
                + escHtml(d.label) + tbl
                + (cups > 0 ? ' <span class="badge ' + (isActive ? 'bg-dark bg-opacity-25 text-white' : 'bg-light text-dark border') + ' ms-1 pc-num">' + cups + '</span>' : '')
                + '</button>';
        });
        box.innerHTML = html;
    }

    function renderMobileCounters() {
        const draft = getActiveDraft();
        const totals = computeDraftTotals(draft);
        const mobCupEl = document.getElementById('posMobCupCount');
        if (mobCupEl) mobCupEl.textContent = totals.cups + ' ly';

        const barLabelEl = document.getElementById('posMobBarDraftLabel');
        if (barLabelEl) {
            if (draft) {
                barLabelEl.innerHTML = '<span class="font-monospace fw-bold text-warning">' + escHtml(draft.label) + '</span>'
                    + (draft.soBan ? ' (' + escHtml(draft.soBan) + ')' : '')
                    + ' • ' + totals.cups + ' ly';
            } else {
                barLabelEl.textContent = 'Bill 1 • 0 ly';
            }
        }
        const barTotalEl = document.getElementById('posMobBarTotal');
        if (barTotalEl) barTotalEl.textContent = fmtVnd(totals.total);
        const barBtnEl = document.getElementById('posMobBarViewBtn');
        if (barBtnEl) barBtnEl.innerHTML = 'Xem đơn (' + totals.cups + ') <i class="bi bi-arrow-right ms-1"></i>';
    }

    function isDraftDirty(draft) {
        if (!draft) return false;
        return (draft.items && draft.items.length > 0)
            || !!draft.customer
            || !!draft.voucher
            || !!(draft.soBan && draft.soBan.trim());
    }

    function renderOrderPanel() {
        const body = document.getElementById('posDraftPanelBody');
        if (!body) return;
        const draft = getActiveDraft();
        if (!draft) return;

        const totals = computeDraftTotals(draft);
        const hasItems = draft.items && draft.items.length > 0;
        const isQr = draft.payMethod === 'QR_TRANSFER';

        let html = '<div class="p-2 border-bottom bg-light">';
        html += '<div class="d-flex justify-content-between align-items-center mb-1">';
        html += '  <span class="small fw-bold text-espresso"><i class="bi bi-receipt me-1 text-caramel"></i>' + escHtml(draft.label) + '</span>';
        html += '  <div class="d-flex align-items-center gap-2">';
        if (isDraftDirty(draft)) {
            html += '<button type="button" class="btn btn-link btn-sm text-danger p-0 text-decoration-none fw-semibold" onclick="clearActivePosDraftItems()"><i class="bi bi-eraser me-1"></i>Làm trống</button>';
        }
        html += '  </div>';
        html += '</div>';

        html += '<div class="d-flex gap-1 mb-2">';
        html += '  <select id="draftServiceSel" class="form-select form-select-sm" onchange="updateActiveDraftMeta()">'
            + '    <option value="DINE_IN"' + (draft.hinhThuc === 'DINE_IN' ? ' selected' : '') + '>Tại quán</option>'
            + '    <option value="TAKE_AWAY"' + (draft.hinhThuc === 'TAKE_AWAY' ? ' selected' : '') + '>Mang đi</option>'
            + '  </select>';
        html += '  <input type="text" id="draftTableInput" class="form-control form-control-sm" value="' + escHtml(draft.soBan || '') + '" placeholder="Số bàn / Thẻ rung (tự lưu)" oninput="updateActiveDraftMeta()">';
        html += '</div>';

        if (draft.customer) {
            const c = draft.customer;
            const pts = Number(c.diemKhaDung) || 0;
            html += '<div class="d-flex justify-content-between align-items-center bg-white border rounded-3 px-2 py-1 small">';
            html += '  <div>';
            html += '    <i class="bi bi-person-check-fill text-success"></i> <strong>' + escHtml(c.hoTen) + '</strong>';
            html += '    <span class="badge bg-caramel-soft text-espresso ms-1">' + escHtml(c.hangThanhVien) + '</span>';
            html += '    <div class="text-muted pc-num" style="font-size:0.75rem;">' + escHtml(c.soDienThoai) + ' • Có <strong>' + pts + '</strong> điểm (= ' + fmtVnd(pts * 1000) + ')</div>';
            html += '  </div>';
            html += '  <button type="button" class="btn btn-sm btn-outline-secondary py-0 px-1" title="Gỡ khách" onclick="detachDraftCustomer()">&times;</button>';
            html += '</div>';
        } else {
            html += '<div class="d-flex gap-1">';
            html += '  <input type="text" id="draftAttachPhoneInput" class="form-control form-control-sm" placeholder="Tìm SĐT tích điểm..." onkeydown="if(event.key===\'Enter\'){event.preventDefault();attachDraftCustomer();}">';
            html += '  <button type="button" class="btn btn-sm btn-outline-coffee text-nowrap" onclick="attachDraftCustomer()">Gắn</button>';
            html += '  <button type="button" class="btn btn-sm btn-caramel" data-bs-toggle="modal" data-bs-target="#quickCustomerModal" title="Tạo nhanh KH + sinh PIN"><i class="bi bi-person-plus"></i></button>';
            html += '</div>';
        }
        html += '</div>';

        html += '<div class="pos-order-items">';
        if (hasItems) {
            draft.items.forEach((it, idx) => {
                const lineUnit = (Number(it.basePrice) || 0) + (Number(it.toppingTotal) || 0);
                const lineTotal = lineUnit * (Number(it.qty) || 1);
                const tpNames = (it.toppings || []).map(t => t.name).join(', ');
                html += '<div class="border rounded-3 p-2 mb-2 bg-white">';
                html += '  <div class="d-flex justify-content-between align-items-start gap-2">';
                html += '    <div>';
                html += '      <div class="fw-bold small text-espresso">' + escHtml(it.drinkName) + ' <span class="badge bg-cream text-coffee">' + escHtml(it.sizeName) + '</span></div>';
                html += '      <div class="text-muted" style="font-size:0.75rem;">Đường: ' + escHtml(it.sugar || '100%') + ' • Đá: ' + escHtml(it.ice || '100%')
                    + (it.note ? ' • <em>' + escHtml(it.note) + '</em>' : '') + '</div>';
                if (tpNames) {
                    html += '      <div class="text-coffee" style="font-size:0.73rem;">+ Topping: ' + escHtml(tpNames) + '</div>';
                }
                html += '    </div>';
                html += '    <div class="text-end fw-bold small text-espresso text-nowrap pc-num">' + fmtVnd(lineTotal) + '</div>';
                html += '  </div>';
                html += '  <div class="d-flex justify-content-between align-items-center mt-2 pt-1 border-top">';
                html += '    <span class="small text-muted pc-num">' + fmtVnd(lineUnit) + ' / ly</span>';
                html += '    <div class="d-flex align-items-center gap-1">';
                html += '      <button type="button" class="btn btn-sm btn-outline-secondary pos-qty-btn py-0 px-2" onclick="stepDraftItemQty(' + idx + ', -1)">-</button>';
                html += '      <span class="px-2 fw-bold small pc-num">' + (Number(it.qty) || 1) + '</span>';
                html += '      <button type="button" class="btn btn-sm btn-outline-secondary pos-qty-btn py-0 px-2" onclick="stepDraftItemQty(' + idx + ', 1)">+</button>';
                html += '      <button type="button" class="btn btn-sm btn-outline-danger pos-qty-btn py-0 px-1 ms-1" onclick="removeDraftItem(' + idx + ')" title="Xóa món"><i class="bi bi-trash"></i></button>';
                html += '    </div>';
                html += '  </div>';
                html += '</div>';
            });
        } else {
            html += '<div class="text-center text-muted py-5 small">'
                + '<i class="bi bi-cart3 fs-1 opacity-50 d-block mb-2"></i>'
                + 'Bấm nút <strong>+</strong> để thêm nhanh hoặc chạm thẻ món để tùy biến'
                + '</div>';
        }
        html += '</div>';

        html += '<div class="pos-checkout-footer">';
        html += '  <div class="mb-2">';
        html += '    <div class="small fw-semibold text-espresso mb-1" style="font-size:0.74rem;">1. Mã giảm giá (Voucher)</div>';
        html += '    <div class="d-flex gap-1">';
        html += '      <input type="text" id="draftVoucherInput" class="form-control form-control-sm text-uppercase" value="' + escHtml(draft.voucher ? draft.voucher.maCodeKm : '') + '" placeholder="Nhập mã Voucher..." onkeydown="if(event.key===\'Enter\'){event.preventDefault();applyDraftVoucher();}">';
        html += '      <button type="button" class="btn btn-sm btn-outline-coffee text-nowrap" onclick="applyDraftVoucher()">Áp mã</button>';
        if (draft.voucher) {
            html += '      <button type="button" class="btn btn-sm btn-outline-danger" onclick="removeDraftVoucher()" title="Gỡ mã"><i class="bi bi-x"></i></button>';
        }
        html += '      <button type="button" class="btn btn-sm btn-outline-secondary" data-bs-toggle="modal" data-bs-target="#voucherPickerModal" title="Chọn mã"><i class="bi bi-ticket-perforated"></i></button>';
        html += '    </div>';
        html += '  </div>';

        if (draft.voucher && !totals.voucherValid && hasItems) {
            html += '  <div class="small text-warning-emphasis mb-1"><i class="bi bi-info-circle me-1"></i>Mã ' + escHtml(draft.voucher.maCodeKm) + ' cần đơn tối thiểu ' + fmtVnd(draft.voucher.donToiThieu) + '</div>';
        }

        if (draft.customer && (Number(draft.customer.diemKhaDung) || 0) > 0) {
            html += '  <div class="mb-2">';
            html += '    <div class="d-flex justify-content-between align-items-center mb-1" style="font-size:0.74rem;">';
            html += '      <span class="fw-semibold text-espresso">2. Đổi điểm (tối đa 50% sau Voucher)</span>';
            html += '      <span class="text-muted pc-num">Tối đa: <strong>' + totals.maxUsablePoints + ' điểm</strong></span>';
            html += '    </div>';
            html += '    <div class="d-flex align-items-center gap-1">';
            html += '      <input type="number" id="draftRedeemInput" min="0" max="' + totals.maxUsablePoints + '" value="' + totals.pointsUsed + '" class="form-control form-control-sm pc-num" placeholder="Điểm đổi..." onkeydown="if(event.key===\'Enter\'){event.preventDefault();redeemDraftPoints();}">';
            html += '      <button type="button" class="btn btn-sm btn-outline-coffee text-nowrap" onclick="redeemDraftPoints()">Áp dụng</button>';
            html += '      <button type="button" class="btn btn-sm btn-caramel text-nowrap" onclick="redeemAllDraftPoints()">Tối đa 50%</button>';
            if (totals.pointsUsed > 0) {
                html += '      <button type="button" class="btn btn-sm btn-outline-danger" onclick="clearDraftPoints()" title="Bỏ đổi điểm"><i class="bi bi-x"></i></button>';
            }
            html += '    </div>';
            html += '  </div>';
        }

        html += '  <div class="small mb-2 pc-num">';
        html += '    <div class="d-flex justify-content-between"><span class="text-muted">Tạm tính món:</span><span class="fw-semibold">' + fmtVnd(totals.subtotal) + '</span></div>';
        if (totals.voucherDiscount > 0) {
            html += '    <div class="d-flex justify-content-between text-success"><span>1. Giảm Voucher (' + escHtml(draft.voucher.maCodeKm) + '):</span><span>-' + fmtVnd(totals.voucherDiscount) + '</span></div>';
            html += '    <div class="d-flex justify-content-between text-muted"><span>Sau giảm Voucher:</span><span>' + fmtVnd(totals.afterVoucher) + '</span></div>';
        }
        if (totals.pointDiscount > 0) {
            html += '    <div class="d-flex justify-content-between text-success"><span>2. Đổi điểm (' + totals.pointsUsed + ' điểm):</span><span>-' + fmtVnd(totals.pointDiscount) + '</span></div>';
        }
        html += '    <div class="d-flex justify-content-between fs-5 fw-bold text-espresso pt-1 border-top mt-1">'
            + '      <span>Cần thanh toán:</span>'
            + '      <span class="text-caramel" id="posPayTotal" data-total="' + totals.total + '">' + fmtVnd(totals.total) + '</span>'
            + '    </div>';
        html += '  </div>';

        html += '  <div class="btn-group w-100 mb-2" role="group">';
        html += '    <input type="radio" class="btn-check" name="draftPayMethodUi" id="pmCash" value="CASH"' + (!isQr ? ' checked' : '') + ' onchange="setDraftPayMethod(\'CASH\')">';
        html += '    <label class="btn btn-outline-coffee btn-sm" for="pmCash"><i class="bi bi-cash"></i> Tiền mặt</label>';
        html += '    <input type="radio" class="btn-check" name="draftPayMethodUi" id="pmQr" value="QR_TRANSFER"' + (isQr ? ' checked' : '') + ' onchange="setDraftPayMethod(\'QR_TRANSFER\')">';
        html += '    <label class="btn btn-outline-coffee btn-sm" for="pmQr"><i class="bi bi-qr-code"></i> Chuyển khoản QR</label>';
        html += '  </div>';

        html += '  <div id="posCashBox" class="mb-2' + (isQr ? ' d-none' : '') + '">';
        html += '    <div class="d-flex flex-wrap gap-1 mb-1">';
        html += '      <button type="button" class="btn btn-light border cash-preset-btn" onclick="setCash(50000)">50k</button>';
        html += '      <button type="button" class="btn btn-light border cash-preset-btn" onclick="setCash(100000)">100k</button>';
        html += '      <button type="button" class="btn btn-light border cash-preset-btn" onclick="setCash(200000)">200k</button>';
        html += '      <button type="button" class="btn btn-light border cash-preset-btn" onclick="setCash(500000)">500k</button>';
        html += '      <button type="button" class="btn btn-caramel cash-preset-btn" onclick="setExactCash()">ĐỦ</button>';
        html += '    </div>';
        html += '    <div class="row g-1 align-items-center">';
        html += '      <div class="col-7"><input type="number" id="posCashGiven" class="form-control form-control-sm fw-bold pc-num" value="' + totals.total + '" min="0" oninput="calcPosChange()"></div>';
        html += '      <div class="col-5 text-end small pc-num">Thối: <strong class="text-success" id="posChangeText">0đ</strong></div>';
        html += '    </div>';
        html += '  </div>';

        html += '  <div id="posQrHint" class="mb-2' + (isQr ? '' : ' d-none') + ' text-center p-2 border rounded-3 bg-cream small text-espresso">';
        html += '    <i class="bi bi-qr-code-scan text-caramel me-1"></i>Bấm <strong>HIỆN MÃ QR</strong> để khách quét mã VietQR tự động xác nhận.';
        html += '  </div>';

        if (!hasOpenShift) {
            html += '  <div class="alert alert-danger py-1.5 px-2 mb-2 small d-flex justify-content-between align-items-center gap-2">';
            html += '    <span><i class="bi bi-lock-fill me-1"></i>Chưa mở ca làm việc</span>';
            html += '    <a href="' + ctxPath + '/employee/shift?returnTo=pos" class="btn btn-danger btn-sm py-0 px-2 fw-bold text-nowrap">Mở ca &rarr;</a>';
            html += '  </div>';
        }

        html += '  <button type="button" id="posCheckoutBtn" class="btn btn-coffee w-100 py-2 fw-bold"' + (hasItems && hasOpenShift ? '' : ' disabled') + ' onclick="submitPosDraftCheckout()">';
        html += isQr
            ? '<i class="bi bi-qr-code-scan me-1"></i> HIỆN MÃ QR CHUYỂN KHOẢN'
            : '<i class="bi bi-check2-circle me-1"></i> THANH TOÁN TIỀN MẶT &amp; IN BILL';
        html += '  </button>';
        html += '</div>';

        body.innerHTML = html;
        calcPosChange();
    }

    function openNewPosDraftModal() {
        const nextEmpty = state.drafts.find(d => (!d.items || d.items.length === 0));
        if (nextEmpty) {
            selectPosDraft(nextEmpty.id);
        } else {
            showToast('Cả 3 bill đang có món', 'Vui lòng thanh toán hoặc làm trống 1 bill trước.', 'warning');
        }
    }

    function createNewPosDraft(hinhThuc, soBan, phone) {
        const target = state.drafts.find(d => d.id === state.activeId) || state.drafts[0];
        if (!target) return null;
        target.hinhThuc = hinhThuc === 'TAKE_AWAY' ? 'TAKE_AWAY' : 'DINE_IN';
        target.soBan = (soBan || '').trim();
        state.activeId = target.id;
        saveState();
        renderAll();
        if (phone && phone.trim()) {
            lookupCustomerForDraft(target.id, phone.trim());
        }
        return target;
    }

    function handleNewDraftModalSubmit() { return false; }

    function selectPosDraft(draftId) {
        if (state.drafts.some(d => d.id === draftId)) {
            state.activeId = draftId;
            saveState();
            renderAll();
        }
    }

    function deleteActivePosDraft() {
        clearActivePosDraftItems();
    }

    function clearActivePosDraftItems() {
        const draft = getActiveDraft();
        if (!draft || !isDraftDirty(draft)) return;
        const hasItems = draft.items && draft.items.length > 0;
        if (hasItems && !confirm('Làm trống ' + draft.label + '? Tất cả món đang chọn sẽ được xóa.')) return;
        const slotIdx = state.drafts.findIndex(d => d.id === draft.id);
        if (slotIdx >= 0) {
            state.drafts[slotIdx] = createEmptySlot(FIXED_SLOTS[slotIdx]);
        }
        saveState();
        renderAll();
        showToast('Đã làm trống', draft.label + ' đã sẵn sàng cho khách mới.', 'info');
    }

    function ensureActiveDraftForItem() {
        return getActiveDraft() || state.drafts[0] || null;
    }

    function pushItemToActiveDraft(newItem) {
        if (!hasOpenShift) {
            showToast('Chưa mở ca làm việc', 'Vui lòng bấm "Mở ca ngay" trước khi thêm món hoặc bán hàng.', 'danger');
            return false;
        }
        const draft = ensureActiveDraftForItem();
        if (!draft) return false;
        const sig = newItem.sizeId + '|' + (newItem.sugar || '') + '|' + (newItem.ice || '')
            + '|' + (newItem.note || '') + '|' + buildToppingSig(newItem.toppings);
        const existing = draft.items.find(it =>
            (it.sizeId + '|' + (it.sugar || '') + '|' + (it.ice || '') + '|' + (it.note || '') + '|' + buildToppingSig(it.toppings)) === sig
        );
        if (existing) {
            existing.qty = (Number(existing.qty) || 1) + (Number(newItem.qty) || 1);
        } else {
            draft.items.push(newItem);
        }
        saveState();
        renderAll();
        return true;
    }

    function quickAddPosDrink(ev, card) {
        if (ev) ev.stopPropagation();
        if (!card) return;
        const sizeId = Number(card.dataset.firstSizeId || 0);
        if (!sizeId) {
            openPosCustomizeModal(card);
            return;
        }
        const allowSugar = card.dataset.sugar !== 'false';
        const item = {
            drinkId: Number(card.dataset.id || 0),
            drinkName: card.dataset.name || 'Đồ uống',
            sizeId: sizeId,
            sizeName: card.dataset.firstSizeName || 'Tiêu chuẩn',
            basePrice: Number(card.dataset.firstSizePrice || 0),
            sugar: allowSugar ? '100%' : 'Không áp dụng',
            ice: allowSugar ? '100%' : 'Không áp dụng',
            note: '',
            toppings: [],
            toppingTotal: 0,
            qty: 1
        };
        if (pushItemToActiveDraft(item)) {
            showToast('Đã thêm món', item.drinkName + ' → ' + getActiveDraft().label, 'success');
        }
    }

    function openPosCustomizeModal(card) {
        if (!hasOpenShift) {
            showToast('Chưa mở ca làm việc', 'Vui lòng mở ca làm việc trước khi lên đơn bán hàng.', 'danger');
            return;
        }
        if (!card) return;
        currentCustomizeDrink = {
            drinkId: Number(card.dataset.id || 0),
            drinkName: card.dataset.name || 'Tùy biến món'
        };
        document.getElementById('custDrinkTitle').textContent = currentCustomizeDrink.drinkName;
        const thumbEl = document.getElementById('custDrinkThumb');
        if (thumbEl && card.dataset.thumb) {
            thumbEl.src = card.dataset.thumb;
            thumbEl.alt = currentCustomizeDrink.drinkName;
        }
        const allowSugarIce = card.dataset.sugar !== 'false';
        document.getElementById('custSugarIceBox').style.display = allowSugarIce ? '' : 'none';
        document.getElementById('custToppingBox').style.display = card.dataset.topping === 'false' ? 'none' : '';

        document.querySelectorAll('.pos-topping-cb').forEach(cb => cb.checked = false);
        const firstSg = document.querySelector('.pos-sugar-rad');
        if (firstSg) firstSg.checked = true;
        const firstIc = document.querySelector('.pos-ice-rad');
        if (firstIc) firstIc.checked = true;
        document.getElementById('custQty').value = 1;
        document.getElementById('custNote').value = '';

        const sizeGroup = document.getElementById('custSizeGroup');
        sizeGroup.innerHTML = '';
        card.querySelectorAll('.size-opt').forEach(function (opt, idx) {
            const sid = opt.dataset.sizeId;
            const sname = opt.dataset.sizeName;
            const price = opt.dataset.price;
            const id = 'posSizeRad_' + sid;
            const wrap = document.createElement('div');
            wrap.innerHTML =
                '<input type="radio" class="btn-check pos-size-radio" name="idKichCoSp" id="' + id + '" value="' + sid
                + '" data-size-name="' + escHtml(sname) + '" data-price="' + price + '"' + (idx === 0 ? ' checked' : '') + ' onchange="recalcCustModal()">'
                + '<label class="btn btn-outline-coffee rounded-pill px-3" for="' + id + '">' + escHtml(sname) + ' • ' + fmtVnd(price) + '</label>';
            sizeGroup.appendChild(wrap);
        });
        recalcCustModal();
        new bootstrap.Modal(document.getElementById('customizeDrinkModal')).show();
    }

    function submitCustomizeToDraft(ev) {
        if (ev) ev.preventDefault();
        const sizeRad = document.querySelector('.pos-size-radio:checked');
        if (!sizeRad || !currentCustomizeDrink) return false;
        const allowSugarIce = document.getElementById('custSugarIceBox').style.display !== 'none';
        const allowTopping = document.getElementById('custToppingBox').style.display !== 'none';
        const sugarEl = document.querySelector('.pos-sugar-rad:checked');
        const iceEl = document.querySelector('.pos-ice-rad:checked');
        const noteEl = document.getElementById('custNote');
        const qty = Math.max(1, parseInt(document.getElementById('custQty').value || '1', 10) || 1);

        const toppings = [];
        let toppingTotal = 0;
        if (allowTopping) {
            document.querySelectorAll('.pos-topping-cb:checked').forEach(cb => {
                const p = Number(cb.dataset.price || 0);
                toppings.push({ id: Number(cb.value), name: cb.dataset.name || 'Topping', price: p });
                toppingTotal += p;
            });
        }

        const item = {
            drinkId: currentCustomizeDrink.drinkId,
            drinkName: currentCustomizeDrink.drinkName,
            sizeId: Number(sizeRad.value),
            sizeName: sizeRad.dataset.sizeName || 'Size',
            basePrice: Number(sizeRad.dataset.price || 0),
            sugar: allowSugarIce && sugarEl ? sugarEl.value : 'Không áp dụng',
            ice: allowSugarIce && iceEl ? iceEl.value : 'Không áp dụng',
            note: noteEl ? noteEl.value.trim() : '',
            toppings: toppings,
            toppingTotal: toppingTotal,
            qty: qty
        };

        if (pushItemToActiveDraft(item)) {
            const modalEl = document.getElementById('customizeDrinkModal');
            const inst = modalEl ? bootstrap.Modal.getInstance(modalEl) : null;
            if (inst) inst.hide();
            showToast('Đã thêm món', item.drinkName + ' x' + qty + ' → ' + getActiveDraft().label, 'success');
        }
        return false;
    }

    function stepDraftItemQty(idx, delta) {
        const draft = getActiveDraft();
        if (!draft || !draft.items[idx]) return;
        const nextQty = (Number(draft.items[idx].qty) || 1) + delta;
        if (nextQty <= 0) {
            draft.items.splice(idx, 1);
        } else {
            draft.items[idx].qty = nextQty;
        }
        clampDraftPoints(draft);
        saveState();
        renderAll();
    }

    function removeDraftItem(idx) {
        const draft = getActiveDraft();
        if (!draft || !draft.items[idx]) return;
        draft.items.splice(idx, 1);
        clampDraftPoints(draft);
        saveState();
        renderAll();
    }

    function updateActiveDraftMeta(showSavedToast) {
        const draft = getActiveDraft();
        if (!draft) return;
        const svc = document.getElementById('draftServiceSel');
        const tbl = document.getElementById('draftTableInput');
        if (svc) draft.hinhThuc = svc.value === 'TAKE_AWAY' ? 'TAKE_AWAY' : 'DINE_IN';
        if (tbl) draft.soBan = tbl.value.trim();
        saveState();
        renderTabs();
        renderMobileCounters();
        if (showSavedToast) showToast('Đã lưu ghi chú', draft.label + (draft.soBan ? (' • ' + draft.soBan) : ''), 'info');
    }

    function lookupCustomerForDraft(draftId, phone) {
        fetch(ctxPath + '/employee/pos/api/customer?phone=' + encodeURIComponent(phone))
            .then(r => r.json())
            .then(data => {
                const target = state.drafts.find(d => d.id === draftId);
                if (!target) return;
                if (data && data.ok && data.customer) {
                    target.customer = data.customer;
                    target.pointsUsed = 0;
                    saveState();
                    renderAll();
                    showToast('Đã gắn thành viên', data.customer.hoTen + ' (' + data.customer.hangThanhVien + ')', 'success');
                } else {
                    showToast('Không tìm thấy', (data && data.message) || 'Không tìm thấy SĐT thành viên', 'warning');
                }
            })
            .catch(() => showToast('Lỗi kết nối', 'Không thể tra cứu khách hàng.', 'danger'));
    }

    function attachDraftCustomer() {
        const draft = getActiveDraft();
        if (!draft) return;
        const inp = document.getElementById('draftAttachPhoneInput');
        const phone = inp ? inp.value.trim() : '';
        if (!phone) return;
        lookupCustomerForDraft(draft.id, phone);
    }

    function detachDraftCustomer() {
        const draft = getActiveDraft();
        if (!draft) return;
        draft.customer = null;
        draft.pointsUsed = 0;
        saveState();
        renderAll();
    }

    function submitQuickCustomerToDraft(ev) {
        if (ev) ev.preventDefault();
        let draft = getActiveDraft();
        if (!draft) draft = createNewPosDraft('DINE_IN', '', '');
        if (!draft) return false;
        const form = ev.target;
        const body = new URLSearchParams(new FormData(form));
        fetch(ctxPath + '/employee/pos/api/quick-customer', { method: 'POST', body: body })
            .then(r => r.json())
            .then(data => {
                if (data && data.ok && data.customer) {
                    draft.customer = data.customer;
                    draft.pointsUsed = 0;
                    saveState();
                    renderAll();
                    form.reset();
                    const modalEl = document.getElementById('quickCustomerModal');
                    const inst = modalEl ? bootstrap.Modal.getInstance(modalEl) : null;
                    if (inst) inst.hide();
                    showToast('Đã tạo & gắn KH', data.customer.hoTen + ' (đã cấp PIN in bill)', 'success');
                } else {
                    showToast('Lỗi tạo khách hàng', (data && data.message) || 'Dữ liệu không hợp lệ.', 'danger');
                }
            })
            .catch(() => showToast('Lỗi kết nối', 'Không thể tạo khách hàng nhanh.', 'danger'));
        return false;
    }

    function verifyDraftCustomer() {
        const draft = getActiveDraft();
        if (!draft || !draft.customer) return;
        const inp = document.getElementById('draftVerifyInput');
        const code = inp ? inp.value.trim() : '';
        if (!code) return;
        const body = new URLSearchParams();
        body.append('customerId', draft.customer.idKhachHang);
        body.append('verifyCode', code);
        fetch(ctxPath + '/employee/pos/api/verify-customer', { method: 'POST', body: body })
            .then(r => r.json())
            .then(data => {
                if (data && data.ok && data.customer) {
                    draft.customer = data.customer;
                    saveState();
                    renderAll();
                    showToast('Xác thực thành công', 'Có thể đổi điểm thành viên trên đơn này.', 'success');
                } else {
                    showToast('Sai mã xác thực', (data && data.message) || 'Sai mã PIN hoặc 4 số cuối SĐT.', 'danger');
                }
            })
            .catch(() => showToast('Lỗi kết nối', 'Không thể xác thực khách hàng.', 'danger'));
    }

    function redeemDraftPoints() {
        const draft = getActiveDraft();
        if (!draft || !draft.customer) return;
        draft.customer.verified = true;
        const totals = computeDraftTotals(draft);
        if (!draft.items || !draft.items.length || totals.afterVoucher <= 0) {
            showToast('Chưa thể đổi điểm', 'Vui lòng thêm món hợp lệ trước khi đổi điểm.', 'warning');
            return;
        }
        const inp = document.getElementById('draftRedeemInput');
        const pts = Math.max(0, parseInt(inp ? inp.value : '0', 10) || 0);
        const avail = Number(draft.customer.diemKhaDung) || 0;
        if (pts > avail) {
            showToast('Điểm không đủ', 'Khách hiện chỉ có ' + avail + ' điểm.', 'danger');
            return;
        }
        if (pts > totals.maxPointsByRule) {
            draft.pointsUsed = totals.maxUsablePoints;
            saveState();
            renderAll();
            showToast('Giới hạn tối đa 50% sau mã giảm',
                'Chỉ được giảm tối đa 50% sau mã giảm (tối đa ' + totals.maxUsablePoints + ' điểm = ' + fmtVnd(totals.maxUsablePoints * 1000) + ').',
                'warning');
            return;
        }
        draft.pointsUsed = pts;
        saveState();
        renderAll();
        if (pts === 0) {
            showToast('Đã bỏ đổi điểm', 'Không áp dụng trừ điểm trên đơn này.', 'info');
        } else {
            showToast('Đã áp dụng đổi điểm', 'Giảm ' + fmtVnd(computeDraftTotals(draft).pointDiscount), 'success');
        }
    }

    function clearDraftPoints() {
        const draft = getActiveDraft();
        if (!draft) return;
        draft.pointsUsed = 0;
        saveState();
        renderAll();
    }

    function redeemAllDraftPoints() {
        const draft = getActiveDraft();
        if (!draft || !draft.customer) return;
        draft.customer.verified = true;
        const avail = Number(draft.customer.diemKhaDung) || 0;
        if (avail <= 0) return;
        const totals = computeDraftTotals(draft);
        if (!draft.items || !draft.items.length || totals.maxUsablePoints <= 0) {
            showToast('Chưa đủ điều kiện đổi điểm',
                'Giá trị sau Voucher chưa đủ để đổi điểm (tối thiểu 2.000đ để đổi 1 điểm).', 'warning');
            return;
        }
        draft.pointsUsed = totals.maxUsablePoints;
        saveState();
        renderAll();
        showToast('Đã áp tối đa 50% sau Voucher',
            'Dùng ' + totals.maxUsablePoints + ' điểm • Giảm ' + fmtVnd(computeDraftTotals(draft).pointDiscount), 'success');
    }

    function applyDraftVoucher(explicitCode) {
        const draft = getActiveDraft();
        if (!draft) return;
        const inp = document.getElementById('draftVoucherInput');
        const code = (explicitCode || (inp ? inp.value : '') || '').trim();
        if (!code) return;
        const totals = computeDraftTotals(draft);
        const body = new URLSearchParams();
        body.append('voucherCode', code);
        body.append('subtotal', totals.subtotal);
        if (draft.customer) body.append('customerId', draft.customer.idKhachHang);

        fetch(ctxPath + '/employee/pos/api/check-voucher', { method: 'POST', body: body })
            .then(r => r.json())
            .then(data => {
                if (data && data.ok && data.voucher) {
                    draft.voucher = data.voucher;
                    draft.voucherDiscount = data.discount || 0;
                    const clamped = clampDraftPoints(draft);
                    saveState();
                    renderAll();
                    const note = clamped
                        ? (' • Điểm đổi tự điều chỉnh còn ' + computeDraftTotals(draft).pointsUsed + ' điểm (50% sau mã)')
                        : '';
                    showToast('Đã áp mã ' + data.voucher.maCodeKm, 'Giảm ' + fmtVnd(data.discount || 0) + note, 'success');
                } else {
                    showToast('Không áp được mã', (data && data.message) || 'Mã không hợp lệ.', 'warning');
                }
            })
            .catch(() => showToast('Lỗi kết nối', 'Không thể kiểm tra mã khuyến mãi.', 'danger'));
    }

    function pickDraftVoucher(code) {
        const modalEl = document.getElementById('voucherPickerModal');
        const inst = modalEl ? bootstrap.Modal.getInstance(modalEl) : null;
        if (inst) inst.hide();
        applyDraftVoucher(code);
    }

    function removeDraftVoucher() {
        const draft = getActiveDraft();
        if (!draft) return;
        draft.voucher = null;
        draft.voucherDiscount = 0;
        saveState();
        renderAll();
    }

    function setDraftPayMethod(method) {
        const draft = getActiveDraft();
        if (!draft) return;
        draft.payMethod = method === 'QR_TRANSFER' ? 'QR_TRANSFER' : 'CASH';
        saveState();
        renderOrderPanel();
    }

    function buildDraftFormParams(draft, extraFields) {
        const params = new URLSearchParams();
        params.append('draftId', draft.id);
        params.append('hinhThucPhucVu', draft.hinhThuc || 'DINE_IN');
        params.append('soBanTheRung', draft.soBan || '');
        params.append('customerId', draft.customer ? draft.customer.idKhachHang : '0');
        params.append('voucherCode', draft.voucher ? draft.voucher.maCodeKm : '');
        params.append('diemSuDung', String(draft.pointsUsed || 0));
        params.append('phuongThucTt', draft.payMethod || 'CASH');
        const items = draft.items || [];
        params.append('itemCount', String(items.length));
        items.forEach((it, idx) => {
            params.append('itemSizeId_' + idx, String(it.sizeId));
            params.append('itemQty_' + idx, String(it.qty || 1));
            params.append('itemSugar_' + idx, it.sugar || '100%');
            params.append('itemIce_' + idx, it.ice || '100%');
            params.append('itemNote_' + idx, it.note || '');
            params.append('itemToppings_' + idx, buildToppingSig(it.toppings));
        });
        if (extraFields) {
            Object.keys(extraFields).forEach(k => params.append(k, String(extraFields[k])));
        }
        return params;
    }

    function postDraftCheckout(draft, extraFields) {
        const form = document.getElementById('posDraftCheckoutForm');
        if (!form) return;
        form.innerHTML = '';
        const params = buildDraftFormParams(draft, extraFields);
        params.forEach((val, key) => {
            const inp = document.createElement('input');
            inp.type = 'hidden';
            inp.name = key;
            inp.value = val;
            form.appendChild(inp);
        });
        form.submit();
    }

    function submitPosDraftCheckout() {
        if (!hasOpenShift) {
            showToast('Chưa mở ca làm việc', 'Vui lòng mở ca làm việc trước khi thanh toán.', 'danger');
            return;
        }
        const draft = getActiveDraft();
        if (!draft || !draft.items || !draft.items.length) return;
        updateActiveDraftMeta(false);
        const totals = computeDraftTotals(draft);

        if (draft.payMethod === 'QR_TRANSFER' && totals.total > 0) {
            const params = buildDraftFormParams(draft);
            fetch(ctxPath + '/employee/pos/api/prepare-qr', { method: 'POST', body: params })
                .then(r => r.json())
                .then(data => {
                    if (data && data.ok) {
                        openDraftQrModal(data);
                    } else {
                        showToast('Không tạo được QR', (data && data.message) || 'Lỗi tạo mã SePay QR.', 'danger');
                    }
                })
                .catch(() => showToast('Lỗi kết nối', 'Không thể kết nối cổng SePay QR.', 'danger'));
            return;
        }

        const cashEl = document.getElementById('posCashGiven');
        const given = Number(cashEl ? cashEl.value : totals.total);
        if (totals.total > 0 && (isNaN(given) || given < totals.total)) {
            showToast('Tiền khách đưa chưa đủ',
                'Cần thu ' + fmtVnd(totals.total) + ' (còn thiếu ' + fmtVnd(Math.max(0, totals.total - given)) + ').', 'danger');
            if (cashEl) { cashEl.focus(); cashEl.select(); }
            return;
        }
        postDraftCheckout(draft, { tienKhachDua: given, autoPrint: '0' });
    }

    function openDraftQrModal(qrData) {
        qrVerifiedReady = false;
        qrCurrentRef = qrData.ref;
        qrCurrentAmount = qrData.amount;
        document.getElementById('posQrAmount').textContent = fmtVnd(qrData.amount);
        document.getElementById('posQrBankInfo').textContent = qrData.bankInfo || '';
        document.getElementById('posQrCodeDisplay').textContent = qrData.ref;

        const qrImg = document.getElementById('posQrImage');
        delete qrImg.dataset.fallbackUsed;
        qrImg.onerror = function () {
            if (!this.dataset.fallbackUsed && qrData.bankCode && qrData.bankAcc) {
                this.dataset.fallbackUsed = '1';
                this.src = 'https://img.vietqr.io/image/' + encodeURIComponent(qrData.bankCode) + '-' + encodeURIComponent(qrData.bankAcc)
                    + '-compact2.png?amount=' + qrData.amount + '&addInfo=' + encodeURIComponent(qrData.ref);
            }
        };
        qrImg.src = qrData.qrUrl;
        document.getElementById('posQrSuccessOverlay').classList.add('d-none');
        document.getElementById('posQrExpiredOverlay').classList.add('d-none');
        document.getElementById('posQrLoadingStatus').classList.remove('d-none');
        document.getElementById('posQrCheckFeedback').textContent = '';

        bootstrap.Modal.getOrCreateInstance(document.getElementById('posQrModal')).show();
        restartPosQrTimer();
    }

    function restartPosQrTimer() {
        clearInterval(qrCountdownTimer);
        clearInterval(qrPollTimer);
        document.getElementById('posQrExpiredOverlay').classList.add('d-none');
        document.getElementById('posQrLoadingStatus').classList.remove('d-none');
        let left = 120;
        const cdEl = document.getElementById('posQrCountdownText');
        if (cdEl) cdEl.textContent = left;

        qrCountdownTimer = setInterval(function () {
            left--;
            if (cdEl) cdEl.textContent = Math.max(0, left);
            if (left <= 0) {
                clearInterval(qrCountdownTimer);
                clearInterval(qrPollTimer);
                document.getElementById('posQrExpiredOverlay').classList.remove('d-none');
                document.getElementById('posQrLoadingStatus').classList.add('d-none');
            }
        }, 1000);

        pollPosQrStatus(false);
        qrPollTimer = setInterval(function () { pollPosQrStatus(false); }, 3000);
    }

    function pollPosQrStatus(manual) {
        if (!qrCurrentRef || qrCurrentAmount <= 0 || qrVerifiedReady) return;
        const fb = document.getElementById('posQrCheckFeedback');
        if (manual && fb) fb.textContent = 'Đang kiểm tra giao dịch trên SePay...';
        fetch(ctxPath + '/api/sepay/check-status?ref=' + encodeURIComponent(qrCurrentRef) + '&amount=' + qrCurrentAmount)
            .then(r => r.json())
            .then(data => {
                if (data && data.paid) {
                    clearInterval(qrPollTimer);
                    clearInterval(qrCountdownTimer);
                    qrVerifiedReady = true;
                    document.getElementById('posQrLoadingStatus').classList.add('d-none');
                    document.getElementById('posQrSuccessOverlay').classList.remove('d-none');
                    if (fb) fb.textContent = '';
                    try { global.PolyCoffee.playChime(); } catch (_) {}
                    setTimeout(function () {
                        const draft = getActiveDraft();
                        if (draft) {
                            postDraftCheckout(draft, { paymentRef: qrCurrentRef, autoPrint: '1' });
                        }
                    }, 750);
                } else if (manual && fb) {
                    fb.textContent = (data && data.message) ? data.message : 'Chưa thấy giao dịch chuyển khoản mới.';
                }
            })
            .catch(() => { if (manual && fb) fb.textContent = 'Lỗi kết nối kiểm tra SePay.'; });
    }

    function cancelPosQrPayment() {
        clearInterval(qrPollTimer);
        clearInterval(qrCountdownTimer);
        const modalEl = document.getElementById('posQrModal');
        const inst = modalEl ? bootstrap.Modal.getInstance(modalEl) : null;
        if (inst) inst.hide();
    }

    function checkPosQrNow() { pollPosQrStatus(true); }

    function getPosPayTotal() {
        const el = document.getElementById('posPayTotal');
        return el ? Number(el.dataset.total || 0) : 0;
    }
    function setCash(amt) {
        const el = document.getElementById('posCashGiven');
        if (el) { el.value = amt; calcPosChange(); }
    }
    function setExactCash() { setCash(getPosPayTotal()); }
    function calcPosChange() {
        const total = getPosPayTotal();
        const cashEl = document.getElementById('posCashGiven');
        const changeEl = document.getElementById('posChangeText');
        if (!cashEl || !changeEl) return;
        const given = Number(cashEl.value || 0);
        if (given < total) {
            changeEl.className = 'text-danger';
            changeEl.textContent = 'Thiếu ' + fmtVnd(total - given);
        } else {
            changeEl.className = 'text-success';
            changeEl.textContent = fmtVnd(given - total);
        }
    }

    function stepCustQty(delta) {
        const el = document.getElementById('custQty');
        el.value = Math.max(1, (parseInt(el.value || '1', 10) || 1) + delta);
        recalcCustModal();
    }
    function recalcCustModal() {
        const sel = document.querySelector('.pos-size-radio:checked');
        const base = sel ? Number(sel.dataset.price || 0) : 0;
        let tp = 0;
        document.querySelectorAll('.pos-topping-cb:checked').forEach(cb => tp += Number(cb.dataset.price || 0));
        const qty = Math.max(1, parseInt(document.getElementById('custQty').value || '1', 10) || 1);
        document.getElementById('custTotalPreview').textContent = fmtVnd((base + tp) * qty);
    }

    function initPosDrafts(ctx, clearedDraftId, shiftOpen) {
        ctxPath = ctx || '';
        hasOpenShift = (shiftOpen !== false);
        loadState();
        if (clearedDraftId) {
            const idx = state.drafts.findIndex(d => d.id === clearedDraftId);
            if (idx >= 0) {
                state.drafts[idx] = createEmptySlot(FIXED_SLOTS[idx]);
                state.activeId = FIXED_SLOTS[idx].id;
            }
            saveState();
            try {
                const url = new URL(window.location.href);
                url.searchParams.delete('clearedDraft');
                window.history.replaceState({}, '', url.toString());
            } catch (_) {}
        }
        const vModal = document.getElementById('voucherPickerModal');
        if (vModal && !vModal.dataset.minBound) {
            vModal.dataset.minBound = '1';
            vModal.addEventListener('show.bs.modal', function () {
                const sub = computeDraftTotals(getActiveDraft()).subtotal;
                vModal.querySelectorAll('.pos-voucher-pick-btn').forEach(function (btn) {
                    const minOrder = Number(btn.dataset.min || 0);
                    const ok = sub >= minOrder;
                    btn.disabled = !ok;
                    btn.textContent = ok ? 'Áp dụng' : 'Chưa đủ đơn';
                });
            });
        }
        renderAll();
    }

    global.initPosDrafts = initPosDrafts;
    global.openNewPosDraftModal = openNewPosDraftModal;
    global.handleNewDraftModalSubmit = handleNewDraftModalSubmit;
    global.selectPosDraft = selectPosDraft;
    global.deleteActivePosDraft = deleteActivePosDraft;
    global.clearActivePosDraftItems = clearActivePosDraftItems;
    global.quickAddPosDrink = quickAddPosDrink;
    global.openPosCustomizeModal = openPosCustomizeModal;
    global.submitCustomizeToDraft = submitCustomizeToDraft;
    global.stepDraftItemQty = stepDraftItemQty;
    global.removeDraftItem = removeDraftItem;
    global.updateActiveDraftMeta = updateActiveDraftMeta;
    global.attachDraftCustomer = attachDraftCustomer;
    global.detachDraftCustomer = detachDraftCustomer;
    global.submitQuickCustomerToDraft = submitQuickCustomerToDraft;
    global.verifyDraftCustomer = verifyDraftCustomer;
    global.redeemDraftPoints = redeemDraftPoints;
    global.clearDraftPoints = clearDraftPoints;
    global.redeemAllDraftPoints = redeemAllDraftPoints;
    global.applyDraftVoucher = applyDraftVoucher;
    global.pickDraftVoucher = pickDraftVoucher;
    global.removeDraftVoucher = removeDraftVoucher;
    global.setDraftPayMethod = setDraftPayMethod;
    global.submitPosDraftCheckout = submitPosDraftCheckout;
    global.restartPosQrTimer = restartPosQrTimer;
    global.checkPosQrNow = checkPosQrNow;
    global.cancelPosQrPayment = cancelPosQrPayment;
    global.setCash = setCash;
    global.setExactCash = setExactCash;
    global.calcPosChange = calcPosChange;
    global.stepCustQty = stepCustQty;
    global.recalcCustModal = recalcCustModal;
})(window);
