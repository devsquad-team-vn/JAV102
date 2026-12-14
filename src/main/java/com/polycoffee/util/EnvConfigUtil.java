package com.polycoffee.util;

/**
 * Lop tien ich doc cau hinh moi truong khi trien khai VPS / Production (Lab 8 - Slide 8).
 * Dong bo hoan toan voi AppConfig (uu tien ENV -> JVM System.getProperty -> application-local.properties -> application.properties).
 *
 * @author Nam (Nhóm PolyCoffee - JAV102)
 */
public class EnvConfigUtil {

    public static String get(String key, String defaultValue) {
        if (key == null || key.isBlank()) {
            return defaultValue;
        }
        String envVal = System.getenv(key);
        if (envVal != null && !envVal.isBlank()) {
            return envVal.trim();
        }
        String propVal = System.getProperty(key);
        if (propVal != null && !propVal.isBlank()) {
            return propVal.trim();
        }
        return defaultValue;
    }

    public static String getDbUrl() {
        String sysProp = System.getProperty("POLYCOFFEE_DB_URL");
        if (sysProp != null && !sysProp.isBlank()) {
            return sysProp.trim();
        }
        return AppConfig.getDbUrl();
    }

    public static String getDbUser() {
        String sysProp = System.getProperty("POLYCOFFEE_DB_USER");
        if (sysProp != null && !sysProp.isBlank()) {
            return sysProp.trim();
        }
        return AppConfig.getDbUser();
    }

    public static String getDbPassword() {
        String sysProp = System.getProperty("POLYCOFFEE_DB_PASS");
        if (sysProp != null && !sysProp.isBlank()) {
            return sysProp.trim();
        }
        sysProp = System.getProperty("POLYCOFFEE_DB_PASSWORD");
        if (sysProp != null && !sysProp.isBlank()) {
            return sysProp.trim();
        }
        return AppConfig.getDbPassword();
    }

    public static String getSmtpUser() {
        String sysProp = System.getProperty("POLYCOFFEE_SMTP_USER");
        if (sysProp != null && !sysProp.isBlank()) {
            return sysProp.trim();
        }
        return AppConfig.getEmailUser();
    }

    public static boolean isSmtpConfigured() {
        String user = getSmtpUser();
        String pass = get("POLYCOFFEE_SMTP_PASS", AppConfig.getEmailPassword());
        return user != null && !user.isBlank() && pass != null && !pass.isBlank();
    }

    public static boolean isSePayConfigured() {
        String token = get("POLYCOFFEE_SEPAY_TOKEN", AppConfig.getSepayToken());
        return token != null && !token.isBlank();
    }

    public static String getUploadDir() {
        String sysProp = System.getProperty("POLYCOFFEE_UPLOAD_DIR");
        if (sysProp != null && !sysProp.isBlank()) {
            return sysProp.trim();
        }
        return AppConfig.getUploadDir();
    }
}
