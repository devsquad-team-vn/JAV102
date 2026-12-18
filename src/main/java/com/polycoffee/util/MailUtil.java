package com.polycoffee.util;

import jakarta.mail.Authenticator;
import jakarta.mail.Message;
import jakarta.mail.PasswordAuthentication;
import jakarta.mail.Session;
import jakarta.mail.Transport;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;

import java.security.SecureRandom;
import java.util.Properties;

/**
 * Lop tien ich gui Email that qua Gmail SMTP (App Password - mien phi 0d).
 * Doc thong tin xac thuc tu AppConfig (ENV / application-local.properties).
 * Khong in mat khau hoac token ra man hinh o che do demo.
 *
 * @author Nam (Nhóm PolyCoffee - JAV102)
 */
public class MailUtil {
    private static final String CHARS = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789@#";
    private static final SecureRandom RANDOM = new SecureRandom();

    public static String generateRandomPassword(int length) {
        int len = Math.max(6, length);
        StringBuilder sb = new StringBuilder(len);
        for (int i = 0; i < len; i++) {
            sb.append(CHARS.charAt(RANDOM.nextInt(CHARS.length())));
        }
        return sb.toString();
    }

    public static boolean sendPasswordResetOtpEmail(String toEmail, String hoTen, String otpCode) {
        String subject = "[PolyCoffee] Mã OTP đặt lại mật khẩu (Hiệu lực 15 phút)";
        String body = "Xin chào " + (hoTen != null ? hoTen : "bạn") + ",\n\n"
                + "Hệ thống PolyCoffee nhận được yêu cầu đặt lại mật khẩu cho tài khoản của bạn.\n"
                + "Mã OTP xác thực dùng một lần của bạn là: " + otpCode + "\n\n"
                + "Mã OTP có hiệu lực trong 15 phút. Vui lòng không chia sẻ mã này cho bất kỳ ai.\n"
                + "Nếu bạn không thực hiện yêu cầu này, vui lòng bỏ qua email này để đảm bảo an toàn.\n"
                + "Trân trọng,\nPolyCoffee System";
        return sendEmail(toEmail, subject, body);
    }

    public static boolean sendActivationOtpEmail(String toEmail, String hoTen, String otpCode) {
        String subject = "[PolyCoffee] Mã OTP kích hoạt tài khoản thành viên (Hiệu lực 15 phút)";
        String body = "Xin chào " + (hoTen != null ? hoTen : "Quý khách") + ",\n\n"
                + "Bạn đang thực hiện kích hoạt tài khoản thành viên PolyCoffee bằng Mã PIN in trên hóa đơn tại quầy.\n"
                + "Mã OTP xác thực dùng một lần của bạn là: " + otpCode + "\n\n"
                + "Mã OTP có hiệu lực trong 15 phút (tối đa 5 lần nhập). Vui lòng không chia sẻ mã này cho bất kỳ ai.\n"
                + "(Lưu ý: Trong quy mô demo học tập, hệ thống gửi OTP qua Gmail; khi triển khai vận hành thực tế tại cửa hàng, OTP sẽ được gửi trực tiếp qua SMS tới số điện thoại khách hàng.)\n\n"
                + "Trân trọng,\nPolyCoffee System";
        return sendEmail(toEmail, subject, body);
    }

    public static boolean sendPasswordResetLinkEmail(String toEmail, String hoTen, String resetLink) {
        String subject = "[PolyCoffee] Liên kết đặt lại mật khẩu (Hiệu lực 15 phút)";
        String body = "Xin chào " + (hoTen != null ? hoTen : "bạn") + ",\n\n"
                + "Hệ thống PolyCoffee nhận được yêu cầu đặt lại mật khẩu cho tài khoản của bạn.\n"
                + "Vui lòng bấm vào liên kết bảo mật dùng một lần dưới đây (hiệu lực trong 15 phút):\n\n"
                + resetLink + "\n\n"
                + "Nếu bạn không thực hiện yêu cầu này, vui lòng bỏ qua email này để đảm bảo an toàn.\n"
                + "Trân trọng,\nPolyCoffee System";
        return sendEmail(toEmail, subject, body);
    }

    public static boolean sendResetPasswordEmail(String toEmail, String hoTen, String newPassword) {
        String subject = "[PolyCoffee] Cấp lại mật khẩu đăng nhập tài khoản nhân viên";
        String body = "Xin chào " + (hoTen != null ? hoTen : "bạn") + ",\n\n"
                + "Quản trị viên hệ thống PolyCoffee vừa cấp lại mật khẩu đăng nhập mới cho bạn.\n"
                + "Mật khẩu mới của bạn là: " + newPassword + "\n\n"
                + "Vui lòng đăng nhập và đổi lại mật khẩu ngay khi có thể.\n"
                + "Trân trọng,\nPolyCoffee System";
        return sendEmail(toEmail, subject, body);
    }

    public static boolean sendEmail(String toEmail, String subject, String body) {
        final String smtpUser = AppConfig.getEmailUser();
        final String smtpPass = AppConfig.getEmailPassword();

        if (toEmail == null || toEmail.isBlank()
                || smtpUser == null || smtpUser.isBlank()
                || smtpPass == null || smtpPass.isBlank()) {
            System.err.println("[MAIL CONFIG ERROR] Thieu email nguoi nhan hoac cau hinh email.user / email.password.");
            return false;
        }

        try {
            Properties props = new Properties();
            props.put("mail.smtp.auth", "true");
            props.put("mail.smtp.starttls.enable", "true");
            props.put("mail.smtp.host", "smtp.gmail.com");
            props.put("mail.smtp.port", "587");
            props.put("mail.smtp.ssl.protocols", "TLSv1.2 TLSv1.3");
            props.put("mail.smtp.connectiontimeout", "8000");
            props.put("mail.smtp.timeout", "8000");

            Session session = Session.getInstance(props, new Authenticator() {
                @Override
                protected PasswordAuthentication getPasswordAuthentication() {
                    return new PasswordAuthentication(smtpUser, smtpPass);
                }
            });

            MimeMessage msg = new MimeMessage(session);
            msg.setFrom(new InternetAddress(smtpUser, "PolyCoffee System", "UTF-8"));
            msg.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail.trim()));
            msg.setSubject(subject, "UTF-8");
            msg.setText(body, "UTF-8");

            Transport.send(msg);
            return true;
        } catch (Exception e) {
            System.err.println("[MAIL ERROR] Khong the gui Gmail SMTP toi " + toEmail + ": " + e.getMessage());
            return false;
        }
    }
}
