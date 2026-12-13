package com.polycoffee.util;

import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.Duration;
import java.util.List;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Tich hop cong thanh toan chuyen khoan that qua SePay API & Webhook (sepay.vn).
 * - Sinh ma QR VietQR theo dung tai khoan ngan hang lien ket tren SePay.
 * - Xac minh giao dich chuyen khoan thuc te qua cache Webhook hoac goi SePay User API.
 * - Tuan thu rang buoc bao mat: sepay.bypass luon khoa cung = false.
 * @author Quang (Nhóm PolyCoffee - JAV102)
 */
public final class SePayUtil {

    private static final String SEPAY_BANK_ACCOUNTS_API = "https://my.sepay.vn/userapi/bankaccounts/list";
    private static final String SEPAY_TRANSACTIONS_API = "https://my.sepay.vn/userapi/transactions/list?limit=25";
    private static final long BANK_CACHE_TTL_MS = 10L * 60L * 1000L;
    private static final long PAYMENT_CACHE_TTL_MS = 24L * 60L * 60L * 1000L;

    private static final HttpClient HTTP = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(8))
            .build();

    private static volatile BankAccountInfo cachedBank;
    private static volatile long bankCachedAtMs = 0L;

    private static final List<VerifiedTransfer> VERIFIED_TRANSFERS = new CopyOnWriteArrayList<>();
    private static final Set<String> CONSUMED_REFS = ConcurrentHashMap.newKeySet();

    public record BankAccountInfo(String bankCode, String accountNumber, String accountName) {
        public boolean isValid() {
            return bankCode != null && !bankCode.isBlank() && accountNumber != null && !accountNumber.isBlank();
        }
    }

    public record VerificationResult(boolean paid, String transactionId, long amountIn, String message) {
    }

    private record VerifiedTransfer(String normalizedContent, long amountIn, String transactionId, long recordedAtMs) {
    }

    private SePayUtil() {
    }

    public static BankAccountInfo resolveBankAccount() {
        String bankCode = AppConfig.getSepayBankCode();
        String accNum = AppConfig.getSepayAccountNumber();
        String accName = AppConfig.getSepayAccountName();
        if (bankCode != null && !bankCode.isBlank() && accNum != null && !accNum.isBlank()) {
            return new BankAccountInfo(bankCode.trim(), accNum.trim(), accName != null ? accName.trim() : "POLYCOFFEE");
        }

        long now = System.currentTimeMillis();
        if (cachedBank != null && (now - bankCachedAtMs) < BANK_CACHE_TTL_MS) {
            return cachedBank;
        }

        String token = AppConfig.getSepayToken();
        if (token == null || token.isBlank()) {
            return new BankAccountInfo("", "", "POLYCOFFEE");
        }

        try {
            HttpRequest req = HttpRequest.newBuilder()
                    .uri(URI.create(SEPAY_BANK_ACCOUNTS_API))
                    .timeout(Duration.ofSeconds(8))
                    .header("Authorization", "Bearer " + token)
                    .header("Accept", "application/json")
                    .GET()
                    .build();
            HttpResponse<String> resp = HTTP.send(req, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            if (resp.statusCode() >= 200 && resp.statusCode() < 300) {
                BankAccountInfo parsed = parseFirstBankAccount(resp.body(), accName);
                if (parsed.isValid()) {
                    cachedBank = parsed;
                    bankCachedAtMs = now;
                    return parsed;
                }
            }
        } catch (Exception e) {
            System.err.println("[SEPAY BANK INFO ERROR] " + e.getMessage());
        }
        return new BankAccountInfo("", "", "POLYCOFFEE");
    }

    static BankAccountInfo parseFirstBankAccount(String json, String fallbackName) {
        if (json == null || json.isBlank()) {
            return new BankAccountInfo("", "", fallbackName != null ? fallbackName : "POLYCOFFEE");
        }
        String bankBrand = extractJsonString(json, "bank_brand_name");
        if (bankBrand.isBlank()) {
            bankBrand = extractJsonString(json, "bank_short_name");
        }
        String accNum = extractJsonString(json, "account_number");
        String holder = extractJsonString(json, "account_holder_name");
        if (holder.isBlank()) {
            holder = (fallbackName != null && !fallbackName.isBlank()) ? fallbackName : "POLYCOFFEE";
        }
        return new BankAccountInfo(bankBrand, accNum, holder);
    }

    public static String buildQrImageUrl(long amount, String transferContent) {
        BankAccountInfo bank = resolveBankAccount();
        if (!bank.isValid() || amount <= 0 || transferContent == null || transferContent.isBlank()) {
            return "";
        }
        return "https://qr.sepay.vn/img?acc=" + urlEncode(bank.accountNumber())
                + "&bank=" + urlEncode(bank.bankCode())
                + "&amount=" + amount
                + "&des=" + urlEncode(transferContent.trim())
                + "&template=compact";
    }

    public static boolean isValidWebhookToken(String authHeader) {
        String configured = AppConfig.getSepayToken();
        if (configured == null || configured.isBlank() || authHeader == null || authHeader.isBlank()) {
            return false;
        }
        String provided = authHeader.trim();
        if (provided.regionMatches(true, 0, "Apikey ", 0, 7)) {
            provided = provided.substring(7).trim();
        } else if (provided.regionMatches(true, 0, "Bearer ", 0, 7)) {
            provided = provided.substring(7).trim();
        }
        return MessageDigest.isEqual(
                configured.trim().getBytes(StandardCharsets.UTF_8),
                provided.getBytes(StandardCharsets.UTF_8)
        );
    }

    public static void recordWebhookPayment(String content, long amountIn, String transactionId) {
        if (content == null || content.isBlank() || amountIn <= 0) {
            return;
        }
        cleanupOldTransfers();
        String norm = normalizeRef(content);
        if (!norm.isEmpty()) {
            VERIFIED_TRANSFERS.add(new VerifiedTransfer(norm, amountIn, transactionId != null ? transactionId : "", System.currentTimeMillis()));
        }
    }

    public static boolean consumePaymentRef(String paymentRef) {
        String needle = normalizeRef(paymentRef);
        if (needle.isEmpty()) {
            return false;
        }
        boolean added = CONSUMED_REFS.add(needle);
        if (added) {
            VERIFIED_TRANSFERS.removeIf(vt -> vt.normalizedContent().contains(needle));
        }
        return added;
    }

    public static VerificationResult verifyPayment(String paymentRef, long requiredAmount) {
        if (requiredAmount <= 0) {
            return new VerificationResult(true, "FREE_0", 0L, "Don hang 0d hop le");
        }
        if (AppConfig.isSepayBypassAllowed()) {
            return new VerificationResult(true, "BYPASS", requiredAmount, "Bypass");
        }
        String needle = normalizeRef(paymentRef);
        if (needle.isEmpty()) {
            return new VerificationResult(false, "", 0L, "Ma tham chieu thanh toan khong hop le!");
        }
        if (CONSUMED_REFS.contains(needle)) {
            return new VerificationResult(false, "", 0L, "Ma giao dich nay da duoc su dung cho mot don hang khac!");
        }

        cleanupOldTransfers();
        for (VerifiedTransfer vt : VERIFIED_TRANSFERS) {
            if (vt.normalizedContent().contains(needle) && vt.amountIn() >= requiredAmount) {
                return new VerificationResult(true, vt.transactionId(), vt.amountIn(), "Da xac nhan chuyen khoan qua SePay Webhook!");
            }
        }

        String token = AppConfig.getSepayToken();
        if (token == null || token.isBlank()) {
            return new VerificationResult(false, "", 0L, "Chua cau hinh SEPAY_TOKEN trong he thong!");
        }

        try {
            HttpRequest req = HttpRequest.newBuilder()
                    .uri(URI.create(SEPAY_TRANSACTIONS_API))
                    .timeout(Duration.ofSeconds(8))
                    .header("Authorization", "Bearer " + token)
                    .header("Accept", "application/json")
                    .GET()
                    .build();
            HttpResponse<String> resp = HTTP.send(req, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            if (resp.statusCode() >= 200 && resp.statusCode() < 300) {
                VerificationResult apiMatch = findMatchingTransactionInJson(resp.body(), needle, requiredAmount);
                if (apiMatch.paid()) {
                    recordWebhookPayment(needle, apiMatch.amountIn(), apiMatch.transactionId());
                    return apiMatch;
                }
            }
        } catch (Exception e) {
            return new VerificationResult(false, "", 0L, "Khong the ket noi SePay API de kiem tra giao dich: " + e.getMessage());
        }

        return new VerificationResult(false, "", 0L,
                "SePay chua ghi nhan khoan chuyen " + paymentRef + " voi so tien " + requiredAmount + "d!");
    }

    static VerificationResult findMatchingTransactionInJson(String json, String needle, long requiredAmount) {
        if (json == null || json.isBlank()) {
            return new VerificationResult(false, "", 0L, "Khong co du lieu giao dich SePay");
        }
        int arrIdx = json.indexOf("\"transactions\"");
        String slice = arrIdx >= 0 ? json.substring(arrIdx) : json;
        String[] blocks = slice.split("\\},\\s*\\{");
        for (String block : blocks) {
            long amountIn = parseAmount(extractJsonNumberOrString(block, "amount_in"));
            String content = extractJsonString(block, "transaction_content");
            String code = extractJsonString(block, "code");
            String id = extractJsonNumberOrString(block, "id");
            String combined = normalizeRef(content + " " + code);
            if (amountIn >= requiredAmount && combined.contains(needle)) {
                return new VerificationResult(true, id, amountIn, "Da xac nhan giao dich SePay #" + id);
            }
        }
        return new VerificationResult(false, "", 0L, "Chua tim thay giao dich khop");
    }

    public static String normalizeRef(String raw) {
        if (raw == null) {
            return "";
        }
        return raw.replaceAll("[^A-Za-z0-9]", "").toUpperCase();
    }

    public static String extractJsonString(String json, String key) {
        Pattern p = Pattern.compile("\"" + Pattern.quote(key) + "\"\\s*:\\s*\"((?:\\\\.|[^\"\\\\])*)\"");
        Matcher m = p.matcher(json);
        return m.find() ? m.group(1).replace("\\\"", "\"").replace("\\\\", "\\") : "";
    }

    public static String extractJsonNumberOrString(String json, String key) {
        Pattern p = Pattern.compile("\"" + Pattern.quote(key) + "\"\\s*:\\s*(?:\"([^\"]*)\"|([0-9]+(?:\\.[0-9]+)?))");
        Matcher m = p.matcher(json);
        if (!m.find()) {
            return "";
        }
        return m.group(1) != null ? m.group(1) : (m.group(2) != null ? m.group(2) : "");
    }

    public static long parseAmount(String raw) {
        if (raw == null || raw.isBlank()) {
            return 0L;
        }
        try {
            return (long) Double.parseDouble(raw.trim());
        } catch (NumberFormatException e) {
            return 0L;
        }
    }

    private static void cleanupOldTransfers() {
        long cutoff = System.currentTimeMillis() - PAYMENT_CACHE_TTL_MS;
        VERIFIED_TRANSFERS.removeIf(t -> t.recordedAtMs() < cutoff);
    }

    private static String urlEncode(String val) {
        return URLEncoder.encode(val, StandardCharsets.UTF_8);
    }
}
