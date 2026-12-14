package com.polycoffee.util;

import jakarta.servlet.http.HttpServletRequest;

import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Map;
import java.util.Properties;

/**
 * Quan ly cau hinh tap trung va bao mat cho he thong PolyCoffee.
 * Thu tu uu tien doc gia tri:
 * 1. Bien moi truong (ENV)
 * 2. Tep cau hinh cuc bo (C:/polycoffee_config/application-local.properties hoac classpath /application-local.properties)
 * 3. Tep mau /application.properties (ho tro placeholder ${ENV_NAME:default})
 *
 * Rang buoc bao mat: sepay.bypass luon bi khoa cung = false.
 * @author Nam (Nhóm PolyCoffee - JAV102)
 */
public final class AppConfig {

    private static final String EXTERNAL_LOCAL_CONFIG = "C:/polycoffee_config/application-local.properties";
    private static final String DEFAULT_DB_URL =
            "jdbc:sqlserver://localhost:1433;databaseName=polycoffee;encrypt=true;trustServerCertificate=true;";
    private static final String DEFAULT_UPLOAD_DIR = "C:/polycoffee_images";

    private static volatile Properties cachedProps;

    private AppConfig() {
    }

    public static String getDbUrl() {
        return get("db.url", new String[]{"DB_URL", "POLYCOFFEE_DB_URL"}, DEFAULT_DB_URL);
    }

    public static String getDbUser() {
        return get("db.user", new String[]{"DB_USER", "POLYCOFFEE_DB_USER"}, "sa");
    }

    public static String getDbPassword() {
        return get("db.password", new String[]{"DB_PASSWORD", "POLYCOFFEE_DB_PASSWORD", "POLYCOFFEE_DB_PASS"}, "");
    }

    public static String getEmailUser() {
        return get("email.user", new String[]{"EMAIL_USER", "POLYCOFFEE_SMTP_USER"}, "");
    }

    public static String getEmailPassword() {
        return get("email.password", new String[]{"EMAIL_PASSWORD", "POLYCOFFEE_SMTP_PASS"}, "");
    }

    public static String getSepayToken() {
        return get("sepay.token", new String[]{"SEPAY_TOKEN", "POLYCOFFEE_SEPAY_TOKEN"}, "");
    }

    public static String getSepayBankCode() {
        return get("sepay.bank.code", new String[]{"SEPAY_BANK_CODE"}, "");
    }

    public static String getSepayAccountNumber() {
        return get("sepay.account.number", new String[]{"SEPAY_ACCOUNT_NUMBER"}, "");
    }

    public static String getSepayAccountName() {
        return get("sepay.account.name", new String[]{"SEPAY_ACCOUNT_NAME"}, "POLYCOFFEE");
    }

    /**
     * Khoa cung co bypass Webhook SePay = false trong van hanh thuc te.
     */
    public static boolean isSepayBypassAllowed() {
        return false;
    }

    public static String getUploadDir() {
        String dir = get("upload.dir", new String[]{"UPLOAD_DIR", "POLYCOFFEE_UPLOAD_DIR"}, DEFAULT_UPLOAD_DIR);
        return (dir == null || dir.isBlank()) ? DEFAULT_UPLOAD_DIR : dir.trim();
    }

    public static String getAppBaseUrl() {
        return get("app.base.url", new String[]{"APP_BASE_URL"}, "");
    }

    public static String buildBaseUrl(HttpServletRequest req) {
        String configured = getAppBaseUrl();
        if (configured != null && !configured.isBlank()) {
            String trimmed = configured.trim();
            return trimmed.endsWith("/") ? trimmed.substring(0, trimmed.length() - 1) : trimmed;
        }
        if (req == null) {
            return "http://localhost:8080";
        }
        String scheme = req.getScheme();
        String host = req.getServerName();
        int port = req.getServerPort();
        boolean defaultPort = ("http".equalsIgnoreCase(scheme) && port == 80)
                || ("https".equalsIgnoreCase(scheme) && port == 443);
        return scheme + "://" + host + (defaultPort ? "" : ":" + port);
    }

    public static void reload() {
        cachedProps = null;
    }

    public static String get(String key, String[] envAliases, String defaultValue) {
        if (envAliases != null) {
            for (String envKey : envAliases) {
                String envVal = System.getenv(envKey);
                if (envVal != null && !envVal.isBlank()) {
                    return envVal.trim();
                }
            }
        }
        Properties props = getProperties();
        String raw = props.getProperty(key);
        if (raw == null) {
            return defaultValue;
        }
        String resolved = resolvePlaceholders(raw.trim());
        return (resolved == null || resolved.isEmpty()) ? defaultValue : resolved;
    }

    private static Properties getProperties() {
        if (cachedProps == null) {
            synchronized (AppConfig.class) {
                if (cachedProps == null) {
                    cachedProps = loadMergedProperties();
                }
            }
        }
        return cachedProps;
    }

    private static Properties loadMergedProperties() {
        Properties merged = new Properties();
        loadClasspathProperties(merged, "/application.properties");
        loadClasspathProperties(merged, "/application-local.properties");
        loadFileProperties(merged, Path.of(EXTERNAL_LOCAL_CONFIG));
        return merged;
    }

    private static void loadClasspathProperties(Properties target, String resourcePath) {
        try (InputStream is = AppConfig.class.getResourceAsStream(resourcePath)) {
            if (is != null) {
                try (InputStreamReader reader = new InputStreamReader(is, StandardCharsets.UTF_8)) {
                    target.load(reader);
                }
            }
        } catch (IOException ignored) {
        }
    }

    private static void loadFileProperties(Properties target, Path path) {
        try {
            if (Files.isRegularFile(path)) {
                try (InputStream is = Files.newInputStream(path);
                     InputStreamReader reader = new InputStreamReader(is, StandardCharsets.UTF_8)) {
                    target.load(reader);
                }
            }
        } catch (IOException ignored) {
        }
    }

    /**
     * Giai quyet cu phap ${ENV_NAME:defaultValue} trong application.properties.
     */
    static String resolvePlaceholders(String raw) {
        if (raw == null || !raw.contains("${")) {
            return raw;
        }
        Map<String, String> env = System.getenv();
        StringBuilder out = new StringBuilder();
        int idx = 0;
        while (idx < raw.length()) {
            int start = raw.indexOf("${", idx);
            if (start < 0) {
                out.append(raw.substring(idx));
                break;
            }
            out.append(raw, idx, start);
            int end = raw.indexOf('}', start + 2);
            if (end < 0) {
                out.append(raw.substring(start));
                break;
            }
            String token = raw.substring(start + 2, end);
            int colon = token.indexOf(':');
            String envName = colon >= 0 ? token.substring(0, colon).trim() : token.trim();
            String fallback = colon >= 0 ? token.substring(colon + 1) : "";
            String envVal = env.get(envName);
            out.append((envVal != null && !envVal.isBlank()) ? envVal.trim() : fallback);
            idx = end + 1;
        }
        return out.toString();
    }
}
