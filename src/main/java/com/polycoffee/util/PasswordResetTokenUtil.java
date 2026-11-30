package com.polycoffee.util;

import java.security.SecureRandom;
import java.util.Base64;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Quan ly Magic Reset Token dung 1 lan qua Gmail SMTP (het han sau 15 phut).
 * Thay the cho OTP / mat khau demo hien thi man hinh, phi = 0d.
 */
public final class PasswordResetTokenUtil {

    public static final long TOKEN_TTL_MS = 15L * 60L * 1000L;
    private static final SecureRandom RANDOM = new SecureRandom();
    private static final Map<String, ResetToken> TOKENS = new ConcurrentHashMap<>();

    public record ResetToken(String scope, int accountId, String email, long expiresAtMs) {
    }

    private PasswordResetTokenUtil() {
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
    }
}
