package com.polycoffee.servlet;

import com.polycoffee.util.AppConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

/**
 * Servlet phuc vu anh upload tu thu muc luu tru ngoai WAR (upload.dir).
 * Dam bao anh khong bi mat khi redeploy Tomcat va khop duong dan /uploads/... trong FileUtil.
 * @author Khoa (Nhóm PolyCoffee - JAV102)
 */
@WebServlet("/uploads/*")
public class ImageServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        if (pathInfo == null || pathInfo.isBlank() || "/".equals(pathInfo) || pathInfo.contains("..")) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        String fileName = Path.of(pathInfo).getFileName().toString();
        if (!fileName.matches("^[A-Za-z0-9._-]+$")) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        Path uploadRoot = Path.of(AppConfig.getUploadDir()).toAbsolutePath().normalize();
        Path filePath = uploadRoot.resolve(fileName).normalize();
        if (!filePath.startsWith(uploadRoot) || !Files.isRegularFile(filePath)) {
            String realUploads = req.getServletContext().getRealPath("/uploads");
            if (realUploads != null) {
                Path fallbackRoot = Path.of(realUploads).toAbsolutePath().normalize();
                Path fallbackFile = fallbackRoot.resolve(fileName).normalize();
                if (fallbackFile.startsWith(fallbackRoot) && Files.isRegularFile(fallbackFile)) {
                    filePath = fallbackFile;
                } else {
                    resp.sendError(HttpServletResponse.SC_NOT_FOUND);
                    return;
                }
            } else {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
        }

        String contentType = getServletContext().getMimeType(fileName);
        if (contentType == null) {
            String lower = fileName.toLowerCase();
            if (lower.endsWith(".png")) {
                contentType = "image/png";
            } else if (lower.endsWith(".webp")) {
                contentType = "image/webp";
            } else if (lower.endsWith(".gif")) {
                contentType = "image/gif";
            } else {
                contentType = "image/jpeg";
            }
        }

        resp.setContentType(contentType);
        resp.setContentLengthLong(Files.size(filePath));
        resp.setHeader("Cache-Control", "public, max-age=86400");
        Files.copy(filePath, resp.getOutputStream());
    }
}
