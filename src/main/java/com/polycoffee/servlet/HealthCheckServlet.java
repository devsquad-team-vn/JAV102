package com.polycoffee.servlet;

import com.polycoffee.util.EnvConfigUtil;
import com.polycoffee.util.JdbcUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.text.SimpleDateFormat;
import java.util.Date;

/**
 * Endpoint HealthCheck kiem tra trang thai Tomcat & CSDL SQL Server sau khi deploy (Lab 8 - Slide 8).
 *
 * @author Quang (Nhóm PolyCoffee - JAV102)
 */
@WebServlet("/health")
public class HealthCheckServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.setContentType("application/json; charset=UTF-8");
        resp.setCharacterEncoding("UTF-8");

        boolean dbOk = false;
        String dbStatus;
        try (Connection conn = JdbcUtil.getConnection()) {
            if (conn != null && !conn.isClosed() && conn.isValid(2)) {
                dbOk = true;
                dbStatus = "CONNECTED";
            } else {
                dbStatus = "DISCONNECTED";
            }
        } catch (Exception e) {
            dbStatus = "ERROR: " + escapeJson(e.getMessage());
        }

        resp.setStatus(dbOk ? HttpServletResponse.SC_OK : HttpServletResponse.SC_SERVICE_UNAVAILABLE);

        String now = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ssZ").format(new Date());
        try (PrintWriter out = resp.getWriter()) {
            out.print("{");
            out.print("\"application\":\"PolyCoffee\",");
            out.print("\"status\":\"" + (dbOk ? "UP" : "DEGRADED") + "\",");
            out.print("\"database\":\"" + escapeJson(dbStatus) + "\",");
            out.print("\"smtpConfigured\":" + EnvConfigUtil.isSmtpConfigured() + ",");
            out.print("\"sepayConfigured\":" + EnvConfigUtil.isSePayConfigured() + ",");
            out.print("\"uploadDir\":\"" + escapeJson(EnvConfigUtil.getUploadDir()) + "\",");
            out.print("\"javaVersion\":\"" + escapeJson(System.getProperty("java.version")) + "\",");
            out.print("\"timestamp\":\"" + now + "\"");
            out.print("}");
        }
    }

    private String escapeJson(String s) {
        if (s == null) {
            return "";
        }
        return s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\r", " ").replace("\n", " ");
    }
}
