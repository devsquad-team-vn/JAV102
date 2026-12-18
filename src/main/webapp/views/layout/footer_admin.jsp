<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- @author Khoa (Nhóm PolyCoffee - JAV102) --%>
        </main>
        <footer class="bg-white border-top px-3 py-2 small text-muted d-flex flex-column flex-sm-row justify-content-between align-items-center gap-1 text-center text-sm-start">
            <span><strong>PolyCoffee</strong> — Botanical Emerald Backoffice &amp; POS</span>
            <span>Nhóm thực hiện: Quang, Nam, Khoa, Kiệt, Quý</span>
        </footer>
    </div>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/polycoffee.js?v=202613"></script>
<c:if test="${not empty sessionScope.user}">
<script>
PolyCoffee.connectOrderSocket('${pageContext.request.contextPath}', function (ev) {
    if (ev && ev.event === 'ACCOUNT_LOCKED' && String(ev.maDonHang) === '${sessionScope.user.idNhanVien}') {
        window.location.href = '${pageContext.request.contextPath}/dang-nhap?msg=account_locked';
    }
});
</script>
</c:if>
</body>
</html>
