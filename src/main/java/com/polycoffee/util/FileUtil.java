package com.polycoffee.util;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.Part;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Set;
import java.util.UUID;

/**
 * Lop tien ich ho tro upload va xoa file anh thong nhat qua AppConfig.getUploadDir() va ImageServlet (/uploads/*).
 *
 * @author Quang (Nhóm PolyCoffee - JAV102)
 */
public class FileUtil {
    private static final String FOLDER = "/uploads/";
    private static final long MAX_FILE_SIZE = 5L * 1024 * 1024;
    private static final Set<String> ALLOWED_EXTENSIONS = Set.of(".jpg", ".jpeg", ".png", ".webp", ".gif");

    public static String upload(HttpServletRequest request, String name) throws IOException {
        try {
            Part part = request.getPart(name);
            if (part == null || part.getSize() == 0 || part.getSize() > MAX_FILE_SIZE) {
                return null;
            }
            String submitted = part.getSubmittedFileName();
            if (submitted == null || submitted.isBlank()) {
                return null;
            }
            String cleanName = Path.of(submitted).getFileName().toString();
            int dotIdx = cleanName.lastIndexOf('.');
            if (dotIdx < 0) {
                return null;
            }
            String ext = cleanName.substring(dotIdx).toLowerCase();
            if (!ALLOWED_EXTENSIONS.contains(ext)) {
                return null;
            }

            String uniqueName = System.currentTimeMillis() + "_" + UUID.randomUUID().toString().substring(0, 8) + ext;
            Path uploadDir = Path.of(AppConfig.getUploadDir()).toAbsolutePath().normalize();
            if (!Files.exists(uploadDir)) {
                Files.createDirectories(uploadDir);
            }
            Path dest = uploadDir.resolve(uniqueName).normalize();
            if (!dest.startsWith(uploadDir)) {
                return null;
            }
            part.write(dest.toString());
            return FOLDER + uniqueName;
        } catch (Exception e) {
            return "";
        }
    }

    public static boolean delete(HttpServletRequest request, String fileNameOrPath) {
        try {
            if (fileNameOrPath == null || fileNameOrPath.isBlank()) {
                return false;
            }
            String fileName = Path.of(fileNameOrPath).getFileName().toString();
            Path extDir = Path.of(AppConfig.getUploadDir()).toAbsolutePath().normalize();
            Path extFile = extDir.resolve(fileName).normalize();
            if (extFile.startsWith(extDir) && Files.isRegularFile(extFile)) {
                return Files.deleteIfExists(extFile);
            }
            String realFolder = request != null ? request.getServletContext().getRealPath(FOLDER) : null;
            if (realFolder != null) {
                Path warDir = Path.of(realFolder).toAbsolutePath().normalize();
                Path warFile = warDir.resolve(fileName).normalize();
                if (warFile.startsWith(warDir) && Files.isRegularFile(warFile)) {
                    return Files.deleteIfExists(warFile);
                }
            }
            return false;
        } catch (Exception e) {
            return false;
        }
    }
}
