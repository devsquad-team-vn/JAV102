/* PolyCoffee Shared Client Utilities v202608 — V22 Icon Rail, Rolling Counters & Collapsible Mobile Tables */
(function (window) {
    'use strict';

    window.PolyCoffee = {
        formatVnd: function (num) {
            const val = Math.max(0, Math.round(Number(num) || 0));
            return val.toLocaleString('vi-VN') + 'đ';
        },

        copyText: function (text, label) {
            if (!text) return;
            const okMsg = label ? ('Đã sao chép ' + label + ': ' + text) : ('Đã sao chép mã: ' + text);
            if (navigator.clipboard && navigator.clipboard.writeText) {
                navigator.clipboard.writeText(text).then(function () {
                    window.PolyCoffee.showToast('Sao chép thành công', okMsg, 'success');
                }).catch(function () {
                    window.PolyCoffee.showToast('Mã ưu đãi', text, 'info');
                });
            } else {
                window.PolyCoffee.showToast('Mã ưu đãi', text, 'info');
            }
        },

        toggleAdminSidebar: function () {
            const sb = document.getElementById('adminSidebar');
            const bd = document.getElementById('adminSidebarBackdrop');
            if (!sb) return;
            const opening = !sb.classList.contains('show');
            sb.classList.toggle('show', opening);
            if (bd) bd.classList.toggle('show', opening);
        },

        toggleSidebarRail: function () {
            const sb = document.getElementById('adminSidebar');
            if (!sb) return;
            const willCollapse = !sb.classList.contains('rail-collapsed');
            sb.classList.toggle('rail-collapsed', willCollapse);
            try {
                localStorage.setItem('pc_rail_expanded', willCollapse ? '0' : '1');
            } catch (e) {}
            const icon = document.getElementById('pcRailToggleIcon');
            if (icon) {
                icon.className = willCollapse ? 'bi bi-layout-sidebar' : 'bi bi-layout-sidebar-inset';
            }
            const tip = document.getElementById('pcRailTooltip');
            if (tip) tip.classList.remove('show');
        },

        initSidebarRail: function () {
            const sb = document.getElementById('adminSidebar');
            if (!sb) return;
            let expanded = false;
            try {
                expanded = localStorage.getItem('pc_rail_expanded') === '1';
            } catch (e) {}
            sb.classList.toggle('rail-collapsed', !expanded);
            const icon = document.getElementById('pcRailToggleIcon');
            if (icon) {
                icon.className = expanded ? 'bi bi-layout-sidebar-inset' : 'bi bi-layout-sidebar';
            }

            let tip = document.getElementById('pcRailTooltip');
            if (!tip) {
                tip = document.createElement('div');
                tip.id = 'pcRailTooltip';
                tip.className = 'pc-rail-tooltip';
                document.body.appendChild(tip);
            }
            const hideTip = function () { tip.classList.remove('show'); };
            sb.querySelectorAll('[data-tooltip]').forEach(function (el) {
                const showTip = function () {
                    if (window.innerWidth < 992 || !sb.classList.contains('rail-collapsed')) return;
                    const text = el.getAttribute('data-tooltip');
                    if (!text) return;
                    const rect = el.getBoundingClientRect();
                    tip.textContent = text;
                    tip.style.top = (rect.top + rect.height / 2) + 'px';
                    tip.style.left = (rect.right + 12) + 'px';
                    tip.classList.add('show');
                };
                el.addEventListener('mouseenter', showTip);
                el.addEventListener('focus', showTip);
                el.addEventListener('mouseleave', hideTip);
                el.addEventListener('blur', hideTip);
            });
            sb.addEventListener('scroll', hideTip);
        },

        initRollingCounters: function () {
            const els = document.querySelectorAll('[data-count-to]');
            if (!els.length) return;
            const reduced = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
            els.forEach(function (el) {
                const target = Math.max(0, Math.round(Number(el.dataset.countTo || 0)));
                const suffix = el.dataset.countSuffix || '';
                const fmt = el.dataset.countFmt || 'int';
                const renderVal = function (val) {
                    const num = Math.round(val);
                    el.textContent = (fmt === 'vnd' ? num.toLocaleString('vi-VN') + 'đ' : num.toLocaleString('vi-VN') + suffix);
                };
                if (reduced || target === 0) {
                    renderVal(target);
                    return;
                }
                const duration = 680;
                const start = performance.now();
                const step = function (now) {
                    const p = Math.min(1, (now - start) / duration);
                    const eased = 1 - Math.pow(1 - p, 3);
                    renderVal(target * eased);
                    if (p < 1) {
                        requestAnimationFrame(step);
                    } else {
                        renderVal(target);
                    }
                };
                requestAnimationFrame(step);
            });
        },

        initCollapsibleTables: function () {
            document.querySelectorAll('table.table-poly').forEach(function (table) {
                if (table.dataset.noCollapse === 'true' || table.dataset.pcInit === '1') return;
                const wrap = table.closest('.table-responsive');
                if (wrap) wrap.classList.add('pc-collapsible-wrap');
                table.classList.add('pc-collapsible-table');
                table.dataset.pcInit = '1';

                const headers = Array.from(table.querySelectorAll('thead th')).map(function (th) {
                    return (th.textContent || '').trim();
                });

                const rows = table.querySelectorAll('tbody tr');
                rows.forEach(function (tr) {
                    const cells = Array.from(tr.children).filter(function (el) { return el.tagName === 'TD'; });
                    if (cells.length === 1 && cells[0].hasAttribute('colspan')) {
                        tr.classList.add('pc-empty-row');
                        return;
                    }
                    if (cells.length <= 2) return;

                    let primaryAssigned = false;
                    let metaAssigned = false;
                    let hiddenCount = 0;

                    cells.forEach(function (td, idx) {
                        const hdr = (headers[idx] || '').trim();
                        const hdrLow = hdr.toLowerCase();
                        td.setAttribute('data-label', hdr || ('Mục ' + (idx + 1)));

                        const roleOverride = td.dataset.colRole;
                        if (roleOverride === 'stt' || hdrLow === 'stt' || hdrLow === '#') {
                            td.classList.add('pc-td-stt');
                            return;
                        }
                        if (roleOverride === 'thumb' || hdrLow === 'ảnh') {
                            td.classList.add('pc-td-thumb');
                            return;
                        }
                        if (roleOverride === 'actions' || (idx === cells.length - 1 && (hdrLow.includes('hành động') || hdrLow.includes('thao tác') || td.querySelector('.action-group, a.btn, button[type="submit"]')))) {
                            td.classList.add('pc-td-actions');
                            hiddenCount++;
                            return;
                        }
                        if (roleOverride === 'detail') {
                            td.classList.add('pc-td-detail');
                            hiddenCount++;
                            return;
                        }
                        if (roleOverride === 'primary' || (!primaryAssigned && !roleOverride)) {
                            td.classList.add('pc-td-primary');
                            primaryAssigned = true;
                            return;
                        }
                        if (roleOverride === 'meta' || (!metaAssigned && (hdrLow.includes('trạng thái') || hdrLow.includes('tổng thanh toán') || hdrLow.includes('giá')) && idx <= cells.length - 2)) {
                            td.classList.add('pc-td-meta');
                            metaAssigned = true;
                            return;
                        }
                        td.classList.add('pc-td-detail');
                        hiddenCount++;
                    });

                    // Ensure right-side summary badge exists in collapsed state
                    if (!metaAssigned) {
                        const candidate = cells.slice(1, -1).find(function (c) {
                            return c.classList.contains('pc-td-detail') && c.querySelector('.badge, code, strong');
                        });
                        if (candidate) {
                            candidate.classList.remove('pc-td-detail');
                            candidate.classList.add('pc-td-meta');
                            hiddenCount = Math.max(0, hiddenCount - 1);
                        }
                    }

                    if (hiddenCount > 0) {
                        const btn = document.createElement('button');
                        btn.type = 'button';
                        btn.className = 'pc-row-expand-btn';
                        btn.setAttribute('aria-expanded', 'false');
                        btn.setAttribute('aria-label', 'Xem đầy đủ thông tin');
                        btn.innerHTML = '<i class="bi bi-chevron-down"></i>';
                        tr.appendChild(btn);

                        const hint = document.createElement('div');
                        hint.className = 'pc-row-tap-hint';
                        hint.innerHTML = '<i class="bi bi-arrows-expand"></i><span>Chạm để xem chi tiết &amp; thao tác (' + hiddenCount + ' mục)</span>';
                        tr.appendChild(hint);

                        const toggleFn = function () {
                            const expanded = tr.classList.toggle('pc-row-expanded');
                            btn.setAttribute('aria-expanded', expanded ? 'true' : 'false');
                        };
                        btn.addEventListener('click', function (ev) {
                            ev.stopPropagation();
                            toggleFn();
                        });
                        tr.addEventListener('click', function (ev) {
                            if (window.innerWidth >= 992) return;
                            if (ev.target.closest('a, button, input, select, textarea, label, form')) return;
                            toggleFn();
                        });
                    }
                });
            });
        },

        showToast: function (title, message, variant) {
            let stack = document.getElementById('pcToastStack');
            if (!stack) {
                stack = document.createElement('div');
                stack.id = 'pcToastStack';
                stack.className = 'pc-toast-container';
                stack.style.top = 'auto';
                stack.style.right = 'auto';
                stack.style.bottom = '18px';
                stack.style.left = '18px';
                document.body.appendChild(stack);
            }
            const tone = variant || 'warning';
            const el = document.createElement('div');
            el.className = 'toast show align-items-center text-bg-' + tone + ' border-0 shadow';
            el.setAttribute('role', 'alert');

            const row = document.createElement('div');
            row.className = 'd-flex';
            const body = document.createElement('div');
            body.className = 'toast-body';
            const titleEl = document.createElement('strong');
            titleEl.textContent = title || '';
            const msgEl = document.createElement('div');
            msgEl.className = 'small';
            msgEl.textContent = message || '';
            body.appendChild(titleEl);
            body.appendChild(msgEl);

            const closeBtn = document.createElement('button');
            closeBtn.type = 'button';
            closeBtn.className = 'btn-close btn-close-white me-2 m-auto';
            closeBtn.setAttribute('data-bs-dismiss', 'toast');

            row.appendChild(body);
            row.appendChild(closeBtn);
            el.appendChild(row);
            stack.appendChild(el);
            setTimeout(function () {
                if (el.parentNode) el.parentNode.removeChild(el);
            }, 6000);
        },

        playChime: function () {
            try {
                const AudioCtx = window.AudioContext || window.webkitAudioContext;
                if (!AudioCtx) return;
                const ctx = new AudioCtx();
                const osc = ctx.createOscillator();
                const gain = ctx.createGain();
                osc.type = 'sine';
                osc.frequency.setValueAtTime(880, ctx.currentTime);
                osc.frequency.setValueAtTime(1174, ctx.currentTime + 0.11);
                gain.gain.setValueAtTime(0.08, ctx.currentTime);
                gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + 0.35);
                osc.connect(gain);
                gain.connect(ctx.destination);
                osc.start();
                osc.stop(ctx.currentTime + 0.36);
            } catch (e) {}
        },

        connectOrderSocket: function (contextPath, onEvent, onStatusChange) {
            const proto = window.location.protocol === 'https:' ? 'wss://' : 'ws://';
            const url = proto + window.location.host + (contextPath || '') + '/ws/orders';
            let ws;
            try {
                ws = new WebSocket(url);
                ws.onopen = function () { if (onStatusChange) onStatusChange(true); };
                ws.onclose = function () { if (onStatusChange) onStatusChange(false); };
                ws.onmessage = function (ev) {
                    try {
                        const data = JSON.parse(ev.data);
                        if (onEvent) onEvent(data);
                    } catch (e) {}
                };
            } catch (e) {
                if (onStatusChange) onStatusChange(false);
            }
            return ws;
        }
    };

    document.addEventListener('DOMContentLoaded', function () {
        window.PolyCoffee.initSidebarRail();
        window.PolyCoffee.initCollapsibleTables();
        window.PolyCoffee.initRollingCounters();

        document.querySelectorAll('.alert-success.alert-dismissible, .alert-info.alert-dismissible').forEach(function (al) {
            setTimeout(function () {
                try {
                    if (window.bootstrap && window.bootstrap.Alert) {
                        window.bootstrap.Alert.getOrCreateInstance(al).close();
                    } else if (al.parentNode) {
                        al.parentNode.removeChild(al);
                    }
                } catch (err) {
                    if (al.parentNode) al.parentNode.removeChild(al);
                }
            }, 6000);
        });

        document.addEventListener('submit', function (e) {
            if (e.defaultPrevented) return;
            const form = e.target;
            if (!form || !form.method || form.method.toLowerCase() !== 'post') return;
            if (form.dataset.allowMulti === 'true') return;
            if (form.dataset.submitting === 'true') {
                e.preventDefault();
                return;
            }
            if (e.submitter && e.submitter.name) {
                let hiddenSub = form.querySelector('input[data-pc-submitter="1"]');
                if (!hiddenSub) {
                    hiddenSub = document.createElement('input');
                    hiddenSub.type = 'hidden';
                    hiddenSub.dataset.pcSubmitter = '1';
                    form.appendChild(hiddenSub);
                }
                hiddenSub.name = e.submitter.name;
                hiddenSub.value = e.submitter.value || '';
            }
            form.dataset.submitting = 'true';
            setTimeout(function () {
                form.querySelectorAll('button[type="submit"], input[type="submit"]').forEach(function (btn) {
                    if (!btn.disabled) {
                        btn.dataset.origHtml = btn.innerHTML;
                        btn.disabled = true;
                        const inTableCell = !!btn.closest('td');
                        if (!inTableCell && btn.innerHTML.indexOf('spinner-border') === -1 && btn.innerText.trim().length > 1) {
                            btn.innerHTML = '<span class="spinner-border spinner-border-sm me-1"></span>Đang xử lý...';
                        }
                    }
                });
            }, 0);
            setTimeout(function () {
                form.dataset.submitting = 'false';
                form.querySelectorAll('button[type="submit"], input[type="submit"]').forEach(function (btn) {
                    if (btn.dataset.origHtml) {
                        btn.disabled = false;
                        btn.innerHTML = btn.dataset.origHtml;
                    }
                });
            }, 8000);
        });
    });

    window.addEventListener('pageshow', function () {
        document.querySelectorAll('form[data-submitting="true"]').forEach(function (form) {
            form.dataset.submitting = 'false';
            form.querySelectorAll('button[type="submit"], input[type="submit"]').forEach(function (btn) {
                if (btn.dataset.origHtml) {
                    btn.disabled = false;
                    btn.innerHTML = btn.dataset.origHtml;
                }
            });
        });
    });
})(window);
