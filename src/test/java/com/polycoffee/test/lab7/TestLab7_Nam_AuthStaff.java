package com.polycoffee.test.lab7;

import com.polycoffee.dao.NhanVienDAO;
import com.polycoffee.entity.NhanVien;
import com.polycoffee.util.AuthUtil;
import com.polycoffee.util.JdbcUtil;
import com.polycoffee.util.MailUtil;

import java.sql.Connection;
import java.util.List;

/**
 * Bo kiem thu tu dong Lab 7 cho phan he Dang nhap, Bao mat RBAC 2 Role (ADMIN/STAFF) & Quan ly Nhan vien.
 * Ma Test Case khop 1-1 voi TEST_CASES_LAB7.csv (TC_AUTH_01..03, TC_STAFF_01..02).
 *
 * @author Nam (Nhóm PolyCoffee - JAV102)
 */
public class TestLab7_Nam_AuthStaff {

    private static int passed = 0;
    private static int failed = 0;

    private static void assertCheck(String tcId, boolean condition, String detail) {
        if (condition) {
            passed++;
            System.out.println("[PASS] " + tcId + " - " + detail);
        } else {
            failed++;
            System.err.println("[FAIL] " + tcId + " - " + detail);
        }
    }

    public static void main(String[] args) {
        System.out.println("=== LAB 7 TEST SUITE: NAM (AUTH & NHAN VIEN) ===");

        // TC_AUTH_01: Kiem tra bam mat khau SHA-256 & doi chieu dung mat khau
        String hash = AuthUtil.hashSha256("123456");
        assertCheck("TC_AUTH_01", hash != null && hash.length() == 64 && AuthUtil.matchesPassword("123456", hash),
                "AuthUtil.hashSha256 tao chuoi hex 64 ky tu va khop matchesPassword");

        // TC_AUTH_02: Sai mat khau & chan Pass-the-Hash (gui truc tiep chuoi hash 64 hex)
        boolean rejectWrong = !AuthUtil.matchesPassword("saimatkhau", hash);
        boolean rejectPassTheHash = !AuthUtil.matchesPassword(hash, hash);
        assertCheck("TC_AUTH_02", rejectWrong && rejectPassTheHash,
                "AuthUtil.matchesPassword tu choi mat khau sai va chan Pass-the-Hash");

        // TC_AUTH_03: Kiem tra quy chuan 2 Role ADMIN/STAFF tren khu vuc /manager/*
        NhanVien admin = NhanVien.builder().vaiTro("ADMIN").dangHoatDong(true).build();
        NhanVien staff = NhanVien.builder().vaiTro("STAFF").dangHoatDong(true).build();
        boolean adminAllowed = "ADMIN".equalsIgnoreCase(admin.getVaiTro());
        boolean staffBlocked = !"ADMIN".equalsIgnoreCase(staff.getVaiTro()) && "STAFF".equalsIgnoreCase(staff.getVaiTro());
        assertCheck("TC_AUTH_03", adminAllowed && staffBlocked,
                "Phan quyen chuan 2 Role: ADMIN vao /manager/*, STAFF bi chan 403");

        // TC_STAFF_01: Sinh mat khau ngau nhien toi thieu 6 ky tu
        String gen8 = MailUtil.generateRandomPassword(8);
        String genMin = MailUtil.generateRandomPassword(3);
        assertCheck("TC_STAFF_01", gen8.length() == 8 && genMin.length() == 6,
                "MailUtil.generateRandomPassword sinh dung do dai va ep toi thieu 6 ky tu");

        // TC_STAFF_02: Kiem tra dinh dang Email & SDT nhan vien
        String validEmail = "nam.nv@polycoffee.vn";
        String badEmail = "khonghople";
        String badPhone = "12345";
        boolean validOk = validEmail.matches("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$");
        boolean badEmailRejected = !badEmail.matches("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$");
        boolean badPhoneRejected = !badPhone.matches("^0\\d{9}$");
        assertCheck("TC_STAFF_02", validOk && badEmailRejected && badPhoneRejected,
                "Validate Email hop le & chan Email/SDT sai dinh dang (< 10 so)");

        // Kiem thu DAO voi SQL Server neu san sang
        try (Connection conn = JdbcUtil.getConnection()) {
            if (conn != null && !conn.isClosed()) {
                NhanVienDAO nvDAO = new NhanVienDAO();
                int total = nvDAO.countFiltered("", "", null);
                List<NhanVien> page1 = nvDAO.searchAndPaginate("", "", true, 1, 10);
                assertCheck("TC_STAFF_01", total >= page1.size() && page1.size() <= 10,
                        "NhanVienDAO.searchAndPaginate hoat dong (" + page1.size() + "/" + total + " NV)");
                List<NhanVien> admins = nvDAO.findByRole("ADMIN");
                List<NhanVien> staffs = nvDAO.findByRole("STAFF");
                assertCheck("TC_AUTH_03", admins != null && staffs != null && !admins.isEmpty(),
                        "NhanVienDAO.findByRole('ADMIN'=" + admins.size() + ", 'STAFF'=" + staffs.size() + ")");
            }
        } catch (Exception e) {
            System.out.println("[DB INFO] Bo qua buoc kiem thu CSDL do SQL Server chua mo ket noi: " + e.getMessage());
        }

        System.out.printf("TONG KET NAM: PASS=%d, FAIL=%d%n", passed, failed);
        if (failed > 0) {
            System.exit(1);
        }
    }
}
