/**
 * PolyCoffee POS Draft Engine — luu don nhap cuc bo bang localStorage (toi da 3 don cho),
 * chi ghi xuong CSDL SQL Server khi thanh toan hoan tat (Tien mat hoac SePay QR da nhan tien).
 */
(function (global) {
    'use strict';

    const STORAGE_KEY = 'polycoffee_pos_drafts_v1';
    const MAX_DRAFTS = 3;

    let ctxPath = '';
    let state = { seq: 1, activeId: null, drafts: [] };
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

    function loadState() {
        try {
            const raw = localStorage.getItem(STORAGE_KEY);
            if (raw) {
                const parsed = JSON.parse(raw);
                if (parsed && Array.isArray(parsed.drafts)) {
                    state = {
                        seq: Number(parsed.seq) || 1,
                        activeId: parsed.activeId || (parsed.drafts[0] ? parsed.drafts[0].id : null),
                        drafts: parsed.drafts.slice(0, MAX_DRAFTS)
                    };
                    if (state.activeId && !state.drafts.some(d => d.id === state.activeId)) {
                        state.activeId = state.drafts[0] ? state.drafts[0].id : null;
                    }
                    return;
                }
            }
        } catch (_) {}
        state = { seq: 1, activeId: null, drafts: [] };
    }

    function saveState() {
        try {
            localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
        } catch (_) {}
    }

    function getActiveDraft() {
        if (!state.activeId) return null;
        return state.drafts.find(d => d.id === state.activeId) || null;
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

        let pointsUsed = 0;
        let pointDiscount = 0;
        if (draft.customer && draft.customer.verified && (Number(draft.pointsUsed) || 0) > 0 && subtotal > voucherDiscount) {
            const avail = Number(draft.customer.diemKhaDung) || 0;
            const afterVoucher = Math.max(0, subtotal - voucherDiscount);
            pointsUsed = Math.min(Math.min(Number(draft.pointsUsed), avail), Math.floor(afterVoucher / 1000));
            pointDiscount = pointsUsed * 1000;
        }

        const total = Math.max(0, subtotal - voucherDiscount - pointDiscount);
        return { cups, subtotal, voucherDiscount, voucherValid, pointsUsed, pointDiscount, total };
    }

    function renderAll() {
        renderTabs();
        renderOrderPanel();
        renderMobileCounters();
    }

    function renderTabs() {
        const box = document.getElementById('posDraftTabs');
        if (!box) return;
        let html = '<button type="button" class="btn btn-sm btn-coffee fw-bold flex-shrink-0" onclick="openNewPosDraftModal()">'
            + '<i class="bi bi-plus-lg me-1"></i>Đơn mới <span class="opacity-75 pc-num">(' + state.drafts.length + '/' + MAX_DRAFTS + ')</span>'
            + '</button>';
        state.drafts.forEach(d => {
            const isActive = d.id === state.activeId;
            const cups = (d.items || []).reduce((s, it) => s + (Number(it.qty) || 1), 0);
            const tbl = d.soBan ? (' • ' + escHtml(d.soBan)) : '';
            html += '<button type="button" class="btn btn-sm flex-shrink-0 '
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
                    + ' • ' + totals.cups + ' ly <span class="opacity-75">(nháp)</span>';
            } else {
                barLabelEl.textContent = 'Chưa mở đơn • Chạm + để tạo đơn nháp';
            }
        }
        const barTotalEl = document.getElementById('posMobBarTotal');
        if (barTotalEl) barTotalEl.textContent = fmtVnd(totals.total);
        const barBtnEl = document.getElementById('posMobBarViewBtn');
        if (barBtnEl) barBtnEl.innerHTML = 'Xem đơn (' + totals.cups + ') <i class="bi bi-arrow-right ms-1"></i>';
    }

    function renderOrderPanel() {
        const body = document.getElementById('posDraftPanelBody');
        if (!body) return;
        const draft = getActiveDraft();
        if (!draft) {
            body.innerHTML =
                '<div class="p-4 text-center my-auto">'
                + '  <div class="rounded-circle bg-cream d-inline-flex align-items-center justify-content-center mb-3" style="width:68px;height:68px;">'
                + '    <i class="bi bi-receipt fs-2 text-coffee"></i>'
                + '  </div>'
                + '  <h6 class="fw-bold text-espresso">Sẵn sàng nhận đơn mới</h6>'
                + '  <p class="small text-muted mb-3">'
                + '    Đơn nháp được lưu cục bộ trên trình duyệt (tối đa <strong>' + MAX_DRAFTS + ' đơn</strong>), chỉ lưu vào SQL Server khi thanh toán xong để không tạo mã rác.'
                + '  </p>'
                + '  <div class="p-3 rounded-4 bg-cream border text-start small mx-auto" style="max-width:300px;">'
                + '    <div class="fw-bold text-espresso mb-2"><i class="bi bi-keyboard me-1 text-caramel"></i>Phím tắt thu ngân</div>'
                + '    <div class="d-flex justify-content-between py-1 border-bottom"><span>Tìm nhanh món</span><kbd>/</kbd></div>'
                + '    <div class="d-flex justify-content-between py-1 border-bottom"><span>Báo hết món</span><kbd>F8</kbd></div>'
                + '    <div class="d-flex justify-content-between pt-1"><span>Bảng phím tắt</span><kbd>F1</kbd></div>'
                + '  </div>'
                + '</div>';
            return;
        }

        const totals = computeDraftTotals(draft);
        const hasItems = draft.items && draft.items.length > 0;
        const isQr = draft.payMethod === 'QR_TRANSFER';

        let html = '<div class="p-2 border-bottom bg-light">';
        html += '<div class="d-flex justify-content-between align-items-center mb-1">';
        html += '  <span class="small fw-bold text-espresso">' + escHtml(draft.label) + ' <span class="badge bg-warning-subtle text-warning-emphasis border ms-1">Nháp máy</span></span>';
        html += '  <div class="d-flex align-items-center gap-2">';
        if (hasItems) {
            html += '<button type="button" class="btn btn-link btn-sm text-warning-emphasis p-0 text-decoration-none" onclick="clearActivePosDraftItems()"><i class="bi bi-eraser me-1"></i>Xóa tất cả</button>';
        }
        html += '    <button type="button" class="btn btn-link btn-sm text-danger p-0 text-decoration-none" onclick="deleteActivePosDraft()">Hủy đơn</button>';
        html += '  </div>';
        html += '</div>';

        html += '<div class="d-flex gap-1 mb-2">';
        html += '  <select id="draftServiceSel" class="form-select form-select-sm" onchange="updateActiveDraftMeta()">'
            + '    <option value="DINE_IN"' + (draft.hinhThuc === 'DINE_IN' ? ' selected' : '') + '>Tại quán</option>'
            + '    <option value="TAKE_AWAY"' + (draft.hinhThuc === 'TAKE_AWAY' ? ' selected' : '') + '>Mang đi</option>'
            + '  </select>';
        html += '  <input type="text" id="draftTableInput" class="form-control form-control-sm" value="' + escHtml(draft.soBan || '') + '" placeholder="Bàn / Thẻ rung" onchange="updateActiveDraftMeta()">';
        html += '  <button type="button" class="btn btn-sm btn-outline-secondary text-nowrap" onclick="updateActiveDraftMeta(true)">Lưu</button>';
        html += '</div>';

        if (draft.customer) {
            const c = draft.customer;
            const pts = Number(c.diemKhaDung) || 0;
            html += '<div class="d-flex justify-content-between align-items-center bg-white border rounded-3 px-2 py-1 small">';
            html += '  <div>';
            html += '    <i class="bi bi-person-check-fill text-success"></i> <strong>' + escHtml(c.hoTen) + '</strong>';
            html += '    <span class="badge bg-caramel-soft text-espresso ms-1">' + escHtml(c.hangThanhVien) + '</span>';
            if (c.verified) html += ' <span class="badge text-bg-success ms-1">Đã xác thực</span>';
            html += '    <div class="text-muted pc-num" style="font-size:0.75rem;">' + escHtml(c.soDienThoai) + ' • Có <strong>' + pts + '</strong> điểm (= ' + fmtVnd(pts * 1000) + ')</div>';
            html += '  </div>';
            html += '  <button type="button" class="btn btn-sm btn-outline-secondary py-0 px-1" title="Gỡ khách" onclick="detachDraftCustomer()">&times;</button>';
            html += '</div>';
            if (pts > 0) {
                if (c.verified) {
                    html += '<div class="d-flex gap-1 mt-1">';
                    html += '  <input type="number" id="draftRedeemInput" min="0" max="' + pts + '" value="' + (Number(draft.pointsUsed) || 0) + '" class="form-control form-control-sm" placeholder="Điểm đổi">';
                    html += '  <button type="button" class="btn btn-sm btn-outline-coffee text-nowrap" onclick="redeemDraftPoints()">Đổi điểm</button>';
                    html += '</div>';
                } else {
                    html += '<div class="d-flex gap-1 mt-1">';
                    html += '  <input type="text" id="draftVerifyInput" class="form-control form-control-sm" placeholder="PIN 6 số hoặc 4 số cuối SĐT...">';
                    html += '  <button type="button" class="btn btn-sm btn-caramel text-nowrap" onclick="verifyDraftCustomer()">Xác thực</button>';
                    html += '</div>';
                }
            }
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
        html += '  <div class="d-flex gap-1 mb-2">';
        html += '    <input type="text" id="draftVoucherInput" class="form-control form-control-sm text-uppercase" value="' + escHtml(draft.voucher ? draft.voucher.maCodeKm : '') + '" placeholder="Nhập mã Voucher..." onkeydown="if(event.key===\'Enter\'){event.preventDefault();applyDraftVoucher();}">';
        html += '    <button type="button" class="btn btn-sm btn-outline-coffee text-nowrap" onclick="applyDraftVoucher()">Áp mã</button>';
        if (draft.voucher) {
            html += '    <button type="button" class="btn btn-sm btn-outline-danger" onclick="removeDraftVoucher()" title="Gỡ mã"><i class="bi bi-x"></i></button>';
        }
        html += '    <button type="button" class="btn btn-sm btn-outline-secondary" data-bs-toggle="modal" data-bs-target="#voucherPickerModal" title="Chọn mã"><i class="bi bi-ticket-perforated"></i></button>';
        html += '  </div>';

        if (draft.voucher && !totals.voucherValid && hasItems) {
            html += '  <div class="small text-warning-emphasis mb-1"><i class="bi bi-info-circle me-1"></i>Mã ' + escHtml(draft.voucher.maCodeKm) + ' cần đơn tối thiểu ' + fmtVnd(draft.voucher.donToiThieu) + '</div>';
        }

        html += '  <div class="small mb-2 pc-num">';
        html += '    <div class="d-flex justify-content-between"><span class="text-muted">Tạm tính món:</span><span class="fw-semibold">' + fmtVnd(totals.subtotal) + '</span></div>';
        if (totals.voucherDiscount > 0) {
            html += '    <div class="d-flex justify-content-between text-success"><span>Giảm Voucher (' + escHtml(draft.voucher.maCodeKm) + '):</span><span>-' + fmtVnd(totals.voucherDiscount) + '</span></div>';
        }
        if (totals.pointDiscount > 0) {
            html += '    <div class="d-flex justify-content-between text-success"><span>Đổi điểm (' + totals.pointsUsed + 'đ):</span><span>-' + fmtVnd(totals.pointDiscount) + '</span></div>';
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
        html += '    <i class="bi bi-qr-code-scan text-caramel me-1"></i>Bấm <strong>HIỆN MÃ QR</strong> — chỉ khi tiền vào SePay mới lưu hóa đơn xuống CSDL!';
        html += '  </div>';

        html += '  <button type="button" id="posCheckoutBtn" class="btn btn-coffee w-100 py-2 fw-bold"' + (hasItems ? '' : ' disabled') + ' onclick="submitPosDraftCheckout()">';
        html += isQr
            ? '<i class="bi bi-qr-code-scan me-1"></i> HIỆN MÃ QR CHUYỂN KHOẢN'
            : '<i class="bi bi-check2-circle me-1"></i> THANH TOÁN TIỀN MẶT &amp; IN BILL';
        html += '  </button>';
        html += '</div>';

        body.innerHTML = html;
        calcPosChange();
    }

    function openNewPosDraftModal() {
        if (state.drafts.length >= MAX_DRAFTS) {
            showToast('Giới hạn ' + MAX_DRAFTS + ' đơn chờ',
                'Mỗi máy POS tối đa ' + MAX_DRAFTS + ' đơn nháp. Hãy thanh toán hoặc hủy bớt đơn hiện có.', 'warning');
            return;
        }
        const modalEl = document.getElementById('newBillModal');
        if (modalEl) bootstrap.Modal.getOrCreateInstance(modalEl).show();
    }

    function createNewPosDraft(hinhThuc, soBan, phone) {
        if (state.drafts.length >= MAX_DRAFTS) {
            showToast('Giới hạn ' + MAX_DRAFTS + ' đơn chờ',
                'Mỗi máy POS tối đa ' + MAX_DRAFTS + ' đơn nháp. Hãy thanh toán hoặc hủy bớt đơn hiện có.', 'warning');
            return null;
        }
        const seqNum = state.seq++;
        const draft = {
            id: 'D_' + Date.now() + '_' + seqNum,
            label: 'Đơn #' + seqNum,
            hinhThuc: hinhThuc === 'TAKE_AWAY' ? 'TAKE_AWAY' : 'DINE_IN',
            soBan: (soBan || '').trim(),
            customer: null,
            pointsUsed: 0,
            voucher: null,
            voucherDiscount: 0,
            payMethod: 'CASH',
            items: []
        };
        state.drafts.push(draft);
        state.activeId = draft.id;
        saveState();
        renderAll();

        if (phone && phone.trim()) {
            lookupCustomerForDraft(draft.id, phone.trim());
        }
        return draft;
    }

    function handleNewDraftModalSubmit(ev) {
        if (ev) ev.preventDefault();
        const svc = document.getElementById('newDraftService');
        const tbl = document.getElementById('newDraftTable');
        const ph = document.getElementById('newDraftPhone');
        const draft = createNewPosDraft(svc ? svc.value : 'DINE_IN', tbl ? tbl.value : '', ph ? ph.value : '');
        const modalEl = document.getElementById('newBillModal');
        const inst = modalEl ? bootstrap.Modal.getInstance(modalEl) : null;
        if (inst) inst.hide();
        if (draft) {
            if (tbl) tbl.value = '';
            if (ph) ph.value = '';
            if (window.innerWidth < 1100 && typeof global.setPosMobileView === 'function') {
                global.setPosMobileView('order');
            }
        }
        return false;
    }

    function selectPosDraft(draftId) {
        if (state.drafts.some(d => d.id === draftId)) {
            state.activeId = draftId;
            saveState();
            renderAll();
        }
    }

    function deleteActivePosDraft() {
        const draft = getActiveDraft();
        if (!draft) return;
        const hasItems = draft.items && draft.items.length > 0;
        if (hasItems && !confirm('Hủy ' + draft.label + '? Các món đã chọn sẽ bị xóa khỏi màn hình (không lưu hóa đơn hủy vào CSDL).')) {
            return;
        }
        state.drafts = state.drafts.filter(d => d.id !== draft.id);
        state.activeId = state.drafts[0] ? state.drafts[0].id : null;
        saveState();
        renderAll();
    }

    function clearActivePosDraftItems() {
        const draft = getActiveDraft();
        if (!draft || !draft.items || !draft.items.length) return;
        if (!confirm('Xóa tất cả món khỏi ' + draft.label + '?')) return;
        draft.items = [];
        draft.voucher = null;
        draft.voucherDiscount = 0;
        draft.pointsUsed = 0;
        saveState();
        renderAll();
        showToast('Đã dọn trống', 'Đã xóa tất cả món trong ' + draft.label + '.', 'info');
    }

    function ensureActiveDraftForItem() {
        let draft = getActiveDraft();
        if (draft) return draft;
        if (state.drafts.length > 0) {
            state.activeId = state.drafts[0].id;
            saveState();
            return state.drafts[0];
        }
        return createNewPosDraft('DINE_IN', '', '');
    }

    function pushItemToActiveDraft(newItem) {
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
        saveState();
        renderAll();
    }

    function removeDraftItem(idx) {
        const draft = getActiveDraft();
        if (!draft || !draft.items[idx]) return;
        draft.items.splice(idx, 1);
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
        if (!draft || !draft.customer || !draft.customer.verified) return;
        const inp = document.getElementById('draftRedeemInput');
        const pts = Math.max(0, parseInt(inp ? inp.value : '0', 10) || 0);
        const avail = Number(draft.customer.diemKhaDung) || 0;
        if (pts > avail) {
            showToast('Điểm không đủ', 'Khách hiện chỉ có ' + avail + ' điểm.', 'danger');
            return;
        }
        draft.pointsUsed = pts;
        saveState();
        renderAll();
        showToast('Đã áp dụng đổi điểm', 'Giảm ' + fmtVnd(computeDraftTotals(draft).pointDiscount), 'success');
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
                    saveState();
                    renderAll();
                    showToast('Đã áp mã ' + data.voucher.maCodeKm, 'Giảm ' + fmtVnd(data.discount || 0), 'success');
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

    function initPosDrafts(ctx, clearedDraftId) {
        ctxPath = ctx || '';
        loadState();
        if (clearedDraftId) {
            state.drafts = state.drafts.filter(d => d.id !== clearedDraftId);
            if (!state.drafts.some(d => d.id === state.activeId)) {
                state.activeId = state.drafts[0] ? state.drafts[0].id : null;
            }
            saveState();
            try {
                const url = new URL(window.location.href);
                url.searchParams.delete('clearedDraft');
                window.history.replaceState({}, '', url.toString());
            } catch (_) {}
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
