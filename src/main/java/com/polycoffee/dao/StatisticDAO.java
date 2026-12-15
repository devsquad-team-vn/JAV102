package com.polycoffee.dao;

import com.polycoffee.entity.BestSellingDrink;
import com.polycoffee.entity.RevenueByDay;
import com.polycoffee.util.DateUtil;
import com.polycoffee.util.JdbcUtil;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

/**
 * DAO thong ke doanh thu & Top 5 do uong ban chay goi Stored Procedure SQL Server (Slide 6 & Lab 6).
 *
 * @author Quý (Nhóm PolyCoffee - JAV102)
 */
public class StatisticDAO {

    /**
     * Goi sp_top_5_best_selling_drinks(@tu_ngay, @den_ngay), co fallback sang truy van tham so hoa
     * neu Stored Procedure trong CSDL dang la ban 0 tham so.
     */
    public List<BestSellingDrink> getTop5BestSellingDrinks(Date fromDate, Date toDate) {
        if (fromDate != null && toDate != null && fromDate.after(toDate)) {
            Date tmp = fromDate;
            fromDate = toDate;
            toDate = tmp;
        }

        List<BestSellingDrink> list = new ArrayList<>();
        try (Connection conn = JdbcUtil.getConnection();
             CallableStatement cs = conn.prepareCall("{CALL dbo.sp_top_5_best_selling_drinks(?, ?)}")) {
            if (fromDate != null) {
                cs.setDate(1, new java.sql.Date(fromDate.getTime()));
            } else {
                cs.setNull(1, Types.DATE);
            }
            if (toDate != null) {
                cs.setDate(2, new java.sql.Date(toDate.getTime()));
            } else {
                cs.setNull(2, Types.DATE);
            }
            try (ResultSet rs = cs.executeQuery()) {
                while (rs.next()) {
                    list.add(mapBestSelling(rs));
                }
            }
            return list;
        } catch (SQLException spEx) {
            list.clear();
        }

        StringBuilder sb = new StringBuilder(
                "SELECT TOP 5 sp.id_san_pham, sp.ma_san_pham, sp.ten_san_pham, "
                        + "ISNULL(SUM(ct.so_luong), 0) AS tong_ly_ban_ra, "
                        + "ISNULL(SUM(CAST(ct.so_luong AS BIGINT) * (ct.don_gia_chot + ISNULL(ct.tong_tien_topping, 0))), 0) AS doanh_so_mon "
                        + "FROM dbo.CHI_TIET_DON_HANG ct "
                        + "JOIN dbo.KICH_CO_SAN_PHAM kc ON ct.id_kich_co_sp = kc.id_kich_co_sp "
                        + "JOIN dbo.SAN_PHAM sp ON kc.id_san_pham = sp.id_san_pham "
                        + "JOIN dbo.DON_HANG dh ON ct.id_don_hang = dh.id_don_hang "
                        + "WHERE dh.trang_thai_don = 'COMPLETED' AND dh.trang_thai_tt = 'PAID' "
        );
        List<Object> params = new ArrayList<>();
        if (fromDate != null) {
            sb.append(" AND CAST(dh.ngay_tao AS DATE) >= ?");
            params.add(new java.sql.Date(fromDate.getTime()));
        }
        if (toDate != null) {
            sb.append(" AND CAST(dh.ngay_tao AS DATE) <= ?");
            params.add(new java.sql.Date(toDate.getTime()));
        }
        sb.append(" GROUP BY sp.id_san_pham, sp.ma_san_pham, sp.ten_san_pham ORDER BY tong_ly_ban_ra DESC");

        try (ResultSet rs = JdbcUtil.executeQuery(sb.toString(), params.toArray());
             Statement stmt = rs.getStatement();
             Connection conn = stmt.getConnection()) {
            while (rs.next()) {
                list.add(mapBestSelling(rs));
            }
        } catch (SQLException e) {
            throw new RuntimeException("Loi truy van Top 5 do uong: " + e.getMessage(), e);
        }
        return list;
    }

    /**
     * Goi Stored Procedure sp_revenue_by_day(@tu_ngay, @den_ngay).
     */
    public List<RevenueByDay> getRevenueByDay(Date fromDate, Date toDate) {
        Date effectiveTo = toDate != null ? toDate : new Date();
        Date effectiveFrom = fromDate != null ? fromDate : DateUtil.addDays(effectiveTo, -6);
        if (effectiveFrom.after(effectiveTo)) {
            Date tmp = effectiveFrom;
            effectiveFrom = effectiveTo;
            effectiveTo = tmp;
        }

        List<RevenueByDay> list = new ArrayList<>();
        try (ResultSet rs = JdbcUtil.executeQuery(
                "{CALL dbo.sp_revenue_by_day(?, ?)}",
                new java.sql.Date(effectiveFrom.getTime()),
                new java.sql.Date(effectiveTo.getTime()));
             Statement stmt = rs.getStatement();
             Connection conn = stmt.getConnection()) {
            while (rs.next()) {
                list.add(RevenueByDay.builder()
                        .ngay(rs.getDate("ngay"))
                        .soDonHoanTat(rs.getInt("so_don_hoan_tat"))
                        .doanhThu(rs.getLong("doanh_thu"))
                        .build());
            }
        } catch (SQLException e) {
            throw new RuntimeException("Loi goi sp_revenue_by_day: " + e.getMessage(), e);
        }
        return list;
    }

    private BestSellingDrink mapBestSelling(ResultSet rs) throws SQLException {
        return BestSellingDrink.builder()
                .idSanPham(rs.getInt("id_san_pham"))
                .maSanPham(rs.getString("ma_san_pham"))
                .tenSanPham(rs.getNString("ten_san_pham"))
                .tongLyBanRa(rs.getInt("tong_ly_ban_ra"))
                .doanhSoMon(rs.getLong("doanh_so_mon"))
                .build();
    }
}
