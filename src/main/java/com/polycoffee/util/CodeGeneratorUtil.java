package com.polycoffee.util;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Collection;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.concurrent.atomic.AtomicInteger;

/**
 * Tiện ích sinh mã định danh tuần tự chuẩn cho toàn bộ hệ thống PolyCoffee (JAV102).
 * Quy chuẩn:
 * - DM0001, SP0001, TP0001, NV0001, KH0001 (tăng tuần tự MAX + 1, 4 chữ số)
 * - CAyyyyMMdd-01 (Phiên ca làm việc theo ngày, 2 chữ số)
 * - DHyyyyMMdd-0001 (Đơn hàng POS/WEB theo ngày, 4 chữ số)
 * - PC-001 (Mã nhận đồ theo ngày, 3 chữ số)
 * @author Quang (Nhóm PolyCoffee - JAV102)
 */
public final class CodeGeneratorUtil {

    private static final DateTimeFormatter DATE_FMT = DateTimeFormatter.ofPattern("yyyyMMdd");
    private static final DateTimeFormatter TS_FMT = DateTimeFormatter.ofPattern("yyyyMMdd-HHmmss");
    private static final AtomicInteger PAY_SEQ = new AtomicInteger(0);

    private CodeGeneratorUtil() {
    }

    public static synchronized String nextCategoryCode() {
        return nextSequentialCode("dbo.DANH_MUC", "ma_danh_muc", "DM", 4);
    }

    public static synchronized String nextProductCode() {
        return nextSequentialCode("dbo.SAN_PHAM", "ma_san_pham", "SP", 4);
    }

    public static synchronized String nextToppingCode() {
        return nextSequentialCode("dbo.TOPPING", "ma_topping", "TP", 4);
    }

    public static synchronized String nextStaffCode() {
        return nextSequentialCode("dbo.NHAN_VIEN", "ma_nhan_vien", "NV", 4);
    }

    public static synchronized String nextCustomerCode() {
        return nextSequentialCode("dbo.KHACH_HANG", "ma_khach_hang", "KH", 4);
    }

    public static synchronized String nextShiftCode() {
        return nextShiftCode(LocalDate.now());
    }

    public static synchronized String nextShiftCode(LocalDate date) {
        String prefix = "CA" + date.format(DATE_FMT) + "-";
        return nextSequentialCode("dbo.PHIEN_CA_LAM_VIEC", "ma_ca_lam", prefix, 2);
    }

    public static synchronized String nextOrderCode() {
        return nextOrderCode(LocalDate.now());
    }

    public static synchronized String nextOrderCode(LocalDate date) {
        String prefix = "DH" + date.format(DATE_FMT) + "-";
        return nextSequentialCode("dbo.DON_HANG", "ma_don_hang", prefix, 4);
    }

    public static synchronized String nextPickupCode() {
        return nextPickupCode(LocalDate.now());
    }

    public static synchronized String nextPickupCode(LocalDate date) {
        String orderPrefix = "DH" + date.format(DATE_FMT) + "-%";
        String sql = "SELECT ma_nhan_do FROM dbo.DON_HANG WHERE ma_don_hang LIKE ? AND ma_nhan_do LIKE 'PC-%'";
        List<String> existing = queryCodes(sql, orderPrefix);
        return nextCodeFromExisting(existing, "PC-", 3);
    }

    public static synchronized String nextPendingPaymentRef() {
        int seq = Math.floorMod(PAY_SEQ.incrementAndGet(), 10000);
        return "PAY" + LocalDateTime.now().format(TS_FMT) + "-" + String.format("%04d", seq);
    }

    /**
     * Tính mã tuần tự tiếp theo từ tập mã hiện có trong DB/DAO.
     * Chỉ xét phần hậu tố toàn chữ số có độ dài <= digits để tránh nhiễu bởi dữ liệu rác cũ.
     */
    public static String nextCodeFromExisting(Collection<String> existingCodes, String prefix, int digits) {
        String prefixUpper = prefix.toUpperCase();
        Set<String> existingSet = new HashSet<>();
        int max = 0;

        if (existingCodes != null) {
            for (String raw : existingCodes) {
                if (raw == null) {
                    continue;
                }
                String code = raw.trim().toUpperCase();
                if (code.isEmpty()) {
                    continue;
                }
                existingSet.add(code);
                if (code.startsWith(prefixUpper)) {
                    String suffix = code.substring(prefixUpper.length());
                    if (suffix.matches("\\d+") && suffix.length() <= digits) {
                        int val = Integer.parseInt(suffix);
                        if (val > max) {
                            max = val;
                        }
                    }
                }
            }
        }

        int next = max + 1;
        String fmt = "%0" + digits + "d";
        String candidate = prefix + String.format(fmt, next);
        while (existingSet.contains(candidate.toUpperCase())) {
            next++;
            candidate = prefix + String.format(fmt, next);
        }
        return candidate;
    }

    private static String nextSequentialCode(String table, String column, String prefix, int digits) {
        String sql = "SELECT " + column + " FROM " + table + " WHERE " + column + " LIKE ?";
        List<String> existing = queryCodes(sql, prefix + "%");
        return nextCodeFromExisting(existing, prefix, digits);
    }

    private static List<String> queryCodes(String sql, String likePattern) {
        List<String> codes = new ArrayList<>();
        try (Connection conn = JdbcUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, likePattern);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String val = rs.getString(1);
                    if (val != null && !val.isBlank()) {
                        codes.add(val);
                    }
                }
            }
        } catch (SQLException e) {
            throw new RuntimeException("Loi sinh ma tu dong (" + likePattern + "): " + e.getMessage(), e);
        }
        return codes;
    }
}
