package com.polycoffee.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * Lop tien ich ket noi va thuc thi truy van JDBC cho he thong PolyCoffee.
 * Doc thong tin ket noi bao mat qua AppConfig (ENV / application-local.properties / application.properties).
 *
 * @author Quang (Nhóm PolyCoffee - JAV102)
 */
public class JdbcUtil {
    static String driver = "com.microsoft.sqlserver.jdbc.SQLServerDriver";
    static String dburl = AppConfig.getDbUrl();
    static String username = AppConfig.getDbUser();
    static String password = AppConfig.getDbPassword();

    static {
        try {
            Class.forName(driver);
        } catch (ClassNotFoundException e) {
            e.printStackTrace();
        }
    }

    /**
     * Mo ket noi moi toi CSDL SQL Server polycoffee.
     */
    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(AppConfig.getDbUrl(), AppConfig.getDbUser(), AppConfig.getDbPassword());
    }

    /**
     * Tao PreparedStatement (hoac CallableStatement neu bat dau bang '{') va gan tham so.
     */
    public static PreparedStatement createPreStmt(String sql, Object... values) throws SQLException {
        Connection connection = getConnection();
        PreparedStatement stmt;
        if (sql.trim().startsWith("{")) {
            stmt = connection.prepareCall(sql);
        } else {
            stmt = connection.prepareStatement(sql);
        }
        for (int i = 0; i < values.length; i++) {
            stmt.setObject(i + 1, values[i]);
        }
        return stmt;
    }

    /**
     * Thuc thi cac cau lenh INSERT, UPDATE, DELETE.
     */
    public static int executeUpdate(String sql, Object... values) throws SQLException {
        PreparedStatement stmt = JdbcUtil.createPreStmt(sql, values);
        try (Connection conn = stmt.getConnection(); PreparedStatement ps = stmt) {
            return ps.executeUpdate();
        }
    }

    /**
     * Thuc thi cau lenh SELECT hoac Stored Procedure tra ve ResultSet.
     */
    public static ResultSet executeQuery(String sql, Object... values) throws SQLException {
        PreparedStatement stmt = JdbcUtil.createPreStmt(sql, values);
        return stmt.executeQuery();
    }
}
