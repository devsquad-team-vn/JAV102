package com.polycoffee.util;

import java.security.SecureRandom;
import java.util.Base64;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Quan ly Ma OTP 6 so (va Token) dat lai mat khau dung 1 lan qua Gmail SMTP (het han sau 15 phut).
 * @author Nam (Nhóm PolyCoffee - JAV102)
 */
public final class PasswordResetTokenUtil {

    public static final long TOKEN_TTL_MS = 15L * 60L * 1000L;
    public static final int MAX_VERIFY_ATTEMPTS = 5;
    private static final SecureRandom RANDOM = new SecureRandom();
    private static final Map<String, ResetToken> TOKENS = new ConcurrentHashMap<>();
    private static final Map<String, OtpEntry> OTPS = new ConcurrentHashMap<>();

    public record ResetToken(String scope, int accountId, String email, long expiresAtMs) {
    }

    public record OtpCheckResult(boolean valid, boolean exhausted, String errorMessage, ResetToken token) {
    }

    private static final class OtpEntry {
        final String scope;
        final int accountId;
        final String email;
        final String otpCode;
        final long expiresAtMs;
        int failedAttempts;

        OtpEntry(String scope, int accountId, String email, String otpCode, long expiresAtMs) {
            this.scope = scope;
            this.accountId = accountId;
            this.email = email;
            this.otpCode = otpCode;
            this.expiresAtMs = expiresAtMs;
            this.failedAttempts = 0;
        }
    }

    private PasswordResetTokenUtil() {
    }

    private static String otpKey(String scope, String email) {
        String normScope = scope == null ? "" : scope.trim().toUpperCase();
        String normEmail = email == null ? "" : email.trim().toLowerCase();
        return normScope + ":" + normEmail;
    }

    /**
     * Sinh ma OTP 6 chu so bang SecureRandom (hieu luc 15 phut, toi da 5 lan nhap sai).
     */
    public static String createOtp(String scope, int accountId, String email) {
        cleanupExpired();
        String normScope = scope == null ? "" : scope.trim().toUpperCase();
        String normEmail = email == null ? "" : email.trim();
        String key = otpKey(normScope, normEmail);

        synchronized (OTPS) {
            OTPS.entrySet().removeIf(e ->
                    (e.getValue().scope.equals(normScope) && e.getValue().accountId == accountId)
                            || e.getKey().equals(key));
            String otp = String.format("%06d", RANDOM.nextInt(1_000_000));
            OTPS.put(key, new OtpEntry(normScope, accountId, normEmail, otp, System.currentTimeMillis() + TOKEN_TTL_MS));
            return otp;
        }
    }

    /**
     * Kiem tra va tieu thu ma OTP 6 so (dung 1 lan, khoa/huy sau 5 lan nhap sai).
     */
    public static OtpCheckResult consumeOtp(String scope, String email, String otpCode) {
        String key = otpKey(scope, email);
        String cleanOtp = otpCode == null ? "" : otpCode.trim();
        long now = System.currentTimeMillis();

        synchronized (OTPS) {
            OtpEntry entry = OTPS.get(key);
            if (entry == null || now > entry.expiresAtMs) {
                if (entry != null) {
                    OTPS.remove(key);
                }
                return new OtpCheckResult(
                        false,
                        true,
                        "Mã OTP không tồn tại hoặc đã hết hạn (15 phút). Vui lòng yêu cầu mã mới!",
                        null
                );
            }

            if (!entry.otpCode.equals(cleanOtp)) {
                entry.failedAttempts++;
                if (entry.failedAttempts >= MAX_VERIFY_ATTEMPTS) {
                    OTPS.remove(key);
                    return new OtpCheckResult(
                            false,
                            true,
                            "Bạn đã nhập sai mã OTP quá " + MAX_VERIFY_ATTEMPTS + " lần. Mã OTP đã bị hủy, vui lòng yêu cầu mã mới!",
                            null
                    );
                }
                int remaining = MAX_VERIFY_ATTEMPTS - entry.failedAttempts;
                return new OtpCheckResult(
                        false,
                        false,
                        "Mã OTP không chính xác! (Còn " + remaining + " lần thử)",
                        null
                );
            }

            OTPS.remove(key);
            return new OtpCheckResult(
                    true,
                    false,
                    null,
                    new ResetToken(entry.scope, entry.accountId, entry.email, entry.expiresAtMs)
            );
        }
    }

    public static String createToken(String scope, int accountId, String email) {
        cleanupExpired();
        String normScope = scope == null ? "" : scope.trim().toUpperCase();
        TOKENS.entrySet().removeIf(e ->
                e.getValue().scope().equals(normScope) && e.getValue().accountId() == accountId);

        byte[] bytes = new byte[32];
        RANDOM.nextBytes(bytes);
        String token = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
        TOKENS.put(token, new ResetToken(normScope, accountId, email, System.currentTimeMillis() + TOKEN_TTL_MS));
        return token;
    }

    public static ResetToken peekValid(String token, String scope) {
        if (token == null || token.isBlank()) {
            return null;
        }
        String normScope = scope == null ? "" : scope.trim().toUpperCase();
        ResetToken entry = TOKENS.get(token.trim());
        if (entry == null) {
            return null;
        }
        if (System.currentTimeMillis() > entry.expiresAtMs() || !entry.scope().equals(normScope)) {
            if (System.currentTimeMillis() > entry.expiresAtMs()) {
                TOKENS.remove(token.trim());
            }
            return null;
        }
        return entry;
    }

    public static ResetToken consumeValid(String token, String scope) {
        if (token == null || token.isBlank()) {
            return null;
        }
        String clean = token.trim();
        String normScope = scope == null ? "" : scope.trim().toUpperCase();
        ResetToken entry = TOKENS.get(clean);
        if (entry == null || System.currentTimeMillis() > entry.expiresAtMs() || !entry.scope().equals(normScope)) {
            if (entry != null && System.currentTimeMillis() > entry.expiresAtMs()) {
                TOKENS.remove(clean);
            }
            return null;
        }
        ResetToken removed = TOKENS.remove(clean);
        return (removed != null && System.currentTimeMillis() <= removed.expiresAtMs()
                && removed.scope().equals(normScope)) ? removed : null;
    }

    private static void cleanupExpired() {
        long now = System.currentTimeMillis();
        TOKENS.entrySet().removeIf(e -> now > e.getValue().expiresAtMs());
        synchronized (OTPS) {
            OTPS.entrySet().removeIf(e -> now > e.getValue().expiresAtMs);
        }
    }
}
